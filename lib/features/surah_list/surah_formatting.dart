import '../../core/localization/generated/app_localizations.dart';
import '../../data/models/surah.dart';

/// "Makki · 7 āyāt" in the current language. Shared by list, search, details.
String surahMetadata(AppLocalizations l10n, SurahSummary surah) {
  final revelation = switch (surah.revelation) {
    RevelationType.makki => l10n.revelationMakki,
    RevelationType.madani => l10n.revelationMadani,
  };
  return '$revelation · ${l10n.ayahCount(surah.ayahCount)}';
}
