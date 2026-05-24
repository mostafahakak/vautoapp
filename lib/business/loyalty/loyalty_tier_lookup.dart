import 'package:flutter/material.dart';

/// Accent color for Silver / Gold / Platinum tiers (matches loyalty accent palette).
Color loyaltyTierAccentColor({
  String? adminLoyaltyType,
  required int points,
}) {
  final key = loyaltyTierNameKeyFor(
    adminLoyaltyType: adminLoyaltyType,
    points: points,
  );
  switch (key) {
    case 'loyalty_tier_platinum':
      return const Color(0xFF5C6BC0);
    case 'loyalty_tier_gold':
      return const Color(0xFFC5A028);
    default:
      return const Color(0xFF78909C);
  }
}

/// Resolves a loyalty tier label (used on home + loyalty program) from admin [UserData.loyaltyType] or [points] thresholds.
String loyaltyTierNameKeyFor({String? adminLoyaltyType, required int points}) {
  if (adminLoyaltyType != null && adminLoyaltyType.trim().isNotEmpty) {
    final t = adminLoyaltyType.toLowerCase();
    if (t.contains('platin')) return 'loyalty_tier_platinum';
    if (t.contains('gold')) return 'loyalty_tier_gold';
    if (t.contains('silver')) return 'loyalty_tier_silver';
    if (t.contains('prime')) return 'loyalty_tier_gold';
  }
  if (points >= 5000) return 'loyalty_tier_platinum';
  if (points >= 2000) return 'loyalty_tier_gold';
  return 'loyalty_tier_silver';
}
