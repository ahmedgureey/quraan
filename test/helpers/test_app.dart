import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/app/app.dart';
import 'package:hanuunkaquraanka/app/routes.dart';
import 'package:hanuunkaquraanka/data/repositories/settings_repository.dart';
import 'package:hanuunkaquraanka/data/repositories/surah_repository.dart';
import 'package:hanuunkaquraanka/data/repositories/user_data_repository.dart';
import 'package:hanuunkaquraanka/data/services/local_json_service.dart';
import 'package:hanuunkaquraanka/features/library/user_data_controller.dart';
import 'package:hanuunkaquraanka/features/settings/settings_controller.dart';
import 'package:hanuunkaquraanka/features/splash/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Builds the real app with in-memory preferences and the real bundled
/// JSON content (assets/data), unless another [repository] is given.
Future<HanuunkaApp> buildTestApp({
  Map<String, Object> prefs = const {},
  SurahRepository? repository,
  bool allowsUnverified = true,
  bool remindOnOpen = false,
}) async {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues(prefs);
  final instance = await SharedPreferences.getInstance();
  return HanuunkaApp(
    remindOnOpen: remindOnOpen,
    settingsController: SettingsController(SettingsRepository(instance)),
    userData: UserDataController(UserDataRepository(instance)),
    surahRepository:
        repository ??
        JsonSurahRepository(
          service: LocalJsonService(),
          allowsUnverified: allowsUnverified,
        ),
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

/// Common phone sizes (logical px).
const Size kSmallAndroid = Size(320, 640);
const Size kLargeAndroid = Size(412, 915);
const Size kIphoneSe = Size(375, 667);
const Size kIphonePro = Size(393, 852);

void setScreenSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Starts the app (past the splash) with the given saved preferences.
Future<void> launchApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  Size size = kIphonePro,
  SurahRepository? repository,
  bool allowsUnverified = true,
  bool remindOnOpen = false,
}) async {
  setScreenSize(tester, size);
  await tester.pumpWidget(
    await buildTestApp(
      prefs: prefs,
      repository: repository,
      allowsUnverified: allowsUnverified,
      remindOnOpen: remindOnOpen,
    ),
  );
  await settle(tester);
  // First run: the welcome stays for a moment, then the list opens.
  if (tester.any(find.byType(SplashScreen))) {
    await tester.pump(SplashScreen.firstRunTime);
    await settle(tester);
  }
}

/// Scrolls the current screen's list until [key] is built, then taps it.
Future<void> tapListRow(WidgetTester tester, String key) async {
  final target = find.byKey(ValueKey(key));
  // The full list has 114 rows: scroll in large steps.
  await tester.scrollUntilVisible(
    target,
    400,
    maxScrolls: 300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
}

/// Taps the app-bar back button in any language (`pageBack()` only finds
/// the English "Back" tooltip).
Future<void> tapBack(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
}

/// Scrolls the current page until [finder] is built and on screen. Surah
/// Details builds its blocks lazily (Phase 20), so anything below the
/// first screen exists only after scrolling to it.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    300,
    maxScrolls: 400,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

/// Opens the backup screen. In the app only My library leads to it, when
/// saved data could not be read.
Future<void> openBackup(WidgetTester tester) async {
  Navigator.of(tester.element(find.byType(Scaffold).last))
      .pushNamed(AppRoutes.backup)
      .ignore();
  await tester.pumpAndSettle();
}

/// Opens Surah [number] from the list and waits for it to load.
Future<void> openSurah(WidgetTester tester, int number) async {
  await tapListRow(tester, 'surah-$number');
  await settle(tester);
}
