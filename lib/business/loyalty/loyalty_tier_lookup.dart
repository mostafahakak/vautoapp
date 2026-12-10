import 'package:flutter/material.dart';

/// Accent color for Plus / Premium / Elite.
Color loyaltyTierAccentColor({
  String? adminLoyaltyType,
  required int points,
}) {
  final key = loyaltyTierNameKeyFor(
    adminLoyaltyType: adminLoyaltyType,
    points: points,
  );
  switch (key) {
    case 'loyalty_tier_elite':
      return const Color(0xFF1A237E);
    case 'loyalty_tier_premium':
      return const Color(0xFFC5A028);
    default:
      return const Color(0xFF607D8B);
  }
}

/// Tier comes from the account (Plus, Premium, Elite), not from the point balance.
String loyaltyTierNameKeyFor({String? adminLoyaltyType, required int points}) {
  if (points < 0) return 'loyalty_tier_plus';
  final t = (adminLoyaltyType ?? '').toLowerCase();
  if (t.contains('elite') || t.contains('platin')) return 'loyalty_tier_elite';
  if (t.contains('premium') || t.contains('gold')) return 'loyalty_tier_premium';
  return 'loyalty_tier_plus';
}
