import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart' show ProcessingState;

import '../../platform/simpleSharedPrefs.dart';
import '../../bluetooth/PresetPreloader.dart';
import '../automationController.dart';
import '../models/setlist.dart';
import '../trackdata/trackData.dart';

enum PlayerState { idle, play, pause }

class SetlistPlayerState extends ChangeNotifier {
  static final SetlistPlayerState _setlistPlayerState = SetlistPlayerState._();

  SetlistPlayerState._() {
    gain = SharedPrefs().getValue(SettingsKeys.trackGain, 0.0);
  }

  factory SetlistPlayerState.instance() {
    return _setlistPlayerState;
  }

  PlayerState state = PlayerState.idle;
  final StreamController<Duration> _positionController =
      StreamController<Duration>.broadcast();

  Stream<Duration> get positionStream => _positionController.stream;
  Setlist? setlist;
  int currentTrack = 0;
  Duration currentPosition = const Duration(seconds: 0);
  bool _autoAdvance = false; // Disabled by default
  bool _inPositionUpdateMode = false;

  bool _expanded = false;
  bool get expanded => _expanded;

  int _pitch = 1;
  double _speed = 1;
  double _gain = 0;

  ABRepeatState get abRepeat => automation?.abRepeatState ?? ABRepeatState.off;

  int get pitch => _pitch;
  set pitch(val) {
    _pitch = val;
    notifyListeners();
  }

  double get speed => _speed;
  set speed(val) {
    _speed = val;
    notifyListeners();
  }

  double get gain => _gain;
  set gain(double val) {
    _gain = val;
    automation?.setGain(_gain);
  }

  AutomationController? get automation => _automation;

  bool get autoAdvance => _autoAdvance;
  set autoAdvance(bool val) {
    _autoAdvance = val;
    notifyListeners();
  }

  AutomationController? _automation;

  Future<void> _ensureSetlistLoaded() async {
    if (setlist != null) return;
    try {
      if (TrackData().setlists.isNotEmpty) {
        setlist = TrackData().setlists.first;
        currentTrack = 0;
      }
    } catch (e) {
      debugPrint("Could not auto-load setlist: $e");
    }
  }

  void openTrack(int setlistIndex) async {
    currentTrack = setlistIndex;
    await closeTrack();

    await _openTrack(setlistIndex);

    await play();
    notifyListeners();
  }

  void openSetlist(Setlist newSetlist) {
    setlist = newSetlist;
  }

  Future _openTrack(int index) async {
    if (setlist == null) return;
    currentPosition = const Duration(milliseconds: 0);
    currentTrack = index;
    var track = setlist!.items[index].trackReference;
    if (track != null) {
      print("Opening track ${track.name}");
      print("Track path: ${track.path}");
      _automation = AutomationController(track, track.automation);
      await _automation?.setAudioFile(track.path, 70);
      _automation?.setTrackCompleteEvent(_onTrackComplete);
      _automation?.positionStream.listen(_onPosition);
      automation?.setGain(_gain);
      pitch = _automation?.pitch ?? 1;
      speed = _automation?.speed ?? 1;
      notifyListeners();
      try {
        await PresetPreloader.instance.preloadForTrackAutomation(track.automation);
      } catch (e) {
        debugPrint("SetlistPlayerState: preload warning: $e");
      }
    }
  }

  Future play() async {
    await _automation?.play();
    state = PlayerState.play;
    notifyListeners();
  }

  Future playPause() async {
    await _ensureSetlistLoaded();
    if (setlist == null) return;
    if (_automation == null) await _openTrack(currentTrack);
    if (_automation == null) return;
    final bool shouldPlay = state != PlayerState.play ||
        _automation!.playerState.processingState == ProcessingState.completed;
    if (shouldPlay) {
      await _automation!.play();
      state = PlayerState.play;
    } else {
      state = PlayerState.pause;
      await _automation!.pause(userInitiated: true);
    }
    debugPrint(state.toString());
    notifyListeners();
  }

  Future stop() async {
    await _automation?.stop();
    state = PlayerState.idle;
    notifyListeners();
  }

  Future clear() async {
    setlist = null;
    currentTrack = 0;
    await stop();
  }

  void previous() async {
    await _ensureSetlistLoaded();
    if (setlist == null) return;
    if (_automation == null) {
      await _openTrack(currentTrack);
    }
    if (_automation == null) return;

    if (currentTrack == 0 || _automation!.player.position.inSeconds > 3) {
      final bool wasPlaying = state == PlayerState.play;
      if (wasPlaying && _automation!.hasManualPresetOverride) {
        state = PlayerState.pause;
        await _automation!.rewind();
        currentPosition = const Duration(milliseconds: 0);
        await play();
      } else {
        await _automation!.rewind();
        currentPosition = const Duration(milliseconds: 0);
      }
    } else if (currentTrack > 0) {
      final bool wasPlaying = state == PlayerState.play;
      await closeTrack();
      currentTrack--;
      await _openTrack(currentTrack);
      if (wasPlaying) await play();
    }

    notifyListeners();
  }

  void next() async {
    await _ensureSetlistLoaded();
    if (setlist == null) return;
    if (currentTrack < setlist!.items.length - 1) {
      final bool wasPlaying = state == PlayerState.play;
      await closeTrack();
      currentTrack++;
      await _openTrack(currentTrack);
      if (wasPlaying) await play();
      notifyListeners();
    }
  }

  Future closeTrack() async {
    state = PlayerState.idle;
    final old = _automation;
    _automation = null;
    await old?.dispose();
  }

  void onTrackRemoved(String trackUuld) {
    if (setlist == null) return;
    bool hasItem =
        setlist!.items.any((element) => element.trackUuid == trackUuld);
    if (hasItem) {
      clear();
      notifyListeners();
    }
  }

  void _onPosition(Duration pos) {
    if (!_inPositionUpdateMode) currentPosition = pos;
    _positionController.add(pos);
  }

  String getMMSS(Duration d) {
    var m = d.inMinutes.toString().padLeft(2, "0");
    var s = d.inSeconds.remainder(60).toString().padLeft(2, "0");
    return "$m:$s";
  }

  Duration getDuration() {
    return _automation?.duration ?? const Duration(seconds: 0);
  }

  void setPosition(int positionMS) {
    if (positionMS < 0) positionMS = 0;

    var duration = getDuration().inMilliseconds;
    if (positionMS > duration) positionMS = duration;

    currentPosition = Duration(milliseconds: positionMS);
    if (!_inPositionUpdateMode) {
      _automation?.seek(currentPosition);
      notifyListeners();
      _positionController.add(currentPosition);
    }
  }

  void setPositionUpdateMode(bool enabled) {
    _inPositionUpdateMode = enabled;
    if (!enabled) _automation?.seek(currentPosition);
  }

  void _onTrackComplete() async {
    await closeTrack();

    if (setlist == null) return;
    currentPosition = const Duration(milliseconds: 0);
    if (currentTrack < setlist!.items.length - 1) {
      currentTrack++;
      await _openTrack(currentTrack);
      if (_autoAdvance) {
        await play();
        state = PlayerState.play;
      } else {
        state = PlayerState.pause;
      }
    } else {
      currentTrack = 0;
      await _openTrack(currentTrack);
      state = PlayerState.pause;
    }
    notifyListeners();
  }

  void toggleExpanded() {
    _expanded = !_expanded;
    notifyListeners();
  }

  void toggleABRepeat() {
    if (state != PlayerState.play) return;
    automation?.toggleABRepeat();
    notifyListeners();
  }
}