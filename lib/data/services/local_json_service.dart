import 'dart:convert';

import 'package:flutter/services.dart';

import '../content_exception.dart';
import '../models/content_metadata.dart';
import '../models/surah.dart';
import '../models/surah_education.dart';
import '../models/surah_summary.dart';

/// Reads the bundled content (assets/data) with Flutter's asset bundle and
/// native `jsonDecode`, then parses it into typed models. Never touches the
/// network. Every failure becomes a [ContentException] subtype.
class LocalJsonService {
  LocalJsonService({AssetBundle? bundle, this.root = 'assets/data'})
    : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  /// Asset folder holding metadata.json, surah_index.json and surahs/.
  final String root;

  static const String metadataFile = 'metadata.json';
  static const String indexFile = 'surah_index.json';

  Future<ContentMetadata> loadMetadata() async =>
      ContentMetadata.fromJson(await _decode(metadataFile), metadataFile);

  Future<SurahIndex> loadIndex() async {
    final index = SurahIndex.fromJson(await _decode(indexFile), indexFile);
    // The validator reports this at build time; the app checks it too, so a
    // damaged index fails clearly instead of listing a Surah twice
    // (Phase 22, BUG-03).
    final surahs = index.surahs;
    for (var i = 1; i < surahs.length; i++) {
      if (surahs[i].number <= surahs[i - 1].number) {
        throw ContentFormatException(
          'Surah ${surahs[i].number} is duplicated or out of order',
          path: indexFile,
        );
      }
    }
    return index;
  }

  /// Loads one Surah file using the path from its index entry.
  Future<Surah> loadSurah(SurahSummary entry) async {
    final surah = Surah.fromJson(await _decode(entry.path), entry.path);
    if (surah.number != entry.number || surah.id != entry.id) {
      throw ContentFormatException(
        'file contains Surah ${surah.number} (${surah.id}), '
        'index expects ${entry.number} (${entry.id})',
        path: entry.path,
      );
    }
    return surah;
  }

  /// Loads the educational sections of one Surah.
  Future<SurahEducation> loadEducation(SurahSummary entry) async {
    final path = 'education/${entry.id}.json';
    final education = SurahEducation.fromJson(await _decode(path), path);
    if (education.number != entry.number) {
      throw ContentFormatException(
        'file contains Surah ${education.number}',
        path: path,
      );
    }
    return education;
  }

  Future<Object?> _decode(String relativePath) async {
    final ByteData data;
    try {
      // Raw bytes, not loadString: loadString moves strings over 50 KB to a
      // background isolate, which costs more than decoding our files
      // (largest ~65 KB) here. No bundle-level cache either: parsed models
      // are cached by the repository.
      data = await _bundle.load('$root/$relativePath');
    } on Object catch (e) {
      throw ContentNotFoundException(
        'asset not found ($e)',
        path: relativePath,
      );
    }
    try {
      return jsonDecode(
        utf8.decode(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        ),
      );
    } on FormatException catch (e) {
      throw ContentFormatException(
        'malformed JSON: ${e.message}',
        path: relativePath,
      );
    }
  }
}
