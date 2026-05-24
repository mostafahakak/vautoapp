import 'package:async_redux/async_redux.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:volvo/business/auth/auth_selectors.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/business/volvo_data/volvo_data_actions.dart';
import 'package:volvo/data/models/car_models.dart';
import 'package:volvo/domain/data/car_model.dart';
import 'package:volvo/gen/assets.gen.dart';
import 'package:volvo/ui/buttons/loading_button.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/loading.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/config/ui.dart';
import 'package:volvo/ui/custom_app_bar/custom_app_bar.dart';
import 'package:volvo/ui/screens/auth_screens/add_car_details_screen/edit_car_details_screen.dart';
import 'package:volvo/ui/screens/auth_screens/choose_your_car_screen/choose_your_car_screen.dart';

class MyCarsScreen extends HookWidget {
  const MyCarsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dispatch = useDispatch();
    final userCars = useSelector<List<UserCarData>>(
        (state) => state.volvoData.userCars);
    final carModels = useSelector<List<CarModelData>>(
        (state) => state.volvoData.carModels);
    final accountVerified = useIsAccountVerified();

    useEffect(() {
      dispatch(FetchUserCarsAction());
      dispatch(FetchCarModelsAction());
      return null;
    }, const []);

    return Scaffold(
      appBar: CustomAppBar(
          title: translate(context, 'app_title_my_cars')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (userCars.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(40),
                  child: Center(child: LoadingWidget()),
                )
              else
                Column(
                  children: userCars.map((uc) {
                    final modelName = carModels
                            .where((m) => m.id == uc.carModel)
                            .map((m) => m.carModel)
                            .firstOrNull ??
                        translate(context, 'car_model_unknown');
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _UserCarDocumentsCard(
                        uc: uc,
                        modelName: modelName,
                      ),
                    );
                  }).toList(),
                ),
              const Gap(24),
              LoadingButton(
                  busy: false,
                  onPressed: () {
                    if (!accountVerified && userCars.length >= 1) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            translate(
                                context, 'snack_one_car_until_account_approved'),
                          ),
                        ),
                      );
                      return;
                    }
                    UI.push(context, const ChooseYourCarScreen());
                  },
                  text: translate(context, 'my_cars_add_new'))
            ],
          ),
        ),
      ),
    );
  }
}

/// Car image + name + model year (same layout as the former book-service card).
class _MyCarSummaryCard extends StatelessWidget {
  const _MyCarSummaryCard({
    required this.car,
    required this.modelYearLabel,
  });

  final CarModel car;
  final String modelYearLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: shadow1,
        borderRadius: BorderRadius.circular(20),
        color: whiteColor,
      ),
      child: Padding(
        padding: const EdgeInsets.all(22.0),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  car.image,
                  width: 150,
                  height: 100,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.directions_car, size: 80),
                ),
                const Gap(12),
                Expanded(child: TextUtils(text: car.name)),
              ],
            ),
            if (car.model.isNotEmpty)
              Row(
                children: [
                  TextUtils(
                    text: modelYearLabel,
                    style: TextStyles.bodyMedium(),
                  ),
                  TextUtils(
                    text: car.model,
                    style: TextStyles.captionMedium(),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _UserCarDocumentsCard extends HookWidget {
  final UserCarData uc;
  final String modelName;

  const _UserCarDocumentsCard({
    required this.uc,
    required this.modelName,
  });

  Future<void> _openUrl(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dispatch = useDispatch();
    final car = CarModel(
      name: modelName,
      model: uc.modelYear.toString(),
      image: Assets.frame13.path,
    );
    final hasDocs = uc.carRegistrationFrontUrl != null ||
        uc.carRegistrationBackUrl != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MyCarSummaryCard(
          car: car,
          modelYearLabel: translate(context, 'car_model_year_label'),
        ),
        const Gap(8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: whiteColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: greyLightColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextUtils(
                text: translate(context, 'my_car_documents_heading'),
                style: TextStyles.subtitleMedium(size: 14),
              ),
              const Gap(6),
              TextUtils(
                text: translate(context, 'my_car_plate_vin')
                    .replaceAll('{plate}', uc.plateNumber)
                    .replaceAll('{vin}', uc.chassisNumber),
                style: TextStyles.caption(size: 12),
              ),
              if (uc.isVerified && !uc.allowUserEdit)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: TextUtils(
                    text: translate(context, 'my_car_verified_locked'),
                    style: TextStyles.caption(size: 11, color: Colors.amber.shade900),
                  ),
                ),
              if (hasDocs) ...[
                const Gap(8),
                _DocLink(
                    label: translate(context, 'my_car_doc_reg_front'),
                    url: uc.carRegistrationFrontUrl,
                    onOpen: _openUrl),
                _DocLink(
                    label: translate(context, 'my_car_doc_reg_back'),
                    url: uc.carRegistrationBackUrl,
                    onOpen: _openUrl),
              ] else
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: TextUtils(
                    text: translate(context, 'my_car_no_doc_urls'),
                    style: TextStyles.caption(size: 11, color: secondryColor),
                  ),
                ),
              if (uc.canEditOrDelete) ...[
                const Gap(10),
                Row(
                  children: [
                    TextButton(
                      onPressed: () {
                        UI.push(context, EditCarDetailsScreen(car: uc));
                      },
                      child: TextUtils(
                        text: translate(context, 'my_car_edit'),
                        style: TextStyles.subtitleMedium(
                            size: 14, color: primaryColor),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: TextUtils(
                              text: translate(ctx, 'my_car_delete_title'),
                              style: TextStyles.h1Bold(size: 18),
                            ),
                            content: TextUtils(
                              text: translate(ctx, 'my_car_delete_body'),
                              style: TextStyles.bodyMedium(),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: Text(translate(ctx, 'my_car_delete_cancel')),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: Text(translate(ctx, 'my_car_delete_confirm')),
                              ),
                            ],
                          ),
                        );
                        if (ok == true && context.mounted) {
                          try {
                            await dispatch(DeleteUserCarAction(uc.id));
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    translate(context, 'my_car_deleted'),
                                  ),
                                ),
                              );
                            }
                          } on UserException catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('$e')),
                              );
                            }
                          }
                        }
                      },
                      child: TextUtils(
                        text: translate(context, 'my_car_delete'),
                        style: TextStyles.subtitleMedium(
                            size: 14, color: errorPrimaryColor),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DocLink extends StatelessWidget {
  final String label;
  final String? url;
  final Future<void> Function(String?) onOpen;

  const _DocLink({
    required this.label,
    required this.url,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final ok = url != null && url!.isNotEmpty;
    final line = ok
        ? translate(context, 'my_car_doc_open').replaceAll('{label}', label)
        : translate(context, 'my_car_doc_not_uploaded')
            .replaceAll('{label}', label);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: InkWell(
        onTap: ok ? () => onOpen(url) : null,
        child: Row(
          children: [
            Icon(
              ok ? Icons.link : Icons.link_off,
              size: 16,
              color: ok ? primaryColor : Colors.grey,
            ),
            const Gap(6),
            Expanded(
              child: TextUtils(
                text: line,
                style: TextStyles.caption(
                  size: 13,
                  color: ok ? primaryColor : secondryColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
