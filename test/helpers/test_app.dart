import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/app/app.dart';
import 'package:hanuunkaquraanka/data/repositories/settings_repository.dart';
import 'package:hanuunkaquraanka/data/services/asset_json_loader.dart';
import 'package:hanuunkaquraanka/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Builds the real app with in-memory preferences.
Future<HanuunkaApp> buildTestApp({Map<String, Object> prefs = const {}}) async {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues(prefs);
  final instance = await SharedPreferences.getInstance();
  return HanuunkaApp(
    settingsController: SettingsController(SettingsRepository(instance)),
    assetLoader: AssetJsonLoader(),
  );
}

/// Lets real async asset I/O complete, then settles route transitions.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }
}
