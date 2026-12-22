import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';
import 'package:hanuunkaquraanka/core/widgets/state_views.dart';
import 'package:hanuunkaquraanka/core/widgets/surah_number_badge.dart';
import 'package:hanuunkaquraanka/data/models/surah.dart';
import 'package:hanuunkaquraanka/data/services/local_json_service.dart';
import 'package:hanuunkaquraanka/features/language/language_screen.dart';
import 'package:hanuunkaquraanka/features/search/search_screen.dart';
import 'package:hanuunkaquraanka/features/surah_details/surah_details_screen.dart';
import 'package:hanuunkaquraanka/features/surah_list/surah_list_screen.dart';

import '../helpers/test_app.dart';

/// Phase 22: the user journeys of the Phase 22 brief, step by step, on the
/// real bundled content. Journey 4 (settings survive a restart) and
/// Journey 5 (offline) run in offline_mode_test.dart with the network
/// blocked; the device copies of the data journeys are in integration_test/.
void main() {
  Future<Surah> load(WidgetTester t, int number) async =>
      (await t.runAsync(() async {
        final service = LocalJsonService();
        final index = await service.loadIndex();
        return service.loadSurah(index.byNumber(number)!);
      }))!;

  Future<void> tapKey(WidgetTester t, String key) async {
    await t.tap(find.byKey(ValueKey(key)));
    await t.pumpAndSettle();
  }

  Future<void> searchAndOpen(WidgetTester t, String query, int number) async {
    await t.tap(find.byIcon(AppIcons.search).first);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), query);
    await t.pump();
    final result = find.byKey(ValueKey('result-$number'));
    expect(result, findsOneWidget, reason: query);
    await t.tap(result);
    await settle(t);
  }

  /// The open Surah is [number], shows its own overview in [language]
  /// with the right direction, and has all three sections.
  Future<void> expectReading(
    WidgetTester t,
    int number,
    AppLanguage language,
  ) async {
    final file = await load(t, number);
    final details = find.byType(SurahDetailsScreen);
    expect(details, findsOneWidget);
    expect(find.byType(ErrorView), findsNothing);
    expect(
      find.byWidgetPredicate(
        (w) => w is SurahNumberBadge && w.number == number,
      ),
      findsWidgets,
    );
    final direction = language == AppLanguage.ar
        ? TextDirection.rtl
        : TextDirection.ltr;
    expect(Directionality.of(t.element(details)), direction);
    final overview = find.text(
      file.overview.text.of(language)!.split('\n\n').first,
    );
    expect(overview, findsOneWidget);
    // Content alignment: the paragraph itself lays out in the language's
    // direction and starts at that side (right in Arabic).
    final paragraph = t.renderObject<RenderParagraph>(overview);
    expect(paragraph.textDirection, direction);
    expect(paragraph.textAlign, anyOf(TextAlign.start, TextAlign.justify));
    for (final s in ['commands', 'prohibitions']) {
      await scrollTo(t, find.byKey(ValueKey('section-$s')));
    }
    expect(t.takeException(), isNull);
  }

  testWidgets('Journey 1: first-time user reads a Surah in Somali', (t) async {
    await launchApp(t); // nothing saved: splash, then language selection
    expect(find.byType(LanguageScreen), findsOneWidget);
    for (final l in AppLanguage.values) {
      expect(find.byKey(ValueKey('language-${l.code}')), findsOneWidget);
    }
    await tapKey(t, 'language-so');
    await tapKey(t, 'language-confirm');
    expect(find.byType(SurahListScreen), findsOneWidget);

    await openSurah(t, 103);
    await expectReading(t, 103, AppLanguage.so);

    await tapBack(t);
    await t.pumpAndSettle();
    expect(find.byType(SurahListScreen), findsOneWidget);
    expect(find.byType(SurahDetailsScreen), findsNothing);
  });

  testWidgets('Journey 2: Arabic user, RTL, searches an Arabic name', (
    t,
  ) async {
    await launchApp(t);
    await tapKey(t, 'language-ar');
    await tapKey(t, 'language-confirm');
    final list = find.byType(SurahListScreen);
    expect(list, findsOneWidget);
    expect(Directionality.of(t.element(list)), TextDirection.rtl);
    // The back arrow and app bar follow RTL: search sits at the left edge.
    final searchX = t.getCenter(find.byIcon(AppIcons.search).first).dx;
    expect(searchX, lessThan(t.view.physicalSize.width / 2));

    await searchAndOpen(t, 'الْكَهْف', 18); // with diacritics
    await expectReading(t, 18, AppLanguage.ar);

    await tapBack(t);
    await t.pumpAndSettle();
    expect(find.byType(SearchScreen), findsOneWidget);
    await tapBack(t);
    await t.pumpAndSettle();
    expect(list, findsOneWidget);
  });

  testWidgets('Journey 3: English user searches an English name', (t) async {
    await launchApp(t, prefs: {PrefKeys.languageCode: 'en'});
    await searchAndOpen(t, 'Surah Maryam', 19);
    await expectReading(t, 19, AppLanguage.en);
    // English content only: the Somali overview is not on screen.
    final file = await load(t, 19);
    expect(
      find.text(file.overview.text.of(AppLanguage.so)!.split('\n\n').first),
      findsNothing,
    );

    await t.binding.handlePopRoute(); // system back
    await t.pumpAndSettle();
    expect(find.byType(SearchScreen), findsOneWidget);
  });
}
