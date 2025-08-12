import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

class BmiDisplayCard extends StatelessWidget {
  final double? bmi;

  const BmiDisplayCard({
    super.key,
    required this.bmi,
  });

  @override
  Widget build(BuildContext context) {
    if (bmi == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppConstants.primaryColor,
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
      ),
      child: Column(
        children: [
          Text(
            'Calculated Body Mass Index (BMI)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppConstants.accentColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${bmi!.toStringAsFixed(1)} kg/m²',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppConstants.accentColor,
            ),
          ),
        ],
      ),
    );
  }
}
