import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/app_search_field.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/language_option_tile.dart';
import '../../core/widgets/readable_width.dart';
import '../../core/widgets/reading_block.dart';
import '../../core/widgets/reference_label.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/settings_row.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/surah_list_item.dart';
import '../../core/widgets/surah_number_badge.dart';
import '../../core/widgets/teaching_item.dart';
import '../../core/widgets/text_size_control.dart';
import '../../core/widgets/theme_mode_selector.dart';

/// DEVELOPMENT ONLY. Previews every design-system component with local
/// theme / language (LTR-RTL) / text-size toggles. Reachable only when
/// `kDesignShowcaseEnabled` (never in release builds).
///
/// All sample text is fictional placeholder copy, not religious content.
/// Strings here are intentionally not localized (developer tool).
class DesignShowcaseScreen extends StatefulWidget {
  const DesignShowcaseScreen({super.key});

  @override
  State<DesignShowcaseScreen> createState() => _DesignShowcaseScreenState();
}

class _DesignShowcaseScreenState extends State<DesignShowcaseScreen> {
  Brightness _brightness = Brightness.light;
  AppLanguage _language = AppLanguage.en;
  double _textScale = 1;

  @override
  Widget build(BuildContext context) {
    final theme = _brightness == Brightness.light
        ? AppTheme.light(_language)
        : AppTheme.dark(_language);
    final media = MediaQuery.of(context);

    return Theme(
      data: theme,
      child: Localizations.override(
        context: context,
        locale: _language.locale,
        child: MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(_textScale)),
          child: Builder(
            builder: (context) => Scaffold(
              appBar: const AppTopBar(
                title: 'Design system (DEV ONLY)',
                showDivider: true,
              ),
              body: SafeArea(
                child: Column(
                  children: [
                    _Toolbar(
                      brightness: _brightness,
                      language: _language,
                      textScale: _textScale,
                      onBrightness: (b) => setState(() => _brightness = b),
                      onLanguage: (l) => setState(() => _language = l),
                      onTextScale: (s) => setState(() => _textScale = s),
                    ),
                    const Divider(height: 1),
                    Expanded(child: _ShowcaseBody(language: _language)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.brightness,
    required this.language,
    required this.textScale,
    required this.onBrightness,
    required this.onLanguage,
    required this.onTextScale,
  });

  final Brightness brightness;
  final AppLanguage language;
  final double textScale;
  final ValueChanged<Brightness> onBrightness;
  final ValueChanged<AppLanguage> onLanguage;
  final ValueChanged<double> onTextScale;

  @override
  Widget build(BuildContext context) {
    // The toolbar itself stays unscaled so it remains usable at 2.0×.
    return MediaQuery.withNoTextScaling(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.xs),
        child: Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          alignment: WrapAlignment.center,
          children: [
            for (final b in Brightness.values)
              ChoiceChip(
                key: ValueKey('showcase-${b.name}'),
                label: Text(b == Brightness.light ? 'Light' : 'Dark'),
                selected: brightness == b,
                onSelected: (_) => onBrightness(b),
              ),
            for (final l in AppLanguage.values)
              ChoiceChip(
                key: ValueKey('showcase-${l.code}'),
                label: Text(l.code.toUpperCase()),
                selected: language == l,
                onSelected: (_) => onLanguage(l),
              ),
            for (final s in const [1.0, 1.3, 2.0])
              ChoiceChip(
                key: ValueKey('showcase-scale-$s'),
                label: Text('${s}x'),
                selected: textScale == s,
                onSelected: (_) => onTextScale(s),
              ),
          ],
        ),
      ),
    );
  }
}

class _ShowcaseBody extends StatefulWidget {
  const _ShowcaseBody({required this.language});

  final AppLanguage language;

  @override
  State<_ShowcaseBody> createState() => _ShowcaseBodyState();
}

class _ShowcaseBodyState extends State<_ShowcaseBody> {
  ThemeMode _themeMode = ThemeMode.system;
  double _scaleStep = 1;
  AppLanguage _languageChoice = AppLanguage.so;

  _Sample get _sample => _Sample.of(widget.language);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = _sample;

    return ListView(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xxl),
      children: [
        const _Group('Colour tokens', child: _ColorGrid()),
        _Group('Typography', child: _TypeSamples(sample: s)),
        _Group(
          'Buttons',
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppPrimaryButton(label: s.shortLabel, onPressed: () {}),
              AppSecondaryButton(label: s.shortLabel, onPressed: () {}),
              AppPrimaryButton(
                label: '${s.shortLabel} (disabled)',
                onPressed: null,
              ),
              AppPrimaryButton(
                label: s.shortLabel,
                icon: AppIcons.search,
                onPressed: () {},
              ),
              AppIconButton(
                icon: AppIcons.themeDark,
                tooltip: 'Icon button',
                onPressed: () {},
              ),
              AppIconButton(
                icon: AppIcons.themeDark,
                tooltip: 'Icon button (selected)',
                isSelected: true,
                onPressed: () {},
              ),
              AppSecondaryButton(
                label: 'Open dialog',
                onPressed: () => showAppConfirmDialog(
                  context,
                  title: s.shortLabel,
                  message: s.paragraph,
                ),
              ),
            ],
          ),
        ),
        const _Group('Icons', child: _IconGrid()),
        const _Group(
          'Surah number badges',
          child: Wrap(
            spacing: AppSpacing.md,
            children: [
              SurahNumberBadge(number: 1),
              SurahNumberBadge(number: 27),
              SurahNumberBadge(number: 114),
            ],
          ),
        ),
        _Group(
          'Surah list items (fictional names)',
          padded: false,
          child: Column(
            children: [
              SurahListItem(
                number: 1,
                name: s.surahName,
                arabicName: 'سورة تجريبية',
                metadata: '${l10n.revelationMakki} · ${l10n.ayahCount(7)}',
                onTap: () {},
              ),
              const Divider(height: 1, indent: AppSpacing.md),
              SurahListItem(
                number: 114,
                name: s.longName,
                arabicName: 'سورة تجريبية طويلة الاسم',
                metadata: '${l10n.revelationMadani} · ${l10n.ayahCount(286)}',
                trailingNote: 'In preparation (dev only)',
                onTap: () {},
              ),
            ],
          ),
        ),
        _Group(
          'Reading experience (placeholder text)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                icon: AppIcons.overview,
                title: l10n.sectionOverview,
              ),
              ReadingBlock(
                paragraphs: [s.paragraph, s.paragraph],
                footer: const SourcesDisclosure(
                  sources: ['Sample source A, vol. 1, p. 1', 'Sample source B'],
                ),
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              SectionHeader(
                icon: AppIcons.commands,
                title: l10n.sectionCommands,
                countLabel: l10n.itemCount(2),
              ),
              TeachingItem(
                index: 1,
                text: s.teaching,
                kind: TeachingKind.explicit,
                verses: const [VerseRange(4), VerseRange(10, 12)],
                sources: const ['Sample source A'],
              ),
              TeachingItem(
                index: 2,
                text: s.paragraph,
                kind: TeachingKind.derived,
                verses: const [VerseRange(21, 23)],
                sources: const ['Sample source B, vol. 2, p. 40'],
                highlighted: true,
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              SectionHeader(
                icon: AppIcons.prohibitions,
                title: l10n.sectionProhibitions,
                countLabel: l10n.itemCount(0),
              ),
              Text(s.emptyNote, style: context.typography.supporting),
            ],
          ),
        ),
        _Group(
          'Language options',
          child: Column(
            children: [
              for (final l in AppLanguage.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    bottom: AppSpacing.xs,
                  ),
                  child: LanguageOptionTile(
                    language: l,
                    selected: _languageChoice == l,
                    onTap: () => setState(() => _languageChoice = l),
                  ),
                ),
            ],
          ),
        ),
        _Group(
          'Settings components',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SettingsGroupLabel(l10n.settingsTitle),
              SettingsRow(
                icon: AppIcons.language,
                title: l10n.settingsLanguage,
                value: _languageChoice.nativeName,
                onTap: () {},
              ),
              const SettingsRow(
                icon: AppIcons.info,
                title: 'Disabled row',
                enabled: false,
              ),
              SettingsGroupLabel(l10n.settingsTheme),
              ThemeModeSelector(
                value: _themeMode,
                onChanged: (m) => setState(() => _themeMode = m),
              ),
              SettingsGroupLabel(l10n.settingsTextSize),
              TextSizeControl(
                value: _scaleStep,
                onChanged: (v) => setState(() => _scaleStep = v),
              ),
            ],
          ),
        ),
        _Group('Search field', child: AppSearchField(onChanged: (_) {})),
        _Group(
          'States',
          child: Column(
            children: [
              const SizedBox(height: 120, child: LoadingView()),
              EmptyView(message: s.shortLabel),
              ErrorView(message: s.paragraph, onRetry: () {}),
            ],
          ),
        ),
      ],
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.title, {required this.child, this.padded = true});

  final String title;
  final Widget child;
  final bool padded;

  @override
  Widget build(BuildContext context) {
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(
            top: AppSpacing.xl,
            bottom: AppSpacing.sm,
          ),
          child: Text(
            title.toUpperCase(),
            style: context.typography.label.copyWith(
              color: context.colors.accent,
              letterSpacing: 0.8,
            ),
          ),
        ),
        child,
      ],
    );
    return padded
        ? ReadableWidth(child: body)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ReadableWidth(child: body.children.first),
              child,
            ],
          );
  }
}

class _ColorGrid extends StatelessWidget {
  const _ColorGrid();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final scheme = Theme.of(context).colorScheme;
    final swatches = <(String, Color)>[
      ('primary', scheme.primary),
      ('onPrimary', scheme.onPrimary),
      ('secondary', scheme.secondary),
      ('accent', c.accent),
      ('accentDecorative', c.accentDecorative),
      ('background', c.background),
      ('surface', c.surface),
      ('surfaceMuted', c.surfaceMuted),
      ('textPrimary', c.textPrimary),
      ('textSecondary', c.textSecondary),
      ('border', c.border),
      ('divider', c.divider),
      ('icon', c.icon),
      ('selected', c.selected),
      ('disabled', c.disabled),
      ('success', c.success),
      ('warning', c.warning),
      ('error', c.error),
    ];
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final (name, color) in swatches)
          SizedBox(
            width: 96,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: AppRadius.smAll,
                    border: Border.all(color: c.divider),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(name, style: context.typography.label),
                Text(
                  _hex(color),
                  style: context.typography.reference,
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
          ),
      ],
    );
  }

  static String _hex(Color color) =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

class _TypeSamples extends StatelessWidget {
  const _TypeSamples({required this.sample});

  final _Sample sample;

  @override
  Widget build(BuildContext context) {
    final t = context.typography;
    final rows = <(String, TextStyle, String)>[
      ('pageTitle', t.pageTitle, sample.shortLabel),
      ('sectionHeading', t.sectionHeading, sample.shortLabel),
      ('surahName', t.surahName, sample.surahName),
      ('surahNameArabic', t.surahNameArabic, 'سورة تجريبية'),
      ('body', t.body, sample.paragraph),
      ('teaching', t.teaching, sample.teaching),
      ('supporting', t.supporting, sample.paragraph),
      (
        'reference',
        t.reference,
        AppLocalizations.of(context).ayahRange(10, 12),
      ),
      ('label', t.label, sample.shortLabel),
      ('button', t.button, sample.shortLabel),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (name, style, text) in rows) ...[
          Text(
            '$name · ${style.fontFamily} ${style.fontSize?.toStringAsFixed(0)}/${style.fontWeight?.value}',
            style: t.reference.copyWith(color: context.colors.accent),
            textDirection: TextDirection.ltr,
          ),
          Text(text, style: style),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _IconGrid extends StatelessWidget {
  const _IconGrid();

  @override
  Widget build(BuildContext context) {
    const icons = <(String, IconData)>[
      ('surahList', AppIcons.surahList),
      ('search', AppIcons.search),
      ('language', AppIcons.language),
      ('settings', AppIcons.settings),
      ('info', AppIcons.info),
      ('overview', AppIcons.overview),
      ('commands', AppIcons.commands),
      ('prohibitions', AppIcons.prohibitions),
      ('references', AppIcons.references),
      ('explicit', AppIcons.explicit),
      ('derived', AppIcons.derived),
      ('themeLight', AppIcons.themeLight),
      ('themeDark', AppIcons.themeDark),
      ('textSize', AppIcons.textSize),
      ('back', AppIcons.back),
      ('chevron', AppIcons.chevron),
    ];
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final (name, icon) in icons)
          SizedBox(
            width: 88,
            child: Column(
              children: [
                Icon(icon),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  name,
                  style: context.typography.reference,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Fictional placeholder copy per language. NOT religious content.
class _Sample {
  const _Sample({
    required this.shortLabel,
    required this.surahName,
    required this.longName,
    required this.paragraph,
    required this.teaching,
    required this.emptyNote,
  });

  final String shortLabel;
  final String surahName;
  final String longName;
  final String paragraph;
  final String teaching;
  final String emptyNote;

  static _Sample of(AppLanguage language) => switch (language) {
    AppLanguage.en => const _Sample(
      shortLabel: 'Sample label',
      surahName: 'Sample Surah',
      longName: 'Sample Surah with an unusually long translated name',
      paragraph:
          'PLACEHOLDER. This fictional paragraph previews the reading layout, '
          'line length and line height. It is not religious content and will '
          'be replaced by verified text.',
      teaching: 'PLACEHOLDER teaching text used only to preview the layout.',
      emptyNote: 'PLACEHOLDER: example of an empty-section note.',
    ),
    AppLanguage.so => const _Sample(
      shortLabel: 'Calaamad tusaale',
      surahName: 'Suurad tusaale',
      longName: 'Suurad tusaale ah oo leh magac turjuman oo aad u dheer',
      paragraph:
          'KU-MEEL-GAAR. Qoraalkan male-awaalka ah wuxuu muujinayaa naqshadda '
          'akhriska, dhererka sadarka iyo kala fogaanshaha. Ma aha waxyaabo '
          'diini ah, waxaana lagu beddeli doonaa qoraal la hubiyay.',
      teaching:
          'KU-MEEL-GAAR: qoraal tusaale ah oo naqshadda kaliya muujinaya.',
      emptyNote: 'KU-MEEL-GAAR: tusaale qoraal qayb madhan.',
    ),
    AppLanguage.ar => const _Sample(
      shortLabel: 'تسمية تجريبية',
      surahName: 'سورة تجريبية',
      longName: 'سورة تجريبية ذات اسم مترجم طويل على غير العادة',
      paragraph:
          'نص مؤقت. هذه الفقرة الوهمية لمعاينة تخطيط القراءة وطول السطر '
          'وارتفاعه فقط، وليست محتوى دينيًا، وستُستبدل بنص موثّق.',
      teaching: 'نص مؤقت لمعاينة التخطيط فقط.',
      emptyNote: 'نص مؤقت: مثال على ملاحظة قسم فارغ.',
    ),
  };
}
