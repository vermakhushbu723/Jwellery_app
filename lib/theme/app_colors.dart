import 'package:flutter/material.dart';

/// Central brand palette for the Jewellery Business Platform.
///
/// Final direction (confirmed by owner):
///   Burgundy + Ivory + Gold — Gold used sparingly so the UI never feels gaudy.
class AppColors {
  AppColors._();

  // ---- Core brand ----
  /// Primary brand colour — sidebars, headers, primary buttons.
  static const Color burgundy = Color(0xFF6A1B2A);
  static const Color burgundyDark = Color(0xFF4E121E);
  static const Color burgundyLight = Color(0xFF8A2B3D);

  /// Primary page background.
  static const Color ivory = Color(0xFFFBF7F0);

  /// Accent — used sparingly for highlights, active states, premium flourishes.
  static const Color gold = Color(0xFFC9A227);
  static const Color goldSoft = Color(0xFFE6CF86);

  // ---- Additional UI colours (from brief) ----
  /// Success / available stock.
  static const Color darkGreen = Color(0xFF263B35);
  static const Color successBg = Color(0xFFE2EDE8);

  /// Due / errors.
  static const Color mutedRed = Color(0xFFB64B45);
  static const Color errorBg = Color(0xFFF6E3E2);

  /// Secondary background / cards on ivory.
  static const Color beige = Color(0xFFEDE7DD);

  // ---- Neutrals ----
  static const Color surface = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF241A1C); // primary text
  static const Color inkSoft = Color(0xFF6B5E61); // secondary text
  static const Color line = Color(0xFFE6DED3); // borders / dividers
  static const Color amber = Color(0xFFCB8A14); // pending / warning

  // Status helpers
  static const Color pending = amber;
  static const Color approved = darkGreen;
  static const Color rejected = mutedRed;
}
