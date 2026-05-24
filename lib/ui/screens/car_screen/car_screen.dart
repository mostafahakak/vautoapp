import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:volvo/domain/data/car_model.dart';
import 'package:volvo/gen/assets.gen.dart';
import 'package:volvo/ui/buttons/loading_button.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/config/ui.dart';
import 'package:volvo/ui/custom_app_bar/custom_app_bar.dart';
import 'package:volvo/ui/screens/used_cars_screen/widgets/images_scroll_widget.dart';

class CarScreen extends HookWidget {
  const CarScreen({
    super.key,
    required this.car,
  });
  final CarModel car;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: ''),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const Gap(12),
            ImagesListScrollWidget(
              images: car.images,
              shadow: true,
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    textAlign: TextAlign.start,
                    TextSpan(
                      children: [
                        TextSpan(
                          text: car.name,
                          style:
                              TextStyles.h1Bold(size: 18, color: primaryColor),
                        ),
                        WidgetSpan(
                          child: TextUtils(
                            text: "(${car.model})",
                            style: TextStyles.h1Bold(size: 14),
                          ),
                        )
                      ],
                    ),
                  ),
                  Gap(18),
                  Row(
                    children: [
                      SvgPicture.asset(Assets.price),
                      const Gap(4),
                      TextUtils(
                        text: "${car.price} EGP",
                        style: TextStyles.h2Medium(size: 16),
                      )
                    ],
                  ),
                  const Gap(8),
                  TextUtils(
                    text: translate(context, 'car_about_section'),
                    style: TextStyles.h2MediumBold(size: 20),
                  ),
                  const Gap(8),
                  TextUtils(
                    style: TextStyles.captionMedium(size: 16),
                    truncate: false,
                    text: car.about,
                  ),
                  const Gap(30),
                  TextUtils(
                    text: "Car aspects",
                    style: TextStyles.h2MediumBold(size: 20),
                  ),
                  const Gap(24),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      ...car.carAspects.map((item) => Container(
                            decoration: BoxDecoration(
                                color: newGreyLightColor,
                                borderRadius: BorderRadius.circular(12)),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: TextUtils(
                                text: item,
                                style: TextStyles.subtitleMedium(
                                    color: primaryColor, size: 16),
                              ),
                            ),
                          ))
                    ],
                  ),
                  const Gap(32),
                  LoadingButton(
                    busy: false,
                    onPressed: () {
                      UI.successDialog(context);
                    },
                    text: "Book Now",
                  ),
                  const Gap(24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
