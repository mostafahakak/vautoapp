/// GENERATED CODE - DO NOT MODIFY BY HAND
/// *****************************************************
///  FlutterGen
/// *****************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: directives_ordering,unnecessary_import,implicit_dynamic_list_literal,deprecated_member_use

import 'package:flutter/widgets.dart';

class $AssetsVideosGen {
  const $AssetsVideosGen();

  /// File path: assets/videos/volvo_splash.mp4
  String get volvoSplash => 'assets/videos/volvo_splash.mp4';

  /// List of all assets
  List<String> get values => [volvoSplash];
}

class Assets {
  Assets._();

  static const AssetGenImage frame13 = AssetGenImage('assets/Frame 13.png');
  static const String group36551 = 'assets/Group 36551.svg';
  static const String group = 'assets/Group.svg';
  static const String aboutUs = 'assets/about_us.svg';
  static const String accessories = 'assets/accessories.svg';
  static const AssetGenImage appIcon = AssetGenImage('assets/app_icon.png');
  static const String award = 'assets/award.svg';
  static const String bookService = 'assets/book_service.svg';
  static const String contactUs = 'assets/contact_us.svg';
  static const AssetGenImage corner = AssetGenImage('assets/corner.png');
  static const String feedback = 'assets/feedback.svg';
  static const String findUs = 'assets/find_us.svg';
  static const AssetGenImage image5RemovebgPreview1 =
      AssetGenImage('assets/image_5-removebg-preview 1.png');
  static const AssetGenImage logoPng = AssetGenImage('assets/logo.png');
  static const String logoSvg = 'assets/logo.svg';
  static const String logout = 'assets/logout.svg';
  static const String menu = 'assets/menu.svg';
  static const AssetGenImage msLogo = AssetGenImage('assets/ms_logo.png');
  static const String myCars = 'assets/my_cars.svg';
  static const String myHistory = 'assets/my_history.svg';
  static const AssetGenImage newlogobluewhite =
      AssetGenImage('assets/newlogobluewhite.png');
  static const AssetGenImage newlogowhiteblue =
      AssetGenImage('assets/newlogowhiteblue.png');
  static const String nextService = 'assets/next_service.svg';
  static const String note2 = 'assets/note-2.svg';
  static const AssetGenImage offer1 = AssetGenImage('assets/offer1.png');
  static const AssetGenImage offer2 = AssetGenImage('assets/offer2.png');
  static const AssetGenImage offer3 = AssetGenImage('assets/offer3.png');
  static const String ourServices = 'assets/our_services.svg';
  static const String price = 'assets/price.svg';
  static const String profileCircle = 'assets/profile-circle.svg';
  static const String profile = 'assets/profile.svg';
  static const String raisd = 'assets/raisd.svg';
  static const AssetGenImage service1 = AssetGenImage('assets/service1.png');
  static const String specialOffers = 'assets/special_offers.svg';
  static const String success = 'assets/success.svg';
  static const String technicalAssistance = 'assets/technical_assistance.svg';
  static const AssetGenImage tickCircle =
      AssetGenImage('assets/tick-circle.png');
  static const String translate = 'assets/translate.svg';
  static const String usedCars = 'assets/used_cars.svg';
  static const $AssetsVideosGen videos = $AssetsVideosGen();

  /// List of all assets
  static List<dynamic> get values => [
        frame13,
        group36551,
        group,
        aboutUs,
        accessories,
        appIcon,
        award,
        bookService,
        contactUs,
        corner,
        feedback,
        findUs,
        image5RemovebgPreview1,
        logoPng,
        logoSvg,
        logout,
        menu,
        msLogo,
        myCars,
        myHistory,
        newlogobluewhite,
        newlogowhiteblue,
        nextService,
        note2,
        offer1,
        offer2,
        offer3,
        ourServices,
        price,
        profileCircle,
        profile,
        raisd,
        service1,
        specialOffers,
        success,
        technicalAssistance,
        tickCircle,
        translate,
        usedCars
      ];
}

class AssetGenImage {
  const AssetGenImage(
    this._assetName, {
    this.size,
    this.flavors = const {},
  });

  final String _assetName;

  final Size? size;
  final Set<String> flavors;

  Image image({
    Key? key,
    AssetBundle? bundle,
    ImageFrameBuilder? frameBuilder,
    ImageErrorWidgetBuilder? errorBuilder,
    String? semanticLabel,
    bool excludeFromSemantics = false,
    double? scale,
    double? width,
    double? height,
    Color? color,
    Animation<double>? opacity,
    BlendMode? colorBlendMode,
    BoxFit? fit,
    AlignmentGeometry alignment = Alignment.center,
    ImageRepeat repeat = ImageRepeat.noRepeat,
    Rect? centerSlice,
    bool matchTextDirection = false,
    bool gaplessPlayback = true,
    bool isAntiAlias = false,
    String? package,
    FilterQuality filterQuality = FilterQuality.low,
    int? cacheWidth,
    int? cacheHeight,
  }) {
    return Image.asset(
      _assetName,
      key: key,
      bundle: bundle,
      frameBuilder: frameBuilder,
      errorBuilder: errorBuilder,
      semanticLabel: semanticLabel,
      excludeFromSemantics: excludeFromSemantics,
      scale: scale,
      width: width,
      height: height,
      color: color,
      opacity: opacity,
      colorBlendMode: colorBlendMode,
      fit: fit,
      alignment: alignment,
      repeat: repeat,
      centerSlice: centerSlice,
      matchTextDirection: matchTextDirection,
      gaplessPlayback: gaplessPlayback,
      isAntiAlias: isAntiAlias,
      package: package,
      filterQuality: filterQuality,
      cacheWidth: cacheWidth,
      cacheHeight: cacheHeight,
    );
  }

  ImageProvider provider({
    AssetBundle? bundle,
    String? package,
  }) {
    return AssetImage(
      _assetName,
      bundle: bundle,
      package: package,
    );
  }

  String get path => _assetName;

  String get keyName => _assetName;
}
