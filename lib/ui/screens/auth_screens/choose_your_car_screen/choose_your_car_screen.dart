import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:volvo/business/auth/auth_selectors.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/business/volvo_data/volvo_data_actions.dart';
import 'package:volvo/data/models/car_models.dart';
import 'package:volvo/domain/data/car_model.dart';
import 'package:volvo/gen/assets.gen.dart';
import 'package:volvo/ui/buttons/loading_button.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/config/ui.dart';
import 'package:volvo/ui/custom_app_bar/custom_app_bar.dart';
import 'package:volvo/ui/screens/auth_screens/add_car_details_screen/add_car_details_screen.dart';
import 'package:volvo/ui/screens/auth_screens/choose_your_car_screen/widgets/cars_list_scroll_widget.dart';
import 'package:volvo/ui/screens/auth_screens/choose_your_car_screen/widgets/choose_car_dropdown_widget.dart'
    show ChooceCardDropDownWidget, carModelYearDropdownValues, kCarModelYearEnd, kCarModelYearStart;

String _formatYearRange(CarModelData m) {
  final yf = m.yearFrom ?? kCarModelYearStart;
  final yt = m.yearTo ?? kCarModelYearEnd;
  return '$yf – $yt';
}

class ChooseYourCarScreen extends HookWidget {
  const ChooseYourCarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accountVerified = useIsAccountVerified();

    final dropdownvalue = useState('$kCarModelYearEnd');
    final pageController =
        usePageController(initialPage: 0, viewportFraction: 1.1);
    final selectedCarIndex = useState(0);
    final dispatch = useDispatch();

    final apiCarModels = useSelector<List<CarModelData>>(
        (state) => state.volvoData.carModels);

    useEffect(() {
      dispatch(FetchCarModelsAction());
      return null;
    }, const []);

    useEffect(() {
      if (apiCarModels.isEmpty) return null;
      final idx = selectedCarIndex.value.clamp(0, apiCarModels.length - 1);
      final m = apiCarModels[idx];
      final years = carModelYearDropdownValues(
        yearFrom: m.yearFrom,
        yearTo: m.yearTo,
      );
      if (!years.contains(dropdownvalue.value)) {
        dropdownvalue.value = years.first;
      }
      return null;
    }, [selectedCarIndex.value, apiCarModels]);

    final displayCars = apiCarModels
        .map((m) {
          final hasRemoteImage =
              m.image != null && m.image!.trim().isNotEmpty;
          return CarModel(
            name: m.carModel,
            model: m.modelType?.trim() ?? '',
            about: m.details?.trim() ?? '',
            image: hasRemoteImage ? m.image! : Assets.frame13.path,
          );
        })
        .toList();

    final carouselIdx = apiCarModels.isEmpty
        ? 0
        : selectedCarIndex.value.clamp(0, apiCarModels.length - 1);
    final selectedApiModel =
        apiCarModels.isEmpty ? null : apiCarModels[carouselIdx];

    return Scaffold(
      appBar: CustomAppBar(
          title: translate(context, 'app_title_choose_car')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (!accountVerified) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextUtils(
                  truncate: false,
                  text: translate(
                      context, 'choose_car_pending_account_note'),
                  style: TextStyles.captionMedium(size: 12),
                ),
              ),
              const Gap(16),
            ],
            const Gap(16),
            TextUtils(
              text: 'choose_car_model_heading',
              style: TextStyles.h1Bold(size: 16),
            ),
            const Gap(16),
            if (displayCars.isEmpty) ...[
              TextUtils(
                text: 'choose_car_no_models',
                style: TextStyles.bodyMedium(size: 14),
              ),
              const Gap(16),
              LoadingButton(
                busy: false,
                onPressed: () => dispatch(FetchCarModelsAction()),
                text: 'btn_retry',
              ),
            ] else ...[
              CarsListScrollWidget(
                pageController: pageController,
                cars: displayCars,
                onPageChanged: (i) => selectedCarIndex.value = i,
              ),
              if (selectedApiModel != null) ...[
                const Gap(20),
                Text(
                  selectedApiModel.carModel,
                  style: TextStyles.h1Bold(size: 18),
                ),
                if (selectedApiModel.modelType != null &&
                    selectedApiModel.modelType!.trim().isNotEmpty) ...[
                  const Gap(6),
                  Text(
                    '${translate(context, 'choose_car_type_label')}: ${selectedApiModel.modelType!.trim()}',
                    style: TextStyles.bodyMedium(size: 14),
                  ),
                ],
                const Gap(8),
                Text(
                  '${translate(context, 'choose_car_years')}: ${_formatYearRange(selectedApiModel)}',
                  style: TextStyles.bodyMedium(size: 14),
                ),
                if (selectedApiModel.details != null &&
                    selectedApiModel.details!.trim().isNotEmpty) ...[
                  const Gap(12),
                  Text(
                    selectedApiModel.details!.trim(),
                    style: TextStyles.bodyMedium(size: 13),
                  ),
                ],
              ],
              const Gap(20),
              TextUtils(
                text: 'choose_car_model_year',
                style: TextStyles.h1Bold(size: 16),
              ),
              const Gap(8),
              ChooceCardDropDownWidget(
                dropdownvalue: dropdownvalue,
                yearFrom: selectedApiModel?.yearFrom,
                yearTo: selectedApiModel?.yearTo,
              ),
            ],
            if (apiCarModels.isNotEmpty) ...[
              const Gap(24),
              LoadingButton(
                busy: false,
                onPressed: () {
                  if (apiCarModels.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          translate(
                              context, 'choose_car_wait_models_snack'),
                        ),
                      ),
                    );
                    return;
                  }
                  final idx =
                      selectedCarIndex.value.clamp(0, apiCarModels.length - 1);
                  final selectedModel = apiCarModels[idx];
                  UI.push(
                    context,
                    AddCarDetailsScreen(
                      carModelId: selectedModel.id,
                      modelYear: int.tryParse(dropdownvalue.value) ?? 2023,
                    ),
                  );
                },
                text: 'choose_car_next',
              ),
            ],
          ]),
        ),
      ),
    );
  }
}
