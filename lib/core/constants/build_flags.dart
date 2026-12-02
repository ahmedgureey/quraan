import 'package:flutter/foundation.dart';

/// The design-system showcase exists only in debug and profile builds.
/// Because this is a compile-time constant, release builds tree-shake the
/// showcase screen and its route entirely (DESIGN_SYSTEM.md §11).
const bool kDesignShowcaseEnabled = !kReleaseMode;

/// Whether unverified religious content (placeholder, draft, under review)
/// may be displayed. Default: allowed in debug/profile, blocked in release.
/// `--dart-define=ALLOW_UNVERIFIED=true` enables it for local release-mode
/// previews only; store builds must never set it (FR-V2, CLAUDE.md §1).
const bool kAllowUnverifiedContent = bool.fromEnvironment(
  'ALLOW_UNVERIFIED',
  defaultValue: !kReleaseMode,
);
