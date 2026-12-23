import 'package:flutter/widgets.dart';

import '../data/repositories/surah_repository.dart';
import '../features/library/user_data_controller.dart';
import '../features/settings/settings_controller.dart';

/// Gives screens access to app-wide controllers and services without a DI
/// package (CLAUDE.md §3).
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.settingsController,
    required this.surahRepository,
    required this.userData,
    this.storageAvailable = true,
    this.remindOnOpen = true,
    required super.child,
  });

  final SettingsController settingsController;
  final SurahRepository surahRepository;

  /// Favorites, bookmarks, history, reading positions and notes.
  final UserDataController userData;

  /// False when the device's storage could not be opened: saved data is
  /// neither shown nor touched, and changes last only until the app closes.
  final bool storageAvailable;

  /// Whether a short reminder is shown when the app opens. Always on in the
  /// app; most widget tests turn it off.
  final bool remindOnOpen;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      settingsController != oldWidget.settingsController ||
      surahRepository != oldWidget.surahRepository ||
      userData != oldWidget.userData ||
      storageAvailable != oldWidget.storageAvailable ||
      remindOnOpen != oldWidget.remindOnOpen;
}
