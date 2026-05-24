import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/business/loyalty/loyalty_tier_lookup.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';

/// Home-only badge: tier from [adminLoyaltyType] when set in dashboard, otherwise from [points] thresholds.
class LoyaltyTierBadgeWidget extends HookWidget {
  const LoyaltyTierBadgeWidget({
    super.key,
    required this.points,
    this.adminLoyaltyType,
  });

  final int points;
  /// [UserData.loyaltyType] from API / admin-assigned [LoyaltyPoints.type] (e.g. silver, gold, prime).
  final String? adminLoyaltyType;

  @override
  Widget build(BuildContext context) {
    useSelector((s) => s.auth.loyaltyThemePack);

    final nameKey = loyaltyTierNameKeyFor(
      adminLoyaltyType: adminLoyaltyType,
      points: points,
    );

    final tierColor = loyaltyTierAccentColor(
      adminLoyaltyType: adminLoyaltyType,
      points: points,
    );

    return Material(
      color: Color.lerp(whiteColor, tierColor, 0.12)!,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.workspace_premium_outlined,
              size: 18,
              color: tierColor,
            ),
            const SizedBox(width: 6),
            TextUtils(
              text: translate(context, 'home_loyalty_badge_label'),
              style: TextStyles.caption(size: 11, color: tierColor),
            ),
            const SizedBox(width: 4),
            TextUtils(
              text: translate(context, nameKey),
              style:
                  TextStyles.subtitleMedium(color: tierColor, size: 13),
            ),
          ],
        ),
      ),
    );
  }
}
