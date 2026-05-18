import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary     = Color(0xFF1565C0);
  static const Color secondary   = Color(0xFF0288D1);
  static const Color background  = Color(0xFF0A0E1A);
  static const Color surface     = Color(0xFF141824);
  static const Color card        = Color(0xFF1E2435);

  static const Color safe        = Color(0xFF4CAF50);
  static const Color violation   = Color(0xFFF44336);
  static const Color warning     = Color(0xFFFF9800);
  static const Color person      = Color(0xFFFF9800);

  static const Color textPrimary   = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9E9E9E);

  // Detection box colors matching Python backend CLASS_COLORS
  static Color fromHex(String hex) {
    final buffer = StringBuffer();
    if (hex.length == 7) buffer.write('ff');
    buffer.write(hex.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }
}