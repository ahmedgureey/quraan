import '../core/localization/generated/app_localizations.dart';
import '../data/content_exception.dart';

/// Friendly, localized text for a content loading failure. Technical
/// details are never shown to ordinary users (debug builds pass them to
/// `ErrorView.technicalDetails` separately).
String contentErrorMessage(AppLocalizations l10n, Object error) =>
    switch (error) {
      ContentNotFoundException() => l10n.errorSurahUnavailable,
      ContentUnverifiedException() => l10n.errorSurahUnavailable,
      UnsupportedSchemaException() => l10n.errorContentVersion,
      ContentFormatException() => l10n.errorContentInvalid,
      _ => l10n.contentLoadError,
    };
