// Loads the app's bundled fonts and the Material icon font into the test
// renderer, so screenshots show real text instead of test boxes.
import 'dart:io';

import 'package:flutter/services.dart';

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final bytes = File(path).readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// Material icon font from the Flutter SDK (the test runner does not load it).
String _materialIconsPath() {
  final candidates = [
    Platform.environment['FLUTTER_ROOT'],
    // Same SDK as the `dart` running this test: <sdk>/bin/cache/dart-sdk/bin.
    File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path,
  ];
  for (final root in candidates.whereType<String>()) {
    final f = File(
      '$root/bin/cache/artifacts/material_fonts/'
      'materialicons-regular.otf',
    );
    if (f.existsSync()) return f.path;
  }
  throw StateError('MaterialIcons font not found; set FLUTTER_ROOT.');
}

/// Call from `setUpAll`.
Future<void> loadRealFonts() async {
  const fonts = 'assets/fonts';
  await _loadFont('Inter', [
    '$fonts/Inter-Regular.ttf',
    '$fonts/Inter-Medium.ttf',
    '$fonts/Inter-SemiBold.ttf',
  ]);
  await _loadFont('NotoSansArabic', [
    '$fonts/NotoSansArabic-Regular.ttf',
    '$fonts/NotoSansArabic-Medium.ttf',
    '$fonts/NotoSansArabic-SemiBold.ttf',
  ]);
  await _loadFont('NotoNaskhArabic', [
    '$fonts/NotoNaskhArabic-Regular.ttf',
    '$fonts/NotoNaskhArabic-SemiBold.ttf',
  ]);
  await _loadFont('Amiri', [
    '$fonts/Amiri-Regular.ttf',
    '$fonts/Amiri-Bold.ttf',
  ]);
  await _loadFont('ScheherazadeNew', [
    '$fonts/ScheherazadeNew-Regular.ttf',
    '$fonts/ScheherazadeNew-SemiBold.ttf',
  ]);
  await _loadFont('MaterialIcons', [_materialIconsPath()]);
}
