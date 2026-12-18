/// Poll [readToken] until it returns a non-empty value, or [attempts] run out.
///
/// Returns true when a token was seen. The pause after a miss is skipped on
/// the final attempt.
Future<bool> waitForNonEmptyToken({
  required Future<String?> Function() readToken,
  int attempts = 10,
  Duration step = const Duration(milliseconds: 300),
  Future<void> Function(Duration delay)? sleep,
}) async {
  final pause = sleep ?? (Duration delay) => Future<void>.delayed(delay);
  for (var i = 0; i < attempts; i++) {
    final token = await readToken();
    if (token != null && token.isNotEmpty) return true;
    if (i < attempts - 1) {
      await pause(step);
    }
  }
  return false;
}
