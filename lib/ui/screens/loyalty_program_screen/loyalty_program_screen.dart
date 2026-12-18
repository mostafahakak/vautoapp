import 'rewards_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:volvo/business/auth/auth_selectors.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/business/loyalty/loyalty_theme_pack.dart';
import 'package:volvo/business/loyalty/loyalty_tier_lookup.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';

/// Vauto Rewards: 20 points = 1 EGP. Tiers follow 12-month spend.
class LoyaltyProgramScreen extends HookWidget {
  const LoyaltyProgramScreen({super.key});

  @override
  Widget build(BuildContext context) {
    useSelector<LoyaltyThemePack>((s) => s.auth.loyaltyThemePack);
    final user = useCurrentUser();
    final points = user?.mypoints ?? 0;
    final egp = user?.pointsValueEgp ?? points ~/ 20;
    final nameKey = loyaltyTierNameKeyFor(
      adminLoyaltyType: user?.loyaltyType,
      points: points,
    );
    final spend = user?.spendLast12Months;
    final toNext = user?.spendToNextTier;
    final nextTier = user?.nextTier;
    final expiring = user?.pointsExpiringSoon ?? 0;

    String tierLabel(String? raw) {
      final key = loyaltyTierNameKeyFor(adminLoyaltyType: raw, points: 0);
      return translate(context, key);
    }

    return RewardsPage(
        label: (key) => translate(context, key),
        current: nameKey,
        points: points,
        value: egp,
        spend: spend,
        remaining: toNext,
        next: nextTier == null ? null : tierLabel(nextTier),
        expiring: expiring);
  }
}
