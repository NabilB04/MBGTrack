// MBGTrack — Design tokens.
//
// Atomic design primitives shared across the app. Per architecture §6.14
// the design system tokens are centralized here so role-specific shells and
// components stay consistent. These values are intentionally code-defined
// rather than asset-driven so they can be tree-shaken and overridden per
// flavor / Remote Config later.

import 'package:flutter/widgets.dart';

/// Brand color palette.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF1B7F4F); // MBG green
  static const Color primaryDark = Color(0xFF0F5A38);
  static const Color primaryLight = Color(0xFFB6E5CC);
  static const Color secondary = Color(0xFFF2A93B); // accent gold
  static const Color secondaryDark = Color(0xFFB87E1F);

  // Semantic
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFED6C02);
  static const Color danger = Color(0xFFC62828);
  static const Color info = Color(0xFF1565C0);

  // Neutrals (light)
  static const Color background = Color(0xFFFAFAFA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF2F4F7);
  static const Color border = Color(0xFFE5E7EB);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF4B5563);
  static const Color textMuted = Color(0xFF9CA3AF);

  // Neutrals (dark)
  static const Color backgroundDark = Color(0xFF0F1115);
  static const Color surfaceDark = Color(0xFF161A20);
  static const Color surfaceAltDark = Color(0xFF1E232B);
  static const Color borderDark = Color(0xFF2A2F38);
  static const Color textPrimaryDark = Color(0xFFF3F4F6);
  static const Color textSecondaryDark = Color(0xFFC7CCD1);
  static const Color textMutedDark = Color(0xFF8A8F98);
}

/// Spacing scale (4-pt grid).
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

/// Corner radius scale.
abstract final class AppRadius {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;
}

/// Elevation tiers.
abstract final class AppElevation {
  static const double level0 = 0;
  static const double level1 = 1;
  static const double level2 = 3;
  static const double level3 = 6;
  static const double level4 = 12;
}

/// Animation durations.
abstract final class AppDurations {
  static const Duration instant = Duration(milliseconds: 80);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 240);
  static const Duration slow = Duration(milliseconds: 400);
}

/// Responsive breakpoints. Used by the adaptive shell (architecture §5.1).
abstract final class AppBreakpoints {
  static const double phone = 600;
  static const double tablet = 905;
  static const double desktop = 1240;
}
