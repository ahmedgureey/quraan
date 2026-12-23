import '../content_exception.dart';
import 'json_reader.dart';
import 'localized_text.dart';
import 'reference.dart';
import 'verification.dart';

/// Version of the assets/data/reminders.json format.
const int kRemindersSchemaVersion = 2;

/// Whether the verses themselves state the command or prohibition, or it is
/// a lesson drawn from them. The app never presents a drawn lesson as a
/// command of Allah.
enum ReminderBasis { explicit, derived }

/// One short sentence that reminds the reader of a teaching in a Surah file. It adds no teaching of its own: [teaching] names the one
/// it shortens, where the explanation and sources stand.
final class Reminder {
  const Reminder({
    required this.teaching,
    required this.basis,
    required this.verses,
    required this.text,
  });

  factory Reminder.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    final teaching = r.string('teaching');
    if (!_teachingId.hasMatch(teaching)) {
      throw ContentFormatException(
        'expected a teaching ID',
        path: '$path.teaching',
      );
    }
    return Reminder(
      teaching: teaching,
      basis: r.enumValue('basis', ReminderBasis.values.asNameMap()),
      verses: r.list('verses', VerseRange.fromJson),
      text: LocalizedText.fromJson(r.raw('text'), '$path.text'),
    );
  }

  static final RegExp _teachingId = RegExp(r'^\d{3}-[cp]\d{2}$');

  /// `NNN-cNN` (command) or `NNN-pNN` (prohibition).
  final String teaching;
  final ReminderBasis basis;
  final List<VerseRange> verses;
  final LocalizedText text;

  int get surahNumber => int.parse(teaching.substring(0, 3));
  bool get isCommand => teaching[4] == 'c';
  bool get isExplicit => basis == ReminderBasis.explicit;
}

/// assets/data/reminders.json (DATA_MODEL.md §12). It has its own review
/// record: an approved teaching does not approve a new, shorter wording.
final class ReminderFile {
  const ReminderFile({
    required this.contentVersion,
    required this.items,
    required this.verification,
  });

  factory ReminderFile.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    final version = r.integer('schemaVersion');
    if (version != kRemindersSchemaVersion) {
      throw UnsupportedSchemaException(version, path: path);
    }
    return ReminderFile(
      contentVersion: r.integer('contentVersion'),
      items: r.list('items', Reminder.fromJson),
      verification: Verification.fromJson(
        r.raw('verification'),
        '$path.verification',
      ),
    );
  }

  final int contentVersion;
  final List<Reminder> items;
  final Verification verification;
}
