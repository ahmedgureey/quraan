import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';
import 'package:hanuunkaquraanka/features/search/search_screen.dart';
import 'package:hanuunkaquraanka/features/surah_details/surah_details_screen.dart';
import 'package:hanuunkaquraanka/features/topics/topic_grid.dart';
import 'package:hanuunkaquraanka/features/topics/topic_screen.dart';

import '../helpers/test_app.dart';

typedef _Json = Map<String, Object?>;

/// The topics on the search screen and the page of one topic.
void main() {
  final topics =
      ((jsonDecode(File('assets/data/topics.json').readAsStringSync())
                  as _Json)['topics']!
              as List)
          .cast<_Json>();
  String nameOf(_Json topic, String lang) =>
      (topic['name']! as _Json)[lang]! as String;

  Future<void> openSearch(
    WidgetTester t,
    String lang, {
    Size size = kIphonePro,
    bool allowsUnverified = true,
  }) async {
    await launchApp(
      t,
      prefs: {PrefKeys.languageCode: lang},
      size: size,
      allowsUnverified: allowsUnverified,
    );
    await t.tap(find.byIcon(AppIcons.search).first);
    await settle(t);
  }

  Finder tile(String id) => find.byKey(ValueKey('topic-$id'));
  Finder row(String id) => find.byKey(ValueKey('topic-teaching-$id'));
  Finder text(Finder of, String s) =>
      find.descendant(of: of, matching: find.text(s));

  Future<void> openTopic(WidgetTester t, String id) async {
    await t.ensureVisible(tile(id));
    await t.pumpAndSettle();
    await t.tap(tile(id));
    await settle(t);
  }

  for (final lang in ['so', 'ar', 'en']) {
    testWidgets('all topics are named in $lang, two in a row', (t) async {
      await openSearch(t, lang);
      for (final topic in topics) {
        expect(
          text(tile(topic['id']! as String), nameOf(topic, lang)),
          findsOneWidget,
        );
      }
      final first = t.getRect(tile('tawhid'));
      final second = t.getRect(tile('prayer'));
      expect(second.top, first.top);
      expect(second.height, first.height);
      expect(second.left > first.left, lang != 'ar');
    });
  }

  testWidgets('a topic lists its teachings; one opens in its Surah', (t) async {
    await openSearch(t, 'en');
    await openTopic(t, 'parents');
    expect(find.byType(TopicScreen), findsOneWidget);
    expect(find.text('Parents'), findsOneWidget);
    expect(text(row('006-c04'), 'Kindness to parents'), findsOneWidget);
    expect(
      find.descendant(
        of: row('006-c04'),
        matching: find.textContaining('6. Al-An'),
      ),
      findsOneWidget,
    );
    expect(
      t.getTopLeft(row('006-c04')).dy,
      lessThan(t.getTopLeft(row('017-c01')).dy),
    );

    await t.tap(row('017-c02'));
    await settle(t);
    expect(find.byType(SurahDetailsScreen), findsOneWidget);
    expect(
      find.text('Humility towards parents and supplicating for them'),
      findsOneWidget,
    );

    // Back: the topic, then the topics.
    await t.binding.handlePopRoute();
    await settle(t);
    expect(row('017-c02'), findsOneWidget);
    await t.binding.handlePopRoute();
    await settle(t);
    expect(find.byType(TopicGrid), findsOneWidget);
  });

  testWidgets('every teaching of a topic is on its page', (t) async {
    await openSearch(t, 'so', size: const Size(400, 6000));
    await openTopic(t, 'satan');
    final satan = topics.singleWhere((x) => x['id'] == 'satan');
    for (final id in satan['teachings']! as List) {
      expect(row('$id'), findsOneWidget, reason: '$id');
    }
  });

  testWidgets('typing replaces the topics; clearing brings them back', (
    t,
  ) async {
    await openSearch(t, 'en');
    await t.enterText(find.byType(TextField), 'baqara');
    await settle(t);
    expect(find.byType(TopicGrid), findsNothing);
    await t.tap(find.byTooltip('Clear search'));
    await settle(t);
    expect(find.byType(TopicGrid), findsOneWidget);
  });

  testWidgets('without approval there are no topics, only the hint', (t) async {
    await openSearch(t, 'en', allowsUnverified: false);
    expect(find.byType(SearchScreen), findsOneWidget);
    expect(find.byType(TopicGrid), findsNothing);
    expect(find.text('Find a Surah'), findsOneWidget);
  });

  for (final lang in ['so', 'ar', 'en']) {
    for (final size in const [Size(320, 640), Size(640, 320)]) {
      testWidgets('$lang fits ${size.width}x${size.height} at 2x text', (
        t,
      ) async {
        t.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await openSearch(t, lang, size: size);
        expect(t.takeException(), isNull);
        await openTopic(t, 'satan');
        expect(t.takeException(), isNull);
        expect(find.byType(TopicScreen), findsOneWidget);
      });
    }
  }

  testWidgets('tiles and rows are labelled buttons of a tappable size', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await openSearch(t, 'so');
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(textContrastGuideline));
    await openTopic(t, 'parents');
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
