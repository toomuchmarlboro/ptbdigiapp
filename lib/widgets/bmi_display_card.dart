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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Calculated Body Mass Index (BMI)',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1D3557),
            fontFamily: 'OpenSans',
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          height: 100, // Match the height of input field containers
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppConstants.primaryColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 8,
                offset: const Offset(0, 4),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Center(
            child: Text(
              bmi != null ? '${bmi!.toStringAsFixed(1)} kg/m²' : '--',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontFamily: 'OpenSans',
              ),
            ),
          ),
        ),
      ],
    );
  }
}
