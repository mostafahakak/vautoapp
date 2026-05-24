import 'package:flutter/material.dart';
import 'package:volvo/business/loyalty/loyalty_theme_pack.dart';

const Color blackColor = Color(0x00000000);
const Color whiteColor = Color(0xFFFFFFFF);

const Color backGroundColor = Color(0xFFFAFBFF);

/// Volvo brand blue — used app-wide (home, services, drawer, etc.). Not loyalty-tier driven.
const Color kVolvoPrimaryBlue = Color(0xFF064B99);

/// App-wide secondary (headings, drawer background, dividers) — fixed brand, not loyalty pack.
Color get primaryColor => kVolvoPrimaryBlue;

Color get secondryColor => Color.lerp(
      kVolvoPrimaryBlue,
      const Color(0xFF14161A),
      0.42,
    )!;

// ---------------------------------------------------------------------------
// Loyalty program (tier pack) — use only on Loyalty screen & optional home tier badge.
// ---------------------------------------------------------------------------

Color get loyaltyAccentColor => LoyaltyThemeBridge.current.accentColor;

Color get loyaltySurfaceSecondary => LoyaltyThemeBridge.current.surfaceSecondary;

Color get loyaltyOnDarkSurfaceIcon => LoyaltyThemeBridge.current.onDarkSurfaceIcon;
const Color primaryLightColor = Color(0xFFE5FAFE);
const Color orangeColor = Color(0xFFFA9700);

const Color disabledPrimaryButtonColor = Color(0xFF6CB0DF);
const Color disabledTextPrimaryButtonColor = Color(0xFFB5E5F9);
const Color disabledSecondryButtonColor = Color(0xFF6CB0DF);

const Color primaryTextColor = Color(0xFF0B0E1F);
const Color captionTextColor = Color(0xFF7E7E83);

// Semantic Colors

// Success
const Color successLightColor = Color(0xFFE6FDE7);
const Color successPrimaryColor = Color(0xFF0ED377);
// Info
const Color infoLightColor = Color(0xFFE7FEF9);
const Color infoPrimaryColor = Color(0xFF1BD1E6);
// Warning
const Color warningLightColor = Color(0xFFFFFCE7);
const Color warningPrimaryColor = Color(0xFFFED710);
const Color alertColor = Color(0xFFFED710);
// Error
const Color errorLightColor = Color(0xFFFFF2EB);
const Color errorPrimaryColor = Color(0xFFFF4139);

//  Grey Colors
const Color newGreyLightColor = Color(0xFFECEEF0);
const Color buttomNavigationTextGray = Color(0xFFA3A3A3);
const Color greyLightColor = Color(0xFFE5E6EB);
const Color greyDarkColor = Color(0xFF86878C);

// Utility Colors
class UtilityColor {
  final Color primary;
  final Color primaryLight;

  UtilityColor(this.primary, this.primaryLight);
}

UtilityColor electricityColor = UtilityColor(
  const Color(0xFF71B744),
  const Color(0xFFE4FCCC),
);

UtilityColor coldWaterColor = UtilityColor(
  const Color(0xFF0097FE),
  const Color(0xFFD8F3FC),
);

UtilityColor hotWaterColor = UtilityColor(
  const Color(0xFFB22B2B),
  const Color(0xFFFFE5E7),
);

UtilityColor gasColor = UtilityColor(
  const Color(0xFFFA9700),
  const Color(0xFFFEF8E4),
);

UtilityColor btuColor = UtilityColor(
  const Color(0xFF086CA2),
  const Color(0xFF71C9E8),
);

UtilityColor pendingColor = UtilityColor(
  const Color(0xFF4460A0),
  const Color(0xFF4460A0).withOpacity(0.16),
);
UtilityColor approvedColor = UtilityColor(
  const Color(0xFF62BD92),
  const Color(0xFF62BD92).withOpacity(0.16),
);
UtilityColor rejectedColor = UtilityColor(
  const Color(0xFFFF5263),
  const Color(0xFFCA5238).withOpacity(0.16),
);
UtilityColor canceledColor = UtilityColor(
  const Color(0xFFFF9300),
  const Color(0xFFFF9300).withOpacity(0.16),
);

List<BoxShadow>? shadow1 = [
  BoxShadow(
    color: Colors.grey.withOpacity(0.2),
    spreadRadius: 2,
    blurRadius: 12,
  ),
];

BoxDecoration containerBoxDecoration = BoxDecoration(
  boxShadow: shadow1,
  borderRadius: BorderRadius.circular(12),
  color: whiteColor,
);

Color get startLinearGradientPrimaryColor => primaryColor;
const Color endLinearGradientPrimaryColor = whiteColor;

LinearGradient verticalGradient({Color? startColor, Color? endColor}) {
  return LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    // stops: [1, 1],
    colors: [
      startColor ?? startLinearGradientPrimaryColor.withOpacity(.6),
      endColor ?? endLinearGradientPrimaryColor,
    ],
  );
}
