import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../PresetPreloader.dart';
import '../NuxConstants.dart';
import '../NuxDevice.dart';
import '../NuxFXID.dart';
import '../presets/NamProPreset.dart';
import 'plugProCommunication.dart';

const List<int> _kNfHeader = [0x43, 0x58, 0x70, 0x04, 0x02, 0x4E, 0x46, 0x01];
const int _kNfReplyMinLength = 50;
const int _kNfOpOffset = 11;
const int _kNfSlotOffset = 12;
const int _kNfTokenLsbOffset = 13;
const int _kNfTokenMsbOffset = 14;
const int _kNfPayloadOffset = 17;

class NamProCommunication extends PlugProCommunication {
  static const int _kMaxCrcRetries = 3;
  static const Duration _kCrcTimeout = Duration(milliseconds: 800);
  static const Duration _kHeartbeatSettleDuration =
      Duration(milliseconds: 1500);

  int _nfNonce = 0;
  int _lastNfReadToken = 0;
  int _crcRetryCount = 0;
  DateTime? _lastChannelChangeTime;

  List<int> activeModelCrc = [0, 0, 0, 0, 0];
  bool _crcReady = false;
  bool _crcRequestPending = false;

  List<int>? _pendingNfPayload;
  int? _pendingSaveSlot;

  Timer? _crcTimeoutTimer;
  Timer? _channelReadTimer;
  Completer<bool>? _crcCompleter;

  NamProCommunication(NuxDevice device, NuxDeviceConfiguration config)
      : super(device, config);

  bool get isCrcReady => _crcReady;

  void _completeCrcWaiter(bool ok) {
    final completer = _crcCompleter;
    _crcCompleter = null;
    if (completer != null && !completer.isCompleted) {
      completer.complete(ok);
    }
  }

  void _cancelCrcTimeout() {
    _crcTimeoutTimer?.cancel();
    _crcTimeoutTimer = null;
  }

  void _resetCrcAndPendingState() {
    _cancelCrcTimeout();
    _channelReadTimer?.cancel();
    _channelReadTimer = null;
    _crcReady = false;
    _crcRequestPending = false;
    _crcRetryCount = 0;
    _pendingNfPayload = null;
    _pendingSaveSlot = null;
    _completeCrcWaiter(false);
  }

  void _flushPendingNfAndSave() {
    if (_pendingNfPayload != null) {
      final List<int> payloadToSend = _pendingNfPayload!;
      _pendingNfPayload = null;
      sendNfPayload(payloadToSend);
    }
    if (_pendingSaveSlot != null) {
      final int slotToSave = _pendingSaveSlot!;
      _pendingSaveSlot = null;
      super.saveCurrentPreset(slotToSave);
    }
  }

  void setHarvestedModelCrc(List<int> crc) {
    if (crc.length < 5) return;
    final bool recentlySwitched = _lastChannelChangeTime != null &&
        DateTime.now().difference(_lastChannelChangeTime!) <
            _kHeartbeatSettleDuration;
    if (recentlySwitched) {
      debugPrint(
          "NamProComm: Ignoring CURSTATE CRC during channel settle window");
      return;
    }
    activeModelCrc = List<int>.from(crc.sublist(0, 5));
    _crcReady = true;
    _crcRequestPending = false;
    _crcRetryCount = 0;
    _cancelCrcTimeout();
    _completeCrcWaiter(true);
    _flushPendingNfAndSave();
  }

  Future<bool> ensureCrcReady({
    Duration timeout = const Duration(milliseconds: 2600),
  }) async {
    if (!device.deviceControl.isConnected) return false;
    if (_crcReady) return true;
    _crcCompleter ??= Completer<bool>();
    if (!_crcRequestPending) {
      requestModelCrc();
    }
    return _crcCompleter!.future.timeout(timeout, onTimeout: () => _crcReady);
  }

  void requestModelCrc({bool isRetry = false}) {
    if (!device.deviceControl.isConnected) return;

    if (_crcRequestPending) return;
    if (!isRetry) {
      _crcRetryCount = 0;
    }
    _crcRequestPending = true;
    _crcReady = false;

    _cancelCrcTimeout();
    _crcTimeoutTimer = Timer(_kCrcTimeout, () {
      if (!_crcRequestPending) return;
      _crcRequestPending = false;
      if (_crcRetryCount < _kMaxCrcRetries &&
          device.deviceControl.isConnected) {
        _crcRetryCount++;
        debugPrint(
            "NamProComm: Model CRC timeout, retrying ($_crcRetryCount/$_kMaxCrcRetries)");
        requestModelCrc(isRetry: true);
        return;
      }
      debugPrint(
          "NamProComm: Model CRC failed after $_kMaxCrcRetries retries");
      _crcRetryCount = 0;
      _completeCrcWaiter(false);
      if (_pendingSaveSlot != null && device.deviceControl.isConnected) {
        final int slotToSave = _pendingSaveSlot!;
        _pendingSaveSlot = null;
        super.saveCurrentPreset(slotToSave);
      }
    });

    final List<int> frame = [
      0x80,
      0x80,
      MidiMessageValues.sysExStart,
      0x43,
      0x58,
      SysexPrivacy.kSYSEX_PRIVATE,
      0x04,
      0x02,
      0x4E,
      0x50,
      0x05,
      MidiMessageValues.sysExEnd
    ];
    device.deviceControl.sendBLEData(frame);
  }

  void sendNfPayload(List<int> config32) {
    if (!device.deviceControl.isConnected) return;

    if (!_crcReady) {
      _pendingNfPayload = List<int>.from(config32);
      requestModelCrc();
      return;
    }

    _nfNonce = (_nfNonce % 16383) + 1;
    final int token = _nfNonce;
    final int slot = device.selectedChannel;

    final List<int> payload = [
      0x80, 0x80,
      MidiMessageValues.sysExStart,
      0x43, 0x58, SysexPrivacy.kSYSEX_PRIVATE, 0x04, 0x02, 0x4E, 0x46, 0x01,
      0x01,
      slot == 255 ? 127 : slot,
      token & 127,
      (token >> 7) & 127,
      0x00,
      ...activeModelCrc,
      ...config32,
      MidiMessageValues.sysExEnd
    ];

    device.deviceControl.sendBLEData(payload);
  }

  @override
  void sendSlotOrder() {
    if (!device.deviceControl.isConnected) return;
    final preset = device.getPreset(device.selectedChannel);

    if (preset is NamProPreset) {
      preset.ensureCustomBlocks();
      final List<NuxFXID> stockBlocks = preset.processorAtSlot
          .where((id) => id != MightyNamFXID.fxA && id != MightyNamFXID.fxB)
          .toList();

      final List<int> nuxOrder = [stockBlocks.length];
      for (var fxid in stockBlocks) {
        nuxOrder.add(fxid.toInt());
      }

      final stockMsg = createSysExMessagePro(
        SysexPrivacy.kSYSEX_PRIVATE,
        SyxMsg.kSYX_MODULELINK,
        SyxDir.kSYXDIR_SET,
        nuxOrder,
      );
      device.deviceControl.sendBLEData(stockMsg);
      markEffectReorderSent();
      sendNfPayload(preset.generateNfPayload());
    } else {
      super.sendSlotOrder();
    }
  }

  @override
  void saveCurrentPreset(int index) {
    var preset = device.getPreset(index);
    if (preset is NamProPreset) {
      final List<int> config32 = preset.generateNfPayload();
      if (!_crcReady) {
        _pendingSaveSlot = index;
        sendNfPayload(config32);
        return;
      }
      sendNfPayload(config32);
    }
    super.saveCurrentPreset(index);
  }

  @override
  List<int> setChannel(int channel) {
    _lastChannelChangeTime = DateTime.now();
    _resetCrcAndPendingState();

    final result = super.setChannel(channel);
    final bool syncing = PresetPreloader.instance.isSyncing;
    final bool playing = PresetPreloader.instance.isAnySongPlaying;

    if (playing) {
      return result;
    }

    if (syncing) {
      // Pre-fetch model CRC during preloader sync without firing op:0 read-back
      // so old flash NF state cannot clobber newly hydrated RAM presets.
      _channelReadTimer = Timer(const Duration(milliseconds: 100), () {
        if (device.deviceControl.isConnected &&
            device.selectedChannel == channel) {
          requestModelCrc();
        }
      });
      return result;
    }

    _channelReadTimer = Timer(const Duration(milliseconds: 200), () {
      if (device.deviceControl.isConnected &&
          device.selectedChannel == channel &&
          !PresetPreloader.instance.isSyncing &&
          !PresetPreloader.instance.isAnySongPlaying) {
        requestModelCrc();
        requestNfPayload(op: 0, slot: channel);
      }
    });
    return result;
  }

  void requestNfPayload({int op = 0, int? slot}) {
    if (!device.deviceControl.isConnected) return;
    _nfNonce = (_nfNonce % 16383) + 1;
    final int token = _nfNonce;
    final int targetSlot = slot ?? device.selectedChannel;
    if ((op & 0x7F) == 0) {
      _lastNfReadToken = token;
    }

    final List<int> frame = [
      0x80,
      0x80,
      MidiMessageValues.sysExStart,
      0x43,
      0x58,
      SysexPrivacy.kSYSEX_PRIVATE,
      0x04,
      0x02,
      0x4E,
      0x46,
      0x01,
      op & 0x7F,
      targetSlot == 255 ? 127 : targetSlot,
      token & 127,
      (token >> 7) & 127,
      MidiMessageValues.sysExEnd,
    ];

    device.deviceControl.sendBLEData(frame);
  }

  bool _isNfReply(List<int> data) {
    if (data.length < _kNfReplyMinLength) return false;
    if (data[2] != MidiMessageValues.sysExStart) return false;
    for (int i = 0; i < _kNfHeader.length; i++) {
      if (data[3 + i] != _kNfHeader[i]) return false;
    }
    return true;
  }

  void _handleNfReply(List<int> data) {
    if (PresetPreloader.instance.isSyncing) return;

    final int requestedOp = data[_kNfOpOffset] & ~0x40;
    if (requestedOp == 1) return;

    final int replySlot = data[_kNfSlotOffset];
    if (replySlot != 127 && replySlot != device.selectedChannel) {
      debugPrint(
          "NamProComm: Dropped stale NF reply for slot $replySlot (active=${device.selectedChannel})");
      return;
    }

    final int replyToken =
        data[_kNfTokenLsbOffset] | (data[_kNfTokenMsbOffset] << 7);
    if (requestedOp == 0 &&
        _lastNfReadToken != 0 &&
        replyToken != 0 &&
        replyToken != _lastNfReadToken) {
      debugPrint(
          "NamProComm: Dropped stale NF reply token=$replyToken (expected=$_lastNfReadToken)");
      return;
    }

    const int payloadStart = _kNfPayloadOffset;
    if (data.length < payloadStart + 32) return;

    final List<int> config32 = data.sublist(payloadStart, payloadStart + 32);
    final preset = device.getPreset(device.selectedChannel);

    if (preset is NamProPreset) {
      preset.applyNfPayload(config32);
      device.deviceControl.forceNotifyListeners();

      // FIRMWARE SYNC WORKAROUND:
      // Echo the read payload back as a write so the active DSP matrix matches
      // the saved screen layout, skipping live song playback to protect audio.
      if (requestedOp == 0 && !PresetPreloader.instance.isAnySongPlaying) {
        sendNfPayload(config32);
      }
    }
  }

  @override
  void onDataReceive(List<int> data) {
    if (data.length >= 17 &&
        data[2] == MidiMessageValues.sysExStart &&
        data[3] == 0x43 &&
        data[4] == 0x58 &&
        data[5] == 0x70 &&
        data[6] == 0x04 &&
        data[7] == 0x02 &&
        data[8] == 0x01) {
      final int page = data[9];
      final int status = data[10];

      if (page == 0x05) {
        _cancelCrcTimeout();
        _crcRequestPending = false;
        _crcRetryCount = 0;

        if (status == 0) {
          activeModelCrc = data.sublist(11, 16);
          _crcReady = true;
          _completeCrcWaiter(true);
          _flushPendingNfAndSave();
        } else {
          debugPrint("NamProComm: Model CRC reply returned status=$status");
          _completeCrcWaiter(false);
          if (_pendingSaveSlot != null && device.deviceControl.isConnected) {
            final int slotToSave = _pendingSaveSlot!;
            _pendingSaveSlot = null;
            super.saveCurrentPreset(slotToSave);
          }
        }
      }
      return;
    }

    if (_isNfReply(data)) {
      _handleNfReply(data);
      return;
    }

    if (data.length >= 4 &&
        (data[2] & 0xF0) == MidiMessageValues.programChange) {
      if (PresetPreloader.instance.isSyncing) {
        return;
      }

      int targetChannel = data[3];
      if (targetChannel < 0 || targetChannel >= device.channelsCount) {
        return;
      }

      if (targetChannel != device.selectedChannel) {
        _lastChannelChangeTime = DateTime.now();
        _resetCrcAndPendingState();

        super.onDataReceive(data);

        device.deviceControl.clearDataQueue();
        if (!PresetPreloader.instance.isAnySongPlaying) {
          requestModelCrc();
          requestNfPayload(op: 0, slot: targetChannel);
        }
      }
      return;
    }

    if (data.length > 9 &&
        data[2] == MidiMessageValues.sysExStart &&
        data[5] == SysexPrivacy.kSYSEX_PRIVATE &&
        data[6] == SyxMsg.kSYX_CURPRESET &&
        data[9] == 0x32) {
      super.onDataReceive(data);

      if (!PresetPreloader.instance.isSyncing &&
          !PresetPreloader.instance.isAnySongPlaying) {
        requestModelCrc();
        requestNfPayload(op: 0);
      }
      return;
    }

    super.onDataReceive(data);
  }

  void onDataQueueCleared() {
    if (_crcRequestPending) {
      _cancelCrcTimeout();
      _crcRequestPending = false;
    }
  }

  @override
  void onDisconnect() {
    _lastChannelChangeTime = null;
    _resetCrcAndPendingState();
    _lastNfReadToken = 0;
    super.onDisconnect();
  }
}
