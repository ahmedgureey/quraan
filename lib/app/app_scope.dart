import 'package:flutter/widgets.dart';

import '../data/repositories/surah_repository.dart';
import '../data/services/asset_json_loader.dart';
import '../features/settings/settings_controller.dart';

/// Gives screens access to app-wide controllers and services without a DI
/// package (CLAUDE.md §3).
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.settingsController,
    required this.assetLoader,
    required this.surahRepository,
    required super.child,
  });

  final SettingsController settingsController;
  final AssetJsonLoader assetLoader;
  final SurahRepository surahRepository;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      settingsController != oldWidget.settingsController ||
      assetLoader != oldWidget.assetLoader ||
      surahRepository != oldWidget.surahRepository;
}
