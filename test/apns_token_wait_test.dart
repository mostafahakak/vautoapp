import 'package:flutter_test/flutter_test.dart';
import 'package:volvo/data/utils/apns_token_wait.dart';

void main() {
  test('returns as soon as a token is present and does not sleep', () async {
    var reads = 0;
    var sleeps = 0;
    final ready = await waitForNonEmptyToken(
      readToken: () async {
        reads++;
        return 'apns';
      },
      sleep: (_) async {
        sleeps++;
      },
    );
    expect(ready, isTrue);
    expect(reads, 1);
    expect(sleeps, 0);
  });

  test('treats an empty token as missing and then succeeds', () async {
    final values = <String?>['', null, 'token'];
    var sleeps = 0;
    final ready = await waitForNonEmptyToken(
      readToken: () async => values.removeAt(0),
      attempts: 5,
      sleep: (_) async {
        sleeps++;
      },
    );
    expect(ready, isTrue);
    expect(sleeps, 2);
    expect(values, isEmpty);
  });

  test('stops after the last miss without an extra sleep', () async {
    var reads = 0;
    var sleeps = 0;
    final ready = await waitForNonEmptyToken(
      readToken: () async {
        reads++;
        return null;
      },
      attempts: 3,
      sleep: (_) async {
        sleeps++;
      },
    );
    expect(ready, isFalse);
    expect(reads, 3);
    expect(sleeps, 2);
  });
}
