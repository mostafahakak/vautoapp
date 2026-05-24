import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:volvo/business/auth/auth_selectors.dart';
import 'package:volvo/business/base/app_state.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/data/models/car_models.dart';
import 'package:volvo/gen/assets.gen.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/config/ui.dart';
import 'package:volvo/ui/screens/accessories_screen/accessories_screen.dart';
import 'package:volvo/ui/screens/book_service_screen/book_service_screen.dart';
import 'package:volvo/ui/screens/maintenance_schedule_screen/maintenance_schedule_screen.dart';
import 'package:volvo/ui/screens/road_assist_screen/road_assist_screen.dart';
import 'package:volvo/ui/screens/special_offers_screen/special_offers_screen.dart';
import 'package:volvo/ui/screens/used_cars_screen/used_cars_screen.dart';

class HomePageCategoriesWidget extends HookWidget {
  HomePageCategoriesWidget({super.key});

  static final List<CategoryItem> _allCategories = [
    CategoryItem(
      icon: Assets.bookService,
      id: 'maintenance_schedule',
    ),
    CategoryItem(
      icon: Assets.group,
      id: 'book_service',
    ),
    CategoryItem(
      icon: Assets.accessories,
      id: 'accessories',
    ),
    CategoryItem(
      icon: Assets.usedCars,
      id: 'used_cars',
    ),
    CategoryItem(
      icon: Assets.raisd,
      id: 'road_assist',
    ),
    CategoryItem(
      icon: Assets.specialOffers,
      id: 'special_offers',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      physics: const NeverScrollableScrollPhysics(),
      primary: true,
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      crossAxisSpacing: 10,
      crossAxisCount: 3,
      children: List.generate(
        _allCategories.length,
        (index) {
          return PaymentServiceCardWidget(category: _allCategories[index]);
        },
      ),
    );
  }
}

class PaymentServiceCardWidget extends HookWidget {
  final CategoryItem category;

  const PaymentServiceCardWidget({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final isGuest = useIsGuest();
    final isLoggedIn = useIsLoggedIn();
    final homeGuestMode = useIsHomeGuestMode();
    final userCars =
        useSelector<List<UserCarData>>((AppState s) => s.volvoData.userCars);
    final hasCar = userCars.isNotEmpty;
    final hasVerifiedCar = userCars.any((c) => c.isVerified);
    final guestLikeLocked = homeGuestMode && category.id != 'used_cars';

    void needVehicle() {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(translate(context, 'snack_add_vehicle_for_service')),
        ),
      );
    }

    void registerFirst() {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(translate(context, 'snack_please_register_first')),
        ),
      );
    }

    return Opacity(
      opacity: guestLikeLocked ? 0.45 : 1.0,
      child: GestureDetector(
      onLongPress: () {
        // TEST ONLY — long-press to open without verification. Remove later.
        if (isGuest || !isLoggedIn) return;
        if (category.id == 'maintenance_schedule' ||
            category.id == 'book_service') {
          if (!hasCar) {
            needVehicle();
            return;
          }
          if (!hasVerifiedCar) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(translate(
                    context, 'snack_cars_pending_dealer_verification')),
              ),
            );
            return;
          }
        }
        if (category.id == 'maintenance_schedule') {
          UI.push(
            context,
            const MaintenanceScheduleScreen(bypassVerificationTest: true),
          );
        } else if (category.id == 'book_service') {
          UI.push(
            context,
            const BookServiceScreen(bypassVerificationTest: true),
          );
        }
      },
      onTap: () {
        void needLogin() {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(translate(context, 'snack_please_sign_in')),
            ),
          );
        }

        void needVerification() {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                translate(context, 'snack_account_pending_verification'),
              ),
              backgroundColor: errorPrimaryColor,
            ),
          );
        }

        if (guestLikeLocked) {
          if (isGuest) {
            registerFirst();
          } else {
            needVerification();
          }
          return;
        }

        if (category.id == 'maintenance_schedule') {
          if (isGuest || !isLoggedIn) {
            needLogin();
            return;
          }
          if (!hasCar) {
            needVehicle();
            return;
          }
          if (!hasVerifiedCar) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(translate(
                    context, 'snack_cars_pending_dealer_verification')),
              ),
            );
            return;
          }
          UI.push(context, const MaintenanceScheduleScreen());
        } else if (category.id == 'book_service') {
          if (isGuest || !isLoggedIn) {
            needLogin();
            return;
          }
          if (!hasCar) {
            needVehicle();
            return;
          }
          if (!hasVerifiedCar) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(translate(
                    context, 'snack_cars_pending_dealer_verification')),
              ),
            );
            return;
          }
          UI.push(context, const BookServiceScreen());
        } else if (category.id == 'accessories') {
          UI.push(context, const AccessoriesScreen());
        } else if (category.id == 'used_cars') {
          if (!isLoggedIn && !isGuest) {
            needLogin();
            return;
          }
          UI.push(context, const UsedCarsScreen());
        } else if (category.id == 'road_assist') {
          UI.push(context, const RoadAssistScreen());
        } else if (category.id == 'special_offers') {
          if (isGuest || !isLoggedIn) {
            needLogin();
            return;
          }
          UI.push(context, const SpecialOffersScreen());
        }
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            category.icon,
            height: 50,
            color: primaryColor,
          ),
          const Gap(8),
          TextUtils(
            textAlign: TextAlign.center,
            text: translate(context, 'cat_${category.id}'),
            style: TextStyles.subtitleMedium(size: 12),
            truncate: false,
          )
        ],
      ),
    ),
    );
  }
}

class CategoryItem {
  CategoryItem({required this.icon, required this.id});

  final String icon;
  final String id;
}
