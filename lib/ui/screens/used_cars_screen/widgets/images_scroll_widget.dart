import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:volvo/domain/data/car_model.dart';
import 'package:volvo/ui/common_widgets/scrolling_pageIndicator_widget/smooth_dot_scroll.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';

class ImagesListScrollWidget extends HookWidget {
  const ImagesListScrollWidget({
    super.key,
    required this.images,
    this.shadow = false,
  });

  final List<String> images;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final pageController =
        usePageController(initialPage: 0, viewportFraction: 1.1);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24),
      child: Column(children: [
        Container(
          decoration: shadow ? containerBoxDecoration : null,
          height: 200,
          child: PageView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: images.length,
            controller: pageController,
            itemBuilder: (context, index) {
              final img = images[index];
              if (img.startsWith('http')) {
                return Image.network(
                  img,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.image_not_supported, size: 60),
                );
              }
              return Image.asset(
                img,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.image_not_supported, size: 60),
              );
            },
          ),
        ),
        Gap(12),
        SmothDotScrollWidget(
          pageController: pageController,
          length: images.length,
          activeDotColor: primaryColor,
          dotColor: greyDarkColor,
          dotHeight: 8,
          dotWidth: 8,
        )
      ]),
    );
  }
}
