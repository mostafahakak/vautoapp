import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gap/gap.dart';
import 'package:volvo/business/auth/auth_selectors.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/business/loyalty/loyalty_theme_pack.dart';
import 'package:volvo/business/loyalty/loyalty_tier_lookup.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/custom_app_bar/custom_app_bar.dart';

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

    return Scaffold(
      appBar: CustomAppBar(title: translate(context, 'Loyalty_program_menu')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextUtils(
              text: translate(context, 'loyalty_your_points'),
              style: TextStyles.h1Bold(size: 18),
            ),
            const Gap(8),
            TextUtils(
              text: '$points',
              style: TextStyles.h1Bold(size: 32),
            ),
            const Gap(4),
            TextUtils(
              text: translate(context, 'loyalty_points_value').replaceAll('{n}', '$egp'),
              style: TextStyles.h1Bold(size: 16),
            ),
            const Gap(8),
            TextUtils(
              truncate: false,
              text: translate(context, 'loyalty_points_help'),
              style: TextStyles.captionMedium(),
            ),
            if (expiring > 0) ...[
              const Gap(8),
              TextUtils(
                truncate: false,
                text: translate(context, 'loyalty_expiring').replaceAll('{n}', '$expiring'),
                style: TextStyles.captionMedium(),
              ),
            ],
            const Gap(8),
            TextUtils(
              truncate: false,
              text: translate(context, 'loyalty_welcome_note'),
              style: TextStyles.captionMedium(),
            ),
            const Gap(24),
            TextUtils(
              text: translate(context, 'loyalty_your_tier'),
              style: TextStyles.h1Bold(size: 16),
            ),
            const Gap(12),
            _tierCard(context, _tiers.firstWhere((t) => t.nameKey == nameKey), true),
            if (spend != null) ...[
              const Gap(12),
              TextUtils(
                truncate: false,
                text: translate(context, 'loyalty_spend_line').replaceAll('{n}', '$spend'),
                style: TextStyles.bodyMedium(),
              ),
            ],
            if (toNext != null && toNext > 0 && nextTier != null) ...[
              const Gap(4),
              TextUtils(
                truncate: false,
                text: translate(context, 'loyalty_next_tier_line')
                    .replaceAll('{tier}', tierLabel(nextTier))
                    .replaceAll('{n}', '$toNext'),
                style: TextStyles.bodyMedium(),
              ),
            ],
            const Gap(24),
            TextUtils(
              text: translate(context, 'loyalty_all_tiers'),
              style: TextStyles.h1Bold(size: 16),
            ),
            const Gap(12),
            for (final tier in _tiers) ...[
              _tierCard(context, tier, false),
              const Gap(8),
            ],
          ],
        ),
      ),
    );
  }

  Widget _tierCard(BuildContext context, _Tier t, bool highlight) {
    return Container(
      width: 100.w,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlight ? loyaltyAccentColor : greyLightColor,
          width: highlight ? 2 : 1,
        ),
        boxShadow: shadow1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextUtils(
            text: translate(context, t.nameKey),
            style: TextStyles.h1Bold(size: 18),
          ),
          const Gap(4),
          TextUtils(
            truncate: false,
            text: translate(context, t.requirementKey),
            style: TextStyles.subtitleMedium(),
          ),
          const Gap(8),
          TextUtils(
            truncate: false,
            text: translate(context, t.perkKey),
            style: TextStyles.bodyMedium(),
          ),
        ],
      ),
    );
  }
}

class _Tier {
  final String nameKey;
  final String requirementKey;
  final String perkKey;

  const _Tier(this.nameKey, this.requirementKey, this.perkKey);
}

const _tiers = <_Tier>[
  _Tier('loyalty_tier_plus', 'loyalty_req_plus', 'loyalty_perk_plus'),
  _Tier('loyalty_tier_premium', 'loyalty_req_premium', 'loyalty_perk_premium'),
  _Tier('loyalty_tier_elite', 'loyalty_req_elite', 'loyalty_perk_elite'),
];
