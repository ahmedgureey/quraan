import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/utils/text_scale.dart';

double _factor(TextScaler scaler) => scaler.scale(10) / 10;

void main() {
  test('multiplies system and user scale', () {
    expect(
      _factor(effectiveTextScaler(const TextScaler.linear(1.2), 1.15)),
      closeTo(1.38, 1e-9),
    );
  });

  test('clamps to the allowed range', () {
    expect(
      _factor(effectiveTextScaler(const TextScaler.linear(2.0), 1.6)),
      2.0,
    );
    expect(
      _factor(effectiveTextScaler(const TextScaler.linear(0.8), 0.85)),
      0.85,
    );
  });
}
