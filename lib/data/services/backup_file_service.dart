import 'package:flutter/services.dart';

enum BackupFileResult { done, cancelled, failed, tooLarge, unavailable }

/// Saves and opens a backup with the device's own file screen: Android
/// `ACTION_CREATE_DOCUMENT` / `ACTION_OPEN_DOCUMENT`, iOS
/// `UIDocumentPickerViewController`. The reader picks the place or the file;
/// the app sees that one file only and needs no permission. A few lines of
/// native code instead of a package (CLAUDE.md §4).
class BackupFileService {
  const BackupFileService();

  static const channel = MethodChannel('hanuunkaquraanka/backup');

  /// Far above any real backup; keeps a wrongly chosen file (a video …) out
  /// of memory. The native side checks it too, while reading.
  static const int maxBytes = 20 * 1024 * 1024;

  Future<BackupFileResult> save(Uint8List bytes, String fileName) async {
    try {
      final saved = await channel.invokeMethod<bool>('save', {
        'bytes': bytes,
        'name': fileName,
      });
      return saved ?? false
          ? BackupFileResult.done
          : BackupFileResult.cancelled;
    } on MissingPluginException {
      return BackupFileResult.unavailable;
    } on PlatformException {
      return BackupFileResult.failed;
    }
  }

  /// `bytes` is set only for [BackupFileResult.done].
  Future<({BackupFileResult result, Uint8List? bytes})> open() async {
    try {
      final bytes = await channel.invokeMethod<Uint8List>('open', maxBytes);
      if (bytes == null) {
        return (result: BackupFileResult.cancelled, bytes: null);
      }
      if (bytes.length > maxBytes) {
        return (result: BackupFileResult.tooLarge, bytes: null);
      }
      return (result: BackupFileResult.done, bytes: bytes);
    } on MissingPluginException {
      return (result: BackupFileResult.unavailable, bytes: null);
    } on PlatformException catch (e) {
      return (
        result: e.code == 'too_large'
            ? BackupFileResult.tooLarge
            : BackupFileResult.failed,
        bytes: null,
      );
    }
  }
}
