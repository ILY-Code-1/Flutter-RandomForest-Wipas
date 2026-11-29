// Firebase Cloud login smoke test on a connected Android device.
// Supply a dedicated test account; this test signs in and reads app data but
// does not write approval decisions to Firestore.
//
// Example:
//   flutter test -d <device-id> integration_test/approve_flow_test.dart
//     --dart-define=WIPAS_TEST_EMAIL=<email>
//     --dart-define=WIPAS_TEST_PASSWORD=<password>
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:wipas_app/main.dart' as app;

const _testEmail = String.fromEnvironment('WIPAS_TEST_EMAIL');
const _testPassword = String.fromEnvironment('WIPAS_TEST_PASSWORD');

Future<void> _pumpUntil(WidgetTester tester, Finder finder, {Duration timeout = const Duration(seconds: 30)}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 250));
    if (finder.evaluate().isNotEmpty) return;
  }
  throw TestFailure('Timed out waiting for $finder');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Firebase Cloud account can sign in on device',
    (tester) async {
      await app.main();

      await _pumpUntil(tester, find.byKey(const Key('login-email')));
      await tester.enterText(find.byKey(const Key('login-email')), _testEmail);
      await tester.enterText(find.byKey(const Key('login-password')), _testPassword);
      await tester.tap(find.byKey(const Key('login-submit')));

      await _pumpUntil(tester, find.text('Beranda'));
      expect(find.text('Gunakan akun WIPAS dari administrator.'), findsNothing);
    },
    skip: _testEmail.isEmpty || _testPassword.isEmpty,
  );
}
