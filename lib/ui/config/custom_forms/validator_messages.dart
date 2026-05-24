import 'package:volvo/main.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';

Map<String, String Function(Object)>? constValidationMessages = {
  'required': (error) =>
      translate(navigatorKey.currentState!.context, "Required"),
  'minLength': (error) => translate(
      navigatorKey.currentState!.context, "Password must exceed 6 characters"),
  'phoneValidation': (error) => translate(
      navigatorKey.currentState!.context, "Please Enter a valid Phone Number"),
  'phoneLength': (error) => translate(
      navigatorKey.currentState!.context, "Please Enter a valid Phone Number"),
  'mustMatch': (error) =>
      translate(navigatorKey.currentState!.context, "Password Must Match"),
  'email': (error) =>
      translate(navigatorKey.currentState!.context, "Invalid email address"),
  'number': (error) =>
      translate(navigatorKey.currentState!.context, "Please Enter Numbers"),
  'weak': (error) => translate(navigatorKey.currentState!.context, "Weak"),
  'average': (error) =>
      translate(navigatorKey.currentState!.context, "average"),
  'Strong': (error) => translate(navigatorKey.currentState!.context, "Strong")
};
