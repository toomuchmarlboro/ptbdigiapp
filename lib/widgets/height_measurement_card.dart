import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

class HeightMeasurementCard extends StatelessWidget {
  final double currentHeight;
  final double savedHeight;
  final bool isMeasurementSaved;
  final VoidCallback onSave;
  final VoidCallback onRemeasure;

  const HeightMeasurementCard({
    super.key,
    required this.currentHeight,
    required this.savedHeight,
    required this.isMeasurementSaved,
    required this.onSave,
    required this.onRemeasure,
  });

  @override
  Widget build(BuildContext context) {
    final displayHeight = isMeasurementSaved 
        ? (savedHeight > 0 ? savedHeight : 0)
        : (currentHeight > 0 ? currentHeight : 0);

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
              decoration: const BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(25),
                  bottomRight: Radius.circular(25),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x3F000000),
                    blurRadius: 4,
                    offset: Offset(0, 4),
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
                const Icon(
                  Icons.access_time,
                  color: Color(0xFFA8DADC),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  '16.20 AM', // This could be made dynamic later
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
                const Icon(
                  Icons.calendar_today,
                  color: Color(0xFFA8DADC),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  '26 July 2025', // This could be made dynamic later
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
                    onPressed: currentHeight > 0 && !isMeasurementSaved ? onSave : null,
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
                    onPressed: isMeasurementSaved ? onRemeasure : null,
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
