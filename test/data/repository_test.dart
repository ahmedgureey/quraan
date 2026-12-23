import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_language.dart';
import 'package:hanuunkaquraanka/data/content_exception.dart';
import 'package:hanuunkaquraanka/data/models/verification.dart';
import 'package:hanuunkaquraanka/data/repositories/surah_repository.dart';
import 'package:hanuunkaquraanka/data/services/local_json_service.dart';

import 'fake_bundle.dart';
import 'fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeBundle bundle;

  JsonSurahRepository repo({bool allowsUnverified = true, int cacheSize = 8}) {
    final verified = surah(number: 1);
    final draft = surah(number: 2, ayahCount: 286, status: 'draft');
    final s3 = surah(number: 3, ayahCount: 200);
    bundle = FakeBundle({
      'assets/data/metadata.json': enc(metadata()),
      'assets/data/surah_index.json': enc(index([verified, draft, s3])),
      'assets/data/surahs/001.json': enc(verified),
      'assets/data/surahs/002.json': enc(draft),
      'assets/data/surahs/003.json': enc(s3),
    });
    return JsonSurahRepository(
      service: LocalJsonService(bundle: bundle),
      allowsUnverified: allowsUnverified,
      cacheSize: cacheSize,
    );
  }

  int loadsOf(String file) =>
      bundle.loaded.where((k) => k.endsWith(file)).length;

  test('listing reads only the index, not Surah files', () async {
    final r = repo();
    final list = await r.listSurahs();
    expect(list.map((s) => s.number), [1, 2, 3]);
    expect(bundle.loaded, ['assets/data/surah_index.json']);
  });

  test('index is loaded once and Surahs are cached', () async {
    final r = repo();
    await r.surah(1);
    await r.surah(1);
    await r.listSurahs();
    expect(loadsOf('surah_index.json'), 1);
    expect(loadsOf('001.json'), 1);
  });

  test('concurrent requests share one load', () async {
    final r = repo();
    await Future.wait([r.surah(3), r.surah(3), r.surah(3)]);
    expect(loadsOf('003.json'), 1);
  });

  test('LRU cache evicts the least recently used Surah', () async {
    final r = repo(cacheSize: 2);
    await r.surah(1);
    await r.surah(2);
    await r.surah(1); // 1 is now most recent
    await r.surah(3); // evicts 2
    await r.surah(1);
    await r.surah(2);
    expect(loadsOf('001.json'), 1);
    expect(loadsOf('002.json'), 2);
  });

  test('Surah not in the index → ContentNotFoundException', () async {
    await expectLater(
      repo().surah(50),
      throwsA(isA<ContentNotFoundException>()),
    );
  });

  test('availability and verification status come from the index', () async {
    final r = repo(allowsUnverified: false);
    expect(await r.isAvailable(1), isTrue);
    expect(await r.isAvailable(2), isFalse); // draft, gated
    expect(await r.isAvailable(99), isFalse);
    expect(await r.verificationStatus(2), VerificationStatus.draft);
    expect(await r.verificationStatus(99), isNull);
  });

  test(
    'release gating rejects unverified content without loading it',
    () async {
      final r = repo(allowsUnverified: false);
      await expectLater(r.surah(2), throwsA(isA<ContentUnverifiedException>()));
      expect(loadsOf('002.json'), 0);
      expect((await r.surah(1)).status, VerificationStatus.verified);
    },
  );

  test('development builds may open unverified content', () async {
    expect((await repo().surah(2)).status, VerificationStatus.draft);
  });

  test('a failed load is not cached, so Retry works', () async {
    final r = repo();
    bundle.files.remove('assets/data/surahs/003.json');
    await expectLater(r.surah(3), throwsA(isA<ContentNotFoundException>()));
    bundle.files['assets/data/surahs/003.json'] = enc(
      surah(number: 3, ayahCount: 200),
    );
    expect((await r.surah(3)).number, 3);
  });

  test('sources resolve from metadata', () async {
    final r = repo();
    expect((await r.source('ibn-kathir'))!.edition, 'Test edition');
    expect(await r.source('unknown'), isNull);
  });

  test('repository works with the real bundled assets', () async {
    final r = JsonSurahRepository(
      service: LocalJsonService(),
      allowsUnverified: true,
    );
    final s = await r.surah(2);
    expect(s.commands.length, 10);
    expect(s.prohibitions.length, 10);
    expect((await r.surah(103)).status, VerificationStatus.draft);
    expect(await r.source('sample'), isNull); // removed in Phase 9
    expect((await r.source('saadi'))!.isPlaceholder, isFalse);

    final strict = JsonSurahRepository(
      service: LocalJsonService(),
      allowsUnverified: false,
    );
    await expectLater(
      strict.surah(1),
      throwsA(isA<ContentUnverifiedException>()),
    );
  });

  group('teaching text search index', () {
    Set<int> surahsIn(TeachingSearchIndex index) => {
      for (final h in index.search('Reviewed test')) h.document.surahNumber,
    };

    test('development builds index every Surah, all sections', () async {
      final index = await repo().teachingSearchIndex(AppLanguage.en);
      expect(index.length, 9); // 3 Surahs × (overview + command + prohibition)
      expect(surahsIn(index), {1, 2, 3});
    });

    test('release builds index only verified Surahs (same gate)', () async {
      final index = await repo(allowsUnverified: false)
          .teachingSearchIndex(AppLanguage.en);
      expect(surahsIn(index), {1, 3});
    });

    test('built once per language and shared', () async {
      final r = repo();
      final a = r.teachingSearchIndex(AppLanguage.so);
      expect(identical(a, r.teachingSearchIndex(AppLanguage.so)), isTrue);
      expect(identical(a, r.teachingSearchIndex(AppLanguage.en)), isFalse);
      await a;
    });

    test('an unreadable Surah is left out, named, and tried again', () async {
      final r = repo();
      bundle.files.remove('assets/data/surahs/003.json');
      final partial = await r.teachingSearchIndex(AppLanguage.en);
      expect(partial.length, 6);
      expect(partial.unreadable, {3});
      bundle.files['assets/data/surahs/003.json'] = enc(
        surah(number: 3, ayahCount: 200),
      );
      final whole = await r.teachingSearchIndex(AppLanguage.en);
      expect(whole.length, 9);
      expect(whole.unreadable, isEmpty);
    });

    test('a failed build is forgotten so Retry works', () async {
      final r = repo();
      final files = {...bundle.files};
      bundle.files.removeWhere((path, _) => path.contains('/surahs/'));
      await expectLater(
        r.teachingSearchIndex(AppLanguage.en),
        throwsA(isA<ContentException>()),
      );
      bundle.files.addAll(files);
      expect((await r.teachingSearchIndex(AppLanguage.en)).length, 9);
    });
  });
}
