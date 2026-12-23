import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/constants/build_flags.dart';
import 'core/theme/font_licenses.dart';
import 'core/widgets/build_error_notice.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/surah_repository.dart';
import 'data/repositories/user_data_repository.dart';
import 'data/services/local_json_service.dart';
import 'data/services/preferences_opener.dart';
import 'features/library/user_data_controller.dart';
import 'features/settings/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  // Debug builds keep Flutter's detailed error widget.
  if (!kDebugMode) ErrorWidget.builder = (_) => const BuildErrorNotice();
  final (:prefs, :available) = await openPreferences();
  runApp(
    HanuunkaApp(
      settingsController: SettingsController(SettingsRepository(prefs)),
      userData: UserDataController(UserDataRepository(prefs)),
      storageAvailable: available,
      surahRepository: JsonSurahRepository(
        service: LocalJsonService(),
        allowsUnverified: kAllowUnverifiedContent,
      ),
    ),
  );
}
