import 'package:url_launcher/url_launcher.dart';

/// Volvo Egypt WhatsApp (same number for technical assistance, roadside, contact).
const String kVolvoWhatsAppE164 = '201011240268';

/// Technical assistance hotline (working hours 9:00–18:00 local).
const String kVolvoTechHotlineE164 = '201011240268';

Future<bool> openVolvoWhatsApp({String? message}) async {
  final encoded = message != null && message.isNotEmpty
      ? Uri.encodeComponent(message)
      : '';
  final uri = Uri.parse(encoded.isEmpty
      ? 'https://wa.me/$kVolvoWhatsAppE164'
      : 'https://wa.me/$kVolvoWhatsAppE164?text=$encoded');
  if (await canLaunchUrl(uri)) {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
  return false;
}
