import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/gen/assets.gen.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/utils/volvo_contact.dart';

class HomePageFloatingButtonWidget extends HookWidget {
  const HomePageFloatingButtonWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final whatsapp = useSelector<String>((s) => s.volvoData.whatsappE164);
    final hotline = useSelector<String>((s) => s.volvoData.techHotlineE164);
    final whatsappNumber = whatsapp.trim().isNotEmpty
        ? whatsapp.trim()
        : kVolvoWhatsAppFallbackE164;
    final hotlineNumber = hotline.trim().isNotEmpty
        ? hotline.trim()
        : kVolvoTechHotlineFallbackE164;
    final hotlineDisplay = formatPhoneDisplay(hotlineNumber);

    return Row(mainAxisAlignment: MainAxisAlignment.end, children: [
      Flexible(
        child: TextUtils(
          truncate: false,
          textAlign: TextAlign.end,
          text: translate(context, 'technical_assistance'),
        ),
      ),
      const Gap(8),
      Material(
        color: primaryColor,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            showModalBottomSheet<void>(
              context: context,
              backgroundColor: whiteColor,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              builder: (ctx) => Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextUtils(
                      text: translate(ctx, 'tech_help_how'),
                      style: TextStyles.h1Bold(size: 18),
                    ),
                    const Gap(16),
                    ListTile(
                      leading: Icon(Icons.chat, color: primaryColor),
                      title: TextUtils(
                          text: translate(ctx, 'tech_whatsapp'),
                          style: TextStyles.subtitleMedium()),
                      subtitle: TextUtils(
                        text: translate(ctx, 'tech_whatsapp_subtitle'),
                        style: TextStyles.captionMedium(),
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        openVolvoWhatsApp(
                          phoneE164: whatsappNumber,
                          message: translate(ctx, 'tech_whatsapp_prefill'),
                        );
                      },
                    ),
                    ListTile(
                      leading: Icon(Icons.phone, color: primaryColor),
                      title: TextUtils(
                          text: translate(ctx, 'tech_hotline'),
                          style: TextStyles.subtitleMedium()),
                      subtitle: TextUtils(
                        truncate: false,
                        text: translate(ctx, 'tech_hotline_hours')
                            .replaceAll('{n}', hotlineDisplay),
                        style: TextStyles.captionMedium(),
                      ),
                      onTap: () async {
                        Navigator.pop(ctx);
                        await callPhoneNumber(hotlineNumber);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: SvgPicture.asset(
              Assets.technicalAssistance,
              color: whiteColor,
            ),
          ),
        ),
      )
    ]);
  }
}
