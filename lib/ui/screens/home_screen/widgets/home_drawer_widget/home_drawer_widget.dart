import 'customer_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:volvo/business/auth/auth_actions.dart';
import 'package:volvo/business/auth/auth_selectors.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/business/settings/actions/change_language.dart';
import 'package:volvo/gen/assets.gen.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/config/ui.dart';
import 'package:volvo/ui/screens/auth_screens/login_screen/login_screen.dart';
import 'package:volvo/ui/screens/branches/find_us_branches_screen.dart';
import 'package:volvo/ui/screens/loyalty_program_screen/loyalty_program_screen.dart';
import 'package:volvo/ui/screens/notifications_screen/notifications_screen.dart';
import 'package:volvo/ui/screens/profile_screen/profile_screen.dart';
import 'package:volvo/ui/utils/volvo_contact.dart';

class HomeDrawerWidget extends HookWidget {
  const HomeDrawerWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dispatch = useDispatch();
    final isGuest = useIsGuest();
    final accountVerified = useIsAccountVerified();
    final whatsapp = useSelector<String>((s) => s.volvoData.whatsappE164);
    final whatsappNumber = whatsapp.trim().isNotEmpty
        ? whatsapp.trim()
        : kVolvoWhatsAppFallbackE164;

    return Container(
      width: 80.w,
      decoration: BoxDecoration(
          color: secondryColor,
          borderRadius:
              const BorderRadius.horizontal(left: Radius.circular(16))),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Gap(80),
                _listTileWidget(
                    Assets.profileCircle, translate(context, 'My_Profile'), () {
                  Navigator.pop(context);
                  UI.push(context, const ProfileScreen());
                }, context),
                if (!isGuest)
                  _listTileWidget(
                    Assets.note2,
                    translate(context, 'notifications_menu'),
                    () {
                      Navigator.pop(context);
                      UI.push(context, const NotificationsScreen());
                    },
                    context,
                  ),
                if (!isGuest && accountVerified)
                  _listTileWidget(Assets.specialOffers,
                      translate(context, 'Loyalty_program_menu'), () {
                    Navigator.pop(context);
                    UI.push(context, const LoyaltyProgramScreen());
                  }, context),
                _listTileWidget(
                    Assets.feedback, translate(context, 'Feedback_menu'), () {
                  Navigator.pop(context);
                  UI.push(context, const CustomerPage('Feedback_menu'));
                }, context),
                _listTileWidget(Assets.findUs, translate(context, 'Find_Us'),
                    () {
                  Navigator.pop(context);
                  UI.push(context, const FindUsBranchesScreen());
                }, context),
                _listTileWidget(
                    Assets.contactUs, translate(context, 'Contact_Us'),
                    () async {
                  Navigator.pop(context);
                  await openVolvoWhatsApp(
                    phoneE164: whatsappNumber,
                    message: 'Hello, I would like to contact Volvo.',
                  );
                }, context),
                _listTileWidget(
                    Assets.aboutUs, translate(context, 'About_Us_menu'), () {
                  Navigator.pop(context);
                  UI.push(context, const CustomerPage('About_Us_menu'));
                }, context),
                _listTileWidget(
                    Assets.ourServices, translate(context, 'Our_Services_menu'),
                    () {
                  Navigator.pop(context);
                  UI.push(context, const CustomerPage('Our_Services_menu'));
                }, context),
              ],
            ),
            Column(
              children: [
                _listTileWidget(
                    Assets.translate, translate(context, 'Language'), () {
                  Navigator.pop(context);
                  showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: TextUtils(
                        text: translate(ctx, 'Select_Language'),
                        style: TextStyles.h1Bold(size: 18),
                      ),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            title: TextUtils(
                                text: translate(ctx, 'English'),
                                style: TextStyles.subtitleMedium()),
                            onTap: () {
                              dispatch(ChangeLanguageAction('en'));
                              Navigator.pop(ctx);
                            },
                          ),
                          ListTile(
                            title: TextUtils(
                                text: translate(ctx, 'Arabic'),
                                style: TextStyles.subtitleMedium()),
                            onTap: () {
                              dispatch(ChangeLanguageAction('ar'));
                              Navigator.pop(ctx);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }, context),
                _listTileWidget(Assets.logout, translate(context, 'Logout'),
                    () {
                  dispatch(LogoutAction());
                  UI.pushReplaceAll(context, const LoginScreen());
                }, context),
                const Gap(24),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _listTileWidget(
      String icon, String title, VoidCallback onPressed, BuildContext context) {
    final iconTint = Color.lerp(whiteColor, kVolvoPrimaryBlue, 0.78)!;
    final labelColor = Color.lerp(whiteColor, kVolvoPrimaryBlue, 0.12)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        onTap: onPressed,
        title: Row(
          children: [
            SvgPicture.asset(
              icon,
              height: 24,
              color: iconTint,
            ),
            const Gap(24),
            TextUtils(
              text: title,
              textAlign: TextAlign.start,
              style: TextStyles.subtitleMedium(color: labelColor),
            ),
          ],
        ),
      ),
    );
  }
}
