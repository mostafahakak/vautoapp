import 'package:flutter/material.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/custom_forms/reactive_widgets.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';

InputDecoration customInputDecoration({
  suffixIcon,
  hoverColor,
  borderColor,
  icon,
  label,
  labelStyle,
  context,
  hintColor,
  hint,
  fillColor,
  filled,
  onTap,
  secure,
  type,
}) {
  return InputDecoration(
    hoverColor: hoverColor ?? Colors.white,
    enabledBorder: outlineInputBorderCustom(borderColor: greyLightColor),
    focusedBorder: outlineInputBorderCustom(borderColor: primaryColor),
    errorBorder: outlineInputBorderCustom(borderColor: errorPrimaryColor),
    border: outlineInputBorderCustom(borderColor: secondryColor),
    suffixIcon: type == ReactiveFields.PASSWORD
        ? InkWell(
            onTap: onTap,
            child: Icon(
              secure! ? Icons.visibility : Icons.visibility_off,
              color: greyDarkColor,
            ),
          )
        : null,
    prefixIcon: icon,
    // label: TextUtils(
    //   text: label,
    //   style: labelStyle ??
    //       TextStyles.bodyRegular(size: 14, color: Color(0xFF88889D)),
    // ),

    labelStyle: labelStyle ?? TextStyles.bodyRegular(color: Color(0xFF88889D)),
    hintStyle: TextStyle(color: hintColor ?? Colors.white.withOpacity(0.3)),
    hintText: label,
    fillColor: fillColor,
    filled: filled,
  );
}

OutlineInputBorder outlineInputBorderCustom({Color? borderColor}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(12.0),
    borderSide: BorderSide(
      color: borderColor ?? secondryColor,
    ),
  );
}
