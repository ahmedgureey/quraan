import '../../data/models/user_backup.dart';
import '../library/user_data_controller.dart';
import '../settings/settings_controller.dart';

enum RestoreMode {
  /// Adds what is missing here; nothing on this device is replaced, and the
  /// preferences stay.
  merge,

  /// The file takes the place of everything, preferences included.
  replace,
}

/// Restores [backup] completely or not at all: if any value cannot be
/// stored, everything that was there before is put back and the result is
/// false.
Future<bool> restoreBackup(
  UserBackup backup,
  RestoreMode mode, {
  required UserDataController userData,
  required SettingsController settings,
}) async {
  final before = userData.data;
  if (mode == RestoreMode.merge) {
    return userData.replaceAll(backup.mergedInto(before));
  }
  if (!await userData.replaceAll(backup.data)) return false;
  if (await settings.restore(backup.settings, backup.lastRead)) return true;
  await userData.replaceAll(before);
  return false;
}
