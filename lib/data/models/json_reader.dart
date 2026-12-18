import '../content_exception.dart';

/// Typed, path-aware access to a decoded JSON object. Every failure throws a
/// [ContentFormatException] naming the exact field, e.g.
/// `surahs/002.json › commands[3].verses[0].from: expected an integer`.
final class JsonReader {
  JsonReader(Object? json, this.path) : _map = _asMap(json, path);

  final Map<String, Object?> _map;
  final String path;

  static Map<String, Object?> _asMap(Object? json, String path) {
    if (json is Map<String, Object?>) return json;
    throw ContentFormatException('expected an object', path: path);
  }

  String _at(String key) => '$path.$key';

  Never _fail(String key, String expected) =>
      throw ContentFormatException('expected $expected', path: _at(key));

  bool has(String key) => _map.containsKey(key);

  Iterable<String> get keys => _map.keys;

  Object? raw(String key) {
    if (!_map.containsKey(key)) {
      throw ContentFormatException('missing required field', path: _at(key));
    }
    return _map[key];
  }

  String string(String key) {
    final v = raw(key);
    return v is String && v.trim().isNotEmpty
        ? v
        : _fail(key, 'a non-empty string');
  }

  String? optString(String key) {
    if (!has(key) || _map[key] == null) return null;
    final v = _map[key];
    return v is String ? v : _fail(key, 'a string or null');
  }

  int integer(String key) {
    final v = raw(key);
    return v is int ? v : _fail(key, 'an integer');
  }

  int? optInt(String key) {
    if (!has(key) || _map[key] == null) return null;
    final v = _map[key];
    return v is int ? v : _fail(key, 'an integer or null');
  }

  bool boolean(String key, {bool? orElse}) {
    if (!has(key) && orElse != null) return orElse;
    final v = raw(key);
    return v is bool ? v : _fail(key, 'true or false');
  }

  JsonReader object(String key) => JsonReader(raw(key), _at(key));

  JsonReader? optObject(String key) =>
      !has(key) || _map[key] == null ? null : object(key);

  /// Required list (may be empty); each element parsed by [parse].
  List<T> list<T>(String key, T Function(Object? item, String path) parse) {
    final v = raw(key);
    if (v is! List) _fail(key, 'a list');
    return [for (var i = 0; i < v.length; i++) parse(v[i], '${_at(key)}[$i]')];
  }

  /// Like [list] but a missing key or null means an empty list.
  List<T> optList<T>(String key, T Function(Object? item, String path) parse) =>
      !has(key) || _map[key] == null ? <T>[] : list(key, parse);

  /// Like [enumValue] but a missing key or null means [orElse].
  T optEnum<T>(String key, Map<String, T> values, T orElse) =>
      !has(key) || _map[key] == null ? orElse : enumValue(key, values);

  /// Parses an enum value from its JSON spelling.
  T enumValue<T>(String key, Map<String, T> values) {
    final v = raw(key);
    final found = v is String ? values[v] : null;
    return found ?? _fail(key, 'one of ${values.keys.join(', ')}');
  }
}
