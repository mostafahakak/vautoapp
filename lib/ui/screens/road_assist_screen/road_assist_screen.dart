import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/data/models/service_models.dart';
import 'package:volvo/gen/assets.gen.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/custom_app_bar/custom_app_bar.dart';
import 'package:volvo/ui/utils/volvo_contact.dart';

/// Third-party tow truck numbers only — Volvo does not provide this service.
class RoadAssistScreen extends HookWidget {
  const RoadAssistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final contacts =
        useSelector<List<WinchContactData>>((s) => s.volvoData.winchContacts);
    final fallback = <WinchContactData>[
      WinchContactData(
        name: translate(context, 'road_assist_line_1'),
        phoneE164: '+201234567890',
      ),
      WinchContactData(
        name: translate(context, 'road_assist_line_2'),
        phoneE164: '+201098765432',
      ),
    ];
    final rows = contacts.isNotEmpty ? contacts : fallback;

    return Scaffold(
      appBar: CustomAppBar(title: translate(context, 'app_title_road_assist')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                Assets.service1.path,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const Gap(24),
            TextUtils(
              text: translate(context, 'road_assist_winch_title'),
              style: TextStyles.h1Bold(size: 18),
            ),
            const Gap(8),
            TextUtils(
              truncate: false,
              text: translate(context, 'road_assist_disclaimer'),
              style: TextStyles.bodyMedium(),
            ),
            const Gap(24),
            ...rows.asMap().entries.map((entry) {
              final i = entry.key;
              final row = entry.value;
              final area = row.name.trim();
              return Padding(
                padding: EdgeInsets.only(bottom: i == rows.length - 1 ? 0 : 12),
                child: _phoneCard(context, area, row.phoneE164),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _phoneCard(BuildContext context, String area, String e164) {
    final phoneDisplay = formatPhoneDisplay(e164);
    return Material(
      color: whiteColor,
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          await callPhoneNumber(e164);
        },
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(Icons.local_shipping_outlined, color: primaryColor, size: 28),
              const Gap(16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (area.isNotEmpty) ...[
                      TextUtils(
                        text: translate(context, 'road_assist_area_label'),
                        style: TextStyles.caption(size: 12, color: secondryColor),
                      ),
                      const Gap(2),
                      TextUtils(text: area, style: TextStyles.subtitleMedium()),
                      const Gap(6),
                    ],
                    TextUtils(
                      text: phoneDisplay,
                      style: TextStyles.h1Bold(size: 16),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: primaryColor),
            ],
          ),
        ),
      ),
    );
  }
}
