import 'dart:io' show Platform;

import 'package:country_code_picker/country_code_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:volvo/business/auth/auth_actions.dart';
import 'package:volvo/business/auth/auth_selectors.dart';
import 'package:volvo/business/base/hooks.dart' show useDispatch, store;
import 'package:volvo/business/volvo_data/volvo_data_actions.dart';
import 'package:volvo/data/datasources/remote/volvo_api_service.dart';
import 'package:volvo/data/injector.dart';
import 'package:volvo/data/utils/api_errors.dart';
import 'package:volvo/data/utils/phone_e164.dart';
import 'package:volvo/data/utils/phone_national_limits.dart';
import 'package:volvo/ui/buttons/loading_button.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/config/ui.dart';
import 'package:volvo/ui/screens/auth_screens/choose_your_car_screen/choose_your_car_screen.dart';
import 'package:volvo/ui/screens/auth_screens/ios_apns_phone_auth.dart';
import 'package:volvo/ui/screens/auth_screens/social_auth_helper.dart';
import 'package:volvo/ui/screens/home_screen/home_screen.dart';

class SignupFormWidget extends HookWidget {
  final String prefillFirstName;
  final String prefillLastName;
  final String prefillEmail;
  final String initialPhone;
  final String initialDial;

  const SignupFormWidget({
    super.key,
    this.prefillFirstName = '',
    this.prefillLastName = '',
    this.prefillEmail = '',
    this.initialPhone = '',
    this.initialDial = '+20',
  });

  @override
  Widget build(BuildContext context) {
    final dispatch = useDispatch();
    final isLoading = useAuthLoading();
    final isLoggedIn = useIsLoggedIn();
    final error = useAuthError();

    final firstNameCtrl = useTextEditingController(text: prefillFirstName);
    final lastNameCtrl = useTextEditingController(text: prefillLastName);
    final phoneCtrl = useTextEditingController(text: initialPhone);
    final otpDigits = useState('');
    final step = useState(0);
    final dialCode = useState(initialDial);
    final verificationId = useState<String?>(null);
    final resendToken = useState<int?>(null);
    final socialEmail = useState<String>(prefillEmail);

    useEffect(() {
      if (!isLoggedIn) return null;
      var cancelled = false;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final pending = dispatch(FetchUserCarsAction());
        if (pending is Future) await pending;
        await Future<void>.delayed(const Duration(milliseconds: 120));
        if (!context.mounted || cancelled) return;
        final hasCars = store.state.volvoData.userCars.isNotEmpty;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              hasCars
                  ? translate(context, 'signup_welcome_back_snack')
                  : translate(context, 'signup_welcome_add_car_snack'),
            ),
          ),
        );
        UI.pushReplaceAll(
          context,
          hasCars ? const HomeScreen() : const ChooseYourCarScreen(),
        );
      });
      return () => cancelled = true;
    }, [isLoggedIn]);

    useEffect(() {
      if (error.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error),
              backgroundColor: errorPrimaryColor,
            ),
          );
        });
      }
      return null;
    }, [error]);

    Future<void> sendOtp({bool resend = false}) async {
      final fn = firstNameCtrl.text.trim();
      final ln = lastNameCtrl.text.trim();
      if (fn.isEmpty || ln.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(translate(context, 'snack_enter_names'))),
        );
        return;
      }
      final maxLen = maxNationalPhoneDigits(dialCode.value);
      var nationalDigits = phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
      while (nationalDigits.startsWith('0') && nationalDigits.length > 1) {
        nationalDigits = nationalDigits.substring(1);
      }
      if (nationalDigits.length > maxLen) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              translate(context, 'snack_phone_wrong_length')
                  .replaceAll('{n}', '$maxLen'),
            ),
          ),
        );
        return;
      }
      final e164 = toE164(dialCode.value, phoneCtrl.text);
      if (e164.length < 8) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(translate(context, 'snack_enter_phone'))),
        );
        return;
      }
      if (!resend) {
        try {
          final api = locator<VolvoApiService>();
          final r = await api.checkMobileRegistered(mobileE164: e164);
          if (r.statusCode == 200) {
            final map = parseVolvoDataMap(r.data);
            if (map != null && map['exists'] == true) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text(translate(context, 'auth_phone_already_exists')),
                ),
              );
              return;
            }
          }
        } catch (_) {
          // If check fails, continue with Firebase so users are not blocked offline.
        }
      }
      otpDigits.value = '';
      dispatch(SetAuthLoadingAction(true));
      // iOS rejects the SMS session with "Invalid token." until Auth has the APNs token.
      await ensureApnsTokenForPhoneAuth();
      if (!context.mounted) {
        dispatch(SetAuthLoadingAction(false));
        return;
      }
      FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: e164,
        timeout: const Duration(seconds: 120),
        forceResendingToken: resend ? resendToken.value : null,
        verificationCompleted: (PhoneAuthCredential credential) async {},
        verificationFailed: (FirebaseAuthException e) {
          dispatch(SetAuthLoadingAction(false));
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content:
                    Text(e.message ?? translate(context, 'error_sms_failed'))),
          );
        },
        codeSent: (String vid, int? forceResendingToken) {
          verificationId.value = vid;
          resendToken.value = forceResendingToken;
          step.value = 1;
          dispatch(SetAuthLoadingAction(false));
        },
        codeAutoRetrievalTimeout: (String _) {},
      );
    }

    Future<void> verifyOtp([String? smsFromPinField]) async {
      final vid = verificationId.value;
      final code = (smsFromPinField ?? otpDigits.value).trim();
      if (vid == null || code.length != 6) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(translate(context, 'snack_enter_sms_code'))),
        );
        return;
      }
      dispatch(SetAuthLoadingAction(true));
      try {
        final cred = PhoneAuthProvider.credential(
          verificationId: vid,
          smsCode: code,
        );
        final userCred = await FirebaseAuth.instance.signInWithCredential(cred);
        final token = await userCred.user?.getIdToken();
        if (token == null) {
          dispatch(SetAuthLoadingAction(false));
          return;
        }
        final e164 = toE164(dialCode.value, phoneCtrl.text);
        await dispatch(
          FirebasePhoneAuthAction(
            mobileE164: e164,
            idToken: token,
            firstName: firstNameCtrl.text.trim(),
            lastName: lastNameCtrl.text.trim(),
            email: socialEmail.value.isNotEmpty ? socialEmail.value : null,
          ),
        );
      } on FirebaseAuthException catch (e) {
        dispatch(SetAuthLoadingAction(false));
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(e.message ?? translate(context, 'error_invalid_code'))),
        );
      } catch (e) {
        dispatch(SetAuthLoadingAction(false));
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    }

    if (step.value == 0) {
      final maxDigits = maxNationalPhoneDigits(dialCode.value);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SignupSocialButtons(
            onResult: (result) {
              firstNameCtrl.text = result.firstName;
              lastNameCtrl.text = result.lastName;
              socialEmail.value = result.email;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(translate(context, 'social_prefilled_name')),
                ),
              );
            },
          ),
          const Gap(16),
          TextUtils(
            text: translate(context, 'login_or'),
            style: TextStyles.subtitleMedium(
                size: 16, color: Theme.of(context).colorScheme.onSurface),
          ),
          const Gap(16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: firstNameCtrl,
                  decoration: InputDecoration(
                    labelText: translate(context, 'signup_first_name'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const Gap(12),
              Expanded(
                child: TextField(
                  controller: lastNameCtrl,
                  decoration: InputDecoration(
                    labelText: translate(context, 'signup_last_name'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const Gap(16),
          Row(
            children: [
              CountryCodePicker(
                onChanged: (c) => dialCode.value = c.dialCode ?? '+20',
                initialSelection: initialDial,
                favorite: const ['+20', 'EG'],
                showCountryOnly: false,
                showOnlyCountryWhenClosed: false,
                alignLeft: false,
                textStyle: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 15),
                dialogTextStyle: const TextStyle(color: Colors.black),
                searchDecoration: const InputDecoration(
                  hintText: 'Search',
                  hintStyle: TextStyle(color: Colors.black54),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  maxLength: maxDigits,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(maxDigits),
                  ],
                  decoration: InputDecoration(
                    labelText: translate(context, 'login_phone_label'),
                    counterText: '',
                    labelStyle: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const Gap(24),
          LoadingButton(
            busy: isLoading,
            onPressed: () => sendOtp(resend: false),
            text: translate(context, 'login_send_code'),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextUtils(
          text: translate(context, 'login_enter_code_title'),
          style: TextStyles.h2Medium(
              color: Theme.of(context).colorScheme.onSurface),
        ),
        const Gap(16),
        PinCodeTextField(
          key: ValueKey('signup-otp-${step.value}'),
          appContext: context,
          length: 6,
          keyboardType: TextInputType.number,
          onChanged: (v) => otpDigits.value = v,
          textStyle: const TextStyle(color: Colors.black, fontSize: 20),
          pinTheme: PinTheme(
            shape: PinCodeFieldShape.box,
            borderRadius: BorderRadius.circular(8),
            fieldHeight: 48,
            fieldWidth: 40,
            activeFillColor: whiteColor,
            inactiveFillColor: whiteColor,
            selectedFillColor: whiteColor,
            activeColor: primaryColor,
            inactiveColor: greyLightColor,
            selectedColor: primaryColor,
          ),
          enableActiveFill: true,
          onCompleted: (pin) => verifyOtp(pin),
        ),
        const Gap(16),
        LoadingButton(
          busy: isLoading,
          onPressed: () => verifyOtp(),
          text: translate(context, 'signup_verify_create'),
        ),
        TextButton(
          onPressed: isLoading
              ? null
              : () => sendOtp(resend: resendToken.value != null),
          child: TextUtils(
            text: translate(context, 'login_resend_code'),
            style: TextStyles.subtitleMedium(
                color: Theme.of(context).colorScheme.primary),
          ),
        ),
        TextButton(
          onPressed: () {
            step.value = 0;
            otpDigits.value = '';
          },
          child: TextUtils(
            text: translate(context, 'signup_back'),
            style: TextStyles.subtitleMedium(
                color: Theme.of(context).colorScheme.primary),
          ),
        ),
      ],
    );
  }
}

class _SignupSocialButtons extends StatelessWidget {
  final void Function(SocialAuthResult result) onResult;

  const _SignupSocialButtons({required this.onResult});

  Future<void> _handleSocial(
    BuildContext context,
    Future<SocialAuthResult> Function() signIn,
  ) async {
    try {
      final result = await signIn();
      onResult(result);
    } catch (e) {
      if (!context.mounted) return;
      if (e.toString().contains('cancelled') || e.toString().contains('cancel'))
        return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(e.toString()), backgroundColor: errorPrimaryColor),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (Platform.isIOS)
          _socialButton(
            context: context,
            onPressed: () => _handleSocial(context, signInWithApple),
            icon: Icons.apple,
            label: translate(context, 'social_register_with_apple'),
            backgroundColor: Colors.black,
            textColor: Colors.white,
          ),
        if (Platform.isIOS) const Gap(12),
        _socialButton(
          context: context,
          onPressed: () => _handleSocial(context, signInWithGoogle),
          icon: null,
          label: translate(context, 'social_register_with_google'),
          backgroundColor: Colors.white,
          textColor: Colors.black87,
          borderColor: Colors.grey.shade300,
          isGoogle: true,
        ),
      ],
    );
  }

  Widget _socialButton({
    required BuildContext context,
    required VoidCallback onPressed,
    required IconData? icon,
    required String label,
    required Color backgroundColor,
    required Color textColor,
    Color? borderColor,
    bool isGoogle = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: backgroundColor,
          side: BorderSide(color: borderColor ?? backgroundColor),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isGoogle)
              Image.network(
                'https://www.gstatic.com/firebasejs/ui/2.0.0/images/auth/google.svg',
                height: 20,
                width: 20,
                errorBuilder: (_, __, ___) =>
                    Icon(Icons.g_mobiledata, size: 24, color: textColor),
              )
            else if (icon != null)
              Icon(icon, color: textColor, size: 24),
            const SizedBox(width: 12),
            Text(label,
                style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
