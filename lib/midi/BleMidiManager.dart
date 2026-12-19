import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mighty_plug_manager/bluetooth/NuxDeviceControl.dart';
import 'package:mighty_plug_manager/bluetooth/PresetPreloader.dart';
import 'package:mighty_plug_manager/bluetooth/bleMidiHandler.dart';

import '../bluetooth/ble_controllers/BLEController.dart';
import 'ControllerConstants.dart';
import 'MidiControllerManager.dart';
import 'controllers/BleMidiController.dart';

class BleMidiManager extends ChangeNotifier {
  bool get isScanning => BLEMidiHandler.instance().isScanning;
  final Function(HotkeyControl) onHotkeyReceived;

  List<BleMidiController> get controllers => _controllers;
  final List<BleMidiController> _controllers = [];

  Timer? _shortScanStopTimer;
  Timer? _postAmpConnectTimer;
  bool _wasScanning = false;

  BleMidiManager(this.onHotkeyReceived) {
    BLEMidiHandler.instance().status.listen(_bleStatusListener);
    BLEMidiHandler.instance().controllerDevicesStream.listen((_) {
      createControllers();
      notifyListeners();
    });
    BLEMidiHandler.instance().isScanningStream.listen(_scanStatusListener);
    NuxDeviceControl.instance().connectStatus.listen(_onAmpConnectionState);
  }

  static String _sanitize(String raw) {
    return raw.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  void startScan() {
    _shortScanStopTimer?.cancel();
    _shortScanStopTimer = null;
    if (BLEMidiHandler.instance().isScanning) return;

    for (int i = _controllers.length - 1; i >= 0; i--) {
      if (!_controllers[i].connected) _controllers.removeAt(i);
    }

    BLEMidiHandler.instance().startScanning(true);
  }

  void startShortBackgroundScan({
    Duration duration = const Duration(seconds: 4),
  }) {
    final handler = BLEMidiHandler.instance();
    if (handler.bleState == BleState.off ||
        handler.isScanning ||
        PresetPreloader.instance.isSyncing ||
        PresetPreloader.instance.isAnySongPlaying) {
      return;
    }
    if (NuxDeviceControl.instance().isConnected &&
        !NuxDeviceControl.instance().isConnectionComplete()) {
      return;
    }
    handler.startBackgroundScanning();
    _shortScanStopTimer?.cancel();
    _shortScanStopTimer = Timer(duration, () {
      if (handler.isScanning) {
        handler.stopScanning();
      }
    });
  }

  void stopScan() {
    _shortScanStopTimer?.cancel();
    _shortScanStopTimer = null;
    BLEMidiHandler.instance().stopScanning();
  }

  void createControllers() {
    final ctrls = BLEMidiHandler.instance().controllerDevices;
    for (final ctl in ctrls) {
      final String targetName = _sanitize(ctl.name);
      final int idx = _controllers.indexWhere((c) =>
          (c.id.isNotEmpty && c.id == ctl.id) ||
          (targetName.isNotEmpty && _sanitize(c.name) == targetName));
      if (idx != -1) {
        _controllers[idx].updateScanResult(ctl);
      } else {
        _controllers.add(BleMidiController(ctl, onHotkeyReceived));
      }
    }
  }

  void _onAmpConnectionState(DeviceConnectionState state) {
    if (state == DeviceConnectionState.disconnected ||
        state == DeviceConnectionState.connectionBegin) {
      _postAmpConnectTimer?.cancel();
      _postAmpConnectTimer = null;
      return;
    }
    if (state == DeviceConnectionState.connectionComplete) {
      _postAmpConnectTimer?.cancel();
      _postAmpConnectTimer =
          Timer(const Duration(milliseconds: 600), () async {
        if (PresetPreloader.instance.isSyncing ||
            PresetPreloader.instance.isAnySongPlaying) {
          return;
        }
        await MidiControllerManager().connectAvailableBLEDevices();
        if (!MidiControllerManager().hasAnyConnectedBleController &&
            MidiControllerManager().hasSavedBleControllerConfig &&
            !PresetPreloader.instance.isSyncing &&
            !PresetPreloader.instance.isAnySongPlaying) {
          startShortBackgroundScan();
        }
      });
    }
  }

  void _scanStatusListener(bool scanning) {
    final bool justFinished = _wasScanning && !scanning;
    _wasScanning = scanning;
    if (!scanning) {
      _shortScanStopTimer?.cancel();
      _shortScanStopTimer = null;
    }
    notifyListeners();
    if (justFinished && !PresetPreloader.instance.isSyncing) {
      if (!NuxDeviceControl.instance().isConnected ||
          NuxDeviceControl.instance().isConnectionComplete()) {
        createControllers();
        notifyListeners();
        MidiControllerManager().onBleScanCompleted();
      }
    }
  }

  void _bleStatusListener(MidiSetupStatus status) {
    switch (status) {
      case MidiSetupStatus.bluetoothOff:
        _postAmpConnectTimer?.cancel();
        MidiControllerManager().onBluetoothTurnedOff();
        break;
      case MidiSetupStatus.deviceIdle:
        if (!BLEMidiHandler.instance().isScanning &&
            !PresetPreloader.instance.isSyncing) {
          MidiControllerManager().connectAvailableBLEDevices();
        }
        break;
      case MidiSetupStatus.deviceFound:
        createControllers();
        break;
      case MidiSetupStatus.deviceDisconnected:
        _postAmpConnectTimer?.cancel();
        break;
      case MidiSetupStatus.deviceSearching:
      case MidiSetupStatus.deviceConnecting:
      case MidiSetupStatus.deviceConnected:
      case MidiSetupStatus.unknown:
        break;
    }

    notifyListeners();
  }
}
