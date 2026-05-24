import 'package:flutter/material.dart';

/// Testing: tier chosen on Loyalty screen → drives app accent via [primaryColor] getter.
enum LoyaltyThemePack {
  volvoDefault,
  silver,
  gold,
  platinum;

  static LoyaltyThemePack fromStorage(String? s) {
    switch (s) {
      case 'silver':
        return LoyaltyThemePack.silver;
      case 'gold':
        return LoyaltyThemePack.gold;
      case 'platinum':
        return LoyaltyThemePack.platinum;
      case 'volvoDefault':
      default:
        return LoyaltyThemePack.volvoDefault;
    }
  }

  String get storageName => name;

  /// Accent used for theme + [primaryColor] bridge.
  Color get accentColor {
    switch (this) {
      case LoyaltyThemePack.silver:
        return const Color(0xFF78909C);
      case LoyaltyThemePack.gold:
        return const Color(0xFFC5A028);
      case LoyaltyThemePack.platinum:
        return const Color(0xFF5C6BC0);
      case LoyaltyThemePack.volvoDefault:
        return const Color(0xFF064B99);
    }
  }

  /// Headings, dividers, drawer — dark surface tinted by the loyalty accent.
  Color get surfaceSecondary {
    return Color.lerp(accentColor, const Color(0xFF14161A), 0.42)!;
  }

  /// Drawer / dark-surface icons: light tint toward accent.
  Color get onDarkSurfaceIcon {
    return Color.lerp(accentColor, const Color(0xFFF5F7FA), 0.78)!;
  }
}

/// Synced from Redux when pack changes so `colors.dart` can stay import-based.
class LoyaltyThemeBridge {
  LoyaltyThemeBridge._();

  static LoyaltyThemePack current = LoyaltyThemePack.volvoDefault;

  static void sync(LoyaltyThemePack pack) {
    current = pack;
  }
}
