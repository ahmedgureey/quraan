import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/constants/build_flags.dart';
import 'core/theme/font_licenses.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/surah_repository.dart';
import 'data/repositories/user_data_repository.dart';
import 'data/services/local_json_service.dart';
import 'features/library/user_data_controller.dart';
import 'features/settings/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    HanuunkaApp(
      settingsController: SettingsController(SettingsRepository(prefs)),
      userData: UserDataController(UserDataRepository(prefs)),
      surahRepository: JsonSurahRepository(
        service: LocalJsonService(),
        allowsUnverified: kAllowUnverifiedContent,
      ),
    ),
  );
}
