import 'package:flutter/material.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';

class TextUtils extends StatelessWidget {
  final String? text;
  final String? changedText;
  final bool truncate;
  @override
  final TextStyle? style;
  @override
  final TextAlign? textAlign;
  final double? width;
  final bool? translateNumber;
  const TextUtils({
    super.key,
    this.text,
    this.changedText,
    this.style,
    this.width,
    this.translateNumber = false,
    this.truncate = true,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Text(
        translate(context, text!) ?? 'text',
        overflow: truncate ? TextOverflow.ellipsis : null,
        softWrap: !truncate,
        style: style ?? Theme.of(context).textTheme.titleSmall,
        textAlign: textAlign,
      ),
    );
  }
}
