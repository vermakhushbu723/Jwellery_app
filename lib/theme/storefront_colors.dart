import 'package:flutter/material.dart';

/// Colour theme for the public storefront (company profile site) only.
/// Charcoal + Gold + Ivory luxury palette. Member names mirror [AppColors]
/// so the page can swap palettes without touching layout or content.
/// Vendor and Admin panels keep using [AppColors].
class SfColors {
  SfColors._();

  // Was burgundy → now charcoal
  static const Color burgundy = Color(0xFF1C1917); // charcoal
  static const Color burgundyDark = Color(0xFF0C0A09); // deep charcoal
  static const Color burgundyLight = Color(0xFF292524);

  static const Color ivory = Color(0xFFFAF8F5);

  /// Gold accent (gold-500) and text-safe deeper gold (gold-600 / 700).
  static const Color gold = Color(0xFFC59B47);
  static const Color goldDeep = Color(0xFFA67C2E);
  static const Color goldText = Color(0xFF856020);
  static const Color goldSoft = Color(0xFFE8D5B0); // gold-200
  static const Color goldTint = Color(0xFFFBF8F1); // gold-50

  static const Color darkGreen = Color(0xFF059669); // emerald-600
  static const Color mutedRed = Color(0xFFDC2626);
  static const Color beige = Color(0xFFF5EEDC); // gold-100

  static const Color surface = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF1C1917);
  static const Color inkSoft = Color(0xFF78716C); // stone-500
  static const Color line = Color(0xFFF5EEDC); // gold-100 borders
  static const Color lineStrong = Color(0xFFE8D5B0); // gold-200

  static const List<BoxShadow> shadowSm = [
    BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1)),
  ];
  static const List<BoxShadow> shadowLg = [
    BoxShadow(color: Color(0x1A000000), blurRadius: 15, offset: Offset(0, 10)),
  ];
}
