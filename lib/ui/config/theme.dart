import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:volvo/ui/config/colors.dart';

class AppTheme {
  AppTheme._();

  static const Color appBackgroundColor = backGroundColor;
  static const Color appBackgroundColorDark = blackColor;
  static const Color unSelectedTabBackgroundColor = greyLightColor;
  static const Color shadowColor = Color(0x290f4c9d);
  static const Color appGreen = Color(0xFF43bb9a);
  static const Color appRed = Color(0xFFbb4343);
  static const Color subTitleTextColor = Color(0xFF505050);
  static const Color coolGrey = Color(0xFFaab0bb);

  static ThemeData lightTheme() {
    final p = primaryColor;
    return ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: appBackgroundColor,
        unselectedWidgetColor: unSelectedTabBackgroundColor,
        shadowColor: shadowColor,
        textTheme: textStyle(),
        disabledColor: unSelectedTabBackgroundColor,
        primaryColor: p,
        iconTheme: IconThemeData(color: p),
        inputDecorationTheme: InputDecorationTheme(
          focusedBorder: OutlineInputBorder(
            borderRadius: const BorderRadius.all(Radius.circular(25)),
            borderSide: BorderSide(
              width: 1,
              color: p,
            ),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20.0),
          hintStyle: _subTitleLight().copyWith(color: coolGrey),
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: p,
          brightness: Brightness.light,
        ),
      );
  }

  static ThemeData darkTheme() {
    const p = Color(0xff98caff);
    const surface = Color(0xFF1A1D24);
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: surface,
      unselectedWidgetColor: greyDarkColor,
      shadowColor: shadowColor,
      textTheme: textStyleDark(),
      disabledColor: greyDarkColor,
      primaryColor: p,
      iconTheme: IconThemeData(color: p),
      inputDecorationTheme: InputDecorationTheme(
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(25)),
          borderSide: BorderSide(width: 1, color: p),
        ),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.all(20.0),
        hintStyle: _subTitleDark().copyWith(color: Colors.white70),
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: p,
        brightness: Brightness.dark,
        surface: surface,
      ),
    );
  }

  static TextTheme textStyleDark() => TextTheme(
        displayLarge: _bigHeaderDark(),
        displayMedium: _headerTextDark(),
        displaySmall: _headerTextDark(),
        headlineMedium: _titleWhite().copyWith(fontWeight: FontWeight.normal),
        headlineSmall: _textHeader(),
        titleMedium: _subTitleDark(),
        titleSmall: _subTitleSmall(),
        bodyLarge: _bodyOne().copyWith(color: Colors.white70),
        labelLarge: _buttonLight(),
      );

  static _bigHeaderDark() => GoogleFonts.almarai(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 3.5,
      );

  static _headerTextDark() => GoogleFonts.almarai(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      );

  static _subTitleDark() => GoogleFonts.almarai(
        color: Colors.white70,
        fontWeight: FontWeight.w300,
        fontSize: 16,
      );

  static _titleWhite() => GoogleFonts.almarai(
        color: Colors.white,
        fontWeight: FontWeight.w500,
        fontSize: 16,
      );

  static textStyle() => TextTheme(
        displayLarge: _bigHeader(),
        displayMedium: _headerText(),
        displaySmall: _headerText(),
        headlineMedium: _titleBlack().copyWith(fontWeight: FontWeight.normal),
        headlineSmall: _textHeader(),
        titleMedium: _subTitleLight(),
        titleSmall: _subTitleSmall(),
        bodyLarge: _bodyOne(),
        labelLarge: _buttonLight(),
      );

  static _bigHeader() => GoogleFonts.almarai(
        color: Colors.black,
        fontWeight: FontWeight.bold,
        fontSize: 3.5,
      );

  static _subTitleLight() => GoogleFonts.almarai(
        color: primaryTextColor,
        fontWeight: FontWeight.w300,
        fontSize: 16,
      );

  static _subTitleSmall() => GoogleFonts.almarai(
        // color: subTitleTextColor,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      );

  static _subTitleGray() => GoogleFonts.almarai(
        color: greyDarkColor,
        fontWeight: FontWeight.w300,
        fontSize: 12,
      );

  static _subTitleMedium() => GoogleFonts.almarai(
        fontWeight: FontWeight.w500,
        fontSize: 16,
      );

  static _bodyOne() => GoogleFonts.almarai(
        fontSize: 12,
        fontWeight: FontWeight.w600,
      );

  static _textHeader() => GoogleFonts.almarai(
        color: primaryColor,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      );

  static _titleBlack() => GoogleFonts.almarai(
        color: primaryTextColor,
        fontWeight: FontWeight.w500,
        fontSize: 16,
      );

  static _buttonLight() => GoogleFonts.almarai(
        color: Colors.white,
        fontSize: 18,
      );

  static _headerText() => GoogleFonts.almarai(
        color: Colors.black,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      );

  static _outlinedButtonStyle(size) => ButtonStyle(
        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(size.widthMultiplier * 4),
            side: const BorderSide(color: Colors.red),
          ),
        ),
      );
}
