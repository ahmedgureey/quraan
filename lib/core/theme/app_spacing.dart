import 'package:flutter/widgets.dart';

/// Spacing scale (logical pixels). Use these instead of literal numbers.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Horizontal page gutter on phones.
  static const double pageGutter = md;

  /// Vertical gap between the three Surah reading sections.
  static const double sectionGap = xl;
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;

  /// Hero panels only.
  static const double xl = 24;
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

abstract final class AppIconSize {
  static const double sm = 16;
  static const double md = 20;
  static const double lg = 24;
  static const double xl = 40;
}

abstract final class AppBorderWidth {
  static const double hairline = 1;
  static const double focus = 2;
}

/// Flat by design: elevation is used only for overlays (dialogs, menus).
abstract final class AppElevation {
  static const double none = 0;
  static const double overlay = 3;
}

abstract final class AppLayout {
  /// Max width of reading content (≈ 65–75 characters of body text).
  static const double maxContentWidth = 640;

  /// The other two reading widths a reader can choose (Phase 25). Even the
  /// wide one stays near 90 characters a line on a tablet.
  static const double narrowContentWidth = 520;
  static const double wideContentWidth = 720;

  /// Minimum interactive size (Android 48dp; also exceeds iOS 44pt).
  static const double minTouchTarget = 48;

  /// Narrowest supported phone width, used in overflow tests.
  static const double minSupportedWidth = 320;

  static const double surahBadgeSize = 44;

  /// Surah number badge in the Surah Details header.
  static const double surahHeaderBadgeSize = 56;

  /// Column for a teaching's index ("10.") so all titles line up.
  static const double teachingIndexWidth = 28;

  /// Tinted square behind an icon (settings rows, section headings).
  static const double iconTileSize = 36;

  /// Circle behind the icon of an empty or error state.
  static const double stateIconSize = 80;
}
