import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:volvo/ui/config/colors.dart';

class TextStyles {
  static h1Bold({Color? color, double? size}) => GoogleFonts.inter(
        fontSize: size ?? 26,
        color: color ?? primaryTextColor,
        fontWeight: FontWeight.w600,
      );
  static h2MediumBold({Color? color, double? size}) => GoogleFonts.inter(
        fontSize: size ?? 20,
        color: color ?? primaryTextColor,
        fontWeight: FontWeight.w600,
      );

  static h2Medium({Color? color, double? size}) => GoogleFonts.inter(
        fontSize: size ?? 26,
        color: color ?? primaryTextColor,
        fontWeight: FontWeight.w400,
      );

  static subtitleMedium({Color? color, double? size}) => GoogleFonts.inter(
        fontSize: size ?? 16,
        color: color ?? primaryTextColor,
        fontWeight: FontWeight.w500,
      );
  static h2small({Color? color, double? size}) => GoogleFonts.inter(
        fontSize: size ?? 15,
        color: color ?? primaryTextColor,
        fontWeight: FontWeight.w200,
      );
  static subtitleRegular({Color? color, double? size}) => GoogleFonts.inter(
        color: color ?? greyDarkColor,
        fontSize: size ?? 16,
        fontWeight: FontWeight.w400,
      );

  static bodyMedium({Color? color, double? size}) => GoogleFonts.inter(
        fontSize: size ?? 14,
        color: color ?? primaryTextColor,
        fontWeight: FontWeight.w500,
      );

  static bodyRegular({Color? color, double? size}) => GoogleFonts.inter(
        color: color ?? greyDarkColor,
        fontSize: size ?? 14,
        fontWeight: FontWeight.w400,
      );

  static captionRegular({Color? color, double? size}) => GoogleFonts.inter(
        color: color ?? greyDarkColor,
        fontSize: size ?? 12,
        fontWeight: FontWeight.w400,
      );

  static captionMedium({Color? color, double? size}) => GoogleFonts.inter(
        color: color ?? captionTextColor,
        fontSize: size ?? 12,
        fontWeight: FontWeight.w400,
      );
  static caption({Color? color, double? size}) => GoogleFonts.inter(
        color: color ?? greyDarkColor,
        fontSize: size ?? 10,
        fontWeight: FontWeight.w400,
      );
}
