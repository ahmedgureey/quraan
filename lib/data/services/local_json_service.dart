import 'dart:convert';

import 'package:flutter/services.dart';

import '../content_exception.dart';
import '../models/content_metadata.dart';
import '../models/surah.dart';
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

  Future<SurahIndex> loadIndex() async =>
      SurahIndex.fromJson(await _decode(indexFile), indexFile);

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

  Future<Object?> _decode(String relativePath) async {
    final String raw;
    try {
      // No bundle-level string cache: parsed models are cached by the
      // repository, so keeping raw strings too would only double memory.
      raw = await _bundle.loadString('$root/$relativePath', cache: false);
    } on Object catch (e) {
      throw ContentNotFoundException(
        'asset not found ($e)',
        path: relativePath,
      );
    }
    try {
      return jsonDecode(raw);
    } on FormatException catch (e) {
      throw ContentFormatException(
        'malformed JSON: ${e.message}',
        path: relativePath,
      );
    }
  }
}
