import 'package:async_redux/async_redux.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/config/ui.dart';
import 'package:volvo/ui/screens/auth_screens/login_screen/login_screen.dart';
import 'package:volvo/ui/screens/auth_screens/signup_screen/signup_screen.dart';

class SignInButtonWidget extends HookWidget {
  const SignInButtonWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dispatch = useDispatch();
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Center(
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                  text: translate(context, 'auth_prompt_have_account'),
                  style: Theme.of(context).textTheme.titleMedium!.copyWith()),
              WidgetSpan(
                child: InkWell(
                  onTap: () {
                    UI.pushReplaceAll(context, LoginScreen());
                    //Navigate To Sign Up Screen
                    // dispatch(NavigateAction.pushNamed("/sendPhoneOtpScreen"));
                  },
                  child: TextUtils(
                      text: translate(context, 'auth_sign_in_link'),
                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                            color: primaryColor,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                          )),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
