import 'package:flutter/material.dart';

/// Central color palette — Prompt Beta "Blue" theme (brand blue #2563EB).
///
/// Every screen pulls its colors from here, so changing a value in this one
/// file re-themes the entire app consistently.
class AppColors {
  // ---- Blue (primary) ----
  static const Color primary = Color(0xFF3B82F6); // Lighter blue — icons, gradient start
  static const Color primaryDark = Color(0xFF2563EB); // BRAND BLUE — buttons, chips, titles, splash
  static const Color primaryDeep = Color(0xFF1D4ED8); // Gradient end / pressed states
  static const Color primaryLight = Color(0xFFE8F0FE); // Soft blue tint for subtle fills

  // Kept for gradients / seed color / unselected-state tints
  // (names preserved so older screens keep compiling).
  static const Color lilac = Color(0xFF93C5FD); // Soft light blue
  static const Color plum = Color(0xFF1E3A8A); // Deep navy blue (dark surfaces)

  // ---- Coral (accent) ----
  static const Color accent = Color(0xFFFF6B6B); // Likes, stars, premium highlights
  static const Color accentGold = Color(0xFFFF6B6B); // Alias kept for older screens

  static const Color dangerRed = Color(0xFFE53950);

  // ---- Welcome / onboarding surface ----
  static const Color welcomeBackgroundTop = Color(0xFFEAF2FF);
  static const Color welcomeBackgroundBottom = Color(0xFFFFFFFF);

  // ---- Text / neutral ----
  static const Color slateText = Color(0xFF0F172A);
  static const Color slateMuted = Color(0xFF64748B);

  // ---- Surfaces ----
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Colors.white;
  static const Color darkBackground = Color(0xFF0B1220);
  static const Color darkSurface = Color(0xFF16213A);
}
