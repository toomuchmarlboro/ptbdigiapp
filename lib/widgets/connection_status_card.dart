import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

class ConnectionStatusCard extends StatelessWidget {
  final bool isConnected;
  final bool isDropdownExpanded;
  final VoidCallback onTap;
  final double rotationTurns;

  const ConnectionStatusCard({
    super.key,
    required this.isConnected,
    required this.isDropdownExpanded,
    required this.onTap,
    required this.rotationTurns,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isConnected ? AppConstants.accentColor : const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: isConnected ? Colors.green : Colors.grey,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Icon(
                isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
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
                                    isConnected ? 'Bluetooth Connected' : 'Connect to Bluetooth',
                                    style: AppConstants.headingStyle,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    isConnected ? 'Connected to PTB-Digi' : 'No Device Found',
                                    style: AppConstants.subheadingStyle,
                                  ),
                                ],
                              ),
            ),
                                        AnimatedRotation(
                              turns: rotationTurns,
                              duration: AppConstants.animationDuration,
                              child: Icon(
                                Icons.keyboard_arrow_down,
                                color: AppConstants.primaryColor,
                                size: AppConstants.iconSize,
                              ),
                            ),
          ],
        ),
      ),
    );
  }
}
