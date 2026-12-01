import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/main.dart' as app;
import 'package:integration_test/integration_test.dart';

/// Launches the real app on a device or emulator (no network required).
/// Run: flutter test integration_test
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app launches and reaches a first screen', (tester) async {
    await app.main();
    await tester.pumpAndSettle(const Duration(seconds: 2));

    final onLanguage = find.byKey(const ValueKey('language-confirm'));
    final onHome = find.byKey(const ValueKey('open-sample-surah'));
    expect(
      onLanguage.evaluate().isNotEmpty || onHome.evaluate().isNotEmpty,
      isTrue,
    );
  });
}
