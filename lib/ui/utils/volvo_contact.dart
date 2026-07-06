import 'package:url_launcher/url_launcher.dart';

/// Fallback defaults if dashboard config is empty.
const String kVolvoWhatsAppFallbackE164 = '201011240268';
const String kVolvoTechHotlineFallbackE164 = '201011240268';

String normalizePhoneForDial(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';
  final keepPlus = trimmed.startsWith('+');
  final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return '';
  return keepPlus ? '+$digits' : digits;
}

String formatPhoneDisplay(String raw) {
  final normalized = normalizePhoneForDial(raw);
  if (normalized.isEmpty) return '';
  return normalized.startsWith('+') ? normalized : '+$normalized';
}

Future<bool> openVolvoWhatsApp({
  required String phoneE164,
  String? message,
}) async {
  final normalized = normalizePhoneForDial(phoneE164);
  if (normalized.isEmpty) return false;
  final waNumber =
      normalized.startsWith('+') ? normalized.substring(1) : normalized;
  final encoded =
      message != null && message.isNotEmpty ? Uri.encodeComponent(message) : '';
  final uri = Uri.parse(encoded.isEmpty
      ? 'https://wa.me/$waNumber'
      : 'https://wa.me/$waNumber?text=$encoded');
  if (await canLaunchUrl(uri)) {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
  return false;
}

Future<bool> callPhoneNumber(String phoneE164) async {
  final normalized = normalizePhoneForDial(phoneE164);
  if (normalized.isEmpty) return false;
  final uri = Uri.parse('tel:$normalized');
  if (await canLaunchUrl(uri)) {
    return launchUrl(uri);
  }
  return false;
}
