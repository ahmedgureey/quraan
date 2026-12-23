/// One place where a JSON value breaks its schema.
final class SchemaError {
  const SchemaError(this.path, this.keyword, this.message);

  /// e.g. `commands[3].title.so`; empty for the whole document.
  final String path;

  /// The schema rule that failed, e.g. `required`.
  final String keyword;
  final String message;

  @override
  String toString() => '${path.isEmpty ? '(document)' : path}: $message';
}

/// A small JSON Schema (draft 2020-12) validator for `schemas/`. It covers
/// the keywords those files use, so no package is needed (CLAUDE.md §4). An
/// unknown keyword throws: a rule must never be skipped in silence.
final class JsonSchemaSet {
  /// [schemas] maps each schema's `$id` to its decoded document.
  JsonSchemaSet(this._schemas) {
    for (final MapEntry(key: id, value: schema) in _schemas.entries) {
      _checkKeywords(schema, id);
    }
  }

  final Map<String, Map<String, Object?>> _schemas;

  static const _annotations = {
    r'$schema',
    r'$id',
    r'$comment',
    'title',
    'description',
  };
  static const _rules = {
    r'$ref', 'type', 'enum', 'const', //
    'pattern', 'minimum', 'maximum',
    'required', 'additionalProperties',
    'minItems', 'maxItems', 'uniqueItems',
  };

  /// Keywords whose value is a schema, or a map of schemas.
  static const _single = {'items', 'if', 'then', 'else'};
  static const _maps = {'properties', r'$defs'};

  void _checkKeywords(Map<String, Object?> schema, String at) {
    schema.forEach((keyword, value) {
      if (_single.contains(keyword)) {
        _checkKeywords(value! as Map<String, Object?>, '$at/$keyword');
      } else if (_maps.contains(keyword)) {
        (value! as Map<String, Object?>).forEach(
          (k, v) =>
              _checkKeywords(v! as Map<String, Object?>, '$at/$keyword/$k'),
        );
      } else if (keyword == 'additionalProperties' && value != false) {
        throw ArgumentError('$at: additionalProperties may only be false');
      } else if (!_annotations.contains(keyword) && !_rules.contains(keyword)) {
        throw ArgumentError('$at: unsupported schema keyword "$keyword"');
      }
      if (keyword == r'$ref') _resolve(value! as String, at);
    });
  }

  /// `other.schema.json#/$defs/x`, or `#/$defs/x` in the same document.
  (Map<String, Object?>, String) _resolve(String ref, String from) {
    final [file, pointer] = ref.split('#');
    final id = file.isEmpty ? from.split('/').first : file;
    Object? node = _schemas[id];
    for (final key in pointer.split('/').skip(1)) {
      node = node is Map<String, Object?> ? node[key] : null;
    }
    if (node is Map<String, Object?>) return (node, id);
    throw ArgumentError('$from: $ref does not exist');
  }

  /// Every violation of the schema [id] in [json]; empty when valid.
  List<SchemaError> validate(String id, Object? json) {
    final schema = _schemas[id];
    if (schema == null) throw ArgumentError('no schema $id');
    final errors = <SchemaError>[];
    _validate(schema, id, json, '', errors);
    return errors;
  }

  void _validate(
    Map<String, Object?> schema,
    String doc,
    Object? value,
    String at,
    List<SchemaError> out,
  ) {
    void fail(String keyword, String message) =>
        out.add(SchemaError(at, keyword, message));

    if (schema[r'$ref'] case final String ref) {
      final (target, targetDoc) = _resolve(ref, doc);
      _validate(target, targetDoc, value, at, out);
    }
    if (schema['type'] case final type?) {
      final types = type is List ? type.cast<String>() : [type as String];
      if (!types.any((t) => _isType(value, t))) {
        // The other rules would only repeat that the type is wrong.
        return fail('type', 'expected ${types.join(' or ')}');
      }
    }
    if (schema['enum'] case final List<Object?> allowed
        when !allowed.contains(value)) {
      fail('enum', 'expected one of ${allowed.join(', ')}');
    }
    if (schema.containsKey('const') && schema['const'] != value) {
      fail('const', 'expected ${schema['const']}');
    }
    if (value is String) {
      if (schema['pattern'] case final String p
          when !RegExp(p, unicode: true).hasMatch(value)) {
        fail('pattern', p == r'\S' ? 'must not be empty' : 'does not match $p');
      }
    }
    if (value is num) {
      if (schema['minimum'] case final num min when value < min) {
        fail('minimum', 'must be at least $min');
      }
      if (schema['maximum'] case final num max when value > max) {
        fail('maximum', 'must be at most $max');
      }
    }
    if (value is List<Object?>) _array(schema, doc, value, at, out, fail);
    if (value is Map<String, Object?>) {
      _object(schema, doc, value, at, out);
    }
    if (schema['if'] case final Map<String, Object?> condition) {
      final trial = <SchemaError>[];
      _validate(condition, doc, value, at, trial);
      final branch = schema[trial.isEmpty ? 'then' : 'else'];
      if (branch is Map<String, Object?>) {
        _validate(branch, doc, value, at, out);
      }
    }
  }

  void _array(
    Map<String, Object?> schema,
    String doc,
    List<Object?> value,
    String at,
    List<SchemaError> out,
    void Function(String, String) fail,
  ) {
    if (schema['minItems'] case final int min when value.length < min) {
      fail('minItems', 'needs at least $min item(s), has ${value.length}');
    }
    if (schema['maxItems'] case final int max when value.length > max) {
      fail('maxItems', 'allows at most $max item(s), has ${value.length}');
    }
    if (schema['uniqueItems'] == true) {
      final seen = {for (final v in value) '$v'};
      if (seen.length != value.length) fail('uniqueItems', 'repeats an item');
    }
    if (schema['items'] case final Map<String, Object?> items) {
      for (final (i, v) in value.indexed) {
        _validate(items, doc, v, '$at[$i]', out);
      }
    }
  }

  void _object(
    Map<String, Object?> schema,
    String doc,
    Map<String, Object?> value,
    String at,
    List<SchemaError> out,
  ) {
    String child(String key) => at.isEmpty ? key : '$at.$key';
    if (schema['required'] case final List<Object?> required) {
      for (final key in required.cast<String>()) {
        if (!value.containsKey(key)) {
          out.add(
            SchemaError(child(key), 'required', 'missing required field'),
          );
        }
      }
    }
    final properties =
        schema['properties'] as Map<String, Object?>? ?? const {};
    value.forEach((key, v) {
      if (properties[key] case final Map<String, Object?> property) {
        _validate(property, doc, v, child(key), out);
      } else if (schema['additionalProperties'] == false) {
        out.add(
          SchemaError(child(key), 'additionalProperties', 'unknown field'),
        );
      }
    });
  }

  static bool _isType(Object? value, String type) => switch (type) {
    'null' => value == null,
    'string' => value is String,
    'boolean' => value is bool,
    'integer' => value is int,
    'array' => value is List,
    'object' => value is Map,
    _ => throw ArgumentError('unsupported type "$type"'),
  };
}
