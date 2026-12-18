import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:volvo/business/auth/auth_actions.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/gen/assets.gen.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/config/ui.dart';
import 'package:volvo/ui/screens/auth_screens/login_screen/widgets/login_form_widget.dart';
import 'package:volvo/ui/screens/auth_screens/login_screen/widgets/sign_up_button_widget.dart';
import 'package:volvo/ui/screens/home_screen/home_screen.dart';

class LoginScreen extends HookWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dispatch = useDispatch();

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Gap(10.h),
            TextUtils(
              text: translate(context, 'login_lets_sign_you_in'),
              style: TextStyles.h1Bold(color:Theme.of(context).colorScheme.onSurface),
            ),
            const Gap(10),
            TextUtils(
              width: 70.w,
              truncate: false,
              text: translate(context, 'login_welcome_back'),
              style: TextStyles.h2Medium(color:Theme.of(context).colorScheme.onSurface),
            ),
            TextUtils(
              width: 70.w,
              truncate: false,
              text: translate(context, 'login_youve_been_missed'),
              style: TextStyles.h2Medium(color:Theme.of(context).colorScheme.onSurface),
            ),
            const Gap(60),
            const LoginFormWidget(),
            const Gap(24),
            Center(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                onTap: () {
                  dispatch(ContinueAsGuestAction());
                  if (!context.mounted) return;
                  UI.pushReplaceAll(context, const HomeScreen());
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: shadow1,
                    color: whiteColor,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        SvgPicture.asset(
                          Assets.profile,
                          color: primaryColor,
                        ),
                        const Gap(12),
                        TextUtils(
                            text: translate(context, 'sign_in_guest'),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ))
                      ],
                    ),
                  ),
                ),
              ),
            ),
            ),
            const Gap(55),
            const SignUpButtonWidget()
          ]),
        ),
      ),
    );
  }
}
