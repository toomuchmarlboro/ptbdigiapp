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
import 'services/personal_info_service.dart';
import 'services/measurement_data_service.dart';
import 'models/measurement_data.dart';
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
  
  // Personal info service
  late final PersonalInfoService _personalInfoService;
  
  // Measurement data service
  late final MeasurementDataService _measurementDataService;
  
  // State variables
  double _currentHeight = 0.0;
  bool _isDropdownExpanded = false;
  bool _isDrawerOpen = false;
  
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  double? _bmi;

  double _savedHeight = 0.0;
  bool _isMeasurementSaved = false;
  
  // Personal info state
  String? _personName;
  bool _hasPersonalInfo = false;

  // Keys for positioning
  final GlobalKey _connectionCardKey = GlobalKey();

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
    _initializePersonalInfo();
    
  }
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh personal info when dependencies change (e.g., returning from other pages)
    _refreshPersonalInfo();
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
      curve: Curves.easeOutCubic, // Changed to easeOutCubic for smoother dropdown effect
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
  
  void _initializePersonalInfo() {
    _personalInfoService = PersonalInfoService();
    _measurementDataService = MeasurementDataService();
    _loadPersonalInfo();
  }
  
  Future<void> _loadPersonalInfo() async {
    try {
      final personalInfo = await _personalInfoService.getPersonalInfo();
      if (mounted) {
        setState(() {
          _personName = personalInfo?.name;
          _hasPersonalInfo = personalInfo != null;
        });
      }
    } catch (e) {
      print('Error loading personal info: $e');
    }
  }
  
  // Method to refresh personal info (can be called when returning from personal info page)
  Future<void> _refreshPersonalInfo() async {
    await _loadPersonalInfo();
    // Refresh connection state when personal info changes
    if (mounted) {
      setState(() {});
    }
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
    // Dismiss keyboard when drawer is opened
    if (!_isDrawerOpen) {
      FocusScope.of(context).unfocus();
    }
    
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

  Future<void> _saveMeasurement() async {
    if (_currentHeight > 0) {
      try {
        // Get current personal info
        final personalInfo = await _personalInfoService.getPersonalInfo();
        
        if (personalInfo != null) {
          // Create measurement data
          final measurementData = MeasurementData(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            personName: personalInfo.name,
            height: _currentHeight,
            weight: personalInfo.weight,
            age: personalInfo.age,
            gender: personalInfo.gender,
            measurementDate: DateTime.now(),
            bmi: AppUtils.calculateBMI(personalInfo.weight, _currentHeight) ?? 0.0,
            createdAt: DateTime.now(),
          );
          
          // Save to measurement data service
          final success = await _measurementDataService.saveMeasurementData(measurementData);
          
          if (success) {
            setState(() {
              _savedHeight = _currentHeight;
              _isMeasurementSaved = true;
            });
            AppUtils.showSuccessPopup(context, 'Measurement saved: ${_currentHeight.toStringAsFixed(1)} cm');
          } else {
            AppUtils.showErrorPopup(context, 'Failed to save measurement data');
          }
        } else {
          // No personal info, just save locally
          setState(() {
            _savedHeight = _currentHeight;
            _isMeasurementSaved = true;
          });
          AppUtils.showSuccessPopup(context, 'Measurement saved: ${_currentHeight.toStringAsFixed(1)} cm');
          AppUtils.showErrorPopup(context, 'Please add personal information to save measurement data');
        }
      } catch (e) {
        AppUtils.showErrorPopup(context, 'Error saving measurement: $e');
      }
    }
  }

  void _remeasure() {
    setState(() {
      _isMeasurementSaved = false;
    });
    AppUtils.showSuccessPopup(context, 'Ready for new measurement');
  }

  // Get the connection card position for dropdown alignment
  double _getConnectionCardPosition() {
    if (_connectionCardKey.currentContext != null) {
      final RenderBox renderBox = _connectionCardKey.currentContext!.findRenderObject() as RenderBox;
      final position = renderBox.localToGlobal(Offset.zero);
      return position.dy;
    }
    // Fallback position if key is not available
    return 130.0; // Status bar + App bar + top padding
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      body: Stack(
        children: [
          // Main Content (with blur when drawer or dropdown is expanded)
          AnimatedContainer(
            duration: AppConstants.animationDuration,
            child: ImageFiltered(
              imageFilter: (_isDropdownExpanded || _isDrawerOpen) 
                ? ImageFilter.blur(sigmaX: 20, sigmaY: 20)
                : ImageFilter.blur(sigmaX: 0, sigmaY: 0),
              child: Column(
                children: [
                  // Status Bar Spacer
                  SizedBox(height: MediaQuery.of(context).padding.top),
                  
                  // App Bar Content (blurred when dropdown is active)
                  Container(
                    height: 80,
                    color: AppConstants.backgroundColor,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0, left: 16.0),
                          child: IconButton(
                            icon: Image.asset(
                              'assets/images/Menu.png',
                              height: 24,
                              width: 24,
                              fit: BoxFit.contain,
                            ),
                            onPressed: _toggleDrawer,
                            color: AppConstants.primaryColor,
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              'DIGIPOMETRY',
                              style: const TextStyle(
                                fontFamily: 'OpenSans',
                                fontWeight: FontWeight.bold,
                                fontSize: 28,
                                color: Color(0xFF1D3557),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0, right: 16.0),
                          child: Image.asset(
                            'assets/images/logoblue.png',
                            height: 40,
                            width: 40,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Main Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const SizedBox(height: 10),
                          
                          // Connection Status Card Header (only when dropdown is not active)
                          if (!_isDropdownExpanded)
                            ConnectionStatusCard(
                              key: _connectionCardKey,
                              isConnected: _bluetoothService.isConnected,
                              isDropdownExpanded: _isDropdownExpanded,
                              onTap: _toggleDropdown,
                              rotationTurns: _isDropdownExpanded ? 0.5 : 0.0,
                            ),
                          
                          // Spacer to maintain consistent layout when dropdown is active
                          if (_isDropdownExpanded)
                            SizedBox(
                              height: 108, // Same height as ConnectionStatusCard (24*2 + 60)
                            ),
                          
                          if (!_isDropdownExpanded) const SizedBox(height: 20),
                          
                          // Greeting text (only show when personal info exists)
                          if (_hasPersonalInfo && _personName != null)
                            Align(
                              alignment: Alignment.center,
                              child: RichText(
                                text: TextSpan(
                                  children: [
                                    const TextSpan(
                                      text: 'Hi, ',
                                      style: TextStyle(
                                        fontFamily: 'OpenSans',
                                        fontSize: 18,
                                        fontWeight: FontWeight.w300,
                                        color: Colors.black,
                                      ),
                                    ),
                                    TextSpan(
                                      text: _personName,
                                      style: const TextStyle(
                                        fontFamily: 'OpenSans',
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          
                          // Spacer between greeting and measurement label
                          if (_hasPersonalInfo && _personName != null)
                            const SizedBox(height: 8),
                          
                          // Your Measurement Label
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Your Measurement',
                              style: TextStyle(
                                fontFamily: 'OpenSans',
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 0),
                          
                          // Height Measurement Card
                          HeightMeasurementCard(
                            currentHeight: _currentHeight,
                            savedHeight: _savedHeight,
                            isMeasurementSaved: _isMeasurementSaved,
                            isConnected: _bluetoothService.isConnected,
                            onSave: _saveMeasurement,
                            onRemeasure: _remeasure,
                          ),
                          
                          const SizedBox(height: 0),
                          
                          // Input Fields
                          InputFieldsSection(
                            weightController: _weightController,
                            ageController: _ageController,
                            onWeightChanged: _calculateBMI,
                          ),
                          
                          const SizedBox(height: 20),
                          
                          // BMI Display
                          BmiDisplayCard(bmi: _bmi),
                        ],
                      ),
                    ),
                  ),
                ],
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
            connectionCardTop: _getConnectionCardPosition(),
          ),

          // Connection Status Card (always visible above dropdown when expanded)
          if (_isDropdownExpanded)
            Positioned(
              top: _getConnectionCardPosition(), // Position exactly where the main connection card would be
              left: 16,
              right: 16,
              child: ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(AppConstants.cardBorderRadius),
                  topRight: Radius.circular(AppConstants.cardBorderRadius),
                  bottomLeft: Radius.circular(0), // No bottom radius to connect with dropdown
                  bottomRight: Radius.circular(0), // No bottom radius to connect with dropdown
                ),
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFFFFF), // Completely solid white
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(AppConstants.cardBorderRadius),
                        topRight: Radius.circular(AppConstants.cardBorderRadius),
                        bottomLeft: Radius.circular(0), // No bottom radius to connect with dropdown
                        bottomRight: Radius.circular(0), // No bottom radius to connect with dropdown
                      ),
                      border: Border(
                        top: BorderSide(
                          color: _bluetoothService.isConnected ? AppConstants.primaryColor : const Color(0xFFE0E0E0),
                          width: 1,
                        ),
                        left: BorderSide(
                          color: _bluetoothService.isConnected ? AppConstants.primaryColor : const Color(0xFFE0E0E0),
                          width: 1,
                        ),
                        right: BorderSide(
                          color: _bluetoothService.isConnected ? AppConstants.primaryColor : const Color(0xFFE0E0E0),
                          width: 1,
                        ),
                        // No bottom border to connect with dropdown
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.4), // Very strong shadow for visibility
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: ConnectionStatusCard(
                      key: _connectionCardKey,
                      isConnected: _bluetoothService.isConnected,
                      isDropdownExpanded: _isDropdownExpanded,
                      onTap: _toggleDropdown,
                      rotationTurns: _isDropdownExpanded ? 0.5 : 0.0,
                    ),
                  ),
                ),
              ),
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
