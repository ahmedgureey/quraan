import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/theme/font_licenses.dart';
import 'data/repositories/settings_repository.dart';
import 'data/services/asset_json_loader.dart';
import 'features/settings/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    HanuunkaApp(
      settingsController: SettingsController(SettingsRepository(prefs)),
      assetLoader: AssetJsonLoader(),
    ),
  );
}
