import 'package:flutter/widgets.dart';

/// Shows [ar] when the app locale is Arabic if non-empty; otherwise [en].
/// For non-Arabic locales, prefers [en] then [ar]. Empty strings are skipped.
String localizedEnAr(BuildContext context, String en, String? ar) {
  final a = (ar ?? '').trim();
  final e = en.trim();
  final lang = Localizations.localeOf(context).languageCode.toLowerCase();
  if (lang.startsWith('ar')) {
    return a.isNotEmpty ? a : e;
  }
  return e.isNotEmpty ? e : a;
}
