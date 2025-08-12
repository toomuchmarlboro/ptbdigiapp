import 'package:flutter/material.dart';

class AppUtils {
  static void showErrorPopup(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static void showSuccessPopup(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static double? calculateBMI(double weight, double height) {
    if (weight > 0 && height > 0) {
      double heightInMeters = height / 100;
      return weight / (heightInMeters * heightInMeters);
    }
    return null;
  }
}
