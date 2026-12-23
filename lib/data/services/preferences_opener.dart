import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

/// Opens the device's key-value storage. When that fails twice (or never
/// answers) the app still starts, on [UnavailablePreferences]: the content
/// is readable, nothing stored is touched, and `available` is false so the
/// screens can say so.
Future<({SharedPreferences prefs, bool available})> openPreferences({
  Future<SharedPreferences> Function() open = SharedPreferences.getInstance,
  Duration timeout = const Duration(seconds: 4),
}) async {
  for (var attempt = 0; attempt < 2; attempt++) {
    try {
      return (prefs: await open().timeout(timeout), available: true);
    } on TimeoutException {
      break; // a second wait would only keep the reader waiting
    } on Object {
      // Not only exceptions: a damaged store can also raise a type error.
      // Reported to the reader through `available`.
    }
  }
  return (prefs: const UnavailablePreferences(), available: false);
}

/// Storage that holds nothing and refuses every write, so each "saved?"
/// answer in the app is honestly "no".
final class UnavailablePreferences implements SharedPreferences {
  const UnavailablePreferences();

  @override
  Object? get(String key) => null;
  @override
  bool? getBool(String key) => null;
  @override
  int? getInt(String key) => null;
  @override
  double? getDouble(String key) => null;
  @override
  String? getString(String key) => null;
  @override
  List<String>? getStringList(String key) => null;
  @override
  bool containsKey(String key) => false;
  @override
  Set<String> getKeys() => const {};

  @override
  Future<bool> setBool(String key, bool value) async => false;
  @override
  Future<bool> setInt(String key, int value) async => false;
  @override
  Future<bool> setDouble(String key, double value) async => false;
  @override
  Future<bool> setString(String key, String value) async => false;
  @override
  Future<bool> setStringList(String key, List<String> value) async => false;
  @override
  Future<bool> remove(String key) async => false;
  @override
  Future<bool> clear() async => false;
  @override
  Future<bool> commit() async => false;
  @override
  Future<void> reload() async {}
}
