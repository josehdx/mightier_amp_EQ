import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mighty_plug_manager/audio/models/trackAutomation.dart';
import 'package:mighty_plug_manager/bluetooth/NuxDeviceControl.dart';
import 'package:mighty_plug_manager/bluetooth/PresetPreloader.dart';
import 'package:mighty_plug_manager/platform/simpleSharedPrefs.dart';
import 'models/jamTrack.dart';
import 'online_sources/sourceResolver.dart';
import '../platform/platformUtils.dart';

enum ABRepeatState { off, addedA, addedB }

class AutomationController {
  final TrackAutomation automation;
  final JamTrack track;
  late AudioPlayer player;
  late AudioPipeline _pipeline;
  final _enhancer = AndroidLoudnessEnhancer();

  final StreamController<Duration> _positionController =
      StreamController<Duration>();
  //StreamController<AutomationEvent> _eventController =
  //    StreamController<AutomationEvent>();

  List<AutomationEvent> get events => automation.events;
  AutomationEvent get initialEvent => automation.initialEvent;

  bool get presetChangeEventsAvailable {
    if (_presetChangeBypass) return false;
    for (var event in events) {
      if (event.type == AutomationEventType.preset) return true;
    }
    return false;
  }

  //optimisation for searching for the next event
  int _nextEvent = 0;
  int _positionReport = 0;
  int _positionResolution = 1;

  int _currentLoop = 0;
  bool _forceLoopDisable = false;

  bool _presetChangeBypass = false;
  bool _userPaused = false;
  bool _manualPresetOverrideActive = false;
  bool _seekedWhilePaused = false;
  int _pausedAtSelectionEpoch = 0;

  bool get hasManualPresetOverride => _manualPresetOverrideActive;

  void clearManualPauseOverride() {
    _userPaused = false;
    _manualPresetOverrideActive = false;
    _seekedWhilePaused = false;
  }

  ABRepeatState _abRepeatState = ABRepeatState.off;
  ABRepeatState get abRepeatState => _abRepeatState;

  AutomationController(this.track, this.automation) {
    if (Platform.isAndroid) {
      _pipeline = AudioPipeline(androidAudioEffects: [_enhancer]);
      player = AudioPlayer(audioPipeline: _pipeline);
      _pipeline.androidAudioEffects.add(_enhancer);
      _enhancer.setEnabled(true);
    } else {
      player = AudioPlayer();
    }
  }

  void setGain(double gain) {
    _enhancer.setTargetGain(gain / 10);
  }

  Stream<Duration> get positionStream => _positionController.stream;

  Duration get duration => player.duration ?? const Duration();
  PlayerState get playerState => player.playerState;
  Stream<PlayerState> get playerStateStream => player.playerStateStream;
  bool get playing => player.playing;

  Function? onTrackComplete;

  int _latency = 0;
  final int _speed = 1;

  StreamSubscription<Duration>? _positionSubscription;

  //loop variables

  bool get loopEnable => _forceLoopDisable ? false : track.loopEnable;

  set loopEnable(val) {
    track.loopEnable = val;
    _currentLoop = 0;
  }

  bool get useLoopPoints =>
      track.useLoopPoints || abRepeatState == ABRepeatState.addedB;

  set useLoopPoints(val) {
    track.useLoopPoints = val;
    _currentLoop = 0;
  }

  int get loopTimes => track.loopTimes;
  set loopTimes(val) {
    track.loopTimes = val;
    if (_currentLoop > track.loopTimes) _currentLoop = track.loopTimes;
  }

  int get currentLoop => _currentLoop;

  double get speed => track.speed;
  set speed(val) => track.speed = val;

  int get pitch => track.pitch;
  set pitch(val) => track.pitch = val;

  //editor use only. don't serialize
  AutomationEvent? selectedEvent;

  String _sourceUrl = "", _resolvedUrl = "";

  Future setAudioFile(String path, int positionEventSkips) async {
    _sourceUrl = path;
    _resolvedUrl = await SourceResolver.getSourceUrl(_sourceUrl);
    var source = ProgressiveAudioSource(Uri.parse(_resolvedUrl));
    await player.setAudioSource(source);

    if (NuxDeviceControl.instance().isConnected) {
      _latency = SharedPrefs().getInt(SettingsKeys.latency, 0);
    } else {
      _latency = 0;
    }

    setSpeed(speed);
    setPitch(pitch);

    //force 10ms precision. It's needed for accurate event switch
    _positionSubscription = player
        .createPositionStream(
            steps: 1,
            minPeriod: const Duration(milliseconds: 5),
            maxPeriod: const Duration(milliseconds: 5))
        .listen(playPositionUpdate);

    _positionResolution = max(1, positionEventSkips);
  }

  void setTrackCompleteEvent(Function onComplete) {
    onTrackComplete = onComplete;
  }

  //stream listener for track position updates
  void playPositionUpdate(Duration position) {
    //switch presets here when needed
    if (_positionReport % _positionResolution == 0) {
      _positionController.add(position);
    }
    _positionReport++;

    if (position == player.duration) {
      //check for looping

      bool looped = false;
      if (loopEnable && !useLoopPoints) {
        if (loopTimes == 0 || _currentLoop < loopTimes) {
          //seek to beginning
          seek(const Duration(seconds: 0));
          looped = true;
          if (loopTimes > 0) _currentLoop++;
        }
      }

      //call and lose ref to prevent double calling
      if (!looped) {
        onTrackComplete?.call();
        onTrackComplete = null;
      }
    }

    if (_nextEvent < automation.events.length) {
      switch (automation.events[_nextEvent].type) {
        case AutomationEventType.preset:
          if (automation.events[_nextEvent].eventTime.inMilliseconds <=
              position.inMilliseconds - _latency * (1 / _speed)) {
            //set event
            executeEvent(automation.events[_nextEvent]);
            //increment expected event
            _nextEvent++;
            if (kDebugMode) print("next event $_nextEvent");
          }
          break;
        case AutomationEventType.loop:
          //loops should not be compensated for latency
          if (automation.events[_nextEvent].eventTime.inMilliseconds <=
              position.inMilliseconds) {
            //set event
            if (loopEnable && useLoopPoints) {
              executeEvent(automation.events[_nextEvent]);
            }
            //increment expected event
            _nextEvent++;
            if (kDebugMode) print("next event $_nextEvent");
          }
          break;
      }
    }
  }

  void executeEvent(AutomationEvent event) {
    var device = NuxDeviceControl.instance().device;

    switch (event.type) {
      case AutomationEventType.preset:
        if (_presetChangeBypass) break;
        debugPrint("Changing preset ${event.name}");
        var rawPreset = event.getPreset();
        if (rawPreset is Map) {
          final Map<String, dynamic> presetMap =
              Map<String, dynamic>.from(rawPreset);
          if (presetMap["product_id"] == device.presetClass) {
            if (_manualPresetOverrideActive &&
                !PresetPreloader.instance
                    .isPresetAllowedWhilePlaying(presetMap)) {
              debugPrint(
                  "AutomationController: skipping '${event.name}' due to manual pause-resume category override");
              break;
            }
            // Switch instantaneously via preloaded hardware color channel slot.
            // Never inject parameter bursts while a song is playing.
            final bool switched = PresetPreloader.instance
                .switchToLoadedPresetIfAvailable(presetMap);
            if (!switched &&
                !player.playing &&
                !PresetPreloader.instance.isAnySongPlaying) {
              device.presetFromJson(
                presetMap,
                event.cabinetLevelOverrideEnable
                    ? event.cabinetLevelOverride
                    : null,
                dontChangeChannel: true,
              );
            }
          }
        }
        break;
      case AutomationEventType.loop:
        if (kDebugMode) print("loop");
        //find previous loop point
        for (int i = _nextEvent - 1; i >= 0; i--) {
          if (events[i].type == AutomationEventType.loop) {
            if (loopTimes == 0 || loopTimes > 0 && _currentLoop < loopTimes) {
              seek(events[i].eventTime);
              _nextEvent = i;
              _currentLoop++;
            }
            break;
          }
        }
        break;
    }
    //_eventController.add(event);
  }

  Future pause({bool userInitiated = true}) async {
    if (userInitiated) {
      _userPaused = true;
      _seekedWhilePaused = false;
      _pausedAtSelectionEpoch = PresetPreloader.instance.manualSelectionEpoch;
    }
    await player.pause();
  }

  Future play() async {
    final preloader = PresetPreloader.instance;
    final bool isCompleted =
        playerState.processingState == ProcessingState.completed;
    if (isCompleted) {
      clearManualPauseOverride();
    }

    final bool allowPauseOverride = preloader.keepManualPresetOnResume;
    if (!allowPauseOverride) {
      _manualPresetOverrideActive = false;
    }

    final bool selectedDuringThisPause = _userPaused &&
        preloader.manualSelectionEpoch != _pausedAtSelectionEpoch;
    if (allowPauseOverride && selectedDuringThisPause) {
      _manualPresetOverrideActive = true;
    }

    final bool resumingFromUserPause = _userPaused && !isCompleted;
    final bool keepCurrentPresetOnResume = resumingFromUserPause &&
        allowPauseOverride &&
        (_manualPresetOverrideActive || !_seekedWhilePaused);

    if (!player.playing && !preloader.isAnySongPlaying) {
      try {
        if (resumingFromUserPause &&
            allowPauseOverride &&
            _manualPresetOverrideActive) {
          debugPrint(
              "AutomationController: keeping manually selected preset/category on pause-resume");
        } else {
          final bool shouldActivateInitial = !resumingFromUserPause ||
              !allowPauseOverride ||
              player.position == Duration.zero;
          await preloader.preloadForTrackAutomation(
            automation,
            activateInitial: shouldActivateInitial,
          );
        }
      } catch (e) {
        debugPrint("AutomationController: preload warning: $e");
      }
    }

    _userPaused = false;
    _seekedWhilePaused = false;

    if (isCompleted) {
      await player.seek(const Duration(seconds: 0));
    }

    player.play();

    if (keepCurrentPresetOnResume) {
      _syncNextEventIndex(executeCurrentPreset: false);
    } else {
      seek(player.position);
    }
  }

  Future playPause() async {
    if (playerState.playing == false ||
        playerState.processingState == ProcessingState.completed) {
      await play();
    } else {
      await pause(userInitiated: true);
    }
  }

  Future stop() async {
    clearManualPauseOverride();
    if (playerState.playing) {
      await player.stop();
    }
  }

  void setSpeed(double speed) {
    player.setSpeed(speed);
  }

  void setPitch(int pitch) {
    if (PlatformUtils.isIOS) return;
    double lPitch = pow(2, pitch / 12).toDouble();
    player.setPitch(lPitch);
  }

  Future<void> rewind() async {
    final bool hadOverride = _manualPresetOverrideActive;
    _currentLoop = 0;
    clearManualPauseOverride();

    if (hadOverride && NuxDeviceControl.instance().isConnected) {
      final bool wasPlaying = player.playing;
      if (wasPlaying) {
        await player.pause();
      }
      await player.seek(const Duration(seconds: 0));
      if (!PresetPreloader.instance.isAnySongPlaying) {
        try {
          await PresetPreloader.instance.preloadForTrackAutomation(
            automation,
            activateInitial: true,
          );
        } catch (e) {
          debugPrint("AutomationController: rewind preload warning: $e");
        }
      }
      if (wasPlaying) {
        player.play();
        _syncNextEventIndex(executeCurrentPreset: true);
      }
      return;
    }

    seek(const Duration(seconds: 0));
    if (!player.playing && !PresetPreloader.instance.isAnySongPlaying) {
      PresetPreloader.instance.preloadForTrackAutomation(
        automation,
        activateInitial: true,
      );
    }
  }

  void forceLoopDisable() {
    _forceLoopDisable = true;
  }

  void seek(Duration position) {
    if (!player.playing && _userPaused) {
      _seekedWhilePaused = true;
    }
    player.seek(position);
    _updateActiveEvent();

    //check if seek before the first loop and if so - reset the loop counter
    if (useLoopPoints && loopTimes > 0) {
      for (int i = 0; i < events.length; i++) {
        if (events[i].type == AutomationEventType.loop) {
          if (position < events[i].eventTime) _currentLoop = 0;
          break;
        }
      }
    }
  }

  void sortEvents() {
    automation.sortEvents();
    _updateActiveEvent();
  }

  void _updateActiveEvent() {
    _syncNextEventIndex(executeCurrentPreset: true);
  }

  void _syncNextEventIndex({required bool executeCurrentPreset}) {
    if (!player.playing) return;
    var position = player.position;
    _nextEvent = automation.events.length;
    //recalculate next event
    for (int i = 0; i < automation.events.length; i++) {
      if (position.inMilliseconds - _latency * (1 / _speed) <
          automation.events[i].eventTime.inMilliseconds) {
        //this is the first event prior the seek time
        _nextEvent = i;
        break;
      }
    }

    if (kDebugMode) print("next event $_nextEvent");
    if (!executeCurrentPreset) return;

    //find previous preset event
    int prevEvent = -1;
    for (int i = _nextEvent - 1; i >= 0; i--) {
      if (automation.events[i].type == AutomationEventType.preset) {
        prevEvent = i;
        break;
      }
    }

    //execute the previous
    if (prevEvent >= 0) {
      //find last
      executeEvent(automation.events[prevEvent]);
    } else {
      executeEvent(automation.initialEvent);
    }
  }

  AutomationEvent addEvent(Duration atPosition, AutomationEventType type) {
    //finally make sure the events are sorted
    var event = AutomationEvent(
      eventTime: atPosition,
      type: type,
    );
    automation.events.add(event);
    selectedEvent = event;
    sortEvents();
    return event;
  }

  void addEventFromOther(AutomationEvent other, Duration atPosition) {
    AutomationEvent ev =
        AutomationEvent(eventTime: atPosition, type: other.type);
    ev.setPresetUuid(other.getPresetUuid());
    ev.cabinetLevelOverride = other.cabinetLevelOverride;
    ev.cabinetLevelOverrideEnable = other.cabinetLevelOverrideEnable;
    automation.events.add(ev);
    selectedEvent = ev;
    sortEvents();
  }

  void removeEvent(AutomationEvent event) {
    if (!automation.events.contains(event)) return;
    //make sure no reference remains
    if (selectedEvent == event) selectedEvent = null;
    automation.events.remove(event);
    sortEvents();
  }

  void bypassPresetChanges() {
    _presetChangeBypass = true;
  }

  //TODO: make sure there are always 2 loop events
  void removeAllLoopEvents() {
    for (int i = events.length - 1; i >= 0; i--) {
      if (events[i].type == AutomationEventType.loop) events.removeAt(i);
    }
  }

  bool hasLoopPoints() {
    int loops = 0;
    for (int i = 0; i < events.length; i++) {
      if (events[i].type == AutomationEventType.loop) loops++;
    }

    //check for errors
    if (loops > 0 && loops != 2) removeAllLoopEvents();

    return loops == 2;
  }

  List<AutomationEvent> getLoopPoints() {
    List<AutomationEvent> loopPoints = [];
    for (int i = 0; i < events.length; i++) {
      if (events[i].type == AutomationEventType.loop) loopPoints.add(events[i]);
    }

    return loopPoints;
  }

  void toggleABRepeat() {
    switch (abRepeatState) {
      case ABRepeatState.off:
        loopEnable = false;
        removeAllLoopEvents();
        addEvent(player.position, AutomationEventType.loop);
        _abRepeatState = ABRepeatState.addedA;
        break;
      case ABRepeatState.addedA:
        loopTimes = 0;
        addEvent(player.position, AutomationEventType.loop);
        var lp = getLoopPoints();
        seek(lp[0].eventTime);
        _abRepeatState = ABRepeatState.addedB;
        loopEnable = true;
        break;
      case ABRepeatState.addedB:
        loopEnable = false;
        _abRepeatState = ABRepeatState.off;
        break;
    }
  }

  Future dispose() async {
    _positionSubscription?.cancel();
    await player.stop();
    await player.dispose();
    _positionController.close();
    SourceResolver.releaseUrl(_sourceUrl, _resolvedUrl);
    //_eventController.close();
  }
}
