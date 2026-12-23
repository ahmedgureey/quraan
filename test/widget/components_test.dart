import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';
import 'package:hanuunkaquraanka/core/widgets/app_buttons.dart';
import 'package:hanuunkaquraanka/core/widgets/app_card.dart';
import 'package:hanuunkaquraanka/core/widgets/app_dialog.dart';
import 'package:hanuunkaquraanka/core/widgets/app_search_field.dart';
import 'package:hanuunkaquraanka/core/widgets/language_option_tile.dart';
import 'package:hanuunkaquraanka/core/widgets/reading_block.dart';
import 'package:hanuunkaquraanka/core/widgets/reference_label.dart';
import 'package:hanuunkaquraanka/core/widgets/section_header.dart';
import 'package:hanuunkaquraanka/core/widgets/settings_row.dart';
import 'package:hanuunkaquraanka/core/widgets/state_views.dart';
import 'package:hanuunkaquraanka/core/widgets/surah_list_item.dart';
import 'package:hanuunkaquraanka/core/widgets/surah_number_badge.dart';
import 'package:hanuunkaquraanka/core/widgets/teaching_item.dart';
import 'package:hanuunkaquraanka/core/widgets/text_size_control.dart';
import 'package:hanuunkaquraanka/core/widgets/theme_mode_selector.dart';

import '../helpers/component_harness.dart';

// Placeholder strings only — never religious content in tests.
const _long =
    'PLACEHOLDER very long translated label that must wrap onto several '
    'lines rather than clip or overflow on the narrowest phone width';

void main() {
  group('cards and the hero panel', () {
    testWidgets('RowGroup and HeroPanel fit everywhere', (tester) async {
      await expectNoOverflowEverywhere(
        tester,
        () => Column(
          children: [
            RowGroup(
              children: [
                SettingsRow(icon: AppIcons.info, title: _long, onTap: () {}),
                const SettingsRow(
                  icon: AppIcons.version,
                  title: _long,
                  enabled: false,
                ),
              ],
            ),
            const HeroPanel(child: Text(_long)),
            const AppCard(child: Row(children: [IconTile(AppIcons.info)])),
          ],
        ),
      );
    });

    testWidgets('a "Continue reading" row and a row with a button fit '
        'everywhere', (tester) async {
      await expectNoOverflowEverywhere(
        tester,
        () => Column(
          children: [
            SurahListItem(
              number: 114,
              name: _long,
              arabicName: 'سورة تجريبية',
              metadata: _long,
              trailingNote: _long,
              overline: _long,
              onTap: () {},
            ),
            SurahListItem(
              number: 114,
              name: _long,
              arabicName: 'سورة تجريبية',
              metadata: _long,
              onTap: () {},
              trailing: IconButton(
                icon: const Icon(AppIcons.favorite),
                onPressed: () {},
              ),
            ),
          ],
        ),
      );
    });

    testWidgets('the button after a row does not open the row', (tester) async {
      var opened = 0;
      var removed = 0;
      await pumpComponent(
        tester,
        SurahListItem(
          number: 2,
          name: 'Sample Surah',
          arabicName: 'سورة تجريبية',
          onTap: () => opened++,
          trailing: IconButton(
            icon: const Icon(AppIcons.favorite),
            onPressed: () => removed++,
          ),
        ),
      );
      expect(find.byIcon(AppIcons.chevron), findsNothing);
      await tester.tap(find.byIcon(AppIcons.favorite));
      expect((opened, removed), (0, 1));
      await tester.tap(find.text('Sample Surah'));
      expect((opened, removed), (1, 1));
    });
  });

  group('SurahListItem', () {
    testWidgets('shows names and metadata, reports taps', (tester) async {
      var taps = 0;
      await pumpComponent(
        tester,
        SurahListItem(
          number: 2,
          name: 'Sample Surah',
          arabicName: 'سورة تجريبية',
          metadata: 'Madani · 286 āyāt',
          onTap: () => taps++,
        ),
      );
      expect(find.text('Sample Surah'), findsOneWidget);
      expect(find.text('سورة تجريبية'), findsOneWidget);
      expect(find.text('Madani · 286 āyāt'), findsOneWidget);
      await tester.tap(find.byType(SurahListItem));
      expect(taps, 1);
    });

    testWidgets('hides duplicate Arabic name in Arabic UI', (tester) async {
      await pumpComponent(
        tester,
        SurahListItem(
          number: 1,
          name: 'سورة تجريبية',
          arabicName: 'سورة تجريبية',
          onTap: () {},
        ),
        language: AppLanguage.ar,
      );
      expect(find.text('سورة تجريبية'), findsOneWidget);
    });

    testWidgets('a one-word Arabic name is never split across lines', (
      tester,
    ) async {
      // Phase 12 finding: at 320dp and large text the Arabic name shared the
      // title line and broke mid-word. It now moves to its own line. (Test
      // glyphs are 1em wide, so 1.3x here is like the app's 160% on a phone.)
      await pumpComponent(
        tester,
        SurahListItem(
          number: 112,
          name: 'Sample-Surahname',
          arabicName: 'الإخلاص',
          metadata: 'Makki · 4 āyāt',
          onTap: () {},
        ),
        textScale: 1.3,
      );
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text('الإخلاص'),
      );
      final lines = paragraph
          .getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 'الإخلاص'.length),
          )
          .map((b) => b.top)
          .toSet();
      expect(lines, hasLength(1), reason: 'the Arabic word was split');
      expect(tester.takeException(), isNull);
    });

    testWidgets('never overflows (all languages, themes, 2.0x, 320dp)', (
      tester,
    ) async {
      await expectNoOverflowEverywhere(
        tester,
        () => SurahListItem(
          number: 114,
          name: _long,
          arabicName: 'سورة تجريبية طويلة الاسم جدًا للاختبار',
          metadata: _long,
          trailingNote: 'In preparation',
          onTap: () {},
        ),
      );
    });
  });

  group('SurahNumberBadge', () {
    testWidgets('has an accessible label and fits 3 digits at 2.0x', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpComponent(
        tester,
        const SurahNumberBadge(number: 114),
        textScale: 2,
      );
      expect(find.bySemanticsLabel('Surah 114'), findsOneWidget);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });
  });

  group('SectionHeader', () {
    testWidgets('is a semantic header with icon and count', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpComponent(
        tester,
        const SectionHeader(
          icon: AppIcons.commands,
          title: 'Commands and guidance',
          countLabel: '6 items',
        ),
      );
      expect(find.byIcon(AppIcons.commands), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(SectionHeader)),
        isSemantics(isHeader: true),
      );
      handle.dispose();
    });

    testWidgets('icon sits on the start side in both LTR and RTL', (
      tester,
    ) async {
      for (final language in [AppLanguage.en, AppLanguage.ar]) {
        await pumpComponent(
          tester,
          const SectionHeader(icon: AppIcons.overview, title: 'X'),
          language: language,
        );
        final icon = tester.getCenter(find.byIcon(AppIcons.overview)).dx;
        final text = tester.getCenter(find.text('X')).dx;
        if (language.isRtl) {
          expect(icon, greaterThan(text), reason: 'RTL: icon on the right');
        } else {
          expect(icon, lessThan(text), reason: 'LTR: icon on the left');
        }
      }
    });
  });

  group('TeachingItem', () {
    Widget item(TeachingKind kind) => TeachingItem(
      index: 3,
      text: 'PLACEHOLDER teaching text',
      kind: kind,
      verses: const [VerseRange(4), VerseRange(10, 12)],
      sources: const ['Sample source A'],
    );

    testWidgets('explicit badge uses icon + text, verses are numbers only', (
      tester,
    ) async {
      await pumpComponent(tester, item(TeachingKind.explicit));
      expect(find.text('3.'), findsOneWidget);
      expect(find.text('Stated explicitly'), findsOneWidget);
      expect(find.byIcon(AppIcons.explicit), findsOneWidget);
      expect(find.text('Āyah 4  ·  Āyāt 10–12'), findsOneWidget);
    });

    testWidgets('derived badge differs by icon and wording', (tester) async {
      await pumpComponent(tester, item(TeachingKind.derived));
      expect(find.text('Derived from Tafsir'), findsOneWidget);
      expect(find.byIcon(AppIcons.derived), findsOneWidget);
      expect(find.byIcon(AppIcons.explicit), findsNothing);
    });

    testWidgets('sources are collapsed until expanded', (tester) async {
      await pumpComponent(tester, item(TeachingKind.explicit));
      expect(find.text('Sample source A'), findsNothing);
      await tester.tap(find.text('Show references'));
      await tester.pumpAndSettle();
      expect(find.text('Sample source A'), findsOneWidget);
      expect(find.text('Hide references'), findsOneWidget);
    });

    testWidgets('localized verse labels in Arabic and Somali', (tester) async {
      await pumpComponent(
        tester,
        item(TeachingKind.derived),
        language: AppLanguage.ar,
      );
      expect(find.text('الآية 4  ·  الآيات 10–12'), findsOneWidget);
      expect(find.text('مستنبط من التفسير'), findsOneWidget);

      await pumpComponent(
        tester,
        item(TeachingKind.derived),
        language: AppLanguage.so,
      );
      expect(find.text('Aayadda 4  ·  Aayadaha 10–12'), findsOneWidget);
    });

    testWidgets('never overflows', (tester) async {
      await expectNoOverflowEverywhere(
        tester,
        () => const TeachingItem(
          index: 10,
          text: _long,
          kind: TeachingKind.derived,
          verses: [VerseRange(100, 120), VerseRange(255), VerseRange(7)],
          sources: [_long],
          highlighted: true,
        ),
      );
    });
  });

  group('Reading and settings components never overflow', () {
    testWidgets('ReadingBlock + SourcesDisclosure', (tester) async {
      await expectNoOverflowEverywhere(
        tester,
        () => const ReadingBlock(
          paragraphs: [_long, _long],
          footer: SourcesDisclosure(sources: [_long], initiallyExpanded: true),
        ),
      );
    });

    testWidgets('SettingsRow, ThemeModeSelector, TextSizeControl', (
      tester,
    ) async {
      await expectNoOverflowEverywhere(
        tester,
        () => Column(
          children: [
            const SettingsGroupLabel(_long),
            SettingsRow(
              icon: AppIcons.language,
              title: _long,
              value: _long,
              onTap: () {},
            ),
            ThemeModeSelector(value: ThemeMode.dark, onChanged: (_) {}),
            TextSizeControl(value: 1.0, onChanged: (_) {}),
            LanguageOptionTile(
              language: AppLanguage.ar,
              selected: true,
              onTap: () {},
            ),
            const AppPrimaryButton(label: _long, onPressed: null, expand: true),
            AppSecondaryButton(label: _long, onPressed: () {}, expand: true),
          ],
        ),
      );
    });

    testWidgets('state views', (tester) async {
      await expectNoOverflowEverywhere(
        tester,
        () => Column(
          children: [
            const EmptyView(message: _long, title: _long),
            ErrorView(message: _long, onRetry: () {}),
          ],
        ),
      );
    });
  });

  group('Interactive controls', () {
    testWidgets('ThemeModeSelector reports the tapped mode', (tester) async {
      ThemeMode? chosen;
      await pumpComponent(
        tester,
        ThemeModeSelector(
          value: ThemeMode.system,
          onChanged: (m) => chosen = m,
        ),
      );
      await tester.tap(find.byKey(const ValueKey('theme-dark')));
      expect(chosen, ThemeMode.dark);
    });

    testWidgets('TextSizeControl steps and disables at the limits', (
      tester,
    ) async {
      double? value;
      await pumpComponent(
        tester,
        TextSizeControl(
          value: kTextScaleSteps.first,
          onChanged: (v) => value = v,
        ),
      );
      final decrease = tester.widget<IconButton>(
        find.byKey(const ValueKey('text-size-decrease')),
      );
      expect(decrease.onPressed, isNull);
      await tester.tap(find.byKey(const ValueKey('text-size-increase')));
      expect(value, kTextScaleSteps[1]);
    });

    testWidgets('LanguageOptionTile is a radio option (checked state)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpComponent(
        tester,
        LanguageOptionTile(
          language: AppLanguage.so,
          selected: true,
          onTap: () {},
        ),
      );
      expect(
        tester.getSemantics(find.byType(LanguageOptionTile)),
        isSemantics(
          isButton: true,
          hasCheckedState: true,
          isChecked: true,
          isInMutuallyExclusiveGroup: true,
          label: 'Af-Soomaali',
        ),
      );
      expect(find.text('Af-Soomaali'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('AppSearchField shows clear button only with text', (
      tester,
    ) async {
      final queries = <String>[];
      await pumpComponent(tester, AppSearchField(onChanged: queries.add));
      expect(find.byIcon(AppIcons.clear), findsNothing);
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();
      expect(find.byIcon(AppIcons.clear), findsOneWidget);
      await tester.tap(find.byIcon(AppIcons.clear));
      await tester.pump();
      expect(queries.last, '');
      expect(find.byIcon(AppIcons.clear), findsNothing);
    });

    testWidgets('ErrorView retry and LoadingView label', (tester) async {
      var retried = false;
      await pumpComponent(
        tester,
        ErrorView(message: 'Failure', onRetry: () => retried = true),
      );
      await tester.tap(find.text('Retry'));
      expect(retried, isTrue);

      await pumpComponent(
        tester,
        const SizedBox(height: 200, child: LoadingView()),
        scrollable: false,
        settle: false,
      );
      expect(find.bySemanticsLabel('Loading…'), findsOneWidget);
    });

    testWidgets('confirm dialog returns true only on confirm', (tester) async {
      bool? result;
      await pumpComponent(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showAppConfirmDialog(
              context,
              title: 'Title',
              message: 'Message',
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(result, isFalse);

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });
  });
}
