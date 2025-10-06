import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'dart:typed_data';

class BluetoothServiceManager {
  BluetoothDevice? _connectedDevice;
  bool _isConnected = false;
  bool _isScanning = false;
  List<ScanResult> _devices = [];

  // Getters
  BluetoothDevice? get connectedDevice => _connectedDevice;
  bool get isConnected => _isConnected;
  bool get isScanning => _isScanning;
  List<ScanResult> get devices => _devices;

  BluetoothServiceManager() {
    print('BluetoothServiceManager constructor called');
    // Emit initial states
    _updateConnectionState(false);
    _updateScanningState(false);
    _updateDevices([]);
    print('BluetoothServiceManager initialized with initial states');
  }

  // Stream controllers for state changes
  final StreamController<bool> _connectionStateController = StreamController<bool>.broadcast();
  final StreamController<bool> _scanningStateController = StreamController<bool>.broadcast();
  final StreamController<List<ScanResult>> _devicesController = StreamController<List<ScanResult>>.broadcast();

  // Streams
  Stream<bool> get connectionStateStream => _connectionStateController.stream;
  Stream<bool> get scanningStateStream => _scanningStateController.stream;
  Stream<List<ScanResult>> get devicesStream => _devicesController.stream;

  void _updateConnectionState(bool connected) {
    print('Updating connection state: $connected');
    _isConnected = connected;
    _connectionStateController.add(connected);
  }

  void _updateScanningState(bool scanning) {
    print('Updating scanning state: $scanning');
    _isScanning = scanning;
    _scanningStateController.add(scanning);
  }

  void _updateDevices(List<ScanResult> devices) {
    print('Updating devices list: ${devices.length} devices');
    _devices = devices;
    _devicesController.add(devices);
  }

  Future<void> startScan() async {
    print('Starting scan for devices...');
    _updateScanningState(true);
    _devices.clear();
    _updateDevices(_devices);
    print('Cleared devices list and updated scanning state');

    try {
      // Stop any existing scan first
      await FlutterBluePlus.stopScan();
      
      // Start scan with proper parameters
      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 15),
        androidUsesFineLocation: true,
      );
      
      // Listen to scan results
      FlutterBluePlus.scanResults.listen((results) {
        print('Scan results: ${results.length} devices found');
        for (var result in results) {
          print('Found device: ${result.device.platformName} (${result.device.remoteId})');
        }
        
        // Show all devices for debugging, then filter
        final filteredDevices = results.where((result) => 
          result.device.platformName.isNotEmpty
        ).toList();
        
        // Also show devices with empty names but valid IDs
        if (filteredDevices.isEmpty) {
          final devicesWithIds = results.where((result) => 
            result.device.remoteId.str.isNotEmpty
          ).toList();
          _updateDevices(devicesWithIds);
        } else {
          _updateDevices(filteredDevices);
        }
      });
      
      // Stop scan after timeout
      Future.delayed(const Duration(seconds: 15), () {
        FlutterBluePlus.stopScan();
        _updateScanningState(false);
        print('Scan completed. Found ${_devices.length} devices');
      });
      
    } catch (e) {
      print('Scan error: $e');
      _updateScanningState(false);
    }
  }

  Future<void> connectToDevice(BluetoothDevice device) async {
    print('BluetoothServiceManager: Connecting to device ${device.platformName}');
    try {
      await device.connect();
      print('BluetoothServiceManager: Device connected successfully');
      _connectedDevice = device;
      _updateConnectionState(true);
      
      // Discover services
      print('Discovering services for device ${device.platformName}');
      List<BluetoothService> services = await device.discoverServices();
      print('Found ${services.length} services');
      
      for (var service in services) {
        print('Checking service: ${service.uuid}');
        if (service.uuid.toString() == '2fe8c776-e396-455c-93f9-2d6c83b2d398') {
          print('Found target service: ${service.uuid}');
          for (var characteristic in service.characteristics) {
            print('Checking characteristic: ${characteristic.uuid}');
            if (characteristic.uuid.toString() == 'fa2b2888-b8c0-4397-9320-c8e581da74e5') {
              print('Found target characteristic: ${characteristic.uuid}');
              await characteristic.setNotifyValue(true);
              print('Set notify value to true');
              characteristic.lastValueStream.listen((value) {
                // New raw 2-byte little-endian decoding logic for height data
                if (value.length < 2) {
                  return; // 2 bytes for Uint16
                }
                try {
                  final bytes = Uint8List.fromList(value);
                  final byteData = ByteData.sublistView(bytes);
                  final rawValue = byteData.getUint16(0, Endian.little);
                  final heightCm = rawValue / 10.0;

                  if (heightCm.isFinite && heightCm > 0) {
                    print('Height data received (raw): $heightCm cm');
                    _heightDataController.add(heightCm);
                  }
                } catch (e) {
                  // Ignore malformed or unexpected packets
                  print('Failed to decode raw height packet: $e');
                }
              });
              print('Height data listener set up');
              break;
            }
          }
        }
      }
    } catch (e) {
      print('Connection error: $e');
      throw Exception('Unable to connect to device "${device.platformName}"');
    }
  }

  Future<void> disconnect() async {
    print('BluetoothServiceManager: Disconnecting device');
    if (_connectedDevice != null) {
      await _connectedDevice!.disconnect();
      _connectedDevice = null;
      _updateConnectionState(false);
      print('BluetoothServiceManager: Device disconnected successfully');
    } else {
      print('BluetoothServiceManager: No device to disconnect');
    }
  }

  // Stream for height data
  final StreamController<double> _heightDataController = StreamController<double>.broadcast();
  Stream<double> get heightDataStream => _heightDataController.stream;

  void dispose() {
    _connectionStateController.close();
    _scanningStateController.close();
    _devicesController.close();
    _heightDataController.close();
  }
}
