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
import 'package:volvo/ui/screens/accessories_screen/widgets/accessories_card_widget.dart';

String _accessoryCoverImage(AccessoryData a) {
  if (a.galleryUrls.isNotEmpty) return a.galleryUrls.first;
  if (a.imageUrl != null && a.imageUrl!.isNotEmpty) return a.imageUrl!;
  return Assets.offer1.path;
}

class AccessoriesScreen extends HookWidget {
  const AccessoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dispatch = useDispatch();
    final apiAccessories = useSelector<List<AccessoryData>>(
        (state) => state.volvoData.accessories);

    useEffect(() {
      dispatch(FetchAccessoriesAction());
      return null;
    }, const []);

    final displayAccessories = apiAccessories.isNotEmpty
        ? apiAccessories
            .map((a) => OfferModel(
                  name: a.title,
                  priceAfter: '',
                  priceBefore: '',
                  about: a.about,
                  image: _accessoryCoverImage(a),
                  gallery: List<String>.from(a.galleryUrls),
                  videoUrl: a.videoUrl ?? '',
                  compatibleWith: a.compatibleWith.map((c) => c.carModel).toList(),
                ))
            .toList()
        : _fallbackAccessories;

    return Scaffold(
      appBar: CustomAppBar(
          title: translate(context, 'app_title_accessories')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: apiAccessories.isEmpty
            ? Center(child: LoadingWidget())
            : GridView.builder(
                itemCount: displayAccessories.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 22.w / 20.h,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12),
                itemBuilder: (BuildContext context, int index) {
                  return AccessoriesCardWidget(
                    offer: displayAccessories[index],
                  );
                },
              ),
      ),
    );
  }
}

List<OfferModel> _fallbackAccessories = [
  OfferModel(
    image: Assets.offer1.path,
    priceAfter: "1,450",
    priceBefore: "2,450",
    name: "Door Mirror",
    about:
        "Intuitive, adjustable door mirrors enhanced with folding and auto-dimming and functions to enhance your driving experience.",
    compatibleWith: ["C300", "CX90", "CX93", "CX80", "CX910"],
  ),
  OfferModel(
    image: Assets.offer2.path,
    priceAfter: "2,450",
    priceBefore: "1,450",
    name: "Genuine Volvo XC90 Auto Dimming Door Mirror",
    about:
        "Intuitive, adjustable door mirrors enhanced with folding and auto-dimming and functions to enhance your driving experience.",
    compatibleWith: ["C300", "CX90", "CX93", "CX80", "CX910"],
  ),
  OfferModel(
    image: Assets.offer3.path,
    priceAfter: "2,000",
    priceBefore: "3,000",
    name: "Genuine Volvo XC90 Auto Dimming Door Mirror",
    about:
        "Intuitive, adjustable door mirrors enhanced with folding and auto-dimming and functions to enhance your driving experience.",
    compatibleWith: ["C300", "CX90", "CX93", "CX80", "CX910"],
  ),
];
