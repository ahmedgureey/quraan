import '../../core/constants/app_language.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/widgets/reference_label.dart';
import '../../data/models/content_metadata.dart';
import '../../data/models/reference.dart';
import '../../data/models/surah_summary.dart';

/// Surah name in [language]. If a transliteration is missing, the canonical
/// Arabic name is shown (never an unrelated text).
String surahName(SurahSummary surah, AppLanguage language) =>
    surah.names.of(language) ?? surah.names.ar ?? surah.id;

/// "2. Al-Baqarah" in the current language.
String numberedSurahName(SurahSummary surah, AppLanguage language) =>
    '${surah.number}. ${surahName(surah, language)}';

/// "Makki · 7 āyāt" in the current language. Shared by list, search, details.
String surahMetadata(AppLocalizations l10n, SurahSummary surah) {
  final revelation = switch (surah.revelation) {
    RevelationType.makki => l10n.revelationMakki,
    RevelationType.madani => l10n.revelationMadani,
  };
  return '$revelation · ${l10n.ayahCount(surah.ayahCount)}';
}

/// One line describing a Tafsir reference, e.g.
/// "Tafsir al-Sa'di · Āyāt 4–6 · vol. 1, p. 34". Location parts appear only
/// when recorded (they are never guessed).
String referenceLabel(
  AppLocalizations l10n,
  TafsirReference reference,
  TafsirSource? source,
  AppLanguage language,
) {
  final location = reference.location;
  return [
    source?.title.of(language) ?? reference.sourceId,
    if (reference.verses != null) reference.verses!.label(l10n),
    if (location?.volume != null && location?.page != null)
      l10n.sourceLocationVolumePage(location!.volume!, location.page!)
    else if (location?.page != null)
      l10n.sourceLocationPage(location!.page!),
    if (location?.section != null) location!.section!,
    if (reference.edition != null) reference.edition!,
  ].join(' · ');
}
