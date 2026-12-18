import 'package:volvo/data/injector.dart';
import 'package:volvo/data/datasources/remote/volvo_api_service.dart';
import 'package:volvo/data/utils/api_errors.dart';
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
import 'package:volvo/ui/screens/auth_screens/signup_screen/signup_screen.dart';
import 'package:volvo/ui/screens/home_screen/home_screen.dart';

class LoginFormWidget extends HookWidget {
  const LoginFormWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final dispatch = useDispatch();
    final isLoading = useAuthLoading();
    final isLoggedIn = useIsLoggedIn();
    final isGuest = useIsGuest();
    final error = useAuthError();

    final phoneCtrl = useTextEditingController();

    /// Pin code without [useTextEditingController] — PinCodeFields + hooks both dispose the controller.
    final otpDigits = useState('');
    final step = useState(0);
    final dialCode = useState('+20');
    final verificationId = useState<String?>(null);
    final resendToken = useState<int?>(null);

    /// True after instant SMS verification succeeded — skip manual OTP to avoid double sign-in.
    final otpDisabledAfterAuto = useRef(false);

    useEffect(() {
      if (!isLoggedIn || isGuest) return null;
      var cancelled = false;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final pending = dispatch(FetchUserCarsAction());
        if (pending is Future) await pending;
        await Future<void>.delayed(const Duration(milliseconds: 120));
        if (!context.mounted || cancelled) return;
        final hasCars = store.state.volvoData.userCars.isNotEmpty;
        UI.pushReplaceAll(
          context,
          hasCars ? const HomeScreen() : const ChooseYourCarScreen(),
        );
      });
      return () => cancelled = true;
    }, [isLoggedIn, isGuest]);

    useEffect(() {
      if (isGuest) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!context.mounted) return;
          UI.pushReplaceAll(context, const HomeScreen());
        });
      }
      return null;
    }, [isGuest]);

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
      otpDisabledAfterAuto.value = false;
      otpDigits.value = '';
      final maxLen = maxNationalPhoneDigits(dialCode.value);
      var nationalDigits = phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
      while (nationalDigits.startsWith('0') && nationalDigits.length > 1) {
        nationalDigits = nationalDigits.substring(1);
      }
      if (nationalDigits.length > maxLen) {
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
      dispatch(SetAuthLoadingAction(true));
      if (!resend) {
        try {
          final response = await locator<VolvoApiService>()
              .checkMobileRegistered(mobileE164: e164);
          final exists = parseVolvoDataMap(response.data)?['exists'];
          if (response.statusCode != 200 || exists is! bool)
            throw StateError('Account lookup failed');
          if (!context.mounted) return;
          if (!exists) {
            dispatch(SetAuthLoadingAction(false));
            Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => SignupScreen(
                    initialPhone: phoneCtrl.text,
                    initialDial: dialCode.value)));
            return;
          }
        } catch (_) {
          dispatch(SetAuthLoadingAction(false));
          if (context.mounted)
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(Directionality.of(context) == TextDirection.rtl
                    ? 'تعذر التحقق من الرقم. حاول مرة أخرى'
                    : 'Could not check this number. Please retry.')));
          return;
        }
      }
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
        verificationCompleted: (PhoneAuthCredential credential) async {
          if (otpDisabledAfterAuto.value) return;
          otpDisabledAfterAuto.value = true;
          try {
            final userCred =
                await FirebaseAuth.instance.signInWithCredential(credential);
            final token = await userCred.user?.getIdToken();
            if (token == null) {
              otpDisabledAfterAuto.value = false;
              return;
            }
            final full = toE164(dialCode.value, phoneCtrl.text);
            await dispatch(
              FirebasePhoneAuthAction(
                mobileE164: full,
                idToken: token,
              ),
            );
            dispatch(SetAuthLoadingAction(false));
          } catch (_) {
            otpDisabledAfterAuto.value = false;
            dispatch(SetAuthLoadingAction(false));
          }
        },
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
      if (otpDisabledAfterAuto.value) return;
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
          Row(
            children: [
              CountryCodePicker(
                onChanged: (c) => dialCode.value = c.dialCode ?? '+20',
                initialSelection: 'EG',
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
          const Gap(12),
          TextUtils(
            text: translate(context, 'login_or'),
            style: TextStyles.subtitleMedium(
                size: 16, color: Theme.of(context).colorScheme.onSurface),
          ),
          const Gap(16),
          _SocialLoginButtons(dispatch: dispatch, context: context),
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
          key: ValueKey('login-otp-${step.value}'),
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
          text: translate(context, 'login_verify_continue'),
        ),
        TextButton(
          onPressed: isLoading
              ? null
              : () {
                  if (resendToken.value != null) {
                    sendOtp(resend: true);
                  } else {
                    sendOtp(resend: false);
                  }
                },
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
            otpDisabledAfterAuto.value = false;
          },
          child: TextUtils(
            text: translate(context, 'login_change_phone'),
            style: TextStyles.subtitleMedium(
                color: Theme.of(context).colorScheme.primary),
          ),
        ),
      ],
    );
  }
}

class _SocialLoginButtons extends StatelessWidget {
  final Function dispatch;
  final BuildContext context;

  const _SocialLoginButtons({required this.dispatch, required this.context});

  Future<void> _handleSocial(Future<SocialAuthResult> Function() signIn) async {
    try {
      dispatch(SetAuthLoadingAction(true));
      final socialResult = await signIn();
      final action = SocialSignInAction(idToken: socialResult.idToken);
      await dispatch(action);
      dispatch(SetAuthLoadingAction(false));

      if (!context.mounted) return;
      final result = action.result;
      if (result == null) return;

      if (result.exists) {
        final hasCars = store.state.volvoData.userCars.isNotEmpty;
        UI.pushReplaceAll(
          context,
          hasCars ? const HomeScreen() : const ChooseYourCarScreen(),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(translate(context, 'social_user_not_found')),
            backgroundColor: errorPrimaryColor,
          ),
        );
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => SignupScreen(
              prefillFirstName: result.firstName,
              prefillLastName: result.lastName,
              prefillEmail: result.email,
            ),
          ),
        );
      }
    } catch (e) {
      dispatch(SetAuthLoadingAction(false));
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
            onPressed: () => _handleSocial(signInWithApple),
            icon: Icons.apple,
            label: translate(context, 'social_sign_in_apple'),
            backgroundColor: Colors.black,
            textColor: Colors.white,
          ),
        if (Platform.isIOS) const Gap(12),
        _socialButton(
          onPressed: () => _handleSocial(signInWithGoogle),
          icon: null,
          label: translate(context, 'social_sign_in_google'),
          backgroundColor: Colors.white,
          textColor: Colors.black87,
          borderColor: Colors.grey.shade300,
          isGoogle: true,
        ),
      ],
    );
  }

  Widget _socialButton({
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
