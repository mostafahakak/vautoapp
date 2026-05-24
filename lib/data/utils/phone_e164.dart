/// Normalize national numbers to E.164 for Firebase + backend.
///
/// Egypt (and similar): users often type a leading `0` after the country code
/// is chosen (+20). `+20` + `01282160015` must become `+201282160015`, not
/// `+2001282160015`.
String toE164(String dialCode, String phoneFieldText) {
  var digits = phoneFieldText.replaceAll(RegExp(r'\D'), '');
  while (digits.startsWith('0') && digits.length > 1) {
    digits = digits.substring(1);
  }
  var dc = dialCode.trim();
  if (!dc.startsWith('+')) {
    dc = '+$dc';
  }
  return '$dc$digits';
}
