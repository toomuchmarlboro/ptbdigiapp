import 'package:flutter/material.dart';

class AppConstants {
  // Colors
  static const Color primaryColor = Color(0xFF1D3557);
  static const Color secondaryColor = Color(0xFF457B9D);
  static const Color accentColor = Color(0xFFA8DADC);
  static const Color backgroundColor = Color(0xFFFAFEFF);
  static const Color successColor = Colors.green;
  static const Color warningColor = Colors.orange;
  static const Color errorColor = Colors.red;
  
  // Text Styles
  static const TextStyle headingStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: primaryColor,
  );
  
  static const TextStyle subheadingStyle = TextStyle(
    fontSize: 14,
    color: primaryColor,
  );
  
  static const TextStyle largeTextStyle = TextStyle(
    fontSize: 48,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );
  
  static const TextStyle mediumTextStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: Colors.black,
  );
  
  // Dimensions
  static const double cardPadding = 20.0;
  static const double cardBorderRadius = 16.0;
  static const double buttonBorderRadius = 8.0;
  static const double iconSize = 24.0;
  static const double largeIconSize = 30.0;
  
  // Animation Durations
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration scanTimeout = Duration(seconds: 15);
  
  // Bluetooth Service UUIDs
  static const String targetServiceUuid = '2fe8c776-e396-455c-93f9-2d6c83b2d398';
  static const String targetCharacteristicUuid = 'fa2b2888-b8c0-4397-9320-c8e581da74e5';
  static const String targetDeviceName = 'PTB-Digi';
}
