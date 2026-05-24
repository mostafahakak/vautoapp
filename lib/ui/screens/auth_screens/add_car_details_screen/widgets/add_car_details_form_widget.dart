import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/custom_forms/reactive_widgets.dart';
import 'package:volvo/ui/config/custom_forms/validator_messages.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';

const int kVinLength = 17;

class _Vin17Validator extends Validator<dynamic> {
  const _Vin17Validator();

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

final addCarForm = FormGroup({
  'VIN': FormControl<String>(
    validators: [const _Vin17Validator()],
  ),
  'PlateNumber': FormControl<String>(
    validators: [Validators.required],
  ),
});

class VehicleDocumentPickers {
  final XFile? carRegistrationFront;
  final XFile? carRegistrationBack;

  const VehicleDocumentPickers({
    this.carRegistrationFront,
    this.carRegistrationBack,
  });

  VehicleDocumentPickers copyWith({
    XFile? carRegistrationFront,
    XFile? carRegistrationBack,
  }) {
    return VehicleDocumentPickers(
      carRegistrationFront: carRegistrationFront ?? this.carRegistrationFront,
      carRegistrationBack: carRegistrationBack ?? this.carRegistrationBack,
    );
  }
}

class AddCarDetailsFormWidget extends HookWidget {
  final VehicleDocumentPickers docs;
  final void Function(VehicleDocumentPickers docs) onDocsChanged;
  /// When editing a vehicle, pass a dedicated [formGroup] so the add flow keeps its own form.
  final FormGroup? formGroup;

  const AddCarDetailsFormWidget({
    super.key,
    this.formGroup,
    required this.docs,
    required this.onDocsChanged,
  });

  FormGroup get _form => formGroup ?? addCarForm;

  Future<ImageSource?> _chooseImageSource(BuildContext context) {
    return showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(translate(context, 'add_car_pick_camera')),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(translate(context, 'add_car_pick_gallery')),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pick(
    BuildContext context,
    VehicleDocumentPickers Function(VehicleDocumentPickers, XFile) apply,
  ) async {
    final source = await _chooseImageSource(context);
    if (source == null || !context.mounted) return;

    final file = await ImagePicker().pickImage(
      source: source,
      imageQuality: 85,
    );
    if (file == null) return;
    onDocsChanged(apply(docs, file));
  }

  @override
  Widget build(BuildContext context) {
    final vinValidationMessages = {
      ...?constValidationMessages,
      'required': (Object e) => translate(context, 'add_car_vin_required'),
      'vin17': (Object e) => translate(context, 'add_car_vin_length'),
    };

    return ReactiveForm(
      formGroup: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReactiveField(
            type: ReactiveFields.TEXT,
            controllerName: "VIN",
            label: translate(context, 'add_car_vin_label'),
            validationMesseges: vinValidationMessages,
            keyboardType: TextInputType.text,
            inputFormatters: [LengthLimitingTextInputFormatter(kVinLength)],
          ),
          TextUtils(
            text: translate(context, 'add_car_vin_hint'),
            style: TextStyles.caption(size: 12),
          ),
          const Gap(18),
          Center(
            child: TextUtils(
              text: translate(context, 'add_car_and'),
              style: TextStyles.subtitleMedium(size: 16, color: primaryColor),
            ),
          ),
          const Gap(18),
          ReactiveField(
            type: ReactiveFields.TEXT,
            controllerName: "PlateNumber",
            label: translate(context, 'add_car_plate_label'),
          ),
          TextUtils(
            text: translate(context, 'add_car_plate_hint'),
            style: TextStyles.caption(size: 12),
          ),
          const Gap(28),
          TextUtils(
            text: translate(context, 'add_car_documents_heading'),
            style: TextStyles.subtitleMedium(size: 16, color: secondryColor),
          ),
          const Gap(12),
          _DocumentTile(
            label: translate(context, 'add_car_doc_reg_front'),
            file: docs.carRegistrationFront,
            onTap: () => _pick(
                  context,
                  (d, f) => d.copyWith(carRegistrationFront: f),
                ),
          ),
          const Gap(10),
          _DocumentTile(
            label: translate(context, 'add_car_doc_reg_back'),
            file: docs.carRegistrationBack,
            onTap: () => _pick(
                  context,
                  (d, f) => d.copyWith(carRegistrationBack: f),
                ),
          ),
        ],
      ),
    );
  }
}

class _DocumentTile extends StatelessWidget {
  final String label;
  final XFile? file;
  final VoidCallback onTap;

  const _DocumentTile({
    required this.label,
    required this.file,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            boxShadow: shadow1,
            borderRadius: BorderRadius.circular(12),
            color: whiteColor,
          ),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text("*",
                        style: TextStyles.bodyMedium(
                          size: 16,
                          color: rejectedColor.primary,
                        )),
                    const Gap(6),
                    Expanded(
                      child: TextUtils(
                        text: label,
                        style: TextStyles.bodyMedium(
                            color: secondryColor, size: 15),
                      ),
                    ),
                    Icon(
                      file == null
                          ? Icons.add_photo_alternate_outlined
                          : Icons.check_circle,
                      color: file == null ? Colors.black45 : Colors.green,
                      size: 22,
                    ),
                  ],
                ),
                if (file != null) ...[
                  const Gap(8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(file!.path),
                      height: 100,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
