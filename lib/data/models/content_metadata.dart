import '../content_exception.dart';
import 'json_reader.dart';
import 'localized_text.dart';

/// The only content schema version this build understands.
const int kContentSchemaVersion = 1;

/// Throws [UnsupportedSchemaException] unless the file declares
/// [kContentSchemaVersion].
void checkSchemaVersion(JsonReader r) {
  final v = r.raw('schemaVersion');
  if (v != kContentSchemaVersion) {
    throw UnsupportedSchemaException(v, path: '${r.path}.schemaVersion');
  }
}

/// A Tafsir work content may cite (metadata.json `sources`).
final class TafsirSource {
  const TafsirSource({
    required this.id,
    required this.title,
    required this.isPlaceholder,
    this.author,
    this.edition,
  });

  factory TafsirSource.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    return TafsirSource(
      id: r.string('id'),
      title: LocalizedText.fromJson(r.raw('title'), '$path.title'),
      author: r.optObject('author') == null
          ? null
          : LocalizedText.fromJson(r.raw('author'), '$path.author'),
      edition: r.optString('edition'),
      isPlaceholder: r.boolean('placeholder', orElse: false),
    );
  }

  /// `saadi`, `ibn-kathir`, `muyassar`, `mukhtasar`, or the development-only
  /// `sample` pseudo-source.
  final String id;
  final LocalizedText title;
  final LocalizedText? author;

  /// Publisher, place, year of the copy actually used. Required for release.
  final String? edition;

  /// True only for the `sample` pseudo-source used by placeholder data.
  final bool isPlaceholder;
}

/// Dataset-wide information (assets/data/metadata.json).
final class ContentMetadata {
  const ContentMetadata({
    required this.contentVersion,
    required this.languages,
    required this.numberingStandard,
    required this.expectedSurahCount,
    required this.sources,
  });

  factory ContentMetadata.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    checkSchemaVersion(r);
    return ContentMetadata(
      contentVersion: r.string('contentVersion'),
      languages: r.list('languages', (v, p) {
        if (v is String) return v;
        throw ContentFormatException('expected a language code', path: p);
      }),
      numberingStandard: r.string('numberingStandard'),
      expectedSurahCount: r.integer('expectedSurahCount'),
      sources: r.list('sources', TafsirSource.fromJson),
    );
  }

  final String contentVersion;
  final List<String> languages;
  final String numberingStandard;
  final int expectedSurahCount;
  final List<TafsirSource> sources;

  TafsirSource? source(String id) {
    for (final s in sources) {
      if (s.id == id) return s;
    }
    return null;
  }
}
