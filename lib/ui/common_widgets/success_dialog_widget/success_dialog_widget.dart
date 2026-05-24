import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:volvo/gen/assets.gen.dart';
import 'package:volvo/ui/buttons/loading_button.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/text_utils.dart';

class SuccessDialogWidget extends HookWidget {
  SuccessDialogWidget({
    Key? key,
    required this.title,
    required this.voidCallbackAction,
    required this.confirmButton,
    this.confirmColor,
    this.content,
  }) : super(key: key);

  Function voidCallbackAction;
  String title;
  String confirmButton;
  Color? confirmColor;
  String? content;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: whiteColor,
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(Assets.tickCircle.path),
            Gap(12),
            TextUtils(
              text: title,
              truncate: false,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall!
                  .copyWith(fontSize: 18),
            ),
            Gap(12),
            TextUtils(
              text: content ??
                  "Are you sure you want to delete your account? This action is permanent and cannot be undone. You will lose access to all content, data, and features associated with your iometer account",
              truncate: false,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium!
                  .copyWith(fontSize: 14),
            ),
            Gap(12),
            LoadingButton(
                busy: false,
                onPressed: () {
                  voidCallbackAction();
                },
                text: "Done")
          ],
        ),
      ),
    );
  }
}
