import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color background = Color(0xFFF7F9FF);
  static const Color primary = Color(0xFF6C63FF);
  static const Color secondary = Color(0xFFFFB703);
  static const Color success = Color(0xFF4CAF50);
  static const Color danger = Color(0xFFFF5252);
  static const Color text = Color(0xFF1F2937);
  static const Color textLight = Color(0xFF6B7280);
  static const Color card = Colors.white;
  static const Color tubeBorder = Color(0x33000000);

  static const Map<String, Color> liquidColors = {
    'red': Color(0xFFE53935),
    'blue': Color(0xFF1E88E5),
    'green': Color(0xFF43A047),
    'yellow': Color(0xFFFDD835),
    'orange': Color(0xFFFB8C00),
    'purple': Color(0xFF8E24AA),
    'pink': Color(0xFFEC407A),
    'cyan': Color(0xFF00ACC1),
    'brown': Color(0xFF6D4C41),
    'lime': Color(0xFF9E9D24),
  };

  static Color getLiquidColor(String name) {
    return liquidColors[name] ?? primary;
  }
}
