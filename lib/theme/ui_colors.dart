import 'package:flutter/material.dart';

/// Blue palette used by the new/updated screens (brand blue #2563EB).
/// Self-contained, so these screens never depend on what is inside app_colors.dart.
class UiColors {
  UiColors._();

  static const Color primary = Color(0xFF3B82F6);
  static const Color primaryDark = Color(0xFF2563EB); // BRAND BLUE
  static const Color primaryDeep = Color(0xFF1E40AF); // Download button / gradient end
  static const Color primaryLight = Color(0xFFE8F0FE);
  static const Color border = Color(0xFFD6E0F5); // light blue outline
  static const Color lilac = Color(0xFF93C5FD);
  static const Color plum = Color(0xFF1E3A8A);
  static const Color accent = Color(0xFFFF6B6B);

  static const Color slateText = Color(0xFF0F172A);
  static const Color slateMuted = Color(0xFF64748B);

  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Colors.white;
  static const Color darkBackground = Color(0xFF0B1220);
  static const Color darkSurface = Color(0xFF16213A);
}
