import '../content_exception.dart';
import 'json_reader.dart';
import 'localized_text.dart';
import 'verification.dart';

/// Version of the assets/data/topics.json format.
const int kTopicsSchemaVersion = 1;

/// A subject (prayer, parents …) and the teachings about it, from any Surah.
/// It holds only their IDs: the texts and sources stay in the Surah files.
final class Topic {
  const Topic({required this.id, required this.name, required this.teachings});

  factory Topic.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    return Topic(
      id: r.string('id'),
      name: LocalizedText.fromJson(r.raw('name'), '$path.name'),
      teachings: r.list('teachings', (value, at) {
        if (value is String && _teachingId.hasMatch(value)) return value;
        throw ContentFormatException('expected a teaching ID', path: at);
      }),
    );
  }

  static final RegExp _teachingId = RegExp(r'^\d{3}-[cp]\d{2}$');

  final String id;
  final LocalizedText name;

  /// `NNN-cNN` / `NNN-pNN`, in Surah and reading order.
  final List<String> teachings;
}

/// assets/data/topics.json (DATA_MODEL.md §13). It has its own review
/// record: whether a teaching belongs to a topic is a judgement too.
final class TopicFile {
  const TopicFile({
    required this.contentVersion,
    required this.topics,
    required this.verification,
  });

  factory TopicFile.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    final version = r.integer('schemaVersion');
    if (version != kTopicsSchemaVersion) {
      throw UnsupportedSchemaException(version, path: path);
    }
    return TopicFile(
      contentVersion: r.integer('contentVersion'),
      topics: r.list('topics', Topic.fromJson),
      verification: Verification.fromJson(
        r.raw('verification'),
        '$path.verification',
      ),
    );
  }

  final int contentVersion;
  final List<Topic> topics;
  final Verification verification;
}
