import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:volvo/ui/config/colors.dart';

class SmothDotScrollWidget extends HookWidget {
  SmothDotScrollWidget({
    Key? key,
    required this.pageController,
    required this.length,
    this.activeDotColor,
    this.dotColor,
    this.dotHeight,
    this.dotWidth,
  }) : super(key: key);

  final PageController pageController;
  final int? length;
  final double? dotHeight, dotWidth;
  final Color? dotColor, activeDotColor;

  @override
  Widget build(BuildContext context) {
    return SmoothPageIndicator(
      controller: pageController, // PageController
      count: length!,
      effect: ExpandingDotsEffect(
          dotHeight: dotHeight ?? 12,
          dotWidth: dotWidth ?? 12,
          dotColor: dotColor ?? primaryColor.withOpacity(0.4),
          activeDotColor:
              activeDotColor ?? primaryColor), // your preferred effect

      onDotClicked: (index) {},
    );
  }
}
