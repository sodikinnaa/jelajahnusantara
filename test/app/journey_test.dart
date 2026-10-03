// End-to-end journey on the REAL stack: GameBootstrap + bundled history_id
// assets + real Drift SQLite file DB + real router/screens. Only the clock,
// settings store (in-memory) and audio (silent) are test doubles.
import 'dart:io';

import 'package:eduquest/app/app.dart';
import 'package:eduquest/app/bootstrap/app_bootstrap.dart';
import 'package:eduquest/app/router/app_router.dart';
import 'package:eduquest/core/audio/audio_service.dart';
import 'package:eduquest/core/settings/settings_store.dart';
import 'package:eduquest/domain/engine/engine_api.dart';
import 'package:eduquest/domain/ids/id_generator.dart';
import 'package:eduquest/domain/time/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/test_database.dart';

void main() {
  late Directory dir;
  late File dbFile;
  final clock = FakeClock(DateTime(2026, 10, 2, 10));
  final settings = InMemorySettingsStore();

  setUp(() {
    dir = createTempDbDir();
    dbFile = File('${dir.path}/journey.sqlite');
  });
  tearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  Future<BootstrapResult> boot() => GameBootstrap.run(
    openDatabase: (_) => openFileDb(dbFile),
    clock: clock,
    ids: SequentialIdGenerator(prefix: 'journey'),
    settings: settings,
    audioFactory: (_) => SilentAudioService(),
    strictContent: true,
  );

  Future<void> pump(WidgetTester tester, BootstrapResult r, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...r.overrides,
          initialLocationProvider.overrideWithValue('/'),
        ],
        child: const EduQuestApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  String path(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(EduQuestApp)),
  ).read(appRouterProvider).state.uri.path;

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'onboarding -> home -> lesson -> quiz -> result, rewards persisted '
    'across restart (360x740, real bootstrap + SQLite)',
    (tester) async {
      final r1 = (await tester.runAsync(boot))!;
      final engine = r1.engine;
      expect(r1.engine.config.features.adsEnabled, isFalse);
      await pump(tester, r1, const Size(360, 740));

      // Splash -> onboarding.
      await tap(tester, find.text('Mulai'));
      expect(path(tester), '/onboarding');
      for (var i = 0; i < 3; i++) {
        await tap(tester, find.text('Lanjut'));
      }
      await tester.enterText(find.byType(TextField), 'Gajah Mada');
      await tap(tester, find.text('Mulai Petualangan'));
      expect(path(tester), '/home');
      expect(find.text('Gajah Mada'), findsWidgets);
      expect(tester.takeException(), isNull);

      // Home -> lesson of the first level (continue CTA).
      await tap(tester, find.text('Lanjutkan Petualangan'));
      expect(path(tester), '/lesson/level_hist_001');
      expect(find.text('Kerajaan Kutai'), findsWidgets);

      // Lesson -> quiz (persisted session id in the route).
      await tap(tester, find.text('Lanjut ke Kuis'));
      final quizPath = path(tester);
      expect(quizPath, startsWith('/quiz/'));
      final sessionId = quizPath.substring('/quiz/'.length);
      final session = (await tester.runAsync(
        () => engine.loadSession(sessionId),
      ))!;
      expect(session.questions, hasLength(3));

      // Answer every question correctly via the real UI.
      for (final q in session.questions) {
        await tap(tester, find.byKey(ValueKey('option-${q.correctOptionId}')));
        await tap(tester, find.text('Periksa Jawaban'));
        expect(find.text(q.explanation), findsWidgets);
        await tap(tester, find.text('Lanjut'));
      }
      expect(path(tester), '/result/$sessionId');
      expect(find.text('Level Selesai!'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Persisted state: 30 correct XP + 20 completion + 20 perfect = 70 XP;
      // 50 starting + 10 level + 10 perfect = 70 coins (provisional demo
      // policy values from config.json); level 2 unlocked.
      Future<void> expectProgress(EduQuestEngine e) async {
        final home = (await tester.runAsync(e.loadHome))!;
        expect(home.profile.totalXp, 70);
        expect(home.profile.coins, 70);
        expect(home.lives.current, 5);
        expect(home.continueLevel?.level.id, 'level_hist_002');
        final ch = (await tester.runAsync(
          () => e.loadChapter('chapter_hist_01'),
        ))!;
        expect(ch.levels.first.status, LevelStatus.completed);
        expect(ch.levels.first.stars, 3);
        expect(ch.levels[1].status, LevelStatus.unlocked);
        expect(ch.levels[2].status, LevelStatus.locked);
      }

      await expectProgress(engine);

      // Retrying completion for the same persisted session is idempotent.
      final again = (await tester.runAsync(
        () => engine.completeSession(sessionId),
      ))!;
      expect(again.alreadyApplied, isTrue);
      await expectProgress(engine);

      // "Close app, open again": dispose UI, close DB, re-bootstrap on the
      // same SQLite file. Progress must still be there and onboarding skipped.
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() => r1.database.close());
      final r2 = (await tester.runAsync(boot))!;
      await expectProgress(r2.engine);
      expect(await tester.runAsync(r2.engine.hasPlayer), isTrue);

      await pump(tester, r2, const Size(360, 740));
      await tap(tester, find.text('Mulai'));
      expect(path(tester), '/home');
      expect(find.text('Gajah Mada'), findsWidgets);

      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() => r2.database.close());
    },
  );
}
