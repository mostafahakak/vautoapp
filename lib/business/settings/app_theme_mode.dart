import 'package:flutter/material.dart';
import 'package:volvo/business/settings/state.dart';

ThemeMode themeModeForSettings(SettingsState s) {
  final can = s.serverUserCanChangeTheme;
  final t = (can ? s.theme : s.serverAppThemeDefault).toLowerCase().trim();
  if (t == 'dark') return ThemeMode.dark;
  if (t == 'system') return ThemeMode.system;
  return ThemeMode.light;
}
