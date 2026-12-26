import 'package:flutter/material.dart';

import '../core/constants/build_flags.dart';
import '../features/about/about_screen.dart';
import '../features/backup/backup_screen.dart';
import '../features/dev_showcase/design_showcase_screen.dart';
import '../features/library/library_screen.dart';
import '../features/library/note_screen.dart';
import '../features/reminder/reminder_on_open.dart';
import '../features/search/search_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/surah_details/surah_details_screen.dart';
import '../features/surah_list/surah_list_screen.dart';
import '../features/topics/topic_screen.dart';

/// Route names. See SCREEN_FLOW.md §1. A single flat stack rooted at the
/// Surah list: no tabs, no bottom navigation.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String surahs = '/surahs';
  static const String surah = '/surah';
  static const String search = '/search';
  static const String settings = '/settings';
  static const String about = '/about';

  /// The teachings of one topic; the argument is the topic's ID.
  static const String topic = '/topic';

  /// Favorites, bookmarks, recently viewed and notes (Phase 24).
  static const String library = '/library';

  /// The note editor of one Surah ([SurahRouteArgs]).
  static const String note = '/note';

  /// Backup and restore of the reader's own data (Phase 27). Reached only
  /// from My library, when saved data could not be read.
  static const String backup = '/backup';

  /// Development only (see [kDesignShowcaseEnabled]).
  static const String designShowcase = '/dev/design-system';
}

@immutable
final class SurahRouteArgs {
  const SurahRouteArgs({required this.number, this.focusItemId});

  final int number;

  /// A teaching to scroll to on open (from a teaching search result).
  final String? focusItemId;
}

Widget _pageFor(RouteSettings settings) => switch (settings.name) {
  AppRoutes.splash => const SplashScreen(),
  AppRoutes.surahs => const ReminderOnOpen(child: SurahListScreen()),
  AppRoutes.surah when settings.arguments is SurahRouteArgs =>
    SurahDetailsScreen(args: settings.arguments! as SurahRouteArgs),
  AppRoutes.search => const SearchScreen(),
  AppRoutes.topic when settings.arguments is String => TopicScreen(
    topicId: settings.arguments! as String,
  ),
  AppRoutes.library => const LibraryScreen(),
  AppRoutes.note when settings.arguments is SurahRouteArgs => NoteScreen(
    number: (settings.arguments! as SurahRouteArgs).number,
  ),
  AppRoutes.settings => const SettingsScreen(),
  AppRoutes.backup => const BackupScreen(),
  AppRoutes.about => const AboutScreen(),
  // Compile-time guard: removed from release builds by tree shaking.
  AppRoutes.designShowcase when kDesignShowcaseEnabled =>
    const DesignShowcaseScreen(),
  // Unknown routes or missing arguments fall back to the home list.
  _ => const SurahListScreen(),
};

/// Platform-native transitions: Android back gesture/predictive back and the
/// iOS edge-swipe come from [MaterialPageRoute].
Route<void> onGenerateRoute(RouteSettings settings) => MaterialPageRoute<void>(
  builder: (_) => _pageFor(settings),
  settings: settings,
);

/// Subtle cross-fade used once, when leaving the splash screen.
Route<void> fadeRouteTo(String name) => PageRouteBuilder<void>(
  settings: RouteSettings(name: name),
  transitionDuration: const Duration(milliseconds: 300),
  pageBuilder: (_, _, _) => _pageFor(RouteSettings(name: name)),
  transitionsBuilder: (context, animation, _, child) =>
      FadeTransition(opacity: animation, child: child),
);

/// Opens the note editor of Surah [number].
void openNote(BuildContext context, int number) {
  if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
  Navigator.of(context)
      .pushNamed(AppRoutes.note, arguments: SurahRouteArgs(number: number));
}

/// Opens the teachings of the topic with this [id].
void openTopic(BuildContext context, String id) {
  if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
  Navigator.of(context).pushNamed(AppRoutes.topic, arguments: id);
}

/// Opens Surah [number] from a list (Surah list, search results). Does
/// nothing if the calling screen is no longer on top: Navigator already
/// cancels pointers on push, and this also covers non-pointer activation
/// (keyboard, accessibility) so one Surah is never stacked twice.
void openSurah(BuildContext context, int number, {String? focusItemId}) {
  if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
  Navigator.of(context).pushNamed(
    AppRoutes.surah,
    arguments: SurahRouteArgs(number: number, focusItemId: focusItemId),
  );
}
