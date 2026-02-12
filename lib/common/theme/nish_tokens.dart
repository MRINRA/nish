import 'package:flutter/material.dart';

class NishTokens {
  // Colors
  static const Color background = Color(0xFF0B0B0D);
  static const Color surface = Color(0xFF141418);
  static const Color surfaceElevated = Color(0xFF1C1C22);
  
  static const Color primary = Color(0xFFE53935); // Premium Red
  static const Color income = Color(0xFF43A047); // Premium Green
  static const Color expense = Color(0xFFE53935); // Premium Red
  static const Color info = Color(0xFF4FC3F7); // Info Blue
  
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9E9E9E);
  static const Color textMuted = Color(0xFF757575);
  
  static const Color border = Color(0xFF2C2C32);

  // Radius
  static const double borderRadius = 18.0;
  static const Radius radius = Radius.circular(borderRadius);
  static BorderRadius get borderCircle => BorderRadius.circular(borderRadius);

  // Spacing
  static const double padding = 16.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;

  // Shadows
  static List<BoxShadow> get shadow => [
    BoxShadow(
      color: Colors.black.withAlpha(51),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
  ];
}
