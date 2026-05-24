import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gap/gap.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/business/volvo_data/volvo_data_actions.dart';
import 'package:volvo/data/datasources/remote/volvo_api_service.dart';
import 'package:volvo/data/injector.dart';
import 'package:volvo/data/services/car_registration_storage_service.dart';
import 'package:volvo/data/utils/api_errors.dart';
import 'package:volvo/firebase_options.dart';
import 'package:volvo/ui/buttons/loading_button.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/ui.dart';
import 'package:volvo/ui/custom_app_bar/custom_app_bar.dart';
import 'package:volvo/ui/screens/auth_screens/add_car_details_screen/vehicle_submit_errors.dart';
import 'package:volvo/ui/screens/auth_screens/add_car_details_screen/widgets/add_car_details_form_widget.dart';
import 'package:volvo/ui/screens/auth_screens/choose_your_car_screen/widgets/choose_car_dropdown_widget.dart'
    show kCarModelYearEnd;
import 'package:volvo/ui/screens/home_screen/home_screen.dart';

class AddCarDetailsScreen extends HookWidget {
  final int? carModelId;
  final int modelYear;

  const AddCarDetailsScreen({
    super.key,
    this.carModelId,
    this.modelYear = kCarModelYearEnd,
  });

  @override
  Widget build(BuildContext context) {
    final dispatch = useDispatch();
    final isSubmitting = useState(false);
    final docs = useState(const VehicleDocumentPickers());
    final userId = useSelector((s) => s.auth.user?.id ?? 0);

    return Scaffold(
      appBar: CustomAppBar(
          title: translate(context, 'app_title_car_details')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(children: [
            AddCarDetailsFormWidget(
              docs: docs.value,
              onDocsChanged: (d) => docs.value = d,
            ),
            Gap(14.h),
            LoadingButton(
              busy: isSubmitting.value,
              onPressed: () async {
                if (carModelId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(
                            translate(context, 'add_car_select_model_snack'))),
                  );
                  return;
                }

                addCarForm.markAllAsTouched();
                if (addCarForm.invalid) return;

                final vin = (addCarForm.control('VIN').value as String).trim();
                final plate = (addCarForm.control('PlateNumber').value as String)
                    .trim();

                final d = docs.value;
                if (d.carRegistrationFront == null ||
                    d.carRegistrationBack == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        translate(context, 'add_car_photos_snack'),
                      ),
                    ),
                  );
                  return;
                }

                if (userId == 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content:
                            Text(translate(context, 'add_car_sign_in_snack'))),
                  );
                  return;
                }

                isSubmitting.value = true;
                try {
                  final firebaseErrorMessage =
                      translate(context, 'add_car_firebase_error');
                  final storage = locator<CarRegistrationStorageService>();

                  String? carRegFrontUrl;
                  String? carRegBackUrl;

                  if (kFirebaseStorageEnabled) {
                    final urls = await Future.wait([
                      storage.uploadDocument(
                        file: File(d.carRegistrationFront!.path),
                        userId: userId,
                        documentType: 'car_reg_front',
                      ),
                      storage.uploadDocument(
                        file: File(d.carRegistrationBack!.path),
                        userId: userId,
                        documentType: 'car_reg_back',
                      ),
                    ]);
                    carRegFrontUrl = urls[0];
                    carRegBackUrl = urls[1];
                    if (carRegFrontUrl == null || carRegBackUrl == null) {
                      throw Exception(firebaseErrorMessage);
                    }
                  }

                  final api = locator<VolvoApiService>();
                  late Response<dynamic> response;
                  try {
                    response = await api.addUserCar(
                      carModel: carModelId!,
                      modelYear: modelYear,
                      chassisNumber: vin,
                      plateNumber: plate,
                      carRegistrationFrontUrl: carRegFrontUrl,
                      carRegistrationBackUrl: carRegBackUrl,
                      driverLicenseFrontUrl: null,
                      driverLicenseBackUrl: null,
                    );
                  } on DioError catch (e) {
                    if (!context.mounted) return;
                    final raw = parseDjangoRestError(
                      e.response?.data,
                      fallback: translate(context, 'add_car_failed')
                          .replaceAll('{e}', ''),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          localizedVehicleConflictMessage(context, raw),
                        ),
                        backgroundColor: errorPrimaryColor,
                      ),
                    );
                    return;
                  }

                  final code = response.statusCode;
                  final ok = code != null && code >= 200 && code < 300;
                  if (!ok) {
                    if (!context.mounted) return;
                    final raw = parseDjangoRestError(
                      response.data,
                      fallback: translate(context, 'add_car_failed')
                          .replaceAll('{e}', ''),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          localizedVehicleConflictMessage(context, raw),
                        ),
                        backgroundColor: errorPrimaryColor,
                      ),
                    );
                    return;
                  }

                  await dispatch(FetchUserCarsAction());
                  if (context.mounted) {
                    UI.successDialog(context);
                    Future.delayed(const Duration(seconds: 2), () {
                      if (context.mounted) {
                        UI.pushReplaceAll(context, const HomeScreen());
                      }
                    });
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(translate(context, 'add_car_failed')
                            .replaceAll('{e}', '$e')),
                        backgroundColor: errorPrimaryColor,
                      ),
                    );
                  }
                } finally {
                  isSubmitting.value = false;
                }
              },
              text: translate(context, 'add_car_submit'),
            )
          ]),
        ),
      ),
    );
  }
}
