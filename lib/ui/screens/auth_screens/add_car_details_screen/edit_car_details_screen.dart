import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gap/gap.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/business/volvo_data/volvo_data_actions.dart';
import 'package:volvo/data/datasources/remote/volvo_api_service.dart';
import 'package:volvo/data/injector.dart';
import 'package:volvo/data/models/car_models.dart';
import 'package:volvo/data/services/car_registration_storage_service.dart';
import 'package:volvo/data/utils/api_errors.dart';
import 'package:volvo/firebase_options.dart';
import 'package:volvo/ui/buttons/loading_button.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/custom_app_bar/custom_app_bar.dart';
import 'package:volvo/ui/screens/auth_screens/add_car_details_screen/vehicle_submit_errors.dart';
import 'package:volvo/ui/screens/auth_screens/add_car_details_screen/widgets/add_car_details_form_widget.dart';

class _EditVin17Validator extends Validator<dynamic> {
  const _EditVin17Validator();

  @override
  Map<String, dynamic>? validate(AbstractControl<dynamic> control) {
    final raw = control.value;
    if (raw == null) return {'required': true};
    final s = raw.toString().trim();
    if (s.isEmpty) return {'required': true};
    if (s.length != kVinLength) return {'vin17': true};
    return null;
  }
}

final editCarForm = FormGroup({
  'VIN': FormControl<String>(
    validators: [const _EditVin17Validator()],
  ),
  'PlateNumber': FormControl<String>(
    validators: [Validators.required],
  ),
});

class EditCarDetailsScreen extends HookWidget {
  final UserCarData car;

  const EditCarDetailsScreen({super.key, required this.car});

  @override
  Widget build(BuildContext context) {
    final dispatch = useDispatch();
    final isSubmitting = useState(false);
    final docs = useState(const VehicleDocumentPickers());
    final userId = useSelector((s) => s.auth.user?.id ?? 0);

    useEffect(() {
      editCarForm.control('VIN').value = car.chassisNumber;
      editCarForm.control('PlateNumber').value = car.plateNumber;
      return null;
    }, [car.id]);

    return Scaffold(
      appBar: CustomAppBar(title: translate(context, 'app_title_edit_car')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              AddCarDetailsFormWidget(
                formGroup: editCarForm,
                docs: docs.value,
                onDocsChanged: (d) => docs.value = d,
              ),
              Gap(14.h),
              LoadingButton(
                busy: isSubmitting.value,
                onPressed: () async {
                  editCarForm.markAllAsTouched();
                  if (editCarForm.invalid) return;

                  final vin =
                      (editCarForm.control('VIN').value as String).trim();
                  final plate =
                      (editCarForm.control('PlateNumber').value as String)
                          .trim();

                  final d = docs.value;
                  final hasFront = d.carRegistrationFront != null ||
                      (car.carRegistrationFrontUrl?.isNotEmpty ?? false);
                  final hasBack = d.carRegistrationBack != null ||
                      (car.carRegistrationBackUrl?.isNotEmpty ?? false);
                  if (!hasFront || !hasBack) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          translate(context, 'edit_car_docs_snack'),
                        ),
                      ),
                    );
                    return;
                  }

                  if (userId == 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text(translate(context, 'add_car_sign_in_snack')),
                      ),
                    );
                    return;
                  }

                  isSubmitting.value = true;
                  try {
                  final firebaseErrorMessage =
                      translate(context, 'add_car_firebase_error');
                  final docsMissingMsg =
                      translate(context, 'edit_car_docs_missing');
                  final storage = locator<CarRegistrationStorageService>();

                    String? carRegFrontUrl = car.carRegistrationFrontUrl;
                    String? carRegBackUrl = car.carRegistrationBackUrl;

                    if (d.carRegistrationFront != null) {
                      if (!kFirebaseStorageEnabled) {
                        throw Exception(firebaseErrorMessage);
                      }
                      carRegFrontUrl = await storage.uploadDocument(
                        file: File(d.carRegistrationFront!.path),
                        userId: userId,
                        documentType: 'car_reg_front',
                      );
                    }
                    if (d.carRegistrationBack != null) {
                      if (!kFirebaseStorageEnabled) {
                        throw Exception(firebaseErrorMessage);
                      }
                      carRegBackUrl = await storage.uploadDocument(
                        file: File(d.carRegistrationBack!.path),
                        userId: userId,
                        documentType: 'car_reg_back',
                      );
                    }

                    if (carRegFrontUrl == null ||
                        carRegFrontUrl.isEmpty ||
                        carRegBackUrl == null ||
                        carRegBackUrl.isEmpty) {
                      throw Exception(docsMissingMsg);
                    }

                    final api = locator<VolvoApiService>();
                    late Response<dynamic> response;
                    try {
                      response = await api.updateUserCar(
                        id: car.id,
                        carModel: car.carModel,
                        modelYear: car.modelYear,
                        chassisNumber: vin,
                        plateNumber: plate,
                        carRegistrationFrontUrl: carRegFrontUrl,
                        carRegistrationBackUrl: carRegBackUrl,
                        driverLicenseFrontUrl: car.driverLicenseFrontUrl,
                        driverLicenseBackUrl: car.driverLicenseBackUrl,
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
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content:
                              Text(translate(context, 'edit_car_saved')),
                        ),
                      );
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
                text: translate(context, 'edit_car_submit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
