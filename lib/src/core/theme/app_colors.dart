import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand
  static const primary = Color(0xFF00B8D9);
  static const primaryDark = Color(0xFF0097B2);
  static const secondary = Color(0xFF536DFE);
  static const highlight = Color(0xFF8B7CFF);

  // Dark surfaces
  static const bgDark = Color(0xFF0B1020);
  static const bgDark2 = Color(0xFF111A2E);
  static const surfaceDark = Color(0xFF151E33);
  static const surfaceDark2 = Color(0xFF1B2740);
  static const borderDark = Color(0xFF26324A);

  // Light surfaces
  static const bgLight = Color(0xFFF7F9FC);
  static const surfaceLight = Color(0xFFFFFFFF);
  static const surfaceLight2 = Color(0xFFF0F4F8);
  static const borderLight = Color(0xFFDCE5F0);

  // Text
  static const textDark = Color(0xFF182230);
  static const textMuted = Color(0xFF8391A7);
  static const textLight = Color(0xFFF4F7FB);
  static const textLightMuted = Color(0xFFA7B4C8);

  // Status
  static const success = Color(0xFF19B47A);
  static const warning = Color(0xFFE9A23B);
  static const danger = Color(0xFFE45C67);
  static const info = Color(0xFF4DA3FF);

  // Gradients
  static const brandGradient = LinearGradient(
    colors: [Color(0xFF00B8D9), Color(0xFF536DFE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const darkHeroGradient = LinearGradient(
    colors: [Color(0xFF0B1020), Color(0xFF14203A), Color(0xFF0F1B2F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const accentGlow = LinearGradient(
    colors: [Color(0xFF00B8D9), Color(0xFF8B7CFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
