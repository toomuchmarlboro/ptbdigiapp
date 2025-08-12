import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

// Import widgets
import 'widgets/connection_status_card.dart';
import 'widgets/height_measurement_card.dart';
import 'widgets/input_fields_section.dart';
import 'widgets/bmi_display_card.dart';
import 'widgets/bluetooth_dropdown.dart';
import 'widgets/navigation_drawer.dart' as app_drawer;

// Import services and utilities
import 'services/bluetooth_service.dart';
import 'utils/app_utils.dart';
import 'constants/app_constants.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> with TickerProviderStateMixin {
  // Bluetooth service
  late final BluetoothServiceManager _bluetoothService;
  
  // State variables
  double _currentHeight = 0.0;
  bool _isDropdownExpanded = false;
  bool _isDrawerOpen = false;
  
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  double? _bmi;

  double _savedHeight = 0.0;
  bool _isMeasurementSaved = false;

  // Animation controllers
  late AnimationController _drawerAnimationController;
  late Animation<double> _drawerSlideAnimation;
  late Animation<double> _drawerFadeAnimation;

  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _initializeBluetoothService();
    _requestPermissions();
    _initializeAnimations();
    _setupBluetoothListeners();
  }

  void _initializeBluetoothService() {
    print('🔧 Initializing Bluetooth service...');
    _bluetoothService = BluetoothServiceManager();
    print('✅ Bluetooth service initialized');
  }

  void _initializeAnimations() {
    // Initialize dropdown animations
    _animationController = AnimationController(
      duration: AppConstants.animationDuration,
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
      duration: AppConstants.animationDuration,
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

  void _setupBluetoothListeners() {
    print('🔧 Setting up Bluetooth listeners...');
    
    // Listen to connection state changes
    _bluetoothService.connectionStateStream.listen((isConnected) {
      print('🔗 Connection state changed: $isConnected');
      if (mounted) {
        setState(() {});
      }
    });

    // Listen to scanning state changes
    _bluetoothService.scanningStateStream.listen((isScanning) {
      print('🔍 Scanning state changed: $isScanning');
      if (mounted) {
        setState(() {});
      }
    });

    // Listen to device list changes
    _bluetoothService.devicesStream.listen((devices) {
      print('📱 Device list updated: ${devices.length} devices');
      if (mounted) {
        setState(() {});
      }
    });

    // Listen to height data
    _bluetoothService.heightDataStream.listen((height) {
      print('📏 Height data received: $height cm');
      if (mounted) {
        setState(() {
          _currentHeight = height;
        });
      }
    });
    
    print('✅ Bluetooth listeners setup complete');
  }

  @override
  void dispose() {
    _animationController.dispose();
    _drawerAnimationController.dispose();
    _bluetoothService.dispose();
    super.dispose();
  }

  Future<void> _requestPermissions() async {
    print('🔐 Requesting permissions...');
    try {
      final bluetooth = await Permission.bluetooth.request();
      final bluetoothScan = await Permission.bluetoothScan.request();
      final bluetoothConnect = await Permission.bluetoothConnect.request();
      final location = await Permission.location.request();
      
      print('🔐 Permission status:');
      print('  - Bluetooth: $bluetooth');
      print('  - Bluetooth Scan: $bluetoothScan');
      print('  - Bluetooth Connect: $bluetoothConnect');
      print('  - Location: $location');
      
      if (bluetooth.isDenied || bluetoothScan.isDenied || bluetoothConnect.isDenied) {
        print('⚠️ Some Bluetooth permissions were denied');
      }
    } catch (e) {
      print('❌ Error requesting permissions: $e');
    }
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
    print('🔍 Starting Bluetooth scan...');
    setState(() {
      _isDropdownExpanded = true;
    });
    
    if (_isDropdownExpanded) {
      _animationController.forward();
    }

    try {
      await _bluetoothService.startScan();
      print('🔍 Bluetooth scan started successfully');
    } catch (e) {
      print('❌ Scan error: $e');
    }
  }

  void _connectToDevice(BluetoothDevice device) async {
    print('🔗 Attempting to connect to device: ${device.platformName}');
    try {
      await _bluetoothService.connectToDevice(device);
      print('✅ Successfully connected to device: ${device.platformName}');
      setState(() {
        _isDropdownExpanded = false;
      });
      _animationController.reverse();
    } catch (e) {
      print('❌ Failed to connect to device: ${device.platformName}, Error: $e');
      AppUtils.showErrorPopup(context, e.toString());
    }
  }

  void _disconnect() async {
    try {
      await _bluetoothService.disconnect();
    } catch (e) {
      AppUtils.showErrorPopup(context, 'Error disconnecting: $e');
    }
  }

  void _calculateBMI() {
    final weight = double.tryParse(_weightController.text);
    if (weight != null && _currentHeight > 0) {
      final bmi = AppUtils.calculateBMI(weight, _currentHeight);
      setState(() {
        _bmi = bmi;
      });
    }
  }

  void _saveMeasurement() {
    if (_currentHeight > 0) {
      setState(() {
        _savedHeight = _currentHeight;
        _isMeasurementSaved = true;
      });
      AppUtils.showSuccessPopup(context, 'Measurement saved: ${_currentHeight.toStringAsFixed(1)} cm');
    }
  }

  void _remeasure() {
    setState(() {
      _isMeasurementSaved = false;
    });
    AppUtils.showSuccessPopup(context, 'Ready for new measurement');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: _toggleDrawer,
          color: AppConstants.primaryColor,
        ),
        title: const Text('DIGIPOMETRY'),
        backgroundColor: AppConstants.backgroundColor,
        foregroundColor: AppConstants.primaryColor,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Main Content (with blur when drawer or dropdown is expanded)
          AnimatedContainer(
            duration: AppConstants.animationDuration,
            child: ImageFiltered(
              imageFilter: (_isDropdownExpanded || _isDrawerOpen) 
                ? ImageFilter.blur(sigmaX: 20, sigmaY: 20)
                : ImageFilter.blur(sigmaX: 0, sigmaY: 0),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Connection Status Card Header
                    ConnectionStatusCard(
                      isConnected: _bluetoothService.isConnected,
                      isDropdownExpanded: _isDropdownExpanded,
                      onTap: _toggleDropdown,
                      rotationTurns: _isDropdownExpanded ? 0.5 : 0.0,
                    ),
                    
                    const SizedBox(height: 30),
                    
                    // Height Measurement Card
                    HeightMeasurementCard(
                      currentHeight: _currentHeight,
                      savedHeight: _savedHeight,
                      isMeasurementSaved: _isMeasurementSaved,
                      onSave: _saveMeasurement,
                      onRemeasure: _remeasure,
                    ),
                    
                    const SizedBox(height: 5),
                    
                    // Input Fields
                    InputFieldsSection(
                      weightController: _weightController,
                      ageController: _ageController,
                      onWeightChanged: _calculateBMI,
                    ),
                    
                    const SizedBox(height: 5),
                    
                    // BMI Display
                    BmiDisplayCard(bmi: _bmi),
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
                  opacity: _fadeAnimation.value * 0.3,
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
          
          // Bluetooth Dropdown Overlay
          BluetoothDropdown(
            isDropdownExpanded: _isDropdownExpanded,
            isConnected: _bluetoothService.isConnected,
            isScanning: _bluetoothService.isScanning,
            devices: _bluetoothService.devices,
            slideAnimation: _slideAnimation,
            fadeAnimation: _fadeAnimation,
            onCloseDropdown: _closeDropdown,
            onConnectDevice: _connectToDevice,
            onScanOrDisconnect: _bluetoothService.isConnected ? _disconnect : _startScan,
          ),

          // Navigation Drawer Overlay
          if (_isDrawerOpen)
            AnimatedBuilder(
              animation: _drawerFadeAnimation,
              builder: (context, child) {
                return Opacity(
                  opacity: _drawerFadeAnimation.value * 0.3,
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
            app_drawer.AppNavigationDrawer(
              slideAnimation: _drawerSlideAnimation,
              onCloseDrawer: _closeDrawer,
            ),
        ],
      ),
    );
  }
}
