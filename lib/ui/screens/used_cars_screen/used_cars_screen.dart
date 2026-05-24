import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/business/volvo_data/volvo_data_actions.dart';
import 'package:volvo/data/models/service_models.dart';
import 'package:volvo/domain/data/car_model.dart';
import 'package:volvo/gen/assets.gen.dart';
import 'package:volvo/ui/config/loading.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/custom_app_bar/custom_app_bar.dart';
import 'package:volvo/ui/screens/used_cars_screen/widgets/car_card_widget.dart';

class UsedCarsScreen extends HookWidget {
  const UsedCarsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dispatch = useDispatch();
    final apiUsedCars = useSelector<List<UsedCarData>>(
        (state) => state.volvoData.usedCars);

    useEffect(() {
      dispatch(FetchUsedCarsAction());
      return null;
    }, const []);

    final displayCars = apiUsedCars.isNotEmpty
        ? apiUsedCars
            .map((uc) => CarModel(
                  name: uc.title,
                  price: uc.price.toString(),
                  about: uc.description,
                  image: uc.images.isNotEmpty ? uc.images.first.image : Assets.frame13.path,
                  images: uc.images.map((i) => i.image).toList(),
                ))
            .toList()
        : cars;

    return Scaffold(
      appBar: CustomAppBar(
          title: translate(context, 'app_title_used_cars')),
      body: apiUsedCars.isEmpty
          ? Center(child: LoadingWidget())
          : ListView.builder(
              itemCount: displayCars.length,
              itemBuilder: (context, index) => CarCardWidget(
                car: displayCars[index],
              ),
            ),
    );
  }
}

List<CarModel> cars = [
  CarModel(
    image: Assets.frame13.path,
    price: "1,450,000",
    name: "Volvo XC90",
    model: "2020",
    images: [
      Assets.frame13.path,
      Assets.image5RemovebgPreview1.path,
      Assets.frame13.path,
      Assets.image5RemovebgPreview1.path,
    ],
    about:
        "Intuitive, adjustable door mirrors enhanced with folding and auto-dimming and functions to enhance your driving experience.",
    carAspects: [
      "17.2 mile/liter",
      "1969 cc",
      "Twin Turbo Petrol Engine",
      "Multi-function Steering Wheel",
      "640Nm@1740rpm",
      "7 Seats",
    ],
  ),
  CarModel(
    image: Assets.frame13.path,
    price: "1,800,000",
    name: "Volvo XC90 T8 SUV",
    model: "2022",
    images: [
      Assets.frame13.path,
      Assets.image5RemovebgPreview1.path,
      Assets.frame13.path,
      Assets.image5RemovebgPreview1.path,
    ],
    about:
        "Intuitive, adjustable door mirrors enhanced with folding and auto-dimming and functions to enhance your driving experience.",
    carAspects: [
      "17.2 mile/liter",
      "1969 cc",
      "Twin Turbo Petrol Engine",
      "Multi-function Steering Wheel",
      "640Nm@1740rpm",
      "7 Seats",
    ],
  ),
];
