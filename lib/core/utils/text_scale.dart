import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';

/// Combines the OS text scale with the in-app [userScale], clamped so layouts
/// stay usable (SCREEN_FLOW.md §4).
TextScaler effectiveTextScaler(TextScaler system, double userScale) {
  const reference = 16.0;
  final systemFactor = system.scale(reference) / reference;
  final combined = (systemFactor * userScale).clamp(
    kMinEffectiveTextScale,
    kMaxEffectiveTextScale,
  );
  return TextScaler.linear(combined);
}
