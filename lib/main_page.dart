import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> with TickerProviderStateMixin {
  BluetoothDevice? _connectedDevice;
  double _currentHeight = 0.0;
  bool _isConnected = false;
  bool _isScanning = false;
  bool _isDropdownExpanded = false;
  List<ScanResult> _devices = [];
  
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  double? _bmi;

  double _savedHeight = 0.0; // New: saved measurement
  bool _isMeasurementSaved = false; // New: track if measurement is saved

  // Navigation Drawer State
  bool _isDrawerOpen = false;
  late AnimationController _drawerAnimationController;
  late Animation<double> _drawerSlideAnimation;
  late Animation<double> _drawerFadeAnimation;

  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
    
    // Initialize dropdown animations
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    // Initialize drawer animations
    _drawerAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _drawerSlideAnimation = Tween<double>(
      begin: -1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _drawerAnimationController,
      curve: Curves.easeOut,
    ));
    _drawerFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _drawerAnimationController,
      curve: Curves.easeOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    _drawerAnimationController.dispose();
    super.dispose();
  }

  Future<void> _requestPermissions() async {
    await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();
  }

  void _toggleDropdown() {
    setState(() {
      _isDropdownExpanded = !_isDropdownExpanded;
    });
    
    if (_isDropdownExpanded) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  void _closeDropdown() {
    if (_isDropdownExpanded) {
      setState(() {
        _isDropdownExpanded = false;
      });
      _animationController.reverse();
    }
  }

  void _toggleDrawer() {
    setState(() {
      _isDrawerOpen = !_isDrawerOpen;
    });
    
    if (_isDrawerOpen) {
      _drawerAnimationController.forward();
    } else {
      _drawerAnimationController.reverse();
    }
  }

  void _closeDrawer() {
    if (_isDrawerOpen) {
      setState(() {
        _isDrawerOpen = false;
      });
      _drawerAnimationController.reverse();
    }
  }

  void _startScan() async {
    print('🔍 Starting scan for devices...');
    setState(() {
      _isScanning = true;
      _devices.clear();
      _isDropdownExpanded = true; // Auto-expand when scan starts
    });
    
    if (_isDropdownExpanded) {
      _animationController.forward();
    }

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
        print('🔍 Scan results: ${results.length} devices found');
        for (var result in results) {
          print('🔍 Found device: ${result.device.platformName} (${result.device.remoteId})');
        }
        
        setState(() {
          // Show all devices for debugging, then filter
          _devices = results.where((result) => 
            result.device.platformName.isNotEmpty
          ).toList();
          
          // Also show devices with empty names but valid IDs
          if (_devices.isEmpty) {
            _devices = results.where((result) => 
              result.device.remoteId.str.isNotEmpty
            ).toList();
          }
        });
      });
      
      // Stop scan after timeout
      Future.delayed(const Duration(seconds: 15), () {
        if (mounted) {
          FlutterBluePlus.stopScan();
          setState(() {
            _isScanning = false;
          });
          print('🔍 Scan completed. Found ${_devices.length} devices');
        }
      });
      
    } catch (e) {
      print('❌ Scan error: $e');
      setState(() {
        _isScanning = false;
      });
    }
  }

  void _connectToDevice(BluetoothDevice device) async {
    try {
      await device.connect();
      setState(() {
        _connectedDevice = device;
        _isConnected = true;
        _isDropdownExpanded = false; // Auto-collapse when connected
      });
      _animationController.reverse();
      
      // Discover services
      List<BluetoothService> services = await device.discoverServices();
      for (BluetoothService service in services) {
        if (service.uuid.toString() == '2fe8c776-e396-455c-93f9-2d6c83b2d398') {
          for (BluetoothCharacteristic characteristic in service.characteristics) {
            if (characteristic.uuid.toString() == 'fa2b2888-b8c0-4397-9320-c8e581da74e5') {
              await characteristic.setNotifyValue(true);
              characteristic.lastValueStream.listen((value) {
                if (value.isNotEmpty) {
                  String data = String.fromCharCodes(value);
                  double? height = double.tryParse(data.trim());
                  if (height != null) {
                    setState(() {
                      _currentHeight = height;
                    });
                  }
                }
              });
              break;
            }
          }
        }
      }
    } catch (e) {
      print('Connection error: $e');
      // Show error popup
      _showErrorPopup('Unable to connect to device "${device.platformName}"');
    }
  }

  void _showErrorPopup(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _disconnect() async {
    if (_connectedDevice != null) {
      await _connectedDevice!.disconnect();
      setState(() {
        _connectedDevice = null;
        _isConnected = false;
        _currentHeight = 0.0;
      });
    }
  }

  void _calculateBMI() {
    final weight = double.tryParse(_weightController.text);
    if (weight != null && _currentHeight > 0) {
      double heightInMeters = _currentHeight / 100;
      setState(() {
        _bmi = weight / (heightInMeters * heightInMeters);
      });
    }
  }

  void _saveMeasurement() {
    if (_currentHeight > 0) {
      setState(() {
        _savedHeight = _currentHeight;
        _isMeasurementSaved = true;
      });
      _showSuccessPopup('Measurement saved: ${_currentHeight.toStringAsFixed(1)} cm');
    }
  }

  void _remeasure() {
    setState(() {
      _isMeasurementSaved = false;
    });
    _showSuccessPopup('Ready for new measurement');
  }

  void _showSuccessPopup(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFEFF),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: _toggleDrawer,
          color: const Color(0xFF1D3557),
        ),
        title: const Text('DIGIPOMETRY'),
        backgroundColor: const Color(0xFFFAFEFF),
        foregroundColor: const Color(0xFF1D3557),
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Main Content (with blur when drawer or dropdown is expanded)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            child: ImageFiltered(
              imageFilter: (_isDropdownExpanded || _isDrawerOpen) 
                ? ImageFilter.blur(sigmaX: 20, sigmaY: 20)
                : ImageFilter.blur(sigmaX: 0, sigmaY: 0),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Connection Status Card Header (Always Visible)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: _isConnected ? const Color(0xFFA8DADC) : const Color(0xFFF3F3F3),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: InkWell(
                        onTap: _toggleDropdown,
                        child: Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: _isConnected ? Colors.green : Colors.grey,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Icon(
                                _isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _isConnected ? 'Bluetooth Connected' : 'Connect to Bluetooth',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1D3557),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _isConnected ? 'Connected to PTB-Digi' : 'No Device Found',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF1D3557),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AnimatedRotation(
                              turns: _isDropdownExpanded ? 0.5 : 0.0,
                              duration: const Duration(milliseconds: 300),
                              child: Icon(
                                Icons.keyboard_arrow_down,
                                color: const Color(0xFF1D3557),
                                size: 24,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Height Measurement Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFB6E0F7), Color(0xFF457B9D)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Your Measurement:',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _isMeasurementSaved 
                              ? (_savedHeight > 0 ? '${_savedHeight.toStringAsFixed(1)}' : '---')
                              : (_currentHeight > 0 ? '${_currentHeight.toStringAsFixed(1)}' : '---'),
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const Text(
                            'cm',
                            style: TextStyle(
                              fontSize: 20,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 20),
                          
                          // Save/Remeasure Buttons
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: _currentHeight > 0 && !_isMeasurementSaved ? _saveMeasurement : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: const Text(
                                    'Save',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: _isMeasurementSaved ? _remeasure : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.orange,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: const Text(
                                    'Remeasure',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Input Fields
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Input Weight (kg)',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1D3557),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFA8DADC),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: TextField(
                                  controller: _weightController,
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    hintText: '--',
                                    hintStyle: TextStyle(
                                      color: Colors.black54,
                                      fontSize: 20,
                                    ),
                                  ),
                                  onChanged: (_) => _calculateBMI(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Input Age',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1D3557),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF457B9D),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: TextField(
                                  controller: _ageController,
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    hintText: '--',
                                    hintStyle: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // BMI Display
                    if (_bmi != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1D3557),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'Calculated Body Mass Index (BMI)',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFA8DADC),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${_bmi!.toStringAsFixed(1)} kg/m²',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFA8DADC),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          
          // Overlay Background (Dark semi-transparent)
          if (_isDropdownExpanded)
            AnimatedBuilder(
              animation: _fadeAnimation,
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeAnimation.value * 0.3, // 30% opacity
                  child: GestureDetector(
                    onTap: () {
                      Future.delayed(const Duration(milliseconds: 100), () {
                        _closeDropdown();
                      });
                    },
                    child: Container(
                      color: Colors.black,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                );
              },
            ),
          
          // Dropdown Overlay
          if (_isDropdownExpanded)
            Positioned(
              top: 0, // Cover entire screen including AppBar
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedBuilder(
                animation: _slideAnimation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, (1 - _slideAnimation.value) * 20), // Smaller slide for dropdown feel
                    child: Opacity(
                      opacity: _slideAnimation.value,
                      child: Container(
                        color: Colors.transparent,
                        child: Column(
                          children: [
                            // Connection Status Card (Inside Popup) - Start from original position
                            Container(
                              margin: const EdgeInsets.fromLTRB(16, 16, 16, 0), // Remove bottom margin
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: _isConnected ? const Color(0xFFA8DADC) : const Color(0xFFF3F3F3),
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(16),
                                  topRight: Radius.circular(16),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: InkWell(
                                onTap: _closeDropdown,
                                child: Row(
                                  children: [
                                    Container(
                                      width: 60,
                                      height: 60,
                                      decoration: BoxDecoration(
                                        color: _isConnected ? Colors.green : Colors.grey,
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      child: Icon(
                                        _isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
                                        color: Colors.white,
                                        size: 30,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _isConnected ? 'Bluetooth Connected' : 'Connect to Bluetooth',
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF1D3557),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _isConnected ? 'Connected to PTB-Digi' : 'No Device Found',
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: Color(0xFF1D3557),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    AnimatedRotation(
                                      turns: _isDropdownExpanded ? 0.5 : 0.0,
                                      duration: const Duration(milliseconds: 300),
                                      child: Icon(
                                        Icons.keyboard_arrow_down,
                                        color: const Color(0xFF1D3557),
                                        size: 24,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            
                            // Dropdown Content (Connected to Connection Card) - Shorter height
                            Container(
                              height: 600, // Shorter fixed height
                              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16), // Remove top margin, keep others
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F3F3), // Always gray background
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(16),
                                  bottomRight: Radius.circular(16),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  // Device List (Scrollable)
                                  Expanded(
                                    child: _devices.isNotEmpty
                                        ? ListView.builder(
                                            padding: const EdgeInsets.all(20),
                                            itemCount: _devices.length,
                                            itemBuilder: (context, index) {
                                              final result = _devices[index];
                                              return Container(
                                                margin: const EdgeInsets.only(bottom: 8),
                                                padding: const EdgeInsets.all(16),
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius: BorderRadius.circular(12),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.black.withValues(alpha: 0.1),
                                                      blurRadius: 2,
                                                      offset: const Offset(0, 1),
                                                    ),
                                                  ],
                                                ),
                                                child: Row(
                                                  children: [
                                                    Container(
                                                      width: 40,
                                                      height: 40,
                                                      decoration: BoxDecoration(
                                                        color: result.device.platformName == 'PTB-Digi' ? Colors.green : Colors.blue,
                                                        borderRadius: BorderRadius.circular(20),
                                                      ),
                                                                                                              child: Icon(
                                                          result.device.platformName == 'PTB-Digi' ? Icons.check : Icons.bluetooth,
                                                          color: Colors.white,
                                                          size: 20,
                                                        ),
                                                    ),
                                                    const SizedBox(width: 12),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            result.device.platformName.isNotEmpty ? result.device.platformName : 'Unknown Device',
                                                            style: const TextStyle(
                                                              fontSize: 16,
                                                              fontWeight: FontWeight.w600,
                                                            ),
                                                          ),
                                                          Text(
                                                            result.device.remoteId.str,
                                                            style: const TextStyle(
                                                              fontSize: 12,
                                                              color: Colors.grey,
                                                            ),
                                                          ),
                                                          if (result.device.platformName == 'PTB-Digi')
                                                            const Text(
                                                              '✅ ESP32 Device',
                                                              style: TextStyle(
                                                                fontSize: 12,
                                                                color: Colors.green,
                                                                fontWeight: FontWeight.w600,
                                                              ),
                                                            ),
                                                        ],
                                                      ),
                                                    ),
                                                    ElevatedButton(
                                                      onPressed: () => _connectToDevice(result.device),
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor: result.device.platformName == 'PTB-Digi' ? Colors.green : Colors.orange,
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius: BorderRadius.circular(8),
                                                        ),
                                                      ),
                                                      child: Text(
                                                        result.device.platformName == 'PTB-Digi' ? 'Connect' : 'Try Connect',
                                                        style: const TextStyle(color: Colors.white),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                          )
                                        : Center(
                                            child: Text(
                                              _isScanning ? 'Scanning for devices...' : 'No devices found',
                                              style: const TextStyle(
                                                fontSize: 16,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ),
                                  ),
                                  
                                  // Scan Status Indicator
                                  if (_isScanning)
                                    Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade50,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Row(
                                        children: [
                                          SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(strokeWidth: 2),
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Faiz monyed ...',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.blue,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  
                                  // Scan Button (Always at bottom)
                                  Container(
                                    padding: const EdgeInsets.all(20),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: _isConnected ? _disconnect : _startScan,
                                        style: ElevatedButton.styleFrom(
                                          padding: const EdgeInsets.all(12),
                                          backgroundColor: _isConnected ? Colors.red : Colors.blue,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                        child: Text(
                                          _isConnected ? 'Disconnect' : (_isScanning ? 'Scanning...' : 'Scan for Devices'),
                                          style: const TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Navigation Drawer Overlay
            if (_isDrawerOpen)
              AnimatedBuilder(
                animation: _drawerFadeAnimation,
                builder: (context, child) {
                  return Opacity(
                    opacity: _drawerFadeAnimation.value * 0.3, // 30% opacity
                    child: GestureDetector(
                      onTap: () {
                        Future.delayed(const Duration(milliseconds: 100), () {
                          _closeDrawer();
                        });
                      },
                      child: Container(
                        color: Colors.black,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                  );
                },
              ),

            // Navigation Drawer
            if (_isDrawerOpen)
              AnimatedBuilder(
                animation: _drawerSlideAnimation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(_drawerSlideAnimation.value * MediaQuery.of(context).size.width * 0.7, 0),
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.7,
                      height: double.infinity,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1D3557), // Dark blue background
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 10,
                            offset: Offset(2, 0),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Header with Logo and App Name
                          Container(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                // Logo Placeholder
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(40),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      'i+D',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1D3557),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'DIGIPOMETRY',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Measurement App',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          // Menu Items
                          Expanded(
                            child: Column(
                              children: [
                                _buildDrawerItem(
                                  icon: Icons.person,
                                  title: 'PERSONAL INFORMATION',
                                  subtitle: 'Update personal details',
                                  onTap: () {
                                    // TODO: Navigate to personal information
                                    _closeDrawer();
                                  },
                                ),
                                _buildDrawerItem(
                                  icon: Icons.straighten,
                                  title: 'Measurement Data',
                                  subtitle: 'View saved measurements',
                                  onTap: () {
                                    // TODO: Navigate to measurement data
                                    _closeDrawer();
                                  },
                                ),
                                _buildDrawerItem(
                                  icon: Icons.show_chart,
                                  title: 'Growth Chart',
                                  subtitle: 'Monitor your growth',
                                  onTap: () {
                                    // TODO: Navigate to growth chart
                                    _closeDrawer();
                                  },
                                ),
                                _buildDrawerItem(
                                  icon: Icons.info,
                                  title: 'About this App',
                                  subtitle: 'Discover about Digipometry',
                                  onTap: () {
                                    // TODO: Navigate to about page
                                    _closeDrawer();
                                  },
                                ),
                                _buildDrawerItem(
                                  icon: Icons.shopping_bag,
                                  title: 'Purchase Devices',
                                  subtitle: 'Get a Stadiometer',
                                  onTap: () {
                                    // TODO: Navigate to purchase page
                                    _closeDrawer();
                                  },
                                ),
                              ],
                            ),
                          ),
                          
                          // Close Button
                          Container(
                            padding: const EdgeInsets.all(24),
                            child: Center(
                              child: GestureDetector(
                                onTap: _closeDrawer,
                                child: Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
        ],
      ),
    );
  }
}