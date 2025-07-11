import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BleManager {
  static final BleManager _instance = BleManager._internal();
  factory BleManager() => _instance;
  BleManager._internal();

  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _heightCharacteristic;
  StreamSubscription<List<int>>? _heightSubscription;
  final StreamController<double> _heightController = StreamController.broadcast();

  Stream<double> get heightStream => _heightController.stream;
  BluetoothDevice? get connectedDevice => _connectedDevice;

  Future<void> connectToDevice(BluetoothDevice device, String serviceUuid, String characteristicUuid) async {
    await device.connect(autoConnect: false);
    _connectedDevice = device;
    List<BluetoothService> services = await device.discoverServices();
    final targetService = services.firstWhere(
      (s) => s.uuid.toString().toLowerCase() == serviceUuid.toLowerCase(),
      orElse: () => throw Exception('Service not found'),
    );
    final characteristic = targetService.characteristics.firstWhere(
      (c) => c.uuid.toString().toLowerCase() == characteristicUuid.toLowerCase(),
      orElse: () => throw Exception('Characteristic not found'),
    );
    _heightCharacteristic = characteristic;
    await characteristic.setNotifyValue(true);
    _heightSubscription?.cancel();
    _heightSubscription = characteristic.value.listen((data) {
      if (data.isNotEmpty) {
        try {
          String dataString = String.fromCharCodes(data);
          if (dataString.contains('cm')) {
            String heightStr = dataString.replaceAll(' cm', '').trim();
            double height = double.parse(heightStr);
            _heightController.add(height);
          }
        } catch (_) {}
      }
    });
  }

  Future<void> disconnect() async {
    _heightSubscription?.cancel();
    _heightSubscription = null;
    if (_connectedDevice != null) {
      try {
        await _connectedDevice!.disconnect();
      } catch (_) {}
    }
    _connectedDevice = null;
    _heightCharacteristic = null;
  }

  void dispose() {
    _heightSubscription?.cancel();
    _heightController.close();
  }
}

class BluetoothScanDialog extends StatefulWidget {
  final Function(BluetoothDevice) onDeviceConnected;
  final Function() onDeviceDisconnected;

  const BluetoothScanDialog({
    super.key,
    required this.onDeviceConnected,
    required this.onDeviceDisconnected,
  });

  @override
  State<BluetoothScanDialog> createState() => _BluetoothScanDialogState();
}

class _BluetoothScanDialogState extends State<BluetoothScanDialog> with TickerProviderStateMixin {
  List<ScanResult> _scanResults = [];

  bool _isScanning = false;
  bool _isConnecting = false;
  String? _errorMessage;
  String? _temporaryError;
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  BluetoothDevice? _selectedDevice;
  BluetoothDevice? _connectedDevice;
  StreamSubscription<BluetoothConnectionState>? _connectionSubscription;
  StreamSubscription<List<BluetoothService>>? _servicesSubscription;
  StreamSubscription<List<BluetoothCharacteristic>>? _characteristicsSubscription;
  StreamSubscription<List<int>>? _notificationsSubscription;
  
  late AnimationController _dotsAnimationController;
  late Animation<int> _dotsAnimation;
  late AnimationController _errorAnimationController;
  late Animation<double> _errorAnimation;

  // ESP32 specific constants
  static const String esp32DeviceName = "ESP32_HeightSensor";
  static const String esp32ServiceUuid = "2fe8c776-e396-455c-93f9-2d6c83b2d398";
  static const String esp32CharacteristicUuid = "fa2b2888-b8c0-4397-9320-c8e581da74e5";

  @override
  void initState() {
    super.initState();
    _dotsAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _dotsAnimation = IntTween(begin: 0, end: 3).animate(_dotsAnimationController);
    _dotsAnimationController.repeat();
    
    _errorAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _errorAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_errorAnimationController);
    
    _loadLastConnectedDevice();
    _checkPermissionsAndStartScan();
  }

  @override
  void dispose() {
    _stopScan();
    _disconnectFromDevice();
    _dotsAnimationController.dispose();
    _errorAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadLastConnectedDevice() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastDeviceId = prefs.getString('last_connected_device_id');
      final lastDeviceName = prefs.getString('last_connected_device_name');
      
      if (lastDeviceId != null && lastDeviceName != null) {
        print('📱 Found last connected device: $lastDeviceName ($lastDeviceId)');
        // We'll try to reconnect when scan results are available
      }
    } catch (e) {
      print('❌ Error loading last connected device: $e');
    }
  }

  Future<void> _saveConnectedDevice(BluetoothDevice device) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_connected_device_id', device.remoteId.toString());
      await prefs.setString('last_connected_device_name', device.platformName);
      print('💾 Saved connected device: ${device.platformName}');
    } catch (e) {
      print('❌ Error saving connected device: $e');
    }
  }

  Future<void> _clearSavedDevice() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('last_connected_device_id');
      await prefs.remove('last_connected_device_name');
      print('🗑️ Cleared saved device');
    } catch (e) {
      print('❌ Error clearing saved device: $e');
    }
  }

  bool _isESP32Device(BluetoothDevice device) {
    return device.platformName == esp32DeviceName;
  }

  Future<void> _checkPermissionsAndStartScan() async {
    try {
      print('🔍 Starting Bluetooth permission check...');
      
      // Request Bluetooth permissions
      Map<Permission, PermissionStatus> statuses = await [
        Permission.bluetooth,
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.location,
        Permission.locationWhenInUse,
        Permission.locationAlways,
      ].request();

      print('📱 Permission statuses: $statuses');

      // Check if all permissions are granted
      bool allGranted = statuses.values.every((status) => status.isGranted);
      
      if (!allGranted) {
        print('❌ Not all permissions granted');
        if (mounted) {
          setState(() {
            _errorMessage = 'Bluetooth and location permissions are required to scan for devices.\n\nPlease go to:\nSettings > Apps > Height Monitor > Permissions\n\nAnd enable:\n• Bluetooth\n• Location';
          });
        }
        return;
      }

      print('✅ All permissions granted');

      // Check if Bluetooth is supported
      if (await FlutterBluePlus.isSupported == false) {
        print('❌ Bluetooth not supported');
        if (mounted) {
          setState(() {
            _errorMessage = 'Bluetooth is not supported on this device.';
          });
        }
        return;
      }

      print('✅ Bluetooth is supported');

      // Check if Bluetooth is on
      bool isOn = await FlutterBluePlus.adapterState.first == BluetoothAdapterState.on;
      if (!isOn) {
        print('❌ Bluetooth is not turned on');
        if (mounted) {
          setState(() {
            _errorMessage = 'Please turn on Bluetooth to scan for devices.';
          });
        }
        return;
      }

      print('✅ Bluetooth is turned on');

      // Start scanning
      _startScan();
    } catch (e) {
      print('❌ Error in permission check: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'Error initializing Bluetooth: $e';
        });
      }
    }
  }

  void _startScan() {
    if (!mounted) return;
    
    print('🔍 Starting Bluetooth scan...');
    
    setState(() {
      _isScanning = true;
      _errorMessage = null;
      _scanResults.clear();
      _selectedDevice = null;
    });

    try {
      _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
        print('📡 Found ${results.length} devices in scan');
        
        if (mounted) {
          setState(() {
            // Filter and sort all devices by signal strength (RSSI)
            _scanResults = results
                .where((result) {
                  bool hasName = result.device.platformName.isNotEmpty;
                  bool hasId = result.device.remoteId.toString().isNotEmpty;
                  bool isBLEDevice = _isBLEDevice(result);
                  
                  print('📱 Device: ${result.device.platformName} (${result.device.remoteId}) - BLE: $isBLEDevice - RSSI: ${result.rssi}');
                  
                  return hasName || hasId;
                })
                .toList()
              ..sort((a, b) => (b.rssi).compareTo(a.rssi)); // Sort by RSSI (strongest first)
            
            print('✅ Filtered to ${_scanResults.length} valid devices');
            
            // Take only the first 6 devices (BLE + regular Bluetooth combined)
            if (_scanResults.length > 6) {
              _scanResults = _scanResults.take(6).toList();
              print('📊 Limited to 6 devices');
            }
          });
        }
      });

      // Start scan with longer timeout and more aggressive settings
      FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 15),
        androidUsesFineLocation: true,
      );
      
      print('✅ Scan started successfully');
    } catch (e) {
      print('❌ Error starting scan: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'Error starting scan: $e';
          _isScanning = false;
        });
      }
    }

    // Stop scanning after timeout
    Future.delayed(const Duration(seconds: 15), () {
      if (mounted) {
        print('⏰ Scan timeout reached, stopping scan');
        _stopScan();
      }
    });
  }

  void _stopScan() {
    print('🛑 Stopping Bluetooth scan...');
    FlutterBluePlus.stopScan();
    _scanSubscription?.cancel();
    if (mounted) {
      setState(() {
        _isScanning = false;
      });
      
      // Check if no devices were found
      if (_scanResults.isEmpty) {
        print('⚠️ No devices found during scan');
        setState(() {
          _errorMessage = 'No Bluetooth devices found nearby. Please ensure:\n• Bluetooth is enabled\n• Devices are in pairing mode\n• You are close to the devices';
        });
      } else {
        print('✅ Scan completed with ${_scanResults.length} devices found');
      }
    }
  }

  Future<void> _connectToDevice(BluetoothDevice device) async {
    if (_isConnecting) return;
    
    print('🔗 Attempting to connect to: ${device.platformName}');
    
    setState(() {
      _isConnecting = true;
      _errorMessage = null;
    });

    try {
      // Check if it's an ESP32 device
      if (!_isESP32Device(device)) {
        _showTemporaryError("This device is not compatible. Only BLE devices can be connected.");
        setState(() {
          _isConnecting = false;
        });
        return;
      }

      // Disconnect from current device if any
      if (_connectedDevice != null) {
        await _disconnectFromDevice();
      }

      // Connect to the new device
      await device.connect(timeout: const Duration(seconds: 10));
      
      print('✅ Connected to ${device.platformName}');
      
      setState(() {
        _connectedDevice = device;
        _isConnecting = false;
      });

      // Save the connected device
      await _saveConnectedDevice(device);

      // Discover services
      List<BluetoothService> services = await device.discoverServices();
      
      // Find the ESP32 service
      BluetoothService? esp32Service;
      for (BluetoothService service in services) {
        if (service.uuid.toString().toUpperCase() == esp32ServiceUuid.toUpperCase()) {
          esp32Service = service;
          break;
        }
      }

      if (esp32Service == null) {
        print('❌ ESP32 service not found');
        _showTemporaryError("ESP32 service not found");
        await _disconnectFromDevice();
        return;
      }

      // Find the characteristic
      BluetoothCharacteristic? characteristic;
      for (BluetoothCharacteristic char in esp32Service.characteristics) {
        if (char.uuid.toString().toUpperCase() == esp32CharacteristicUuid.toUpperCase()) {
          characteristic = char;
          break;
        }
      }

      if (characteristic == null) {
        print('❌ ESP32 characteristic not found');
        _showTemporaryError("ESP32 characteristic not found");
        await _disconnectFromDevice();
        return;
      }

      // Subscribe to notifications
      await characteristic.setNotifyValue(true);
      _notificationsSubscription = characteristic.onValueReceived.listen((value) {
        String data = String.fromCharCodes(value);
        print('📊 Received data: $data');
        
        // Parse height data (format: "123.4 cm")
        if (data.contains('cm')) {
          try {
            String heightStr = data.replaceAll(' cm', '').trim();
            double height = double.parse(heightStr);
            print('📏 Parsed height: $height cm');
            
            // Notify parent widget about height update
            widget.onDeviceConnected(device);
          } catch (e) {
            print('❌ Error parsing height data: $e');
          }
        }
      });

      // Monitor connection state
      _connectionSubscription = device.connectionState.listen((state) {
        print('🔗 Connection state changed: $state');
        if (state == BluetoothConnectionState.disconnected) {
          _handleDisconnection();
        }
      });

      print('✅ ESP32 connection established successfully');
      
    } catch (e) {
      print('❌ Error connecting to device: $e');
      setState(() {
        _isConnecting = false;
        _errorMessage = 'Failed to connect: $e';
      });
      
      // Clear saved device if connection failed
      await _clearSavedDevice();
    }
  }

  Future<void> _disconnectFromDevice() async {
    if (_connectedDevice != null) {
      try {
        print('🔌 Disconnecting from ${_connectedDevice!.platformName}');
        
        await _notificationsSubscription?.cancel();
        await _connectionSubscription?.cancel();
        await _servicesSubscription?.cancel();
        await _characteristicsSubscription?.cancel();
        
        await _connectedDevice!.disconnect();
        
        setState(() {
          _connectedDevice = null;
        });
        
        await _clearSavedDevice();
        widget.onDeviceDisconnected();
        
        print('✅ Disconnected successfully');
      } catch (e) {
        print('❌ Error disconnecting: $e');
      }
    }
  }

  void _handleDisconnection() {
    if (mounted) {
      setState(() {
        _connectedDevice = null;
      });
      widget.onDeviceDisconnected();
      print('🔌 Device disconnected');
    }
  }

  String _getDeviceName(ScanResult result) {
    return result.device.platformName.isNotEmpty
        ? result.device.platformName
        : 'Unknown Device';
  }

  String _getDeviceId(ScanResult result) {
    return result.device.remoteId.toString();
  }

  void _showTemporaryError(String message) {
    setState(() {
      _temporaryError = message;
    });
    
    _errorAnimationController.forward().then((_) {
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          _errorAnimationController.reverse().then((_) {
            setState(() {
              _temporaryError = null;
            });
          });
        }
      });
    });
  }

  bool _isBLEDevice(ScanResult result) {
    // More comprehensive BLE detection
    bool hasServices = result.advertisementData.serviceUuids.isNotEmpty;
    bool hasManufacturerData = result.advertisementData.manufacturerData.isNotEmpty;
    bool hasTxPower = result.advertisementData.txPowerLevel != null;
    bool isConnectable = result.advertisementData.connectable == true;
    bool hasLocalName = result.advertisementData.localName.isNotEmpty;
    
    // Check if device name contains common BLE indicators
    String deviceName = result.device.platformName.toLowerCase();
    bool hasBLEName = deviceName.contains('ble') || 
                     deviceName.contains('smart') || 
                     deviceName.contains('sensor') ||
                     deviceName.contains('esp') ||
                     deviceName.contains('arduino');
    
    bool isBLEDevice = hasServices || hasManufacturerData || hasTxPower || 
                      isConnectable || hasLocalName || hasBLEName;
    
    print('🔍 BLE Detection for ${result.device.platformName}:');
    print('   - Services: $hasServices');
    print('   - Manufacturer Data: $hasManufacturerData');
    print('   - TX Power: $hasTxPower');
    print('   - Connectable: $isConnectable');
    print('   - Local Name: $hasLocalName');
    print('   - BLE Name: $hasBLEName');
    print('   - Final Result: $isBLEDevice');
    
    return isBLEDevice;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    
    // Calculate scaling factors based on design size (1080x2400)
    final scaleX = screenWidth / 1080;
    final scaleY = screenHeight / 2400;
    final scale = scaleX < scaleY ? scaleX : scaleY; // Use the smaller scale to fit everything
    
    // Helper function to scale dimensions
    double scaleSize(double size) => size * scale;
    
    // Calculate dynamic height based on number of devices
    final headerHeight = scaleSize(238.32);
    final deviceSpacing = scaleSize(200);
    final errorMessageHeight = _errorMessage != null ? scaleSize(80) : 0;
    final errorMessagePadding = _errorMessage != null ? scaleSize(100) : 0;
    
    final totalHeight = headerHeight + 
                       (_scanResults.length * deviceSpacing) + 
                       errorMessagePadding + 
                       errorMessageHeight;
    
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(
          horizontal: scaleSize(20),
          vertical: scaleSize(20),
        ),
        child: Center(
          child: Container(
            width: scaleSize(901),
            height: totalHeight,
            constraints: BoxConstraints(
              maxWidth: screenWidth - scaleSize(40),
              maxHeight: screenHeight - scaleSize(40),
            ),
            child: Stack(
              children: [
                // Main background
                Positioned(
                  left: 0,
                  top: 0,
                  child: Container(
                    width: scaleSize(901),
                    height: totalHeight,
                    decoration: ShapeDecoration(
                      color: const Color(0xFFF3F3F3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(scaleSize(50)),
                      ),
                      shadows: [
                        BoxShadow(
                          color: const Color(0x3F000000),
                          blurRadius: scaleSize(4),
                          offset: Offset(0, scaleSize(4)),
                          spreadRadius: 0,
                        )
                      ],
                    ),
                  ),
                ),
              // Header background
              Positioned(
                left: 0,
                top: 0,
                child: Container(
                  width: scaleSize(901),
                  height: scaleSize(238.32),
                  decoration: ShapeDecoration(
                    color: const Color(0xFFF3F3F3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(scaleSize(50)),
                    ),
                    shadows: [
                      BoxShadow(
                        color: const Color(0x3F000000),
                        blurRadius: scaleSize(4),
                        offset: Offset(0, scaleSize(4)),
                        spreadRadius: 0,
                      )
                    ],
                  ),
                ),
              ),
              // Bluetooth icon
              Positioned(
                left: scaleSize(18.31),
                top: scaleSize(24.52),
                child: Container(
                  width: scaleSize(176.38),
                  height: scaleSize(176.38),
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage("assets/images/Bluetooth 2.png"),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              // Title
              Positioned(
                left: scaleSize(215),
                top: scaleSize(53.62),
                child: SizedBox(
                  width: scaleSize(609),
                  height: scaleSize(77.46),
                  child: Text(
                    'Connect to Bluetooth',
                    style: TextStyle(
                      color: const Color(0xFF1D3557),
                      fontSize: scaleSize(57),
                      fontFamily: 'Open Sans',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              // Subtitle
              Positioned(
                left: scaleSize(215),
                top: scaleSize(131.08),
                child: SizedBox(
                  width: scaleSize(603),
                  height: scaleSize(53.62),
                  child: AnimatedBuilder(
                    animation: _dotsAnimation,
                    builder: (context, child) {
                      final dots = '.' * _dotsAnimation.value;
                      return Text(
                        'Searching for devices$dots',
                        style: TextStyle(
                          color: const Color(0xFF1D3557),
                          fontSize: scaleSize(40),
                          fontFamily: 'Open Sans',
                          fontWeight: FontWeight.w300,
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Device dropdown selector
              ..._buildDeviceDropdown(scaleSize),
              // Temporary error message overlay
              if (_temporaryError != null)
                Positioned(
                  left: scaleSize(40),
                  right: scaleSize(40),
                  top: scaleSize(100),
                  child: AnimatedBuilder(
                    animation: _errorAnimation,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _errorAnimation.value,
                        child: Container(
                          padding: EdgeInsets.all(scaleSize(16)),
                          decoration: BoxDecoration(
                            color: Colors.red.shade100,
                            borderRadius: BorderRadius.circular(scaleSize(15)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: scaleSize(4),
                                offset: Offset(0, scaleSize(2)),
                              ),
                            ],
                          ),
                          child: Text(
                            _temporaryError!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.red.shade800, 
                              fontSize: scaleSize(32),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              // Close button
              Positioned(
                top: scaleSize(20),
                right: scaleSize(20),
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(
                    Icons.close,
                    color: Colors.black,
                    size: scaleSize(40),
                  ),
                ),
              ),
              // Retry button (when no devices found)
              if (!_isScanning && _scanResults.isEmpty && _errorMessage != null)
                Positioned(
                  left: scaleSize(62),
                  right: scaleSize(62),
                  bottom: scaleSize(40),
                  child: ElevatedButton.icon(
                    onPressed: _startScan,
                    icon: Icon(Icons.refresh, size: scaleSize(30)),
                    label: Text(
                      'Retry Scan',
                      style: TextStyle(fontSize: scaleSize(32)),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1D3557),
                      foregroundColor: Colors.white,
                      minimumSize: Size(double.infinity, scaleSize(60)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(scaleSize(30)),
                      ),
                    ),
                  ),
                ),
              // Grant Permissions button (when permissions denied)
              if (!_isScanning && _scanResults.isEmpty && _errorMessage != null && _errorMessage!.contains('permissions'))
                Positioned(
                  left: scaleSize(62),
                  right: scaleSize(62),
                  bottom: scaleSize(120),
                  child: ElevatedButton.icon(
                    onPressed: () => _checkPermissionsAndStartScan(),
                    icon: Icon(Icons.settings, size: scaleSize(30)),
                    label: Text(
                      'Grant Permissions',
                      style: TextStyle(fontSize: scaleSize(32)),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      minimumSize: Size(double.infinity, scaleSize(60)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(scaleSize(30)),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ));
  }

  List<Widget> _buildDeviceDropdown(double Function(double) scaleSize) {
    List<Widget> widgets = [];
    
    // Convert scan results to dropdown items
    List<Map<String, dynamic>> devicesToShow = _scanResults.map((result) => {
      'name': _getDeviceName(result),
      'id': _getDeviceId(result),
      'device': result.device,
      'isBLE': _isBLEDevice(result),
      'isESP32': _isESP32Device(result.device),
    }).toList();

    // Add "Select a device" option
    if (devicesToShow.isNotEmpty) {
      final dropdownTop = scaleSize(283);
      
      widgets.addAll([
        // Dropdown container background
        Positioned(
          left: scaleSize(62),
          top: dropdownTop,
          child: Container(
            width: scaleSize(777),
            height: scaleSize(80),
            decoration: ShapeDecoration(
              color: const Color(0xFFD9D9D9),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(scaleSize(30)),
              ),
              shadows: [
                BoxShadow(
                  color: const Color(0x3F000000),
                  blurRadius: scaleSize(4),
                  offset: Offset(0, scaleSize(4)),
                  spreadRadius: 0,
                )
              ],
            ),
          ),
        ),
        // Dropdown button
        Positioned(
          left: scaleSize(62),
          top: dropdownTop,
          child: SizedBox(
            width: scaleSize(777),
            height: scaleSize(80),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedDevice?.remoteId.toString(),
                hint: Padding(
                  padding: EdgeInsets.only(left: scaleSize(20)),
                  child: Text(
                    'Select a device',
                    style: TextStyle(
                      color: const Color(0xFF1D3557),
                      fontSize: scaleSize(40),
                      fontFamily: 'Open Sans',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                items: devicesToShow.map((device) {
                  final isBLEDevice = device['isBLE'] as bool;
                  final isESP32Device = device['isESP32'] as bool;
                  final deviceName = device['name'] as String;
                  final deviceId = device['id'] as String;
                  
                  return DropdownMenuItem<String>(
                    value: deviceId,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Device type indicator
                        Container(
                          width: scaleSize(20),
                          height: scaleSize(20),
                          decoration: ShapeDecoration(
                            color: isBLEDevice ? const Color(0xFF1D3557) : const Color(0xFFFFFFFF),
                            shape: const OvalBorder(),
                          ),
                        ),
                        SizedBox(width: scaleSize(15)),
                        // Device info
                        Flexible(
                          fit: FlexFit.loose,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                deviceName,
                                style: TextStyle(
                                  color: const Color(0xFF1D3557),
                                  fontSize: scaleSize(36),
                                  fontFamily: 'Open Sans',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                deviceId,
                                style: TextStyle(
                                  color: const Color(0xFF1D3557),
                                  fontSize: scaleSize(28),
                                  fontFamily: 'Open Sans',
                                  fontWeight: FontWeight.w300,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // ESP32 indicator
                        if (isESP32Device)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: scaleSize(8),
                              vertical: scaleSize(4),
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(scaleSize(12)),
                            ),
                            child: Text(
                              'ESP32',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: scaleSize(24),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: _isConnecting ? null : (String? deviceId) {
                  if (deviceId != null) {
                    final selectedDevice = devicesToShow.firstWhere(
                      (device) => device['id'] == deviceId,
                    );
                    setState(() {
                      _selectedDevice = selectedDevice['device'] as BluetoothDevice;
                    });
                  }
                },
                icon: Icon(
                  Icons.arrow_drop_down,
                  color: const Color(0xFF1D3557),
                  size: scaleSize(40),
                ),
                dropdownColor: const Color(0xFFD9D9D9),
                borderRadius: BorderRadius.circular(scaleSize(30)),
                menuMaxHeight: scaleSize(400),
              ),
            ),
          ),
        ),
      ]);

      // Connect button
      if (_selectedDevice != null) {
        final connectButtonTop = dropdownTop + scaleSize(120);
        
        widgets.add(
          Positioned(
            left: scaleSize(62),
            top: connectButtonTop,
            child: SizedBox(
              width: scaleSize(777),
              height: scaleSize(80),
              child: ElevatedButton(
                onPressed: _isConnecting ? null : () => _connectToDevice(_selectedDevice!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D3557),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(scaleSize(30)),
                  ),
                  elevation: scaleSize(4),
                ),
                child: _isConnecting
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: scaleSize(24),
                            height: scaleSize(24),
                            child: CircularProgressIndicator(
                              strokeWidth: scaleSize(2),
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                          SizedBox(width: scaleSize(15)),
                          Text(
                            'Connecting...',
                            style: TextStyle(
                              fontSize: scaleSize(36),
                              fontFamily: 'Open Sans',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        'Connect to ${_getDeviceName(_scanResults.firstWhere((r) => r.device == _selectedDevice))}',
                        style: TextStyle(
                          fontSize: scaleSize(36),
                          fontFamily: 'Open Sans',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ),
        );
      }

      // Disconnect button (if connected)
      if (_connectedDevice != null) {
        final disconnectButtonTop = dropdownTop + scaleSize(220);
        
        widgets.add(
          Positioned(
            left: scaleSize(62),
            top: disconnectButtonTop,
            child: SizedBox(
              width: scaleSize(777),
              height: scaleSize(80),
              child: ElevatedButton(
                onPressed: () => _disconnectFromDevice(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(scaleSize(30)),
                  ),
                  elevation: scaleSize(4),
                ),
                child: Text(
                  'Disconnect from ${_connectedDevice!.platformName}',
                  style: TextStyle(
                    fontSize: scaleSize(36),
                    fontFamily: 'Open Sans',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        );
      }

      // Connection status
      if (_connectedDevice != null) {
        final statusTop = dropdownTop + scaleSize(320);
        
        widgets.add(
          Positioned(
            left: scaleSize(62),
            top: statusTop,
            child: Container(
              width: scaleSize(777),
              height: scaleSize(60),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(scaleSize(15)),
                border: Border.all(color: Colors.green, width: scaleSize(2)),
              ),
              child: Center(
                child: Text(
                  'Connected to ${_connectedDevice!.platformName}',
                  style: TextStyle(
                    color: Colors.green.shade800,
                    fontSize: scaleSize(32),
                    fontFamily: 'Open Sans',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        );
      }
    }

    // Add error message if no devices found
    if (_errorMessage != null && devicesToShow.isEmpty) {
      final errorMessageTop = scaleSize(283);
      
      widgets.add(
        Positioned(
          left: scaleSize(40),
          top: errorMessageTop,
          right: scaleSize(40),
          child: Container(
            padding: EdgeInsets.all(scaleSize(16)),
            decoration: BoxDecoration(
              color: Colors.red.shade100,
              borderRadius: BorderRadius.circular(scaleSize(15)),
            ),
            child: Text(
              _errorMessage!,
              style: TextStyle(color: Colors.red.shade800, fontSize: scaleSize(32)),
            ),
          ),
        ),
      );
    }

    return widgets;
  }
}