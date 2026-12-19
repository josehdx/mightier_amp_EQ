import 'package:flutter_midi_command/flutter_midi_command.dart';
import 'package:mighty_plug_manager/midi/controllers/MidiController.dart';

class UsbMidiController extends MidiController {
  MidiDevice device;
  bool _connecting = false;

  @override
  ControllerType get type => ControllerType.MidiUsb;
  UsbMidiController(this.device, super.onHotkeyReceived);

  @override
  String get id => device.id;

  static String _normalizeDeviceName(String raw) {
    return raw.replaceAll(RegExp(r'#\d+'), '').trim();
  }

  static String _sanitizeForMatch(String raw) {
    return _normalizeDeviceName(raw)
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  String? _name;

  @override
  String get name {
    _name ??= _normalizeDeviceName(device.name);
    return _name!;
  }

  void updateDevice(MidiDevice freshDevice) {
    device = freshDevice;
    _name = _normalizeDeviceName(freshDevice.name);
  }

  bool _matchesMidiDevice(MidiDevice d) {
    if (id.isNotEmpty && d.id == id) return true;
    final String target = _sanitizeForMatch(name);
    return target.isNotEmpty && _sanitizeForMatch(d.name) == target;
  }

  Future<MidiDevice?> _findLiveDevice() async {
    final devs = await MidiCommand().devices;
    if (devs == null) return null;
    MidiDevice? byName;
    for (final d in devs) {
      if (id.isNotEmpty && d.id == id) return d;
      if (_matchesMidiDevice(d)) byName ??= d;
    }
    return byName;
  }

  @override
  bool get connected => device.connected;

  @override
  Future<bool> connect() async {
    if (_connecting) return device.connected;
    _connecting = true;
    try {
      // Refresh native handle first so replugged USB controllers use the new Android ID
      final liveBefore = await _findLiveDevice();
      if (liveBefore != null) {
        updateDevice(liveBefore);
        if (device.connected) {
          onStatus?.call(this, ControllerStatus.Connected);
          return true;
        }
      }

      MidiCommand().connectToDevice(device);

      // Poll up to 2.5 seconds for Android MidiManager.openDevice callback
      for (int i = 0; i < 10; i++) {
        await Future.delayed(const Duration(milliseconds: 250));
        final live = await _findLiveDevice();
        if (live != null) {
          updateDevice(live);
          if (device.connected) {
            onStatus?.call(this, ControllerStatus.Connected);
            return true;
          }
        }
      }
      return device.connected;
    } finally {
      _connecting = false;
    }
  }

  Future<void> refreshConnectionState() async {
    final bool wasConnected = device.connected;
    final live = await _findLiveDevice();
    if (live != null) {
      updateDevice(live);
      if (!wasConnected && device.connected) {
        onStatus?.call(this, ControllerStatus.Connected);
      }
    }
  }

  Future<void> checkForDisconnection() async {
    final bool wasConnected = device.connected;
    final live = await _findLiveDevice();
    if (live != null) {
      updateDevice(live);
    } else {
      device.connected = false;
    }
    if (wasConnected && !device.connected) {
      onStatus?.call(this, ControllerStatus.Disconnected);
    }
  }

  void onDataReceivedLoopback(List<int> data) {
    if (data.isEmpty) return;
    if (data[0] != 248 && data[0] != 254) onDataReceived?.call(this, data);
  }
}
