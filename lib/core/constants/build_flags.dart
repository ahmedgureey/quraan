import 'package:flutter/foundation.dart';

/// The design-system showcase exists only in debug and profile builds.
/// Because this is a compile-time constant, release builds tree-shake the
/// showcase screen and its route entirely (DESIGN_SYSTEM.md §11).
const bool kDesignShowcaseEnabled = !kReleaseMode;
