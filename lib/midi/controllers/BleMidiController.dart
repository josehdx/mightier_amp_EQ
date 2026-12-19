import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mighty_plug_manager/bluetooth/PresetPreloader.dart';
import 'package:mighty_plug_manager/bluetooth/bleMidiHandler.dart';
import 'package:mighty_plug_manager/midi/controllers/MidiController.dart';

import '../../bluetooth/ble_controllers/BLEController.dart';
import '../../bluetooth/ble_controllers/FlutterBluePlusController.dart';

class BleMidiController extends MidiController {
  BLEScanResult _scanResult;
  BLEConnection? _bleConnection;
  StreamSubscription? _characteristicSubscription;
  StreamSubscription? _deviceStatusSubscription;

  bool _connected = false;
  bool _connecting = false;
  bool _manualDisconnect = false;
  bool _autoReconnectArmed = false;
  int _reconnectAttempts = 0;
  Timer? _reconnectTimer;
  String _cachedName = "";

  VoidCallback? onRequestReconnectScan;

  @override
  ControllerType get type => ControllerType.MidiBle;

  BleMidiController(this._scanResult, super.onHotkeyReceived) {
    _cachedName = _scanResult.name.trim();
  }

  BLEScanResult get scanResult => _scanResult;

  @override
  String get id => _scanResult.id;

  @override
  String get name =>
      _cachedName.isNotEmpty ? _cachedName : _scanResult.name.trim();

  @override
  bool get connected => _connected;

  bool get needsAutoReconnect =>
      _autoReconnectArmed && !_connected && !_manualDisconnect;

  void armAutoReconnect() {
    _autoReconnectArmed = true;
  }

  static String _sanitizeForMatch(String raw) {
    return raw.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  void updateScanResult(BLEScanResult fresh) {
    _scanResult = fresh;
    final String freshName = fresh.name.trim();
    if (freshName.isNotEmpty) {
      _cachedName = freshName;
    }
  }

  void _refreshScanResultFromHandler() {
    final String targetName = _sanitizeForMatch(name);
    for (final sr in BLEMidiHandler.instance().controllerDevices) {
      if ((id.isNotEmpty && sr.id == id) ||
          (targetName.isNotEmpty && _sanitizeForMatch(sr.name) == targetName)) {
        updateScanResult(sr);
        return;
      }
    }
  }

  @override
  Future<bool> connect({bool isAutoRetry = false}) async {
    if (_connected) return true;
    if (_connecting) return _connected;

    if (!isAutoRetry) {
      _manualDisconnect = false;
      _reconnectTimer?.cancel();
      _reconnectTimer = null;
    }

    _connecting = true;
    try {
      _refreshScanResultFromHandler();
      _cancelSubscriptions();

      _bleConnection =
          await BLEMidiHandler.instance().connectToDevice(_scanResult.device);

      // Manual tap fallback: if cached BLE peripheral handle went stale, run a
      // brief scan refresh and retry once automatically.
      if (_bleConnection == null &&
          !isAutoRetry &&
          BLEMidiHandler.instance().bleState == BleState.on &&
          !BLEMidiHandler.instance().isScanning &&
          !PresetPreloader.instance.isSyncing) {
        BLEMidiHandler.instance().startBackgroundScanning();
        await Future.delayed(const Duration(milliseconds: 2500));
        if (BLEMidiHandler.instance().isScanning) {
          BLEMidiHandler.instance().stopScanning();
        }
        _refreshScanResultFromHandler();
        _bleConnection =
            await BLEMidiHandler.instance().connectToDevice(_scanResult.device);
      }

      if (_bleConnection != null) {
        _reconnectTimer?.cancel();
        _reconnectTimer = null;
        _reconnectAttempts = 0;
        _autoReconnectArmed = true;
        _manualDisconnect = false;
        _onConnected();
        return true;
      }
      return false;
    } finally {
      _connecting = false;
    }
  }

  void _onConnected() {
    bool sawConnectedState = false;
    final DateTime connectedAt = DateTime.now();
    _connected = true;
    _characteristicSubscription =
        _bleConnection!.data.listen(_onDataReceivedEvent);
    _deviceStatusSubscription = _scanResult.device.state.listen((event) {
      if (event == BleDeviceState.connected) {
        sawConnectedState = true;
      } else if (event == BleDeviceState.disconnected) {
        // Ignore immediate cached BehaviorSubject replay right after subscribe
        if (!sawConnectedState &&
            DateTime.now().difference(connectedAt).inMilliseconds < 600) {
          return;
        }
        _handleUnexpectedDisconnect();
      }
    });
    onStatus?.call(this, ControllerStatus.Connected);
  }

  void _onDataReceivedEvent(List<int> data) {
    onDataReceived?.call(this, data);
  }

  Future<void> _releaseNativeGatt(FBPBleDevice dev) async {
    if (Platform.isAndroid) {
      try {
        await dev.device.clearGattCache();
      } catch (_) {}
    }
    try {
      await dev.device.disconnect();
    } catch (_) {}
  }

  void _handleUnexpectedDisconnect() {
    debugPrint("BLE MIDI controller disconnected: $name");
    final dev = _scanResult.device;
    _cleanup(notifyDisconnected: true);
    if (dev is FBPBleDevice) {
      _releaseNativeGatt(dev);
    }
    if (!_manualDisconnect && _autoReconnectArmed) {
      _reconnectAttempts = 0;
      _scheduleAutoReconnect();
    }
  }

  void _scheduleAutoReconnect() {
    if (_connected || _manualDisconnect || !_autoReconnectArmed) return;
    _reconnectTimer?.cancel();

    const List<int> directDelaysMs = <int>[1500, 3500, 6000];
    final bool useDirect = _reconnectAttempts < directDelaysMs.length;
    final int delayMs = useDirect ? directDelaysMs[_reconnectAttempts] : 12000;

    _reconnectTimer = Timer(Duration(milliseconds: delayMs), () async {
      if (_connected || _manualDisconnect || !_autoReconnectArmed) return;
      if (BLEMidiHandler.instance().bleState == BleState.off ||
          PresetPreloader.instance.isSyncing) {
        _scheduleAutoReconnect();
        return;
      }

      if (_reconnectAttempts < directDelaysMs.length) {
        _reconnectAttempts++;
        final bool ok = await connect(isAutoRetry: true);
        if (!ok && !_connected && !_manualDisconnect) {
          _scheduleAutoReconnect();
        }
      } else {
        // Long power-off wake check: only scan when no song is playing to keep
        // A2DP backing-track audio glitch-free.
        if (!PresetPreloader.instance.isAnySongPlaying &&
            !BLEMidiHandler.instance().isScanning) {
          onRequestReconnectScan?.call();
        }
        if (!_connected && !_manualDisconnect) {
          _scheduleAutoReconnect();
        }
      }
    });
  }

  void onBluetoothTurnedOff() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    if (_connected) {
      _cleanup(notifyDisconnected: true);
    }
  }

  // Explicitly disconnect the underlying BLE MIDI hardware
  Future<void> disconnect() async {
    _manualDisconnect = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    final dev = _scanResult.device;
    _cleanup(notifyDisconnected: true);
    if (dev is FBPBleDevice) {
      await _releaseNativeGatt(dev);
    }
  }

  void _cancelSubscriptions() {
    _characteristicSubscription?.cancel();
    _characteristicSubscription = null;
    _deviceStatusSubscription?.cancel();
    _deviceStatusSubscription = null;
  }

  void _cleanup({required bool notifyDisconnected}) {
    final bool wasConnected = _connected;
    _connected = false;
    _cancelSubscriptions();
    _bleConnection = null;
    if (notifyDisconnected && wasConnected) {
      onStatus?.call(this, ControllerStatus.Disconnected);
    }
  }
}
