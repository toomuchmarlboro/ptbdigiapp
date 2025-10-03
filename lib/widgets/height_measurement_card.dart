import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

class HeightMeasurementCard extends StatelessWidget {
  final double currentHeight;
  final double savedHeight;
  final bool isMeasurementSaved;
  final bool isConnected;
  final VoidCallback onSave;
  final VoidCallback onRemeasure;

  const HeightMeasurementCard({
    super.key,
    required this.currentHeight,
    required this.savedHeight,
    required this.isMeasurementSaved,
    required this.isConnected,
    required this.onSave,
    required this.onRemeasure,
  });

  String _getMonthName(int month) {
    switch (month) {
      case 1:
        return 'Jan';
      case 2:
        return 'Feb';
      case 3:
        return 'Mar';
      case 4:
        return 'Apr';
      case 5:
        return 'May';
      case 6:
        return 'Jun';
      case 7:
        return 'Jul';
      case 8:
        return 'Aug';
      case 9:
        return 'Sep';
      case 10:
        return 'Oct';
      case 11:
        return 'Nov';
      case 12:
        return 'Dec';
      default:
        return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayHeight = isMeasurementSaved 
        ? (savedHeight > 0 ? savedHeight : 0)
        : (currentHeight > 0 ? currentHeight : 0);

    // Get current date and time
    final now = DateTime.now();
    final timeString = '${now.hour.toString().padLeft(2, '0')}.${now.minute.toString().padLeft(2, '0')} ${now.hour < 12 ? 'AM' : 'PM'}';
    final dateString = '${now.day} ${_getMonthName(now.month)} ${now.year}';

    return Container(
      width: double.infinity,
      height: 300, // Adjusted height for better mobile proportions
      child: Stack(
        children: [
          // Bottom black section with rounded bottom corners
          Positioned(
            left: 0,
            bottom: 40,
            right: 0,
            height: 40,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(25),
                  bottomRight: Radius.circular(25),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                    spreadRadius: 0,
                  ),
                ],
              ),
            ),
          ),
          
          // Top gradient section with rounded top corners
          Positioned(
            left: 0,
            top: 0,
            right: 0,
            bottom: 80,
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.00, 0.08),
                  radius: 1.98,
                  colors: [
                    Color(0xFFA8DADC), // Light blue
                    Color(0xFF1D3557), // Dark blue
                  ],
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
            ),
          ),
          
          // Measurement value (large "---" or actual height)
          Positioned(
            left: 0,
            right: 60,
            top: 20,
            child: Text(
              displayHeight > 0 ? '${displayHeight.toStringAsFixed(1)}' : '---',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 100, // Adjusted for mobile
                fontFamily: 'Open Sans',
                fontWeight: FontWeight.w200,
                shadows: [
                  Shadow(
                    offset: Offset(0, 4),
                    blurRadius: 4,
                    color: Color(0x40000000), // reduced transparency (25% opacity)
                  ),
                ],
              ),
            ),
          ),
          
          // Unit "cm"
          Positioned(
            right: 30,
            top: 90,
            child: const Text(
              'cm',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Colors.white,
                fontSize: 32, // Adjusted for mobile
                fontFamily: 'Open Sans',
                fontWeight: FontWeight.w300,
              ),
            ),
          ),
          
          // Time display
          Positioned(
            left: 50,
            bottom: 50,
            child: Row(
              children: [
                Image.asset(
                  'assets/images/Clock.png',
                  height: 20,
                  width: 20,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 8),
                Text(
                  timeString,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFA8DADC),
                    fontSize: 14, // Adjusted for mobile
                    fontFamily: 'Open Sans',
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ],
            ),
          ),
          
          // Date display
          Positioned(
            right: 50,
            bottom: 50,
            child: Row(
              children: [
                Image.asset(
                  'assets/images/Calendar.png',
                  height: 20,
                  width: 20,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 8),
                Text(
                  dateString,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFA8DADC),
                    fontSize: 14, // Adjusted for mobile
                    fontFamily: 'Open Sans',
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ],
            ),
          ),
          
          // Save/Remeasure Buttons - positioned at the bottom of the gradient section
          Positioned(
            left: 20,
            right: 20,
            bottom: 90,
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: currentHeight > 0 && !isMeasurementSaved && isConnected ? onSave : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.successColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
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
                    onPressed: isMeasurementSaved && isConnected ? onRemeasure : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.warningColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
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
          ),
        ],
      ),
    );
  }
}
