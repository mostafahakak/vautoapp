import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gap/gap.dart';
import 'package:volvo/domain/data/offer_model.dart';
import 'package:volvo/ui/buttons/loading_button.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/config/ui.dart';
import 'package:volvo/ui/screens/special_offers_screen/offer_details_screen/offer_details_screen.dart';
import 'package:volvo/ui/widgets/catalog_tile_image.dart';

class AccessoriesCardWidget extends StatelessWidget {
  const AccessoriesCardWidget({
    required this.offer,
    super.key,
  });
  final OfferModel offer;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 33.h,
          decoration: containerBoxDecoration,
          child: Column(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12)), // Image border
                child: SizedBox(
                  height: 130,
                  child: catalogTileImage(offer.image, height: 130),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 7),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextUtils(
                      text: offer.name,
                      truncate: false,
                      style: TextStyles.h2MediumBold(size: 14),
                    ),
                    const Gap(12),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        ...offer.compatibleWith.map((item) => Container(
                              decoration: BoxDecoration(
                                  color: newGreyLightColor,
                                  borderRadius: BorderRadius.circular(8)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                child: TextUtils(
                                  text: item,
                                  style: TextStyles.subtitleMedium(
                                      color: primaryColor, size: 12),
                                ),
                              ),
                            ))
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        LoadingButton(
            busy: false,
            onPressed: () {
              UI.push(
                  context,
                  OfferDetailsScreen(
                    offer: offer,
                    hidePrice: true,
                  ));
            },
            text: translate(context, 'btn_learn_more'))
      ],
    );
  }
}
