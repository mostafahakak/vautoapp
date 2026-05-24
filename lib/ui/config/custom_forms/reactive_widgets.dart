import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:volvo/data/models/service_models.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/custom_forms/input_decoration.dart';
import 'package:volvo/ui/config/custom_forms/validator_messages.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/utils/locale_text.dart';

enum ReactiveFields {
  TEXT,
  PASSWORD,
  DROP_DOWN,
  DATE_PICKER_FIELD,
  TIME_PICKER_FIELD,
  // CHECKBOX_LISTTILE,
  // RADIO_LISTTILE,
}

class ReactiveField extends StatelessWidget {
  final ReactiveFields type;
  final String controllerName;
  final String? label;
  final int? maxLines;
  final Color? hoverColor;
  final double? width;
  final TextInputAction? textInputAction;
  final Map<String, String Function(Object)>? validationMesseges;
  final TextInputType? keyboardType;
  final InputDecoration? decoration;
  final String? hint, radioTitle, radioVal;
  final Color? borderColor, hintColor, textColor, fillColor, enabledBorderColor;
  final bool? secure, autoFocus, filled;
  final bool readOnly;
  final List<dynamic>? itemList;
  final BuildContext? context;
  final VoidCallback? onTap;
  final VoidCallback? onSubmitted;
  final VoidCallback? onPickDate;
  final Function? onChanged;
  final TextStyle? labelStyle;
  final Widget? icon, suffixIcon;
  final Function? function;
  final List<TextInputFormatter>? inputFormatters;
  final DateTime? firstDate, lastDate;
  final Iterable<String>? autofillHints;
  const ReactiveField({
    super.key,
    required this.type,
    this.inputFormatters,
    this.onChanged,
    this.onPickDate,
    required this.controllerName,
    this.label,
    this.validationMesseges,
    this.hint,
    this.firstDate,
    this.lastDate,
    this.labelStyle,
    this.onSubmitted,
    this.function,
    this.hoverColor,
    this.autofillHints,
    this.width = double.infinity,
    this.keyboardType = TextInputType.emailAddress,
    this.secure = false,
    this.autoFocus = false,
    this.readOnly = false,
    this.icon,
    this.suffixIcon,
    this.onTap,
    this.textInputAction,
    this.radioTitle = '',
    this.borderColor = greyDarkColor,
    this.hintColor = greyDarkColor,
    this.textColor = Colors.black,
    this.fillColor = Colors.transparent,
    this.enabledBorderColor = Colors.white,
    this.maxLines = 1,
    this.filled = false,
    this.radioVal = '',
    this.itemList,
    this.context,
    this.decoration,
  });

  @override
  Widget build(BuildContext context) {
    TextEditingController controller = TextEditingController();
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 8,
      ),
      child: SizedBox(
        width: width,
        child: buildReactiveField(context, controller),
      ),
    );
  }

  buildReactiveField(context, controller) {
    Map<String, String Function(Object)>? validationM =
        validationMesseges ?? constValidationMessages;

    switch (type) {
      case ReactiveFields.TEXT:
        return ReactiveTextField(
          autofillHints: autofillHints,

          // toolbarOptions: const ToolbarOptions(
          //   selectAll: true,
          //   copy: true,
          //   cut: true,
          //   paste: true,
          // ),
          formControlName: controllerName,
          validationMessages: validationM,
          keyboardType: keyboardType,
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
                color: textColor,
              ),
          textInputAction: textInputAction,
          maxLines: maxLines,
          autocorrect: false,
          inputFormatters: inputFormatters,
          textCapitalization: TextCapitalization.sentences,
          decoration: decoration ??
              customInputDecoration(
                  borderColor: borderColor,
                  context: context,
                  fillColor: fillColor,
                  filled: filled,
                  hint: hint,
                  hintColor: hintColor,
                  hoverColor: hoverColor,
                  icon: icon,
                  label: label,
                  labelStyle: labelStyle,
                  suffixIcon: suffixIcon,
                  onTap: onTap,
                  secure: secure,
                  type: type),
          autofocus: autoFocus!,
          readOnly: readOnly,
          scribbleEnabled: readOnly,
          obscureText: secure!,
        );
      case ReactiveFields.PASSWORD:
        return ReactiveTextField(
          autofillHints: autofillHints,
          formControlName: controllerName,
          textInputAction: textInputAction,
          validationMessages: validationM,
          keyboardType: TextInputType.visiblePassword,
          style: TextStyle(color: textColor),
          decoration: decoration ??
              customInputDecoration(
                  type: type,
                  borderColor: borderColor,
                  context: context,
                  fillColor: fillColor,
                  filled: filled,
                  hint: hint,
                  hintColor: hintColor,
                  hoverColor: hoverColor,
                  icon: icon,
                  label: label,
                  labelStyle: labelStyle,
                  suffixIcon: suffixIcon,
                  onTap: onTap,
                  secure: secure),
          controller: controller,
          autofocus: autoFocus!,
          readOnly: readOnly,
          obscureText: secure!,
        );
      case ReactiveFields.DROP_DOWN:
        return ReactiveDropdownField<dynamic>(
          hint: Text(hint ?? ""),
          items: itemList!
              .map((item) => DropdownMenuItem<dynamic>(
                    value: item.service.toString(),
                    child: Text(
                      item.service is ServiceData
                          ? localizedEnAr(
                              context,
                              (item.service as ServiceData).name,
                              (item.service as ServiceData).nameAr,
                            )
                          : item.service.name.toString(),
                      style: const TextStyle(color: Colors.black, fontSize: 16),
                    ),
                  ))
              .toList(),
          style: const TextStyle(color: Colors.black),
          icon: const Icon(
            Icons.arrow_drop_down_rounded,
          ),
          decoration: decoration ??
              InputDecoration(
                filled: filled,
                fillColor: fillColor,
                focusedErrorBorder:
                    outlineInputBorderCustom(borderColor: errorPrimaryColor),
                enabledBorder:
                    outlineInputBorderCustom(borderColor: greyLightColor),
                focusedBorder:
                    outlineInputBorderCustom(borderColor: primaryColor),
                errorBorder:
                    outlineInputBorderCustom(borderColor: errorPrimaryColor),
                border: outlineInputBorderCustom(borderColor: secondryColor),
                labelText: label,
                hintText: hint,
                labelStyle: TextStyle(color: textColor),
                hintStyle: TextStyle(color: hintColor),
              ),
          readOnly: readOnly,
          formControlName: controllerName,
          // style: TextStyle(color: textColor),
        );
      case ReactiveFields.DATE_PICKER_FIELD:
        return ReactiveTextField(
          formControlName: controllerName,
          readOnly: true,
          decoration: InputDecoration(
            // labelText: label,
            filled: filled,
            fillColor: fillColor,
            focusedErrorBorder:
                outlineInputBorderCustom(borderColor: errorPrimaryColor),
            enabledBorder:
                outlineInputBorderCustom(borderColor: greyLightColor),
            focusedBorder: outlineInputBorderCustom(borderColor: primaryColor),
            errorBorder:
                outlineInputBorderCustom(borderColor: errorPrimaryColor),
            border: outlineInputBorderCustom(borderColor: secondryColor),
            hintText: translate(context, hint!),
            // labelStyle: TextStyle(color: textColor),
            hintStyle: TextStyle(color: hintColor),
            suffixIcon: ReactiveDatePicker(
              formControlName: controllerName,
              initialEntryMode: DatePickerEntryMode.calendarOnly,
              initialDate: firstDate ?? DateTime.now(),
              firstDate: firstDate ?? DateTime.now(),
              lastDate: DateTime.parse('2080-01-16'),
              builder: (context, picker, child) {
                return IconButton(
                  onPressed: onPickDate,
                  icon: const Icon(Icons.date_range),
                );
              },
            ),
          ),
        );
      case ReactiveFields.TIME_PICKER_FIELD:
        return ReactiveTextField(
          formControlName: controllerName,
          readOnly: true,
          decoration: InputDecoration(
            // labelText: label,
            filled: filled,
            fillColor: fillColor,
            focusedErrorBorder:
                outlineInputBorderCustom(borderColor: errorPrimaryColor),
            enabledBorder:
                outlineInputBorderCustom(borderColor: greyLightColor),
            focusedBorder: outlineInputBorderCustom(borderColor: primaryColor),
            errorBorder:
                outlineInputBorderCustom(borderColor: errorPrimaryColor),
            border: outlineInputBorderCustom(borderColor: secondryColor),
            hintText: translate(context, label ?? ''),
            // labelStyle: TextStyle(color: textColor),
            hintStyle: TextStyle(color: hintColor),
            suffixIcon: ReactiveTimePicker(
              formControlName: controllerName,
              minuteLabelText: "",
              builder: (context, picker, child) {
                return IconButton(
                  onPressed: picker.showPicker,
                  icon: const Icon(Icons.access_time_outlined),
                );
              },
            ),
          ),
        );
    }
  }
}
