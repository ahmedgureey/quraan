import 'package:flutter/services.dart';

/// What happened to a text the reader wanted to share.
enum ShareOutcome { shared, copied, failed }

/// Opens the system share sheet with plain text: Android `ACTION_SEND`, iOS
/// `UIActivityViewController`. A few lines of native code instead of a
/// package (CLAUDE.md §4). The app itself sends nothing; the reader picks
/// the receiving app.
class ShareService {
  const ShareService();

  static const channel = MethodChannel('hanuunkaquraanka/share');

  /// Falls back to the clipboard where there is no share sheet.
  Future<ShareOutcome> share(String text, {required String subject}) async {
    try {
      await channel.invokeMethod<void>('shareText', {
        'text': text,
        'subject': subject,
      });
      return ShareOutcome.shared;
    } on MissingPluginException {
      return _copy(text);
    } on PlatformException {
      return _copy(text);
    }
  }

  Future<ShareOutcome> _copy(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      return ShareOutcome.copied;
    } on Exception {
      return ShareOutcome.failed;
    }
  }
}
