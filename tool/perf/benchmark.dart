// Phase 20 micro-benchmarks for the pure-Dart data layer: JSON decoding,
// model parsing and Surah search, on the real bundled assets.
//
// Measure in AOT mode (closest to a release build) from the project root:
//
//   dart compile exe tool/perf/benchmark.dart -o build/perf_benchmark.exe
//   build/perf_benchmark.exe
//
// Where Windows blocks new programs (Smart App Control), run it as an AOT
// snapshot with the SDK runtime instead:
//
//   dart compile aot-snapshot tool/perf/benchmark.dart -o build/perf_benchmark.aot
//   dartaotruntime build/perf_benchmark.aot
//
// Numbers are for the machine that runs this, not a phone. Use them to
// compare before and after a change on the same machine.
import 'dart:convert';
import 'dart:io';

import 'package:hanuunkaquraanka/data/models/surah.dart';
import 'package:hanuunkaquraanka/data/models/surah_summary.dart';
import 'package:hanuunkaquraanka/data/repositories/surah_search_index.dart';

const _root = 'assets/data';

Object? _decode(List<int> bytes) => jsonDecode(utf8.decode(bytes));

/// Median and max of [runs] timings of [f], in microseconds.
({double median, double max}) _time(int runs, void Function() f) {
  for (var i = 0; i < 5; i++) {
    f(); // warm-up
  }
  final us = <int>[];
  final sw = Stopwatch();
  for (var i = 0; i < runs; i++) {
    sw
      ..reset()
      ..start();
    f();
    sw.stop();
    us.add(sw.elapsedMicroseconds);
  }
  us.sort();
  return (median: us[us.length ~/ 2].toDouble(), max: us.last.toDouble());
}

String _ms(double us) => '${(us / 1000).toStringAsFixed(3)} ms';

void main() {
  final out = StringBuffer();
  void row(String name, String value) => out.writeln('| $name | $value |');

  out
    ..writeln('| Measurement | Result |')
    ..writeln('|---|---|');

  // 1. Start-up data: the index only.
  final indexBytes = File('$_root/surah_index.json').readAsBytesSync();
  late SurahIndex index;
  final indexTime = _time(200, () {
    index = SurahIndex.fromJson(_decode(indexBytes), 'surah_index.json');
  });
  row(
    'Index: decode + parse (${(indexBytes.length / 1024).toStringAsFixed(1)} KB, '
        '${index.surahs.length} entries)',
    'median ${_ms(indexTime.median)}, max ${_ms(indexTime.max)}',
  );

  // 2. Surah files: every one, and the largest.
  final files = {
    for (final e in index.surahs) e: File('$_root/${e.path}').readAsBytesSync(),
  };
  final perFile = <double>[];
  for (final MapEntry(key: e, value: bytes) in files.entries) {
    perFile.add(_time(20, () => Surah.fromJson(_decode(bytes), e.path)).median);
  }
  perFile.sort();
  final total = perFile.fold<double>(0, (a, b) => a + b);
  row(
    'Surah file: decode + parse, median over 114 files',
    _ms(perFile[perFile.length ~/ 2]),
  );
  row('Surah file: slowest of 114 (median of 20 runs)', _ms(perFile.last));
  row('All 114 Surah files once (sum)', _ms(total));
  final largest = files.entries.reduce(
    (a, b) => a.value.length >= b.value.length ? a : b,
  );
  final decodeOnly = _time(50, () => _decode(largest.value));
  row(
    'Largest file ${largest.key.path} '
    '(${(largest.value.length / 1024).toStringAsFixed(1)} KB): jsonDecode only',
    _ms(decodeOnly.median),
  );

  // 3. Search.
  late SurahSearchIndex search;
  final build = _time(200, () => search = SurahSearchIndex(index.surahs));
  row('Search index build (114 × 3 names)', _ms(build.median));
  const typed = ['a', 'al', 'al-', 'al-b', 'al-ba', 'al-baq', 'al-baqarah'];
  final typing = _time(500, () => typed.forEach(search.search));
  row(
    'Typing "al-baqarah" (7 keystrokes, all searches)',
    'median ${_ms(typing.median)}, max ${_ms(typing.max)}',
  );
  for (final q in ['2', 'البقرة', 'الْبَقَرَة', 'Cimraan', 'ikhlas', 'zzzz']) {
    row('Search "$q"', _ms(_time(2000, () => search.search(q)).median));
  }

  // 4. Size of the bundled content.
  row(
    'Bundled JSON on disk (index + 114 files)',
    '${((indexBytes.length + files.values.fold<int>(0, (a, b) => a + b.length)) / (1024 * 1024)).toStringAsFixed(2)} MB',
  );

  stdout.write(out);
}
