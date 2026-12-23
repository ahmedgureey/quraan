import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/widgets/teaching_item.dart';
import 'package:hanuunkaquraanka/data/repositories/surah_repository.dart';
import 'package:hanuunkaquraanka/data/services/local_json_service.dart';
import 'package:hanuunkaquraanka/features/surah_details/surah_details_screen.dart';

import '../helpers/component_harness.dart';
import '../helpers/test_app.dart';

/// Phase 26: introduction, themes, lessons, revelation context and related
/// Surahs on Surah Details.
void main() {
  Finder key(String k) => find.byKey(ValueKey(k));

  Map<String, Object> prefs(String lang) => {
    PrefKeys.languageCode: lang,
    PrefKeys.themeMode: 'light',
  };

  for (final (lang, headings, notice) in [
    (
      'so',
      [
        'Hordhac',
        'Mawduucyada ugu muhiimsan',
        'Casharrada laga baranayo',
        'Sababta soo degista',
        'Suuradaha la xiriira',
      ],
      'Ilihii la eegay lagama helin sabab gaar ah oo la xaqiijiyay.',
    ),
    (
      'ar',
      [
        'تعريف بالسورة',
        'أبرز الموضوعات',
        'الدروس المستفادة',
        'سبب النزول',
        'سور ذات صلة',
      ],
      'لا يتوفر سبب نزول محدد موثّق في المصادر المعتمدة هنا.',
    ),
    (
      'en',
      [
        'Introduction',
        'Key themes',
        'Lessons learned',
        'Revelation context',
        'Related Surahs',
      ],
      'No verified specific context is available in the sources consulted.',
    ),
  ]) {
    testWidgets('$lang: every section in reading order, with the draft '
        'notice and the "no context" line', (t) async {
      await launchApp(t, prefs: prefs(lang));
      await openSurah(t, 114); // no occasion of its own in the data
      expect(key('content-status-notice'), findsOneWidget);
      for (final h in headings) {
        await scrollTo(t, find.textContaining(h));
      }
      await scrollTo(t, find.text(notice));
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('themes have no kind; lessons and reports are labelled', (
    t,
  ) async {
    await launchApp(t, prefs: prefs('en'));
    await openSurah(t, 111);
    await scrollTo(t, key('111-t01'));
    expect(t.widget<TeachingItem>(key('111-t01')).kind, isNull);
    await scrollTo(t, key('111-l01'));
    expect(t.widget<TeachingItem>(key('111-l01')).kind, isNotNull);
    await scrollTo(t, key('111-context-1'));
    expect(
      find.descendant(
        of: key('111-context-1'),
        matching: find.text('Sound, per the source'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('references open under the introduction', (t) async {
    await launchApp(t, prefs: prefs('en'));
    await openSurah(t, 112);
    await scrollTo(t, key('introduction-text'));
    final show = find.descendant(
      of: key('introduction-text'),
      matching: find.text('Show references'),
    );
    await scrollTo(t, show);
    await t.ensureVisible(show);
    await t.pumpAndSettle();
    await t.tap(show);
    await t.pumpAndSettle();
    expect(
      find.descendant(
        of: key('introduction-text'),
        matching: find.textContaining('Mukhtasar'),
      ),
      findsWidgets,
    );
  });

  testWidgets('a related Surah opens, and Back returns', (t) async {
    await launchApp(t, prefs: prefs('en'));
    await openSurah(t, 113);
    final link = find.byWidgetPredicate(
      (w) => w is InkWell && '${w.key}'.contains('related-surah-'),
    );
    await scrollTo(t, link);
    await t.ensureVisible(link.first);
    await t.pumpAndSettle();
    expect(t.getSize(link.first).height, greaterThanOrEqualTo(48));
    await t.tap(link.first);
    await settle(t);
    expect(
      t
          .widget<SurahDetailsScreen>(find.byType(SurahDetailsScreen).last)
          .args
          .number,
      isNot(113),
    );
    await tapBack(t);
    await t.pumpAndSettle();
    expect(link, findsWidgets);
  });

  for (final (name, replacement) in [
    ('missing', null),
    ('broken', '{'),
    ('newer', jsonEncode({'schemaVersion': 9})),
  ]) {
    testWidgets('a $name education file leaves the Surah readable', (t) async {
      await launchApp(
        t,
        prefs: prefs('en'),
        repository: JsonSurahRepository(
          service: LocalJsonService(
            bundle: _EditedBundle('education/112.json', replacement),
          ),
          allowsUnverified: true,
        ),
      );
      await openSurah(t, 112);
      expect(key('overview-text'), findsOneWidget);
      await scrollTo(t, key('surah-next'));
      expect(key('section-introduction'), findsNothing);
      expect(key('section-lessons'), findsNothing);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('small phone, 2.0x text, all languages and themes: no overflow '
      'through the whole page', (t) async {
    for (final lang in ['so', 'ar', 'en']) {
      for (final theme in ['light', 'dark']) {
        t.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await t.pumpWidget(const SizedBox());
        await launchApp(
          t,
          prefs: {PrefKeys.languageCode: lang, PrefKeys.themeMode: theme},
          size: kSmallAndroid,
        );
        await openSurah(t, 108);
        await scrollTo(t, key('surah-next'));
        expect(t.takeException(), isNull, reason: '$lang $theme');
      }
    }
  });

  testWidgets('accessibility guidelines hold on the new sections', (t) async {
    final handle = t.ensureSemantics();
    for (final lang in ['so', 'ar']) {
      await t.pumpWidget(const SizedBox());
      await launchApp(t, prefs: prefs(lang));
      await openSurah(t, 111);
      for (final k in [
        'introduction-text',
        '111-t01',
        '111-l01',
        '111-context-1',
        'section-related',
      ]) {
        await scrollTo(t, key(k));
        await expectLater(t, meetsGuideline(androidTapTargetGuideline));
        await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(t, meetsGuideline(textContrastGuideline));
      }
    }
    handle.dispose();
  });

  testWidgets('LabelBadge fits everywhere', (t) async {
    await expectNoOverflowEverywhere(
      t,
      () => const LabelBadge(
        icon: Icons.abc,
        label: 'PLACEHOLDER PLACEHOLDER PLACEHOLDER PLACEHOLDER',
      ),
    );
  });
}

/// The real assets, with one file missing (`null`) or replaced.
class _EditedBundle extends CachingAssetBundle {
  _EditedBundle(this.path, this.replacement);

  final String path;
  final String? replacement;

  @override
  Future<ByteData> load(String key) {
    if (!key.endsWith(path)) return rootBundle.load(key);
    final text = replacement;
    if (text == null) throw FlutterError('Unable to load asset: "$key".');
    return Future.value(
      ByteData.sublistView(Uint8List.fromList(utf8.encode(text))),
    );
  }
}
