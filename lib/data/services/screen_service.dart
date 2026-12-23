import 'package:flutter/services.dart';

/// Stops the screen from turning off: Android `FLAG_KEEP_SCREEN_ON` (needs
/// no permission), iOS `isIdleTimerDisabled`. A few lines of native code
/// instead of a package (CLAUDE.md §4).
class ScreenService {
  const ScreenService();

  static const channel = MethodChannel('hanuunkaquraanka/screen');

  /// Returns false where the device cannot do this.
  Future<bool> keepAwake({required bool on}) async {
    try {
      await channel.invokeMethod<void>('keepAwake', on);
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
