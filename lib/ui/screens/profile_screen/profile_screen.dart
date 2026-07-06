import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:volvo/business/auth/auth_actions.dart';
import 'package:volvo/business/auth/auth_selectors.dart';
import 'package:volvo/business/base/hooks.dart' show useDispatch, store;
import 'package:volvo/business/base/hooks.dart' as hooks;
import 'package:volvo/business/settings/actions/change_theme.dart';
import 'package:volvo/business/settings/selectors.dart';
import 'package:volvo/business/volvo_data/volvo_data_actions.dart';
import 'package:volvo/gen/assets.gen.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/config/ui.dart';
import 'package:volvo/ui/custom_app_bar/custom_app_bar.dart';
import 'package:volvo/ui/screens/auth_screens/login_screen/login_screen.dart';
import 'package:volvo/ui/screens/profile_screen/my_cars_screen/my_car_screen.dart';
import 'package:volvo/ui/screens/profile_screen/my_service_bookings_screen.dart';

class ProfileScreen extends HookWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = useCurrentUser();
    final dispatch = useDispatch();
    final isLoading = useAuthLoading();
    final appTheme = useCurrentTheme();
    final canChangeTheme = hooks.useSelector((s) => s.settings.serverUserCanChangeTheme);

    useEffect(() {
      dispatch(FetchProfileAction());
      dispatch(FetchHistoryAction());
      dispatch(FetchServiceBookingsAction());
      dispatch(FetchLoyaltyLevelsAction());
      dispatch(FetchUserCarsAction());
      return null;
    }, const []);

    final name = user != null
        ? '${user.firstName} ${user.lastName}'
        : translate(context, 'Guest_user');
    final phone = user?.mobile ?? '';
    final points = user?.mypoints?.toString() ?? '0';
    final localeTag = Localizations.localeOf(context).toString();
    final nextServiceLabel = user?.nextServiceDate != null
        ? DateFormat.yMMMd(localeTag).format(user!.nextServiceDate!)
        : '—';
    final nextKm = '${user?.nextServiceKm ?? 0}';

    Future<void> onRefresh() async {
      await dispatch(FetchProfileAction());
      await dispatch(FetchHistoryAction());
      await dispatch(FetchServiceBookingsAction());
      await dispatch(FetchLoyaltyLevelsAction());
      await dispatch(FetchUserCarsAction());
    }

    Future<void> confirmDeleteAccount() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(translate(context, 'delete_account_title')),
          content: Text(translate(context, 'delete_account_message')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(translate(context, 'delete_account_cancel')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(
                translate(context, 'delete_account_confirm'),
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;

      await dispatch(DeleteAccountAction());
      if (!context.mounted) return;
      if (store.state.auth.isLoggedIn) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(translate(context, 'delete_account_success'))),
      );
      UI.pushReplaceAll(context, const LoginScreen());
    }

    Future<void> editName() async {
      final firstCtrl = TextEditingController(text: user?.firstName ?? '');
      final lastCtrl = TextEditingController(text: user?.lastName ?? '');
      final saved = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            translate(context, 'profile_edit_name_title'),
            style: TextStyles.h1Bold(size: 16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: firstCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: translate(context, 'First_Name'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const Gap(12),
              TextField(
                controller: lastCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: translate(context, 'Last_Name'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(translate(context, 'profile_cancel')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: whiteColor,
              ),
              child: Text(translate(context, 'profile_save')),
            ),
          ],
        ),
      );

      final fn = firstCtrl.text.trim();
      final ln = lastCtrl.text.trim();
      firstCtrl.dispose();
      lastCtrl.dispose();

      if (saved != true || !context.mounted) return;
      if (fn.isEmpty || ln.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(translate(context, 'profile_name_required'))),
        );
        return;
      }

      await dispatch(UpdateProfileAction(
        email: user?.email ?? '',
        mobile: user?.mobile ?? '',
        firstName: fn,
        lastName: ln,
      ));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(translate(context, 'profile_updated'))),
      );
    }

    return Scaffold(
      appBar: CustomAppBar(title: translate(context, 'Your_Profile')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: RefreshIndicator(
          onRefresh: onRefresh,
          color: primaryColor,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
            children: [
              _profileHeader(
                context: context,
                name: name,
                phone: phone,
                onEditName: user != null && !isLoading ? editName : null,
              ),
              const Gap(20),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextUtils(
                  text: translate(context, 'settings_appearance'),
                  style: TextStyles.h1Bold(size: 14),
                ),
              ),
              const Gap(8),
              if (canChangeTheme)
                _themeDropdown(context, appTheme, dispatch)
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: TextUtils(
                    text: translate(context, 'theme_set_by_dealer'),
                    style: TextStyles.bodyMedium(size: 12),
                  ),
                ),
              const Gap(32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                      flex: 2,
                      child: InkWell(
                          onTap: () {
                            UI.push(context, const MyCarsScreen());
                          },
                          child: _cardWidget(
                              Assets.myCars, translate(context, 'My_Cars')))),
                  const Gap(32),
                  Expanded(
                      flex: 2,
                      child: _cardWidget(Assets.award,
                          '$points ${translate(context, 'Points_suffix')}')),
                ],
              ),
              const Gap(32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                      flex: 2,
                      child: InkWell(
                        onTap: () {
                          UI.push(context, const MyServiceBookingsScreen());
                        },
                        child: _cardWidget(
                            Assets.myHistory, translate(context, 'My_History')),
                      )),
                ],
              ),
              const Gap(30),
              _nextService(context, nextServiceLabel, nextKm),
              const Gap(30),
              const Divider(thickness: .4, color: greyLightColor),
              const Gap(16),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextUtils(
                  text: translate(context, 'settings_account'),
                  style: TextStyles.h1Bold(size: 14),
                ),
              ),
              const Gap(12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: isLoading ? null : confirmDeleteAccount,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: rejectedColor.primary,
                    side: BorderSide(color: rejectedColor.primary.withOpacity(0.6)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(translate(context, 'delete_account_button')),
                ),
              ),
              const Gap(30),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _themeDropdown(
    BuildContext context,
    String value,
    dynamic dispatch,
  ) {
    return DropdownButtonFormField<String>(
      value: {'light', 'dark', 'system'}.contains(value) ? value : 'light',
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryColor.withOpacity(0.5)),
        ),
      ),
      items: [
        DropdownMenuItem(
          value: 'light',
          child: Text(translate(context, 'theme_light')),
        ),
        DropdownMenuItem(
          value: 'dark',
          child: Text(translate(context, 'theme_dark')),
        ),
        DropdownMenuItem(
          value: 'system',
          child: Text(translate(context, 'theme_system')),
        ),
      ],
      onChanged: (v) {
        if (v != null) {
          dispatch(ChangeThemeAction(v));
        }
      },
    );
  }

  Widget _cardWidget(String icon, String title) {
    return Container(
      decoration: containerBoxDecoration,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
        child: Column(children: [
          SvgPicture.asset(icon, color: primaryColor),
          const Gap(8),
          TextUtils(
            text: title,
            style: TextStyles.subtitleMedium(),
          )
        ]),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '';
    final first = parts.first;
    final last = parts.length > 1 ? parts.last : '';
    final a = first.isNotEmpty ? first[0] : '';
    final b = last.isNotEmpty ? last[0] : '';
    return (a + b).toUpperCase();
  }

  Widget _profileHeader({
    required BuildContext context,
    required String name,
    required String phone,
    VoidCallback? onEditName,
  }) {
    final initials = _initials(name);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: shadow1,
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: primaryColor,
              shape: BoxShape.circle,
            ),
            child: initials.isNotEmpty
                ? Text(
                    initials,
                    style: TextStyles.h1Bold(color: whiteColor, size: 22),
                  )
                : const Icon(Icons.person, color: whiteColor, size: 32),
          ),
          const Gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.h1Bold(color: primaryTextColor, size: 18),
                ),
                if (phone.isNotEmpty) ...[
                  const Gap(4),
                  Row(
                    children: [
                      Icon(Icons.phone_outlined,
                          size: 14, color: greyDarkColor),
                      const Gap(6),
                      Expanded(
                        child: Text(
                          phone,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.bodyRegular(
                              color: greyDarkColor, size: 13),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (onEditName != null)
            IconButton(
              onPressed: onEditName,
              tooltip: translate(context, 'profile_edit_name_button'),
              icon: Icon(Icons.edit_outlined, color: primaryColor),
            ),
        ],
      ),
    );
  }

  Widget _nextService(
      BuildContext context, String dateLabel, String kmLabel) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withOpacity(0.85)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SvgPicture.asset(
              Assets.nextService,
              color: primaryColor,
            ),
            Column(
              children: [
                TextUtils(
                  text: translate(context, 'Next_service_to_be'),
                  style: TextStyles.bodyMedium(),
                ),
                TextUtils(
                  text: dateLabel,
                  style: TextStyles.h1Bold(size: 18, color: primaryColor),
                ),
              ],
            ),
            Row(
              children: [
                Container(height: 30, color: primaryColor, width: 2),
                const Gap(8),
                Column(
                  children: [
                    TextUtils(
                      text: kmLabel,
                      style: TextStyles.h1Bold(size: 22, color: secondryColor),
                    ),
                    TextUtils(
                      text: translate(context, 'KM'),
                      style: TextStyles.caption(color: secondryColor),
                    ),
                  ],
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
