import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:volvo/domain/data/offer_model.dart';
import 'package:volvo/gen/assets.gen.dart';
import 'package:volvo/ui/buttons/loading_button.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/config/ui.dart';
import 'package:volvo/ui/custom_app_bar/custom_app_bar.dart';

List<String> _detailImageUrls(OfferModel offer) {
  if (offer.gallery.isNotEmpty) return List<String>.from(offer.gallery);
  if (offer.image.isNotEmpty) return [offer.image];
  return [];
}

class OfferDetailsScreen extends StatefulWidget {
  const OfferDetailsScreen({
    super.key,
    required this.offer,
    this.hidePrice = false,
  });

  final OfferModel offer;
  final bool hidePrice;

  @override
  State<OfferDetailsScreen> createState() => _OfferDetailsScreenState();
}

class _OfferDetailsScreenState extends State<OfferDetailsScreen> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _openVideo() async {
    final raw = widget.offer.videoUrl.trim();
    if (raw.isEmpty) return;
    final uri = Uri.tryParse(raw);
    if (uri == null) return;
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final urls = _detailImageUrls(widget.offer);
    final video = widget.offer.videoUrl.trim();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: CustomAppBar(title: ''),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: 40.h,
              width: 100.w,
              child: urls.isEmpty
                  ? const Center(child: Icon(Icons.shopping_bag, size: 60))
                  : PageView.builder(
                      controller: _pageController,
                      itemCount: urls.length,
                      itemBuilder: (context, i) {
                        final u = urls[i];
                        if (u.startsWith('http')) {
                          return Image.network(
                            u,
                            fit: BoxFit.cover,
                            width: 100.w,
                            height: 40.h,
                            errorBuilder: (_, __, ___) => SizedBox(
                              height: 40.h,
                              child: const Center(
                                  child: Icon(Icons.image_not_supported, size: 60)),
                            ),
                          );
                        }
                        return Image.asset(
                          u,
                          fit: BoxFit.cover,
                          width: 100.w,
                          height: 40.h,
                          errorBuilder: (_, __, ___) => SizedBox(
                            height: 40.h,
                            child: const Center(
                                child: Icon(Icons.image_not_supported, size: 60)),
                          ),
                        );
                      },
                    ),
            ),
            if (urls.length > 1) ...[
              const Gap(8),
              SmoothPageIndicator(
                controller: _pageController,
                count: urls.length,
                effect: WormEffect(
                  dotHeight: 6,
                  dotWidth: 6,
                  activeDotColor: primaryColor,
                  dotColor: greyLightColor,
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    textAlign: TextAlign.start,
                    TextSpan(
                      children: [
                        TextSpan(
                          text: widget.offer.name,
                          style: TextStyles.h1Bold(
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Gap(18),
                  if (!widget.hidePrice)
                    Builder(
                      builder: (context) {
                        final hasPriceLine = widget.offer.priceBefore.isNotEmpty &&
                            widget.offer.priceAfter.isNotEmpty;
                        if (hasPriceLine) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Row(
                                    children: [
                                      SvgPicture.asset(Assets.price, color: primaryColor),
                                      TextUtils(
                                        style: TextStyle(
                                          decoration: TextDecoration.lineThrough,
                                          decorationColor: rejectedColor.primary,
                                          fontSize: 16,
                                        ),
                                        text:
                                            "${widget.offer.priceBefore} ${translate(context, "EGP")}",
                                      ),
                                      const Gap(20),
                                      TextUtils(
                                        style: const TextStyle(),
                                        text: "${widget.offer.priceAfter} ${translate(
                                          context,
                                          "EGP",
                                        )}",
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const Gap(8),
                            ],
                          );
                        }
                        if (widget.offer.discount > 0) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextUtils(
                                text: translate(context, 'offer_discount_percent')
                                    .replaceAll('{n}', '${widget.offer.discount}'),
                                style: TextStyles.h2MediumBold(size: 16),
                              ),
                              const Gap(8),
                            ],
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  if (video.isNotEmpty) ...[
                    OutlinedButton.icon(
                      onPressed: _openVideo,
                      icon: const Icon(Icons.play_circle_outline),
                      label: Text(translate(context, 'offer_watch_video')),
                    ),
                    const Gap(16),
                  ],
                  TextUtils(
                    text: translate(context, 'car_about_section'),
                    style: TextStyles.h2MediumBold(size: 20),
                  ),
                  const Gap(8),
                  TextUtils(
                    style: TextStyles.captionMedium(size: 16),
                    truncate: false,
                    text: widget.offer.about,
                  ),
                  const Gap(30),
                  TextUtils(
                    text: translate(context, 'offer_compatible_with'),
                    style: TextStyles.h2MediumBold(size: 20),
                  ),
                  const Gap(24),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      ...widget.offer.compatibleWith.map((item) => Container(
                            decoration: BoxDecoration(
                              color: newGreyLightColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: TextUtils(
                                text: item,
                                style: TextStyles.subtitleMedium(
                                    color: primaryColor, size: 16),
                              ),
                            ),
                          )),
                    ],
                  ),
                  const Gap(32),
                  LoadingButton(
                    busy: false,
                    onPressed: () {
                      UI.successDialog(context);
                    },
                    text: translate(context, 'btn_book_now'),
                  ),
                  const Gap(24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
