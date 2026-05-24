import 'package:flutter/material.dart';
import 'package:volvo/ui/screens/splash_screen/splash_screen.dart';

class Routes {
  static Map<String, WidgetBuilder> routes = {
    "/splash": (context) => const SplashScreen(),
  };
}
