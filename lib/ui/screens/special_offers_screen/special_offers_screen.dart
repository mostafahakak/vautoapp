import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/business/volvo_data/volvo_data_actions.dart';
import 'package:volvo/data/models/service_models.dart';
import 'package:volvo/domain/data/offer_model.dart';
import 'package:volvo/gen/assets.gen.dart';
import 'package:volvo/ui/config/loading.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/custom_app_bar/custom_app_bar.dart';
import 'package:volvo/ui/screens/special_offers_screen/widgets/offer_card_widget.dart';

String _offerCoverImage(AccessoryData o) {
  if (o.galleryUrls.isNotEmpty) return o.galleryUrls.first;
  if (o.imageUrl != null && o.imageUrl!.isNotEmpty) return o.imageUrl!;
  return Assets.offer1.path;
}

class SpecialOffersScreen extends HookWidget {
  const SpecialOffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dispatch = useDispatch();
    final apiOffers = useSelector<List<AccessoryData>>(
        (state) => state.volvoData.offers);

    useEffect(() {
      dispatch(FetchOffersAction());
      return null;
    }, const []);

    final displayOffers = apiOffers.isNotEmpty
        ? apiOffers
            .map((o) => OfferModel(
                  name: o.title,
                  priceAfter: o.priceAfter != null
                      ? o.priceAfter!.toStringAsFixed(0)
                      : '',
                  priceBefore: o.price != null ? o.price.toString() : '',
                  discount: o.discount,
                  about: o.about,
                  image: _offerCoverImage(o),
                  gallery: List<String>.from(o.galleryUrls),
                  videoUrl: o.videoUrl ?? '',
                  compatibleWith: o.compatibleWith.map((c) => c.carModel).toList(),
                ))
            .toList()
        : _fallbackOffers;

    return Scaffold(
      appBar: CustomAppBar(
          title: translate(context, 'app_title_special_offers')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: apiOffers.isEmpty
            ? Center(child: LoadingWidget())
            : GridView.builder(
                itemCount: displayOffers.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 22.w / 20.h,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12),
                itemBuilder: (BuildContext context, int index) {
                  return OfferCardWidget(
                    offer: displayOffers[index],
                  );
                },
              ),
      ),
    );
  }
}

List<OfferModel> _fallbackOffers = [
  OfferModel(
    image: Assets.offer1.path,
    priceAfter: "1,450",
    priceBefore: "2,450",
    discount: 41,
    name: "Door Mirror",
    about:
        "Intuitive, adjustable door mirrors enhanced with folding and auto-dimming and functions to enhance your driving experience.",
    compatibleWith: ["C300", "CX90", "CX93", "CX80", "CX910"],
  ),
  OfferModel(
    image: Assets.offer2.path,
    priceAfter: "2,450",
    priceBefore: "1,450",
    discount: 15,
    name: "Genuine Volvo XC90 Auto Dimming Door Mirror",
    about:
        "Intuitive, adjustable door mirrors enhanced with folding and auto-dimming and functions to enhance your driving experience.",
    compatibleWith: ["C300", "CX90", "CX93", "CX80", "CX910"],
  ),
  OfferModel(
    image: Assets.offer3.path,
    priceAfter: "2,000",
    priceBefore: "3,000",
    discount: 33,
    name: "Genuine Volvo XC90 Auto Dimming Door Mirror",
    about:
        "Intuitive, adjustable door mirrors enhanced with folding and auto-dimming and functions to enhance your driving experience.",
    compatibleWith: ["C300", "CX90", "CX93", "CX80", "CX910"],
  ),
];
