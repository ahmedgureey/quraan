import 'package:flutter/material.dart';

import '../core/constants/build_flags.dart';
import '../features/about/about_screen.dart';
import '../features/dev_showcase/design_showcase_screen.dart';
import '../features/language/language_screen.dart';
import '../features/search/search_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/surah_details/surah_details_screen.dart';
import '../features/surah_list/surah_list_screen.dart';

/// Route names. See SCREEN_FLOW.md §1 (route table).
abstract final class AppRoutes {
  static const String splash = '/';
  static const String language = '/language';
  static const String surahs = '/surahs';
  static const String surah = '/surah';
  static const String search = '/search';
  static const String settings = '/settings';
  static const String about = '/about';

  /// Development only (see [kDesignShowcaseEnabled]).
  static const String designShowcase = '/dev/design-system';
}

enum LanguageScreenMode { firstRun, change }

@immutable
final class SurahRouteArgs {
  const SurahRouteArgs({required this.number, this.focusItemId});

  final int number;
  final String? focusItemId;
}

Route<void> onGenerateRoute(RouteSettings settings) {
  final Widget page = switch (settings.name) {
    AppRoutes.splash => const SplashScreen(),
    AppRoutes.language => LanguageScreen(
      mode: settings.arguments is LanguageScreenMode
          ? settings.arguments! as LanguageScreenMode
          : LanguageScreenMode.firstRun,
    ),
    AppRoutes.surahs => const SurahListScreen(),
    AppRoutes.surah when settings.arguments is SurahRouteArgs =>
      SurahDetailsScreen(args: settings.arguments! as SurahRouteArgs),
    AppRoutes.search => const SearchScreen(),
    AppRoutes.settings => const SettingsScreen(),
    AppRoutes.about => const AboutScreen(),
    // Compile-time guard: removed from release builds by tree shaking.
    AppRoutes.designShowcase when kDesignShowcaseEnabled =>
      const DesignShowcaseScreen(),
    // Unknown routes or missing arguments fall back to the home list.
    _ => const SurahListScreen(),
  };
  return MaterialPageRoute<void>(builder: (_) => page, settings: settings);
}
