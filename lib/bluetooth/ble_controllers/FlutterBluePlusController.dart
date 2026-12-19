/* The original plugin used in Mightier Amp. For Android and iOS
https://pub.dev/packages/flutter_blue_plus
This plugin works great. Unfortunately it's only for mobile platforms.
MacOS is possible, due to almost 100% identical code to iOS
*/

import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:mighty_plug_manager/bluetooth/ble_controllers/BLEController.dart';
import 'package:mighty_plug_manager/utilities/list_extenstions.dart';

class FBPScanResult extends BLEScanResult {
  @override
  String get id => (device as FBPBleDevice).device.id.toString().toLowerCase();

  @override
  String get name => device.name;

  FBPScanResult(ScanResult sr) {
    device = FBPBleDevice(
      sr.device,
      fallbackName: sr.advertisementData.localName,
    );
  }
}

class FBPBleDevice extends BLEDevice {
  final BluetoothDevice _device;
  final String fallbackName;
  BluetoothDevice get device => _device;
  FBPBleDevice(this._device, {this.fallbackName = ""});

  @override
  String get name => _device.name.isNotEmpty ? _device.name : fallbackName;

  @override
  String get id => _device.id.toString().toLowerCase();

  @override
  Stream<BleDeviceState> get state {
    StreamController<BleDeviceState> stateStream = StreamController();
    StreamSubscription<BluetoothDeviceState> s = _device.state.listen((event) {
      switch (event) {
        case BluetoothDeviceState.disconnected:
          stateStream.add(BleDeviceState.disconnected);
          break;
        case BluetoothDeviceState.connecting:
          stateStream.add(BleDeviceState.connecting);
          break;
        case BluetoothDeviceState.connected:
          stateStream.add(BleDeviceState.connected);
          break;
        case BluetoothDeviceState.disconnecting:
          stateStream.add(BleDeviceState.disconnecting);
          break;
      }
    });

    stateStream.onCancel = () {
      s.cancel();
    };
    return stateStream.stream;
  }
}

class FlutterBluePlusController extends BLEController {
  FlutterBluePlus flutterBlue = FlutterBluePlus.instance;
  FBPBleDevice? _device;

  @override
  BLEDevice? get connectedDevice => _device;
  BluetoothCharacteristic? _midiCharacteristic;

  StreamSubscription? _deviceStreamSubscription;

  bool _connectInProgress = false;
  final Set<String> _loggedScanDevices = <String>{};

  StreamSubscription<bool>? _scanningStatusSubscription;
  StreamSubscription<BluetoothState>? _bluetoothStateSubscription;
  StreamSubscription<List<ScanResult>>? _scanSubscription;

  FlutterBluePlusController(List<String> forcedDevices) : super(forcedDevices);

  @override
  Future<bool> isAvailable() {
    return flutterBlue.isAvailable;
  }

  @override
  Future init(ScanResultsCallback callback) async {
    await super.init(callback);
    _subscribeBleState();
    _subscribeScanningStatus();
    _subscribeScanResults();
    flutterBlue.setLogLevel(LogLevel.info);
  }

  @override
  void startScanning() {
    if (bleState == BleState.off || isScanning) return;
    _loggedScanDevices.clear();
    if (_device == null) {
      setMidiSetupStatus(MidiSetupStatus.deviceSearching);
    }
    flutterBlue
        .startScan(
      timeout: const Duration(seconds: 8),
    )
        .then((result) {
      if (_device == null && !_connectInProgress) {
        setMidiSetupStatus(MidiSetupStatus.deviceIdle);
      }
    }).catchError((e) {
      debugPrint("BLE: startScan error: $e");
      if (_device == null && !_connectInProgress) {
        setMidiSetupStatus(MidiSetupStatus.deviceIdle);
      }
    });
  }

  @override
  Future stopScanning() {
    if (bleState == BleState.off) return Future.value(null);
    return flutterBlue.stopScan();
  }

  @override
  Future<BLEConnection?> connectToDevice(BLEDevice device) async {
    bool ampDevice = deviceListProvider.call().containsPartial(device.name);
    if (ampDevice && (_connectInProgress || _device != null)) {
      debugPrint(
          "BLE: Amp connection already active/in progress. Ignoring duplicate request.");
      return null;
    }

    if (!ampDevice && _connectInProgress) {
      for (int i = 0; i < 30 && _connectInProgress; i++) {
        await Future.delayed(const Duration(milliseconds: 200));
      }
      if (_connectInProgress) {
        debugPrint(
            "BLE: Connection busy. Skipping concurrent BLE MIDI connect.");
        return null;
      }
    }

    _connectInProgress = true;
    bool ampConnectedOnThisCall = false;
    BluetoothDevice fbpDevice = (device as FBPBleDevice).device;

    if (ampDevice && _device == null) {
      setMidiSetupStatus(MidiSetupStatus.deviceConnecting);
    }

    try {
      if (!ampDevice) {
        var state = await fbpDevice.state.first.timeout(
          const Duration(milliseconds: 600),
          onTimeout: () => BluetoothDeviceState.disconnected,
        );
        if (state == BluetoothDeviceState.connected) {
          debugPrint("M-Vave/MIDI: Clearing cache and forcing disconnect...");
          if (Platform.isAndroid) {
            try {
              await fbpDevice.clearGattCache();
            } catch (_) {}
          }
          try {
            await fbpDevice.disconnect();
          } catch (_) {}
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }

      if (isScanning) {
        try {
          await stopScanning();
        } catch (_) {}
      }

      bool alreadyConnected = false;
      try {
        debugPrint("BLE: Initiating connection to ${device.name}...");
        await fbpDevice.connect(
            autoConnect: false, timeout: const Duration(seconds: 5));
      } on Exception catch (e) {
        if (!ampDevice && e.toString().contains('already_connected')) {
          debugPrint(
              "BLE MIDI: Already connected at OS level; continuing discovery.");
          alreadyConnected = true;
        } else {
          debugPrint("BLE: Connection failed with exception: $e");
          return null;
        }
      } catch (e) {
        if (e == 'already_connected' ||
            e.toString().contains('already_connected')) {
          if (!ampDevice) {
            debugPrint(
                "BLE MIDI: Already connected; continuing service discovery.");
            alreadyConnected = true;
          } else {
            return null;
          }
        } else {
          debugPrint("Connect error $e");
          rethrow;
        }
      }

      if (ampDevice) {
        _device = device;
      }

      if (Platform.isAndroid && (ampDevice || !alreadyConnected)) {
        const int minNamMtu = 57;
        try {
          debugPrint("BLE: Requesting MTU 256 for Android...");
          int negotiatedMtu = await fbpDevice.requestMtu(256);
          await Future.delayed(const Duration(milliseconds: 100));
          if (ampDevice && negotiatedMtu < minNamMtu) {
            debugPrint(
                "BLE: Negotiated MTU ($negotiatedMtu) < $minNamMtu; retrying MTU 256...");
            await Future.delayed(const Duration(milliseconds: 150));
            negotiatedMtu = await fbpDevice.requestMtu(256);
          }
          if (ampDevice && negotiatedMtu < minNamMtu) {
            debugPrint(
                "BLE WARNING: Negotiated MTU ($negotiatedMtu) is below $minNamMtu; 54-byte NAM NF SysEx writes may fail.");
          } else {
            debugPrint("BLE: Negotiated MTU=$negotiatedMtu");
          }
        } catch (e) {
          debugPrint("BLE: Request MTU failed: $e");
        }
      }

      List<BluetoothService> services = [];
      try {
        services = await fbpDevice.discoverServices();
      } catch (e) {
        debugPrint("BLE: Service discovery failed: $e");
        if (ampDevice) _device = null;
        try {
          await fbpDevice.disconnect();
        } catch (_) {}
        return null;
      }

      //find midi service
      BluetoothService? midiService;
      for (var element in services) {
        if (element.uuid.toString().toUpperCase() ==
                "03B80E5A-EDE8-4B33-A751-6CE34EC4C700" ||
            element.uuid == Guid(BLEController.midiServiceGuid)) {
          midiService = element;
        }
      }
      if (midiService != null) {
        for (var characteristic in midiService.characteristics) {
          if (characteristic.uuid.toString().toUpperCase() ==
                  "7772E5DB-3868-4112-A1A9-F2669D106BF3" ||
              characteristic.uuid ==
                  Guid(BLEController.midiCharacteristicGuid)) {
            if (ampDevice) {
              ampConnectedOnThisCall = true;
              _connectAmpDevice(fbpDevice, characteristic);
              return null;
            } else {
              debugPrint("M-Vave/MIDI: Resetting CCCD notifications...");
              try {
                await characteristic.setNotifyValue(false);
              } catch (_) {}

              await Future.delayed(const Duration(milliseconds: 300));
              try {
                await characteristic.setNotifyValue(true);
                debugPrint("M-Vave/MIDI: Notifications forced on.");
              } catch (e) {
                debugPrint("M-Vave/MIDI: setNotifyValue(true) failed: $e");
                try {
                  await fbpDevice.disconnect();
                } catch (_) {}
                return null;
              }

              return BLEConnection(characteristic.value);
            }
          }
        }
      }

      if (ampDevice) _device = null;
      try {
        await fbpDevice.disconnect();
      } catch (_) {}
      return null;
    } finally {
      _connectInProgress = false;
      if (!ampConnectedOnThisCall && _device == null) {
        setMidiSetupStatus(MidiSetupStatus.deviceIdle);
      }
    }
  }

  void _connectAmpDevice(
      BluetoothDevice device, BluetoothCharacteristic characteristic) {
    _midiCharacteristic = characteristic;
    _midiCharacteristic?.setNotifyValue(true);
    _connectInProgress = false;
    setMidiSetupStatus(MidiSetupStatus.deviceConnected);

    _deviceStreamSubscription?.cancel();
    _deviceStreamSubscription = device.state.listen((event) {
      if (event == BluetoothDeviceState.disconnected) {
        if (Platform.isAndroid) {
          device.clearGattCache().then((value) {
            device.disconnect();
          }).catchError((_) {});
        }

        _deviceStreamSubscription?.cancel();
        _deviceStreamSubscription = null;
        _device = null;
        _midiCharacteristic = null;
        _connectInProgress = false;
        setMidiSetupStatus(MidiSetupStatus.deviceDisconnected);
      }
    });
  }

  @override
  StreamSubscription<List<int>> registerDataListener(
      Function(List<int>) listener) {
    return _midiCharacteristic!.value.listen(listener);
  }

  @override
  void disconnectDevice() async {
    final FBPBleDevice? active = _device;
    if (active != null) {
      _deviceStreamSubscription?.cancel();
      _deviceStreamSubscription = null;
      _connectInProgress = false;
      _midiCharacteristic = null;
      _device = null;
      if (Platform.isAndroid) {
        try {
          await active.device.clearGattCache();
        } catch (_) {}
      }
      try {
        await active.device.disconnect();
      } catch (_) {}
      setMidiSetupStatus(MidiSetupStatus.deviceDisconnected);
    }
  }

  @override
  void dispose() {
    _scanningStatusSubscription?.cancel();
    _bluetoothStateSubscription?.cancel();
    _scanSubscription?.cancel();
    _deviceStreamSubscription?.cancel();
    _device?.device.disconnect();
    _connectInProgress = false;
  }

  _subscribeBleState() {
    _bluetoothStateSubscription = flutterBlue.state.listen((event) {
      debugPrint(event.toString());
      switch (event) {
        case BluetoothState.unknown:
          if (Platform.isIOS) {
            Future.delayed(const Duration(milliseconds: 500)).then((value) {
              flutterBlue.isOn.then((value) {
                if (value) {
                  bleState = BleState.on;
                  setMidiSetupStatus(MidiSetupStatus.deviceSearching);
                  startScanning();
                }
              });
            });
          }
          break;
        case BluetoothState.unavailable:
        case BluetoothState.unauthorized:
          bleState = BleState.off;
          setMidiSetupStatus(MidiSetupStatus.bluetoothOff);
          break;
        case BluetoothState.turningOn:
        case BluetoothState.on:
          bleState = BleState.on;
          if (_device == null) {
            setMidiSetupStatus(MidiSetupStatus.deviceSearching);
            startScanning();
          }
          break;
        case BluetoothState.turningOff:
          flutterBlue.stopScan();
          break;
        case BluetoothState.off:
          bleState = BleState.off;
          setMidiSetupStatus(MidiSetupStatus.bluetoothOff);
          _device = null;
          _connectInProgress = false;
          break;
      }
    });
  }

  _subscribeScanningStatus() {
    _scanningStatusSubscription = flutterBlue.isScanning.listen((event) {
      setScanningStatus(event);
    });
  }

  _subscribeScanResults() {
    _scanSubscription = flutterBlue.scanResults.listen((results) {
      List<ScanResult> nuxDevices = <ScanResult>[];
      List<ScanResult> controllerDevices = <ScanResult>[];

      var devNames = deviceListProvider.call();

      for (ScanResult result in results) {
        final String advName = result.device.name.isNotEmpty
            ? result.device.name
            : result.advertisementData.localName;
        if (advName.isNotEmpty && devNames.containsPartial(advName)) {
          nuxDevices.add(result);
        } else {
          bool validDevice = false;
          for (var uuid in result.advertisementData.serviceUuids) {
            if (uuid.toLowerCase() == BLEController.midiServiceGuid) {
              validDevice = true;
            }
          }
          if (validDevice ||
              forcedDevices.contains(result.advertisementData.localName) ||
              forcedDevices.contains(result.device.name)) {
            controllerDevices.add(result);
          }
        }
      }

      List<BLEScanResult> nuxBle = [], ctrlBle = [];

      for (var dev in nuxDevices) {
        nuxBle.add(FBPScanResult(dev));
      }
      for (var dev in controllerDevices) {
        ctrlBle.add(FBPScanResult(dev));
      }

      onScanResults(nuxBle, ctrlBle);

      // Keep MidiSetupStatus locked at deviceConnected while an amp is active
      if (_device == null && !_connectInProgress) {
        setMidiSetupStatus(MidiSetupStatus.deviceFound);
      }

      for (ScanResult r in results) {
        final String rName = r.device.name.isNotEmpty
            ? r.device.name
            : r.advertisementData.localName;
        if (rName.isEmpty) continue;
        final String rId = r.device.id.toString().toLowerCase();
        if (_loggedScanDevices.add(rId)) {
          debugPrint('$rName found! rssi: ${r.rssi}');
        }
      }
    });
  }

  @override
  bool get isWriteReady => _midiCharacteristic != null;

  @override
  Future writeToCharacteristic(List<int> data, bool noResponse) async {
    // Respect the noResponse flag to allow proper pacing of heavy payloads
    return _midiCharacteristic!.write(data, withoutResponse: noResponse);
  }
}
