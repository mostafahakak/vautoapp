import 'dart:async' show unawaited;
import 'dart:io' show Platform;

import 'package:firebase_messaging/firebase_messaging.dart' show AuthorizationStatus;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gap/gap.dart';
import 'package:volvo/business/auth/auth_actions.dart';
import 'package:volvo/business/auth/auth_selectors.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/business/volvo_data/volvo_data_actions.dart';
import 'package:volvo/data/models/car_models.dart';
import 'package:volvo/data/services/fcm_service.dart';
import 'package:volvo/domain/data/car_model.dart';
import 'package:volvo/firebase_options.dart';
import 'package:volvo/gen/assets.gen.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/screens/auth_screens/choose_your_car_screen/widgets/cars_list_scroll_widget.dart';
import 'package:volvo/ui/screens/home_screen/widgets/home_drawer_widget/home_drawer_widget.dart';
import 'package:volvo/ui/screens/home_screen/widgets/home_page_app_bar_widget.dart';
import 'package:volvo/ui/screens/home_screen/widgets/home_page_floating_button_widget.dart';
import 'package:volvo/ui/screens/home_screen/widgets/items_list_widget.dart';
import 'package:volvo/ui/screens/home_screen/widgets/loyalty_tier_badge_widget.dart';

final GlobalKey<ScaffoldState> homeScaffoldKey = GlobalKey();

class _HomeNotifLifecycle with WidgetsBindingObserver {
  _HomeNotifLifecycle({required this.onResumed});
  final Future<void> Function() onResumed;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(onResumed());
    }
  }
}

class HomeScreen extends HookWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pageController =
        usePageController(initialPage: 0, viewportFraction: 1.1);
    final dispatch = useDispatch();
    final user = useCurrentUser();
    final isLoggedIn = useIsLoggedIn();
    final isGuest = useIsGuest();
    final selectedCarIndex = useState(0);
    final carouselHeading =
        useSelector<String>((s) => s.settings.homeCarouselHeading);

    final homeBanners = useSelector<List<HomeBannerData>>(
        (state) => state.volvoData.homeBanners);
    final displayPromos = useMemoized(
      () => homeBanners
          .map(
            (b) => CarModel(
              name: b.label,
              model: b.text,
              image: (b.image != null && b.image!.trim().isNotEmpty)
                  ? b.image!.trim()
                  : Assets.frame13.path,
              about: '',
            ),
          )
          .toList(),
      [homeBanners],
    );

    useEffect(() {
      if (displayPromos.isEmpty) return null;
      final idx = selectedCarIndex.value.clamp(0, displayPromos.length - 1);
      if (idx != selectedCarIndex.value) {
        selectedCarIndex.value = idx;
      }
      return null;
    }, [displayPromos.length]);

    final showNotifDeniedBanner = useState(false);
    final userDismissedNotifBanner = useState(false);

    useEffect(() {
      if (!isLoggedIn) {
        userDismissedNotifBanner.value = false;
      }
      return null;
    }, [isLoggedIn]);

    useEffect(() {
      if (!isLoggedIn || isGuest) {
        showNotifDeniedBanner.value = false;
        return null;
      }
      if (!kFirebaseStorageEnabled || kIsWeb) return null;
      if (!Platform.isAndroid && !Platform.isIOS) return null;
      var cancelled = false;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (cancelled) return;
        await FcmService.init();
        var status = await FcmService.getAuthorizationStatus();
        if (cancelled) return;
        if (status == AuthorizationStatus.authorized ||
            status == AuthorizationStatus.provisional) {
          await FcmService.syncTokenToBackend();
          return;
        }
        if (status == AuthorizationStatus.notDetermined) {
          status = await FcmService.requestNotificationPermission();
          await FcmService.syncTokenToBackend();
        }
        if (cancelled || !context.mounted) return;
        if (status != AuthorizationStatus.authorized &&
            status != AuthorizationStatus.provisional) {
          showNotifDeniedBanner.value = true;
        } else {
          showNotifDeniedBanner.value = false;
        }
      });
      return () => cancelled = true;
    }, [isLoggedIn, isGuest]);

    useEffect(() {
      if (!isLoggedIn || isGuest) return null;
      if (!kFirebaseStorageEnabled || kIsWeb) return null;
      if (!Platform.isAndroid && !Platform.isIOS) return null;
      final obs = _HomeNotifLifecycle(
        onResumed: () async {
          final s = await FcmService.getAuthorizationStatus();
          if (s == AuthorizationStatus.authorized ||
              s == AuthorizationStatus.provisional) {
            showNotifDeniedBanner.value = false;
            userDismissedNotifBanner.value = false;
            await FcmService.syncTokenToBackend();
          }
        },
      );
      WidgetsBinding.instance.addObserver(obs);
      return () => WidgetsBinding.instance.removeObserver(obs);
    }, [isLoggedIn, isGuest]);

    useEffect(() {
      if (isLoggedIn) {
        dispatch(FetchProfileAction());
        dispatch(FetchUserCarsAction());
      }
      if (isGuest) {
        dispatch(FetchAccessoriesAction());
      }
      dispatch(FetchCarModelsAction());
      dispatch(FetchHomeBannersAction());
      dispatch(FetchBranchesAction());
      dispatch(FetchServicesAction());
      return null;
    }, [isLoggedIn, isGuest]);

    final firstName = isGuest
        ? translate(context, 'Guest_user')
        : (user?.firstName ?? translate(context, 'Guest_user'));

    final showBanner = showNotifDeniedBanner.value &&
        !userDismissedNotifBanner.value &&
        isLoggedIn &&
        !isGuest;

    return Scaffold(
      key: homeScaffoldKey,
      endDrawer: const HomeDrawerWidget(),
      floatingActionButton: const HomePageFloatingButtonWidget(),
      body: Stack(
        children: [
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: 200,
              decoration: BoxDecoration(
                gradient: verticalGradient(),
              ),
            ),
          ),
          SingleChildScrollView(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const HomePageAppBarWidget(),
                    if (showBanner) ...[
                      _NotificationPermissionCard(
                        onAllow: () async {
                          final s =
                              await FcmService.requestNotificationPermission();
                          await FcmService.syncTokenToBackend();
                          if (!context.mounted) return;
                          if (s == AuthorizationStatus.authorized ||
                              s == AuthorizationStatus.provisional) {
                            showNotifDeniedBanner.value = false;
                          } else {
                            showNotifDeniedBanner.value = true;
                          }
                        },
                        onOpenSettings: FcmService.openSystemNotificationSettings,
                        onDismiss: () => userDismissedNotifBanner.value = true,
                      ),
                      const Gap(12),
                    ],
                    if (carouselHeading.trim().isNotEmpty) ...[
                      TextUtils(
                        text: carouselHeading.trim(),
                        style: TextStyles.h1Bold(
                          color: primaryColor,
                          size: 16,
                        ),
                        truncate: false,
                      ),
                      const Gap(8),
                    ],
                    if (displayPromos.isNotEmpty)
                      Stack(
                        children: [
                          CarsListScrollWidget(
                            pageController: pageController,
                            cars: displayPromos,
                            onPageChanged: (i) => selectedCarIndex.value = i,
                            subtitleMaxLines: 4,
                          ),
                          Image.asset(
                            Assets.corner.path,
                            height: 120,
                          ),
                        ],
                      )
                    else
                      const SizedBox(height: 24),
                    const Gap(24),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextUtils(
                                    text: translate(context, 'Hello_home'),
                                    style:
                                        TextStyles.h1Bold(color: primaryColor),
                                  ),
                                  const Gap(4),
                                  TextUtils(
                                    text: firstName,
                                    style:
                                        TextStyles.h1Bold(color: secondryColor),
                                    truncate: false,
                                    width: 100.w,
                                  ),
                                ],
                              ),
                            ),
                            if (isLoggedIn &&
                                !isGuest &&
                                (user?.isVerified == true)) ...[
                              const Gap(8),
                              LoyaltyTierBadgeWidget(
                                points: user?.mypoints ?? 0,
                                adminLoyaltyType: user?.loyaltyType,
                              ),
                            ],
                          ],
                        ),
                        Divider(
                          thickness: 2,
                          color: secondryColor,
                        ),
                        const Gap(32),
                      ],
                    ),
                    HomePageCategoriesWidget()
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationPermissionCard extends StatelessWidget {
  const _NotificationPermissionCard({
    required this.onAllow,
    required this.onOpenSettings,
    required this.onDismiss,
  });

  final Future<void> Function() onAllow;
  final VoidCallback onOpenSettings;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 100.w,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: whiteColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: primaryColor.withValues(alpha: 0.4),
          ),
          boxShadow: shadow1,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextUtils(
              text: translate(context, 'notif_home_title'),
              style: TextStyles.h1Bold(size: 15, color: secondryColor),
            ),
            const Gap(6),
            TextUtils(
              text: translate(context, 'notif_home_body'),
              style: TextStyles.captionMedium(),
              truncate: false,
            ),
            const Gap(12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                TextButton(
                  onPressed: onDismiss,
                  child: Text(translate(context, 'notif_home_dismiss')),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: whiteColor,
                  ),
                  onPressed: () => onAllow(),
                  child: Text(translate(context, 'notif_home_allow')),
                ),
                OutlinedButton(
                  onPressed: onOpenSettings,
                  child: Text(translate(context, 'notif_home_settings')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
