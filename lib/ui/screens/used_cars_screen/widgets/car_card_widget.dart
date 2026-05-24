import 'package:volvo/ui/buttons/loading_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:volvo/domain/data/car_model.dart';
import 'package:volvo/gen/assets.gen.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/config/ui.dart';
import 'package:volvo/ui/screens/car_screen/car_screen.dart';
import 'package:volvo/ui/screens/used_cars_screen/widgets/images_scroll_widget.dart';

class CarCardWidget extends StatelessWidget {
  const CarCardWidget({
    required this.car,
    super.key,
  });
  final CarModel car;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
      child: Container(
        decoration: containerBoxDecoration,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ImagesListScrollWidget(images: car.images),
              const Gap(18),
              Text.rich(
                textAlign: TextAlign.start,
                TextSpan(
                  children: [
                    TextSpan(
                      text: car.name,
                      style: TextStyles.h1Bold(size: 18, color: primaryColor),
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
                  SvgPicture.asset(Assets.price, color: primaryColor),
                  const Gap(4),
                  TextUtils(
                    text:
                        "${car.price} ${translate(context, 'EGP')}",
                  )
                ],
              ),
              const Gap(8),
              Text.rich(
                textAlign: TextAlign.start,
                TextSpan(
                  children: [
                    WidgetSpan(
                      child: TextUtils(
                        style: TextStyles.captionMedium(size: 16),
                        truncate: false,
                        text: car.about,
                      ),
                    ),
                    WidgetSpan(
                      child: TextUtils(
                        text: "Read more...",
                        style: TextStyles.subtitleMedium(
                            size: 14, color: primaryColor),
                      ),
                    )
                  ],
                ),
              ),
              const Gap(18),
              LoadingButton(
                busy: false,
                onPressed: () {
                  UI.push(context, CarScreen(car: car));
                },
                text: "Learn more",
              )
            ],
          ),
        ),
      ),
    );
  }
}
