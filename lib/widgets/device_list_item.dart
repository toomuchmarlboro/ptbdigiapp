import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../constants/app_constants.dart';

class DeviceListItem extends StatelessWidget {
  final ScanResult result;
  final VoidCallback onConnect;

  const DeviceListItem({
    super.key,
    required this.result,
    required this.onConnect,
  });

  @override
  Widget build(BuildContext context) {
    final isTargetDevice = result.device.platformName == AppConstants.targetDeviceName;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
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
              color: isTargetDevice ? Color(0xFF1D3557) : Color(0xFF1D3557),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              isTargetDevice ? Icons.check : Icons.bluetooth,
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
                  result.device.platformName.isNotEmpty 
                      ? result.device.platformName 
                      : 'Unknown Device',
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
                if (isTargetDevice)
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
                                                      onPressed: () {
                                                        print('🔘 Connect button pressed for device: ${result.device.platformName}');
                                                        onConnect();
                                                      },
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor: isTargetDevice ? AppConstants.successColor : const Color.fromARGB(255, 146, 146, 146),
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
                                                        ),
                                                      ),
                                                      child: Text(
                                                        isTargetDevice ? 'Connect' : 'Try Connect',
                                                        style: const TextStyle(color: Colors.white),
                                                      ),
                                                    ),
        ],
      ),
    );
  }
}
