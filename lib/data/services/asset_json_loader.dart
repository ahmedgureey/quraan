import 'dart:convert';

import 'package:flutter/services.dart';

/// Loads and decodes bundled JSON assets. Never touches the network.
class AssetJsonLoader {
  AssetJsonLoader({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  Future<Map<String, Object?>> loadObject(String path) async {
    // No bundle-level caching: parsed results are cached by repositories,
    // so keeping the raw string too would only double memory use.
    final raw = await _bundle.loadString(path, cache: false);
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, Object?>) {
      throw FormatException('Expected a JSON object in $path');
    }
    return decoded;
  }
}
