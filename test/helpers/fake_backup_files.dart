import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/data/services/backup_file_service.dart';

/// Stands in for the native file screen: what the reader saved, and the file
/// they will pick (null: they close the screen).
class FakeBackupFiles {
  FakeBackupFiles(WidgetTester t) {
    final messenger = t.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(BackupFileService.channel, (call) async {
      if (error case final code?) throw PlatformException(code: code);
      if (call.method == 'open') return toOpen;
      final args = call.arguments as Map;
      if (cancelSave) return false;
      saved = args['bytes'] as Uint8List;
      name = args['name'] as String;
      return true;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(BackupFileService.channel, null),
    );
  }

  Uint8List? saved;
  String? name;
  Uint8List? toOpen;
  bool cancelSave = false;
  String? error;
}
