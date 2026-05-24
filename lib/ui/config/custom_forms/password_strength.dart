import 'package:flutter/material.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/constant.dart';
import 'package:volvo/ui/config/text_utils.dart';

Widget passwordStrengthWidget(password, context) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      TextUtils(
        text: "Password Strength",
        style: Theme.of(context)
            .textTheme
            .titleSmall!
            .copyWith(color: greyDarkColor),
      ),
      // checkPasswordStrength(password, context),
    ],
  );
}
