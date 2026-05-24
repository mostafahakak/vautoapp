/// Max digits for the national part of the number (after [dialCode], excluding a leading 0).
/// Egypt mobile: 10 digits (e.g. 1xxxxxxxxx). Defaults to 15 (ITU practical max) if unknown.
int maxNationalPhoneDigits(String dialCode) {
  var c = dialCode.trim();
  if (!c.startsWith('+')) {
    c = '+$c';
  }
  const m = <String, int>{
    '+20': 10, // Egypt
    '+1': 10, // US/CA NANP
    '+44': 10, // UK (mobile)
    '+33': 9, // France
    '+49': 11, // Germany (variable; cap high)
    '+966': 9, // Saudi
    '+971': 9, // UAE
    '+965': 8, // Kuwait
    '+973': 8, // Bahrain
    '+974': 8, // Qatar
    '+968': 8, // Oman
  };
  return m[c] ?? 15;
}
