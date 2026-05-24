import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:volvo/data/utils/media_url.dart';
import 'package:volvo/domain/data/car_model.dart';
import 'package:volvo/ui/common_widgets/scrolling_pageIndicator_widget/smooth_dot_scroll.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';

class CarsListScrollWidget extends HookWidget {
  const CarsListScrollWidget({
    super.key,
    required this.cars,
    required this.pageController,
    this.onPageChanged,
    this.titleMaxLines = 2,
    this.subtitleMaxLines = 1,
  });

  final PageController pageController;
  final List<CarModel> cars;
  final ValueChanged<int>? onPageChanged;
  final int titleMaxLines;
  final int subtitleMaxLines;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      SizedBox(
        height: 250,
        child: PageView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: cars.length,
          controller: pageController,
          onPageChanged: onPageChanged,
          itemBuilder: (context, index) => FractionallySizedBox(
            widthFactor: 1 / pageController.viewportFraction,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: shadow1,
                  borderRadius: BorderRadius.circular(12),
                  color: whiteColor,
                ),
                child: Stack(children: [
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _buildImage(cars[index].image),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(12)),
                        color: whiteColor.withValues(alpha: 0.95),
                        boxShadow: [
                          BoxShadow(
                            color: greyDarkColor.withValues(alpha: 0.12),
                            blurRadius: 6,
                            offset: const Offset(0, -1),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cars[index].name,
                            maxLines: titleMaxLines,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyles.h1Bold(size: 15),
                          ),
                          if (cars[index].model.trim().isNotEmpty) ...[
                            const Gap(4),
                            Text(
                              cars[index].model,
                              maxLines: subtitleMaxLines,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyles.bodyMedium(size: 13),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                ]),
              ),
            ),
          ),
        ),
      ),
      const Gap(12),
      SmothDotScrollWidget(
        pageController: pageController,
        length: cars.length,
        activeDotColor: primaryColor,
        dotColor: greyDarkColor,
        dotHeight: 8,
        dotWidth: 8,
      )
    ]);
  }

  Widget _buildImage(String imagePath) {
    if (imagePath.startsWith('assets/')) {
      return Image.asset(
        imagePath,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.directions_car, size: 80),
      );
    }
    final url = carModelImageUrl(imagePath) ?? imagePath;
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return Image.network(
        url,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.directions_car, size: 80),
      );
    }
    return Image.asset(
      imagePath,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) =>
          const Icon(Icons.directions_car, size: 80),
    );
  }
}
