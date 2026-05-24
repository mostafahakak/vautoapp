import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:volvo/gen/assets.gen.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/custom_app_bar/custom_app_bar.dart';

/// Third-party winch numbers only — Volvo does not provide this service.
class RoadAssistScreen extends HookWidget {
  const RoadAssistScreen({super.key});

  static const _winch1 = '+201234567890';
  static const _winch2 = '+201098765432';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
          title: translate(context, 'app_title_road_assist')),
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
            _phoneCard(
                context, translate(context, 'road_assist_line_1'), _winch1),
            const Gap(12),
            _phoneCard(
                context, translate(context, 'road_assist_line_2'), _winch2),
          ],
        ),
      ),
    );
  }

  Widget _phoneCard(BuildContext context, String label, String e164) {
    return Material(
      color: whiteColor,
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          final uri = Uri.parse('tel:${e164.replaceAll(' ', '')}');
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(Icons.phone_in_talk, color: primaryColor, size: 28),
              const Gap(16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextUtils(text: label, style: TextStyles.subtitleMedium()),
                    TextUtils(
                      text: e164,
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
