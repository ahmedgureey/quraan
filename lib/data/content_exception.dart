/// Errors raised while loading bundled content. Pure Dart so the validator
/// script can use it. Screens map each type to a friendly, localized message;
/// [message] is technical detail for developers only.
sealed class ContentException implements Exception {
  const ContentException(this.message, {this.path});

  final String message;

  /// Asset path and/or JSON location, e.g. `surahs/002.json › commands[3].type`.
  final String? path;

  @override
  String toString() =>
      '$runtimeType: $message${path == null ? '' : ' ($path)'}';
}

/// The asset does not exist, or the Surah is not in the index.
final class ContentNotFoundException extends ContentException {
  const ContentNotFoundException(super.message, {super.path});
}

/// Malformed JSON, a missing required field, or a value of the wrong type.
final class ContentFormatException extends ContentException {
  const ContentFormatException(super.message, {super.path});
}

/// The file declares a schema version this app does not support.
final class UnsupportedSchemaException extends ContentException {
  const UnsupportedSchemaException(this.found, {super.path})
    : super('Unsupported schema version $found');

  final Object? found;
}

/// Content exists but is not verified, and this build only shows verified
/// religious content (CLAUDE.md §1, FR-V2).
final class ContentUnverifiedException extends ContentException {
  const ContentUnverifiedException(super.message, {super.path});
}
