import 'package:flutter/material.dart';

/// Single source of truth for icons: Material outlined set only, so styles
/// never mix. Use semantic names, not raw `Icons.*`, in screens.
abstract final class AppIcons {
  static const IconData surahList = Icons.menu_book_outlined;
  static const IconData search = Icons.search;
  static const IconData clear = Icons.close;
  static const IconData language = Icons.translate;
  static const IconData selected = Icons.check;
  static const IconData settings = Icons.settings_outlined;
  static const IconData info = Icons.info_outline;
  static const IconData overview = Icons.article_outlined;
  static const IconData introduction = Icons.auto_stories_outlined;
  static const IconData themes = Icons.category_outlined;
  static const IconData lessons = Icons.school_outlined;
  static const IconData revelationContext = Icons.history_edu_outlined;
  static const IconData relatedSurahs = Icons.link;
  static const IconData disputed = Icons.compare_arrows;
  static const IconData commands = Icons.check_circle_outline;
  static const IconData prohibitions = Icons.do_not_disturb_on_outlined;
  static const IconData references = Icons.library_books_outlined;
  static const IconData explicit = Icons.description_outlined;
  static const IconData derived = Icons.lightbulb_outline;
  static const IconData themeSystem = Icons.brightness_auto_outlined;
  static const IconData themeLight = Icons.light_mode_outlined;
  static const IconData themeDark = Icons.dark_mode_outlined;
  static const IconData textSize = Icons.format_size;
  static const IconData less = Icons.remove;
  static const IconData plus = Icons.add;
  static const IconData focusMode = Icons.fullscreen;
  static const IconData exitFocusMode = Icons.fullscreen_exit;
  static const IconData scrollToTop = Icons.arrow_upward;
  static const IconData reset = Icons.restart_alt;

  /// Mirrors automatically in RTL (`matchTextDirection`).
  static const IconData back = Icons.arrow_back;

  /// "Forward" chevron for rows; mirrors automatically in RTL.
  static const IconData chevron = Icons.chevron_right;
  static const IconData expand = Icons.expand_more;
  static const IconData verification = Icons.fact_check_outlined;
  static const IconData offline = Icons.cloud_off_outlined;

  /// Previous / next Surah. Both mirror automatically in RTL.
  static const IconData previous = Icons.arrow_back;
  static const IconData next = Icons.arrow_forward;
  static const IconData error = Icons.error_outline;
  static const IconData empty = Icons.inbox_outlined;
  static const IconData library = Icons.collections_bookmark_outlined;
  static const IconData favorite = Icons.favorite;
  static const IconData favoriteAdd = Icons.favorite_border;
  static const IconData bookmark = Icons.bookmark;
  static const IconData bookmarkAdd = Icons.bookmark_border;
  static const IconData recent = Icons.history;
  static const IconData reminder = Icons.notifications_outlined;
  static const IconData note = Icons.edit_note;
  static const IconData share = Icons.share_outlined;
  static const IconData backup = Icons.save_outlined;
  static const IconData backupSave = Icons.download_outlined;
  static const IconData backupOpen = Icons.folder_open_outlined;
  static const IconData copy = Icons.copy_outlined;
  static const IconData chat = Icons.chat_outlined;
  static const IconData email = Icons.mail_outlined;
  static const IconData delete = Icons.delete_outline;
  static const IconData more = Icons.more_vert;
  static const IconData warning = Icons.warning_amber_outlined;

  /// By topic ID (assets/data/topics.json).
  static const Map<String, IconData> topics = {
    'tawhid': Icons.looks_one_outlined,
    'prayer': Icons.mosque_outlined,
    'charity': Icons.volunteer_activism_outlined,
    'quran': Icons.menu_book_outlined,
    'remembrance': Icons.nights_stay_outlined,
    'messenger': Icons.signpost_outlined,
    'taqwa': Icons.shield_outlined,
    'patience': Icons.hourglass_empty,
    'gratitude': Icons.wb_sunny_outlined,
    'repentance': Icons.replay,
    'trust': Icons.anchor,
    'arrogance': Icons.trending_down,
    'parents': Icons.people_outline,
    'family': Icons.home_outlined,
    'orphans': Icons.soup_kitchen_outlined,
    'brotherhood': Icons.handshake_outlined,
    'justice': Icons.balance_outlined,
    'trusts': Icons.key_outlined,
    'speech': Icons.record_voice_over_outlined,
    'wealth': Icons.payments_outlined,
    'food': Icons.restaurant,
    'chastity': Icons.visibility_off_outlined,
    'good-deeds': Icons.eco_outlined,
    'hereafter': Icons.public,
    'satan': Icons.dangerous_outlined,
  };
}
