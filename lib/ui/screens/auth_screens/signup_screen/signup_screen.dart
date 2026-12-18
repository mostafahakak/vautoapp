import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gap/gap.dart';
import 'package:volvo/business/auth/auth_selectors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/custom_app_bar/custom_app_bar.dart';
import 'package:volvo/ui/screens/auth_screens/signup_screen/widgets/signin_button_widget.dart';
import 'package:volvo/ui/screens/auth_screens/signup_screen/widgets/signup_form_widget.dart';

class SignupScreen extends HookWidget {
  final String prefillFirstName;
  final String prefillLastName;
  final String prefillEmail;
  final String initialPhone;
  final String initialDial;

  const SignupScreen({
    super.key,
    this.prefillFirstName = '',
    this.prefillLastName = '',
    this.prefillEmail = '',
    this.initialPhone = '',
    this.initialDial = '+20',
  });

  @override
  Widget build(BuildContext context) {
    final busy = useAuthLoading();
    return Stack(
      children: [
        Scaffold(
          appBar: CustomAppBar(title: translate(context, 'app_title_sign_up')),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextUtils(
                      text: translate(context, 'signup_creating_account_title'),
                      style: TextStyles.h1Bold(
                          color: Theme.of(context).colorScheme.onSurface),
                    ),
                    const Gap(10),
                    TextUtils(
                      width: 70.w,
                      truncate: false,
                      text: translate(
                          context, 'signup_creating_account_subtitle'),
                      style: TextStyles.h2Medium(
                          color: Theme.of(context).colorScheme.onSurface),
                    ),
                    Gap(12),
                    SignupFormWidget(
                      prefillFirstName: prefillFirstName,
                      prefillLastName: prefillLastName,
                      prefillEmail: prefillEmail,
                      initialPhone: initialPhone,
                      initialDial: initialDial,
                    ),
                    const Gap(40),
                    const SignInButtonWidget()
                  ]),
            ),
          ),
        ),
        if (busy)
          ModalBarrier(
            dismissible: false,
            color: Colors.black.withValues(alpha: 0.35),
          ),
        if (busy)
          Center(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(translate(context, 'signup_signing_in_overlay')),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
