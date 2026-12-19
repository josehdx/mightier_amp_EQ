import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../audio/models/trackAutomation.dart';
import '../audio/setlist_player/setlistPlayerState.dart';
import '../platform/presetsStorage.dart';
import '../platform/simpleSharedPrefs.dart';
import 'NuxDeviceControl.dart';
import 'bleMidiHandler.dart';
import 'devices/NuxDevice.dart';
import 'devices/communication/namProCommunication.dart';
import 'devices/presets/NamProPreset.dart';

typedef PresetJsonMap = Map<String, dynamic>;

enum PresetTapResult { switched, synced, blockedWhilePlaying, ignored }

class PresetSyncStatus {
  final bool isSyncing;
  final int current;
  final int total;
  final String presetName;
  final Color? channelColor;

  const PresetSyncStatus({
    this.isSyncing = false,
    this.current = 0,
    this.total = 0,
    this.presetName = "",
    this.channelColor,
  });
}

class PresetPreloader {
  static final PresetPreloader instance = PresetPreloader._();
  PresetPreloader._();

  final ValueNotifier<PresetSyncStatus> statusNotifier =
      ValueNotifier<PresetSyncStatus>(const PresetSyncStatus());

  // Tracks which preset JSON is currently staged in each hardware slot (0..6)
  final Map<int, PresetJsonMap> _slotToPreset =
      <int, PresetJsonMap>{};
  final Map<String, int> _keyToSlot = <String, int>{};
  final Map<String, int> _uuidToSlot = <String, int>{};
  final Set<String> _activeSongPresetKeys = <String>{};

  String _loadedDeviceId = "";
  String _activeCategoryName = "";
  bool _editorAudioPlaying = false;
  DateTime _suppressHardwareEchoUntil = DateTime.fromMillisecondsSinceEpoch(0);
  Future<void>? _activeSync;

  bool get isSyncing => statusNotifier.value.isSyncing;
  String get activeCategoryName => _activeCategoryName;

  int _manualSelectionEpoch = 0;
  int get manualSelectionEpoch => _manualSelectionEpoch;

  late final ValueNotifier<bool> keepManualPresetOnResumeNotifier =
      ValueNotifier<bool>(
    SharedPrefs().getInt(SettingsKeys.keepManualPresetOnResume, 1) != 0,
  );

  bool get keepManualPresetOnResume =>
      SharedPrefs().getInt(SettingsKeys.keepManualPresetOnResume, 1) != 0;

  void setKeepManualPresetOnResume(bool value) {
    SharedPrefs().setInt(
      SettingsKeys.keepManualPresetOnResume,
      value ? 1 : 0,
    );
    keepManualPresetOnResumeNotifier.value = value;
    _log("keepManualPresetOnResume=$value");
  }

  void recordManualPresetSelection([String reason = ""]) {
    _manualSelectionEpoch++;
    if (reason.isNotEmpty) {
      _log("manualSelectionEpoch=$_manualSelectionEpoch ($reason)");
    }
  }

  void _log(String msg) {
    // Uses print() so entries appear in both adb logcat and in-app Debug Console
    // ignore: avoid_print
    print("[Preloader] $msg");
  }

  void setEditorAudioPlaying(bool playing) {
    _editorAudioPlaying = playing;
  }

  /// True strictly while a song is actively playing (false when paused or stopped).
  bool get isAnySongPlaying {
    if (_editorAudioPlaying) return true;
    final sps = SetlistPlayerState.instance();
    if (sps.state == PlayerState.play) return true;
    if (sps.automation?.playing == true) return true;
    return false;
  }

  bool shouldIgnoreHardwareChannelEcho(int incomingSlot, int currentSlot) {
    if (isSyncing) return true;
    if (incomingSlot == currentSlot &&
        DateTime.now().isBefore(_suppressHardwareEchoUntil)) {
      return true;
    }
    return false;
  }

  void _markEchoSuppression([int ms = 350]) {
    _suppressHardwareEchoUntil =
        DateTime.now().add(Duration(milliseconds: ms));
  }

  void onDisconnected() {
    _log("onDisconnected -> clearing cache (was activeCat='$_activeCategoryName')");
    _slotToPreset.clear();
    _keyToSlot.clear();
    _uuidToSlot.clear();
    _activeSongPresetKeys.clear();
    _loadedDeviceId = "";
    _activeCategoryName = "";
    statusNotifier.value = const PresetSyncStatus();
  }

  void invalidateCache() {
    _log("invalidateCache -> clearing cache (was activeCat='$_activeCategoryName')");
    _slotToPreset.clear();
    _keyToSlot.clear();
    _uuidToSlot.clear();
    _activeSongPresetKeys.clear();
    _activeCategoryName = "";
  }

  void invalidateSlot(int slot) {
    final PresetJsonMap? removed = _slotToPreset.remove(slot);
    if (removed != null) {
      final String k = _presetKey(removed);
      if (_keyToSlot[k] == slot) _keyToSlot.remove(k);
      final String u = (removed["uuid"] ?? "").toString().trim();
      if (u.isNotEmpty && _uuidToSlot[u] == slot) _uuidToSlot.remove(u);
      _log("invalidateSlot($slot) removed '${removed['name']}'");
    }
  }

  void _ensureDeviceCacheValid(NuxDevice dev) {
    if (_loadedDeviceId != dev.productStringId) {
      if (_loadedDeviceId.isNotEmpty) {
        _log("device changed '$_loadedDeviceId' -> '${dev.productStringId}', clearing cache");
      }
      _slotToPreset.clear();
      _keyToSlot.clear();
      _uuidToSlot.clear();
      _activeSongPresetKeys.clear();
      _activeCategoryName = "";
      _loadedDeviceId = dev.productStringId;
    }
  }

  /// Composite key: stays unique even if two presets in presets.json share a
  /// duplicate or empty UUID.
  String _presetKey(PresetJsonMap preset) {
    final String u = (preset["uuid"] ?? "").toString().trim();
    final String prod = (preset["product_id"] ?? "").toString();
    final String name = (preset["name"] ?? "").toString();
    final int ch =
        (preset["channel"] is num) ? (preset["channel"] as num).toInt() : 0;
    return "$u|$prod|$ch|$name";
  }

  PresetJsonMap? _safeMap(dynamic raw) {
    if (raw is Map) {
      return PresetJsonMap.from(raw);
    }
    return null;
  }

  String _findCategoryNameForPreset(PresetJsonMap preset) {
    final dynamic cat = PresetsStorage().findCategoryOfPreset(preset);
    if (cat is Map && cat["name"] != null) {
      return cat["name"].toString();
    }
    return "";
  }

  int? getLoadedSlotForUuid(String? uuid) {
    if (uuid == null || uuid.isEmpty) return null;
    final dev = NuxDeviceControl.instance().device;
    if (_loadedDeviceId != dev.productStringId) return null;
    return _uuidToSlot[uuid];
  }

  int? _getLoadedSlotForPreset(PresetJsonMap preset) {
    final dev = NuxDeviceControl.instance().device;
    if (_loadedDeviceId != dev.productStringId) return null;
    final String key = _presetKey(preset);
    final int? byKey = _keyToSlot[key];
    if (byKey != null) return byKey;
    final String u = (preset["uuid"] ?? "").toString().trim();
    if (u.isNotEmpty) {
      final int? byUuid = _uuidToSlot[u];
      if (byUuid != null) {
        final PresetJsonMap? staged = _slotToPreset[byUuid];
        if (staged != null && (staged["name"] ?? "") == (preset["name"] ?? "")) {
          return byUuid;
        }
      }
    }
    return null;
  }

  bool isPresetAllowedWhilePlaying(PresetJsonMap preset) {
    final String key = _presetKey(preset);
    if (_activeSongPresetKeys.contains(key)) return true;
    final String cat = _findCategoryNameForPreset(preset);
    if (_activeCategoryName.isNotEmpty && cat == _activeCategoryName) {
      return true;
    }
    return false;
  }

  /// Called by NuxDevice._handleChannelChange when the user switches channels on
  /// hardware or via MIDI footswitch, keeping UI parameters and list highlight synced.
  void onHardwareChannelChanged(int slot) {
    if (isSyncing) return;
    final ctrl = NuxDeviceControl.instance();
    final dev = ctrl.device;
    if (_loadedDeviceId != dev.productStringId) return;
    final PresetJsonMap? staged = _slotToPreset[slot];
    if (staged == null) return;

    _hydrateInMemoryPresetSilently(dev, slot, staged);
    ctrl.presetName = (staged["name"] ?? "").toString();
    ctrl.presetCategory = _findCategoryNameForPreset(staged);
    ctrl.presetUUID = (staged["uuid"] ?? "").toString();
    if (!isAnySongPlaying) {
      recordManualPresetSelection("hw/midi slot $slot");
    }
    ctrl.forceNotifyListeners();
  }

  void _switchToSlotInstant(
    NuxDevice dev,
    NuxDeviceControl ctrl,
    int slot,
    PresetJsonMap preset,
  ) {
    _markEchoSuppression();
    dev.setSelectedChannel(
      slot,
      notifyBT: false,
      sendFullPreset: false,
      notifyUI: false,
    );
    ctrl.changeDeviceChannel(slot);
    _hydrateInMemoryPresetSilently(dev, slot, preset);
    ctrl.presetName = (preset["name"] ?? "").toString();
    ctrl.presetCategory = _findCategoryNameForPreset(preset);
    ctrl.presetUUID = (preset["uuid"] ?? "").toString();
    ctrl.forceNotifyListeners();
  }

  /// Instantaneous switch using a single hardware channel change (no parameter storm).
  bool switchToLoadedPresetIfAvailable(PresetJsonMap preset) {
    final ctrl = NuxDeviceControl.instance();
    if (!ctrl.isConnected) return false;
    final dev = ctrl.device;
    final int? slot = _getLoadedSlotForPreset(preset);
    if (slot == null || slot < 0 || slot >= dev.channelsCount) {
      return false;
    }
    _switchToSlotInstant(dev, ctrl, slot, preset);
    return true;
  }

  void _hydrateInMemoryPresetSilently(
      NuxDevice dev, int slot, PresetJsonMap preset) {
    try {
      final int pVersion = (preset["version"] is num)
          ? (preset["version"] as num).toInt()
          : 0;
      final targetPreset = dev.getPreset(slot);

      if (targetPreset is NamProPreset) {
        targetPreset.ensureCustomBlocks();
        if (!preset.containsKey("fxa")) {
          targetPreset.fxAEnabled = false;
        }
        if (!preset.containsKey("fxb")) {
          targetPreset.fxBEnabled = false;
        }
      }

      if (preset.containsKey("volume") && preset["volume"] is num) {
        final double newVol = (preset["volume"] as num).toDouble();
        targetPreset.setVolume(newVol, false);
      }

      if (dev.reorderableFXChain) {
        final List<String> keyOrder = <String>[];
        for (final String key in preset.keys) {
          if (dev.getProcessorInfoByKey(key) != null) {
            keyOrder.add(key);
          }
        }
        for (final pInfo in dev.processorList) {
          if (!keyOrder.contains(pInfo.keyName)) {
            keyOrder.add(pInfo.keyName);
          }
        }
        for (int i = 0;
            i < keyOrder.length && i < dev.effectsChainLength;
            i++) {
          final pInfo = dev.getProcessorInfoByKey(keyOrder[i]);
          if (pInfo != null) {
            targetPreset.setFXIDAtSlot(i, pInfo.nuxFXID);
          }
        }
      }

      for (final String key in preset.keys) {
        final int? idx = dev.getSlotByEffectKeyName(key);
        final PresetJsonMap? fxMap = _safeMap(preset[key]);
        if (idx != null && fxMap != null && fxMap.containsKey("fx_type")) {
          dev.parseEffect(
            fxMap,
            idx,
            targetPreset,
            pVersion,
            false,
            null,
          );
        }
      }
    } catch (e) {
      _log("hydrate warning for ${preset['name']}: $e");
    }
  }

  /// Deterministically collects up to 7 compatible presets from the anchor's category
  /// (never shifting windows between taps of different presets in the same category).
  List<PresetJsonMap> _collectCategoryPresets(
      NuxDevice dev, PresetJsonMap anchorPreset) {
    final dynamic rawCategory =
        PresetsStorage().findCategoryOfPreset(anchorPreset);
    final List<PresetJsonMap> candidates = <PresetJsonMap>[];

    if (rawCategory is Map && rawCategory["presets"] is List) {
      final List<dynamic> rawList =
          rawCategory["presets"] as List<dynamic>;
      final int maxSlots = math.min(7, dev.channelsCount);
      final Set<int> usedChannels = <int>{};
      final List<PresetJsonMap> overflow =
          <PresetJsonMap>[];

      for (final item in rawList) {
        final PresetJsonMap? mapItem = _safeMap(item);
        if (mapItem != null && dev.isPresetSupported(mapItem)) {
          final int ch = (mapItem["channel"] is num)
              ? (mapItem["channel"] as num).toInt().clamp(0, maxSlots - 1)
              : 0;
          if (!usedChannels.contains(ch)) {
            usedChannels.add(ch);
            candidates.add(mapItem);
          } else {
            overflow.add(mapItem);
          }
        }
      }

      for (final extra in overflow) {
        if (candidates.length >= maxSlots) break;
        candidates.add(extra);
      }
      if (candidates.length > maxSlots) {
        return candidates.sublist(0, maxSlots);
      }
    } else {
      candidates.add(anchorPreset);
    }

    return candidates;
  }

  /// Handles manual preset selection from the Presets menu:
  /// - While a song is playing: allows free instant switching inside the active
  ///   category/song bank, and blocks switching to any other category.
  /// - While paused/stopped: switches instantaneously if the tapped preset is
  ///   already staged in the active category; otherwise syncs only the target
  ///   category's unwritten color slots.
  Future<PresetTapResult> preloadCategoryForPreset(
      PresetJsonMap selectedPreset) async {
    final ctrl = NuxDeviceControl.instance();
    final dev = ctrl.device;
    if (!dev.isPresetSupported(selectedPreset)) {
      return PresetTapResult.ignored;
    }

    final String tappedCategory = _findCategoryNameForPreset(selectedPreset);
    final int? loadedSlot = _getLoadedSlotForPreset(selectedPreset);
    _log(
      "tap name='${selectedPreset['name']}' ch=${selectedPreset['channel']} "
      "cat='$tappedCategory' activeCat='$_activeCategoryName' "
      "loadedSlot=$loadedSlot cachedSlots=${_slotToPreset.keys.toList()} "
      "playing=$isAnySongPlaying connected=${ctrl.isConnected}",
    );

    if (isAnySongPlaying) {
      if (!isPresetAllowedWhilePlaying(selectedPreset)) {
        return PresetTapResult.blockedWhilePlaying;
      }
      if (!ctrl.isConnected) {
        return PresetTapResult.ignored;
      }
      if (switchToLoadedPresetIfAvailable(selectedPreset)) {
        return PresetTapResult.switched;
      }
      final int maxSlots = math.min(7, dev.channelsCount);
      final int rawChan = (selectedPreset["channel"] is num)
          ? (selectedPreset["channel"] as num).toInt()
          : 0;
      final int slot = rawChan.clamp(0, maxSlots - 1);
      _switchToSlotInstant(dev, ctrl, slot, selectedPreset);
      return PresetTapResult.switched;
    }

    if (!ctrl.isConnected) {
      dev.presetFromJson(selectedPreset, null);
      recordManualPresetSelection("offline tap '${selectedPreset['name']}'");
      return PresetTapResult.switched;
    }

    _ensureDeviceCacheValid(dev);

    // Already on this category and preset is staged -> instant switch, ZERO re-injection
    if (tappedCategory.isNotEmpty &&
        tappedCategory == _activeCategoryName &&
        loadedSlot != null) {
      if (switchToLoadedPresetIfAvailable(selectedPreset)) {
        recordManualPresetSelection(
            "fast-switch '${selectedPreset['name']}' in '$tappedCategory'");
        _log("fast-switch -> slot $loadedSlot (zero BLE injection)");
        return PresetTapResult.switched;
      }
    }

    final List<PresetJsonMap> candidates =
        _collectCategoryPresets(dev, selectedPreset);

    final bool didSync = await preloadPresetsBatch(
      candidates,
      activatePreset: selectedPreset,
      categoryName: tappedCategory,
      fromSongAutomation: false,
      activateOnNoOp: true,
    );
    recordManualPresetSelection(
        "category tap '${selectedPreset['name']}' in '$tappedCategory'");
    return didSync ? PresetTapResult.synced : PresetTapResult.switched;
  }

  /// Preloads presets linked to a song when "Edit Initial Parameters" has an initial
  /// preset: includes the initial preset, explicit timeline preset events, and sibling
  /// presets in the initial preset's category—leaving unaffected colors untouched.
  Future<void> preloadForTrackAutomation(
    TrackAutomation automation, {
    bool activateInitial = true,
  }) async {
    if (isAnySongPlaying) return;

    final ctrl = NuxDeviceControl.instance();
    if (!ctrl.isConnected) return;
    final dev = ctrl.device;

    final String initialUuid = automation.initialEvent.getPresetUuid();
    if (initialUuid.isEmpty) {
      return;
    }

    final PresetJsonMap? initialRaw =
        _safeMap(automation.initialEvent.getPreset()) ??
            _safeMap(PresetsStorage().findPresetByUuid(initialUuid));
    if (initialRaw == null || !dev.isPresetSupported(initialRaw)) {
      return;
    }

    final String songCategory = _findCategoryNameForPreset(initialRaw);
    final List<PresetJsonMap> ordered = <PresetJsonMap>[];
    final Set<String> seenKeys = <String>{};

    PresetJsonMap applyEventOverride(PresetJsonMap base, AutomationEvent ev) {
      final copy = PresetJsonMap.from(base);
      if (ev.cabinetLevelOverrideEnable && copy["cabinet"] is Map) {
        final cabCopy = PresetJsonMap.from(copy["cabinet"] as Map);
        cabCopy["level"] = ev.cabinetLevelOverride;
        copy["cabinet"] = cabCopy;
      }
      return copy;
    }

    void addPresetUnique(PresetJsonMap p) {
      if (!dev.isPresetSupported(p)) return;
      final String k = _presetKey(p);
      if (k.isNotEmpty && !seenKeys.contains(k)) {
        seenKeys.add(k);
        ordered.add(p);
      }
    }

    // 1. Initial preset (with any cabinet level override)
    final PresetJsonMap initialPreset =
        applyEventOverride(initialRaw, automation.initialEvent);
    addPresetUnique(initialPreset);

    // 2. Explicit timeline preset events on this track
    for (final ev in automation.events) {
      if (ev.type == AutomationEventType.preset) {
        final String evUuid = ev.getPresetUuid();
        final PresetJsonMap? raw = _safeMap(ev.getPreset()) ??
            (evUuid.isNotEmpty
                ? _safeMap(PresetsStorage().findPresetByUuid(evUuid))
                : null);
        if (raw != null && dev.isPresetSupported(raw)) {
          addPresetUnique(applyEventOverride(raw, ev));
        }
      }
    }

    // 3. Sibling presets from the initial preset's category (e.g. solo 1, solo 2)
    final List<PresetJsonMap> categorySiblings =
        _collectCategoryPresets(dev, initialRaw);
    for (final sibling in categorySiblings) {
      addPresetUnique(sibling);
    }

    if (ordered.isEmpty) return;

    await preloadPresetsBatch(
      ordered,
      activatePreset: initialPreset,
      categoryName: songCategory,
      fromSongAutomation: true,
      activateOnNoOp: activateInitial,
    );
  }

  /// Core batch injector: maps up to 7 presets to their saved color channels,
  /// injects ONLY slots whose staged preset differs, saves each written slot,
  /// and activates/highlights the target preset via a single hardware channel change.
  /// Returns true if BLE injection ran, false if all slots were already staged.
  Future<bool> preloadPresetsBatch(
    List<PresetJsonMap> presets, {
    PresetJsonMap? activatePreset,
    String? categoryName,
    bool fromSongAutomation = false,
    bool activateOnNoOp = true,
  }) async {
    if (isAnySongPlaying) return false;

    final ctrl = NuxDeviceControl.instance();
    if (!ctrl.isConnected || presets.isEmpty) return false;

    if (_activeSync != null) {
      try {
        await _activeSync;
      } catch (_) {}
    }
    if (isAnySongPlaying || !ctrl.isConnected) return false;

    final completer = Completer<void>();
    _activeSync = completer.future;

    try {
      final dev = ctrl.device;
      _ensureDeviceCacheValid(dev);
      final int maxSlots = math.min(7, dev.channelsCount);

      final List<PresetJsonMap> batch = <PresetJsonMap>[];
      final Set<String> seen = <String>{};
      for (final p in presets) {
        if (!dev.isPresetSupported(p)) continue;
        final String key = _presetKey(p);
        if (!seen.contains(key)) {
          seen.add(key);
          batch.add(p);
          if (batch.length >= maxSlots) break;
        }
      }

      if (batch.isEmpty) return false;

      // Pass 1: honor each preset's saved hardware color channel (0..6)
      final Map<int, PresetJsonMap> slotAssignments =
          <int, PresetJsonMap>{};
      final List<PresetJsonMap> colliding =
          <PresetJsonMap>[];

      for (final p in batch) {
        final int rawChan =
            (p["channel"] is num) ? (p["channel"] as num).toInt() : 0;
        final int preferred = rawChan.clamp(0, maxSlots - 1);
        if (!slotAssignments.containsKey(preferred)) {
          slotAssignments[preferred] = p;
        } else {
          colliding.add(p);
        }
      }

      // Pass 2: place any same-color collisions into remaining unused slots
      int nextFreeSlot = 0;
      for (final p in colliding) {
        while (slotAssignments.containsKey(nextFreeSlot) &&
            nextFreeSlot < maxSlots) {
          nextFreeSlot++;
        }
        if (nextFreeSlot < maxSlots) {
          slotAssignments[nextFreeSlot] = p;
          nextFreeSlot++;
        }
      }

      final List<int> sortedSlots = slotAssignments.keys.toList()
        ..sort();

      // Determine ONLY the slots that actually need BLE injection right now.
      final List<int> slotsToWrite = <int>[];
      for (final int slot in sortedSlots) {
        final PresetJsonMap desired = slotAssignments[slot]!;
        final String desiredKey = _presetKey(desired);
        final PresetJsonMap? existing = _slotToPreset[slot];
        final String existingKey = existing != null ? _presetKey(existing) : "";
        if (desiredKey != existingKey) {
          slotsToWrite.add(slot);
        }
      }

      final PresetJsonMap target =
          activatePreset ?? slotAssignments[sortedSlots.first]!;
      final String resolvedCategory =
          (categoryName != null && categoryName.isNotEmpty)
              ? categoryName
              : _findCategoryNameForPreset(target);

      _log(
        "batch cat='$resolvedCategory' assigned=$sortedSlots "
        "toWrite=$slotsToWrite fromSong=$fromSongAutomation",
      );

      // Fast path: all required slots in this category/song are already staged!
      if (slotsToWrite.isEmpty) {
        if (resolvedCategory.isNotEmpty) {
          _activeCategoryName = resolvedCategory;
        }
        _activeSongPresetKeys.clear();
        if (fromSongAutomation) {
          for (final p in slotAssignments.values) {
            _activeSongPresetKeys.add(_presetKey(p));
          }
        }
        if (activatePreset != null && activateOnNoOp) {
          switchToLoadedPresetIfAvailable(activatePreset);
        }
        return false;
      }

      final colors = dev.getPreset(0).channelColorsList;
      final int total = slotsToWrite.length;

      // Ensure the target slots are active in the hardware channel range mask
      bool maskUpdated = false;
      for (final int slot in slotsToWrite) {
        if (!dev.getChannelActive(slot)) {
          dev.toggleChannelActive(slot);
          maskUpdated = true;
        }
      }
      if (maskUpdated) {
        await _waitForBleQueueDrain();
        await Future.delayed(const Duration(milliseconds: 60));
      }

      await _waitForBleQueueDrain();

      for (int i = 0; i < total; i++) {
        if (!ctrl.isConnected || isAnySongPlaying) {
          _log("ABORT loop at i=$i/$total connected=${ctrl.isConnected} playing=$isAnySongPlaying");
          return true;
        }

        final int slot = slotsToWrite[i];
        final PresetJsonMap p = slotAssignments[slot]!;
        final String pName = (p["name"] ?? "Preset ${i + 1}").toString();
        final Color slotColor = (colors.isNotEmpty && slot < colors.length)
            ? colors[slot]
            : Colors.blue;

        statusNotifier.value = PresetSyncStatus(
          isSyncing: true,
          current: i + 1,
          total: total,
          presetName: pName,
          channelColor: slotColor,
        );

        try {
          // 1. Switch amp to target color slot (single Program Change / CC)
          dev.setSelectedChannel(
            slot,
            notifyBT: false,
            sendFullPreset: false,
            notifyUI: false,
          );
          ctrl.changeDeviceChannel(slot);
          await _waitForBleQueueDrain();
          await Future.delayed(const Duration(milliseconds: 220));

          if (!ctrl.isConnected || isAnySongPlaying) {
            _log("ABORT after channel select slot=$slot connected=${ctrl.isConnected} playing=$isAnySongPlaying");
            return true;
          }

          // 2. Hydrate target slot in memory and transmit complete preset settings
          _hydrateInMemoryPresetSilently(dev, slot, p);
          ctrl.sendFullPresetSettings(forceAllSlots: true);
          await _waitForBleQueueDrain();
          await Future.delayed(const Duration(milliseconds: 120));

          if (!ctrl.isConnected || isAnySongPlaying) {
            _log("ABORT after sendFullPreset slot=$slot connected=${ctrl.isConnected} playing=$isAnySongPlaying");
            return true;
          }

          // 3. Persist into this hardware color slot's flash memory
          if (dev.presetSaveSupport) {
            if (dev.communication is NamProCommunication) {
              await (dev.communication as NamProCommunication).ensureCrcReady();
            }
            dev.communication.saveCurrentPreset(slot);
            await _waitForBleQueueDrain();
            await Future.delayed(const Duration(milliseconds: 240));
          }

          // Update slot & key caches cleanly
          final PresetJsonMap? prevInSlot = _slotToPreset[slot];
          if (prevInSlot != null) {
            final String prevKey = _presetKey(prevInSlot);
            if (_keyToSlot[prevKey] == slot) {
              _keyToSlot.remove(prevKey);
            }
            final String prevUuid = (prevInSlot["uuid"] ?? "").toString().trim();
            if (prevUuid.isNotEmpty && _uuidToSlot[prevUuid] == slot) {
              _uuidToSlot.remove(prevUuid);
            }
          }
          _slotToPreset[slot] = p;
          final String newKey = _presetKey(p);
          _keyToSlot[newKey] = slot;
          final String newUuid = (p["uuid"] ?? "").toString().trim();
          if (newUuid.isNotEmpty) {
            _uuidToSlot[newUuid] = slot;
          }
        } catch (e) {
          _log("ERROR staging slot $slot ($pName): $e");
        }
      }

      if (resolvedCategory.isNotEmpty) {
        _activeCategoryName = resolvedCategory;
      }
      _activeSongPresetKeys.clear();
      if (fromSongAutomation) {
        for (final p in slotAssignments.values) {
          _activeSongPresetKeys.add(_presetKey(p));
        }
      }

      // Activate & highlight target preset via single hardware channel switch
      final int? targetSlot = _getLoadedSlotForPreset(target);
      final int finalSlot = targetSlot ?? sortedSlots.first;

      _switchToSlotInstant(dev, ctrl, finalSlot, target);
      await _waitForBleQueueDrain();
      await Future.delayed(const Duration(milliseconds: 120));
      if (dev.communication is NamProCommunication) {
        final finalPreset = dev.getPreset(finalSlot);
        if (finalPreset is NamProPreset) {
          final namComm = dev.communication as NamProCommunication;
          await namComm.ensureCrcReady();
          namComm.sendNfPayload(finalPreset.generateNfPayload());
          await _waitForBleQueueDrain();
        }
      }
      _log("batch complete activeCat='$_activeCategoryName' finalSlot=$finalSlot cachedSlots=${_slotToPreset.keys.toList()}");
      return true;
    } catch (e) {
      _log("batch ERROR: $e");
      return false;
    } finally {
      statusNotifier.value = const PresetSyncStatus();
      if (!completer.isCompleted) completer.complete();
      _activeSync = null;
    }
  }

  Future<void> _waitForBleQueueDrain() async {
    final completer = Completer<void>();
    BLEMidiHandler.instance().onDataQueueEmpty(() {
      if (!completer.isCompleted) completer.complete();
    });
    await completer.future.timeout(
      const Duration(seconds: 6),
      onTimeout: () {
        _log("BLE queue drain timed out after 6s");
      },
    );
  }
}
