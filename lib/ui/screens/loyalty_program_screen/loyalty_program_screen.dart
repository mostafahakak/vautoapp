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

/// Loyalty points, tiers, and benefits. Tier pack accent applies on this screen (and the home tier badge) only.
class LoyaltyProgramScreen extends HookWidget {
  const LoyaltyProgramScreen({super.key});

  @override
  Widget build(BuildContext context) {
    useSelector<LoyaltyThemePack>((s) => s.auth.loyaltyThemePack);
    final user = useCurrentUser();
    final points = user?.mypoints ?? 0;
    final nameKey = loyaltyTierNameKeyFor(
      adminLoyaltyType: user?.loyaltyType,
      points: points,
    );

    final tier = nameKey == 'loyalty_tier_platinum'
        ? _Tier(
            5000,
            'loyalty_tier_platinum',
            'loyalty_perk_platinum_current',
            const Color(0xFF5C6BC0),
          )
        : nameKey == 'loyalty_tier_gold'
            ? _Tier(
                2000,
                'loyalty_tier_gold',
                'loyalty_perk_gold_current',
                const Color(0xFFC5A028),
              )
            : _Tier(
                0,
                'loyalty_tier_silver',
                'loyalty_perk_silver_current',
                newGreyLightColor,
              );

    return Scaffold(
      appBar: CustomAppBar(
          title: translate(context, 'Loyalty_program_menu')),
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
            const Gap(8),
            TextUtils(
              truncate: false,
              text: translate(context, 'loyalty_points_help'),
              style: TextStyles.captionMedium(),
            ),
            const Gap(24),
            TextUtils(
              text: translate(context, 'loyalty_your_tier'),
              style: TextStyles.h1Bold(size: 16),
            ),
            const Gap(12),
            _tierCard(context, tier, true),
            const Gap(24),
            TextUtils(
              text: translate(context, 'loyalty_all_tiers'),
              style: TextStyles.h1Bold(size: 16),
            ),
            const Gap(12),
            _tierCard(
              context,
              _Tier(
                0,
                'loyalty_tier_silver',
                'loyalty_perk_silver_all',
                newGreyLightColor,
              ),
              false,
            ),
            const Gap(8),
            _tierCard(
              context,
              _Tier(
                2000,
                'loyalty_tier_gold',
                'loyalty_perk_gold_all',
                const Color(0xFFC5A028),
              ),
              false,
            ),
            const Gap(8),
            _tierCard(
              context,
              _Tier(
                5000,
                'loyalty_tier_platinum',
                'loyalty_perk_platinum_all',
                const Color(0xFF5C6BC0),
              ),
              false,
            ),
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
            text: translate(context, 'loyalty_from_points')
                .replaceAll('{n}', '${t.threshold}'),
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
  final int threshold;
  final String nameKey;
  final String perkKey;
  final Color color;

  _Tier(this.threshold, this.nameKey, this.perkKey, this.color);
}
