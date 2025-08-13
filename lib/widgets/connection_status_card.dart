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
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isConnected ? AppConstants.accentColor : Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppConstants.cardBorderRadius),
          topRight: Radius.circular(AppConstants.cardBorderRadius),
          bottomLeft: isDropdownExpanded ? Radius.circular(0) : Radius.circular(AppConstants.cardBorderRadius),
          bottomRight: isDropdownExpanded ? Radius.circular(0) : Radius.circular(AppConstants.cardBorderRadius),
        ),
        border: isDropdownExpanded 
          ? Border(
              top: BorderSide(color: isConnected ? AppConstants.primaryColor : const Color(0xFFE0E0E0), width: 1),
              left: BorderSide(color: isConnected ? AppConstants.primaryColor : const Color(0xFFE0E0E0), width: 1),
              right: BorderSide(color: isConnected ? AppConstants.primaryColor : const Color(0xFFE0E0E0), width: 1),
              // No bottom border when dropdown is active to create seamless connection
            )
          : Border.all(
              color: isConnected ? AppConstants.primaryColor : const Color(0xFFE0E0E0),
              width: 1,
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
                                    style: TextStyle(
                                      fontFamily: 'OpenSans',
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 4), // Increased spacing
                                  Text(
                                    isConnected ? 'Connected to PTB-Digi' : 'No Device Found',
                                    style: TextStyle(
                                      fontFamily: 'OpenSans',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.black54,
                                    ),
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
