import 'dart:convert';

/// Validates the UI translation files (ARB) and scans Dart sources for
/// hard-coded user-facing strings. Pure Dart (no Flutter import) so
/// `scripts/validate_l10n.dart` and the tests share it.
///
/// Development mode: missing/empty/inconsistent translations are errors;
/// possibly-untranslated values and hard-coded strings are warnings.
/// Production mode: those warnings become errors too.
enum L10nMode { development, production }

final class L10nIssue {
  const L10nIssue(this.isError, this.code, this.location, this.message);

  final bool isError;
  final String code;
  final String location;
  final String message;

  @override
  String toString() =>
      '${isError ? 'ERROR  ' : 'WARNING'} $code  $location: $message';
}

final class L10nReport {
  const L10nReport(this.issues);

  final List<L10nIssue> issues;

  List<L10nIssue> get errors => [...issues.where((i) => i.isError)];
  List<L10nIssue> get warnings => [...issues.where((i) => !i.isError)];
  bool get passed => errors.isEmpty;
  bool has(String code) => issues.any((i) => i.code == code);
}

final class ArbValidator {
  ArbValidator({
    required this.mode,
    this.supportedLocales = const ['so', 'ar', 'en'],
    this.templateLocale = 'en',
    this.allowedIdentical = const {
      // Proper names / terms written the same way in Somali.
      'so': {
        'appTitle',
        'contactWhatsApp',
        'revelationMakki',
        'revelationMadani',
      },
    },
  });

  final L10nMode mode;
  final List<String> supportedLocales;
  final String templateLocale;

  /// Keys whose value may equal the template in a given locale.
  final Map<String, Set<String>> allowedIdentical;

  static final RegExp _simplePlaceholder = RegExp(r'\{(\w+)\}');
  static final RegExp _icuArgument = RegExp(r'\{(\w+),\s*(plural|select)');

  late List<L10nIssue> _issues;
  bool get _production => mode == L10nMode.production;

  void _error(String code, String where, String msg) =>
      _issues.add(L10nIssue(true, code, where, msg));
  void _warn(String code, String where, String msg) =>
      _issues.add(L10nIssue(_production, code, where, msg));

  /// [arbFiles]: file name (`app_so.arb`) → raw contents.
  /// [dartSources]: path → contents, for unused-key and hard-coded checks.
  L10nReport validate(
    Map<String, String> arbFiles, {
    Map<String, String> dartSources = const {},
  }) {
    _issues = [];
    final parsed = <String, Map<String, Object?>>{};
    for (final entry in arbFiles.entries) {
      final match = RegExp(r'^app_(\w+)\.arb$').firstMatch(entry.key);
      if (match == null) {
        _error('INVALID_ARB_FILE', entry.key, 'name must be app_<locale>.arb');
        continue;
      }
      final code = match.group(1)!;
      if (!supportedLocales.contains(code)) {
        _error(
          'UNSUPPORTED_LOCALE',
          entry.key,
          '"$code" is not a supported locale',
        );
        continue;
      }
      final Object? json;
      try {
        json = jsonDecode(entry.value);
      } on FormatException catch (e) {
        _error('INVALID_ARB_FILE', entry.key, 'invalid JSON: ${e.message}');
        continue;
      }
      if (json is! Map<String, Object?>) {
        _error('INVALID_ARB_FILE', entry.key, 'must be a JSON object');
        continue;
      }
      if (json['@@locale'] != code) {
        _error('LOCALE_MISMATCH', entry.key, '@@locale must be "$code"');
      }
      parsed[code] = json;
    }
    for (final code in supportedLocales) {
      if (!arbFiles.containsKey('app_$code.arb')) {
        _error(
          'MISSING_LOCALE_FILE',
          'app_$code.arb',
          'required translation file is missing',
        );
      }
    }

    final template = parsed[templateLocale];
    if (template == null) return L10nReport(_issues);
    final keys = _messageKeys(template);
    _checkTemplate(template, keys);

    for (final MapEntry(key: code, value: arb) in parsed.entries) {
      if (code == templateLocale) continue;
      final file = 'app_$code.arb';
      final localeKeys = _messageKeys(arb);
      for (final k in keys.difference(localeKeys)) {
        _error('MISSING_KEY', '$file › $k', 'translation missing');
      }
      for (final k in localeKeys.difference(keys)) {
        _error(
          'EXTRA_KEY',
          '$file › $k',
          'not in the $templateLocale template',
        );
      }
      for (final k in keys.intersection(localeKeys)) {
        _checkMessage(arb[k], template[k], '$file › $k', code, k);
      }
    }

    if (dartSources.isNotEmpty) {
      _checkUsage(keys, dartSources);
      _checkHardCoded(dartSources);
    }
    return L10nReport(_issues);
  }

  static Set<String> _messageKeys(Map<String, Object?> arb) =>
      arb.keys.where((k) => !k.startsWith('@')).toSet();

  void _checkTemplate(Map<String, Object?> template, Set<String> keys) {
    final file = 'app_$templateLocale.arb';
    for (final k in keys) {
      final value = template[k];
      final where = '$file › $k';
      if (value is! String || value.trim().isEmpty) {
        _error('EMPTY_TRANSLATION', where, 'empty or not a string');
        continue;
      }
      _checkBraces(value, where);
      final meta = template['@$k'];
      if (meta is! Map || meta['description'] is! String) {
        _warn(
          'MISSING_DESCRIPTION',
          where,
          'add an @$k description for translators',
        );
      }
      final declared = meta is Map && meta['placeholders'] is Map
          ? (meta['placeholders'] as Map).keys.cast<String>().toSet()
          : <String>{};
      for (final used in _variables(value)) {
        if (!declared.contains(used)) {
          _error(
            'UNDECLARED_PLACEHOLDER',
            where,
            '{$used} is not declared in @$k.placeholders',
          );
        }
      }
    }
  }

  void _checkMessage(
    Object? value,
    Object? templateValue,
    String where,
    String code,
    String key,
  ) {
    if (value is! String) {
      _error('NON_STRING_VALUE', where, 'translation must be a string');
      return;
    }
    if (value.trim().isEmpty) {
      _error('EMPTY_TRANSLATION', where, 'translation is empty');
      return;
    }
    _checkBraces(value, where);
    if (templateValue is String) {
      final expected = _variables(templateValue);
      final actual = _variables(value);
      if (expected.length != actual.length || !expected.containsAll(actual)) {
        _error(
          'PLACEHOLDER_MISMATCH',
          where,
          'uses {${actual.join('}, {')}} but template uses {${expected.join('}, {')}}',
        );
      }
      if (value == templateValue &&
          !(allowedIdentical[code]?.contains(key) ?? false)) {
        _warn('UNTRANSLATED', where, 'identical to the $templateLocale text');
      }
    }
  }

  static Set<String> _variables(String message) => {
    for (final m in _simplePlaceholder.allMatches(message)) m.group(1)!,
    for (final m in _icuArgument.allMatches(message)) m.group(1)!,
  };

  void _checkBraces(String value, String where) {
    var depth = 0;
    for (final ch in value.split('')) {
      if (ch == '{') depth++;
      if (ch == '}') depth--;
      if (depth < 0) break;
    }
    if (depth != 0) _error('ICU_SYNTAX', where, 'unbalanced { } braces');
  }

  void _checkUsage(Set<String> keys, Map<String, String> sources) {
    final code = sources.entries
        .where((e) => !e.key.contains('/generated/'))
        .map((e) => e.value)
        .join('\n');
    for (final k in keys) {
      if (!RegExp('\\.$k\\b').hasMatch(code)) {
        _issues.add(
          L10nIssue(
            false,
            'UNUSED_KEY',
            'app_$templateLocale.arb › $k',
            'not referenced in lib/',
          ),
        );
      }
    }
  }

  /// Flags string literals containing letters passed to text-bearing
  /// parameters. Lines marked `// l10n-ignore` and files under
  /// `dev_showcase/` or `generated/` are skipped.
  void _checkHardCoded(Map<String, String> sources) {
    // Single-quoted literals only: the `prefer_single_quotes` lint makes
    // them the project style.
    final pattern = RegExp(
      r"(?:\bText\(\s*|\b(?:title|label|tooltip|message|hintText|semanticLabel|retryLabel|confirmLabel|semanticsLabel):\s*)'([^'\n]*)'",
    );
    final letters = RegExp(
      '[A-Za-z${String.fromCharCode(0x0600)}-'
      '${String.fromCharCode(0x06FF)}]',
    );
    for (final MapEntry(key: path, value: text) in sources.entries) {
      if (path.contains('/generated/') || path.contains('dev_showcase/')) {
        continue;
      }
      final lines = text.split('\n');
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line.contains('l10n-ignore') ||
            (i > 0 && lines[i - 1].contains('l10n-ignore'))) {
          continue;
        }
        for (final m in pattern.allMatches(line)) {
          // Ignore interpolations: '•  $source' has no literal words.
          final literal = m
              .group(1)!
              .replaceAll(RegExp(r'\$\{[^}]*\}|\$\w+'), '');
          if (letters.hasMatch(literal)) {
            _warn(
              'HARDCODED_STRING',
              '$path:${i + 1}',
              'user-facing text should come from AppLocalizations',
            );
          }
        }
      }
    }
  }
}
