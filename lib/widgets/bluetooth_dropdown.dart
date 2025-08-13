import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'connection_status_card.dart';
import 'device_list_item.dart';
import '../constants/app_constants.dart';

class BluetoothDropdown extends StatelessWidget {
  final bool isDropdownExpanded;
  final bool isConnected;
  final bool isScanning;
  final List<ScanResult> devices;
  final Animation<double> slideAnimation;
  final Animation<double> fadeAnimation;
  final VoidCallback onCloseDropdown;
  final Function(BluetoothDevice) onConnectDevice;
  final VoidCallback onScanOrDisconnect;
  final double connectionCardTop; // New parameter for positioning

  const BluetoothDropdown({
    super.key,
    required this.isDropdownExpanded,
    required this.isConnected,
    required this.isScanning,
    required this.devices,
    required this.slideAnimation,
    required this.fadeAnimation,
    required this.onCloseDropdown,
    required this.onConnectDevice,
    required this.onScanOrDisconnect,
    required this.connectionCardTop, // Add this parameter
  });

  @override
  Widget build(BuildContext context) {
    if (!isDropdownExpanded) return const SizedBox.shrink();

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      bottom: 0,
      child: AnimatedBuilder(
        animation: slideAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, (1 - slideAnimation.value) * 20),
            child: Opacity(
              opacity: slideAnimation.value,
              child: Container(
                color: Colors.transparent,
                child: Column(
                  children: [
                    // Spacer to push dropdown to exact connection card position
                    SizedBox(height: connectionCardTop + 108), // Status bar + App bar + top padding + connection card height (24*2 + 60)
                    
                    // Dropdown Content - Connected to connection card
                    Container(
                      height: 500 * slideAnimation.value, // Animate height from 0 to 500
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16), // Remove top margin to connect with card
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(0), // No top radius to connect with card
                          topRight: Radius.circular(0),
                          bottomLeft: Radius.circular(AppConstants.cardBorderRadius),
                          bottomRight: Radius.circular(AppConstants.cardBorderRadius),
                        ),
                        border: Border.all(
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
                      child: Opacity(
                        opacity: slideAnimation.value,
                        child: Column(
                          children: [
                            // Device List (Scrollable)
                            Expanded(
                              child: devices.isNotEmpty
                                  ? ListView.builder(
                                      padding: const EdgeInsets.all(20),
                                      itemCount: devices.length,
                                      itemBuilder: (context, index) {
                                        final result = devices[index];
                                        return DeviceListItem(
                                          result: result,
                                          onConnect: () => onConnectDevice(result.device),
                                        );
                                      },
                                    )
                                  : Center(
                                      child: Text(
                                        isScanning ? 'Scanning for devices...' : 'No devices found',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                            ),
                            
                            // Scan Status Indicator
                            if (isScanning)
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
                                      'Scanning...',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF457B9D),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            
                            // Scan Button
                            Container(
                              padding: const EdgeInsets.all(20),
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: onScanOrDisconnect,
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.all(12),
                                    backgroundColor: isConnected ? AppConstants.errorColor : Color(0xFF1D3557),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
                                    ),
                                  ),
                                  child: Text(
                                    isConnected ? 'Disconnect' : (isScanning ? 'Scanning...' : 'Scan for Devices'),
                                    style: const TextStyle(
                                      fontSize: 14, 
                                      color: Colors.white, 
                                      fontWeight: FontWeight.w600
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
