import 'package:flutter/material.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/text_utils.dart';

class LoadingButton extends StatelessWidget {
  final bool busy;
  final bool bold;
  final double? width;
  final double? height;
  final double raduis;
  final double elevation;
  final String text;
  final TextStyle? textStyle;
  final Widget? child;
  /// If null, uses [primaryColor] at build time (loyalty theme).
  final Color? color;
  final EdgeInsets margin;
  final EdgeInsets padding;
  final Function onPressed;
  final Color textColor;

  const LoadingButton({
    Key? key,
    this.textStyle,
    required this.busy,
    this.child,
    required this.onPressed,
    required this.text,
    this.width,
    this.height,
    this.elevation = 0,
    this.raduis = 12,
    this.margin = const EdgeInsets.symmetric(vertical: 5),
    this.padding = const EdgeInsets.all(12),
    this.textColor = Colors.white,
    this.color,
    this.bold = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: MaterialButton(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(raduis)),
        elevation: elevation,
        hoverElevation: 0,
        focusElevation: 0,
        highlightElevation: elevation,
        minWidth: width,
        color: busy ? disabledPrimaryButtonColor : (color ?? primaryColor),
        height: height ?? 50,
        onPressed: () => busy ? null : onPressed(),
        child: Padding(
            padding: padding,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                busy
                    ? const Padding(
                        padding: EdgeInsets.only(right: 10),
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white70,
                          ),
                        ),
                      )
                    : const SizedBox(),
                TextUtils(
                  text: text,
                  style: textStyle ??
                      Theme.of(context).textTheme.labelLarge!.copyWith(
                          color: busy
                              ? disabledTextPrimaryButtonColor
                              : textColor),
                ),
              ],
            )),
      ),
    );
  }
}
