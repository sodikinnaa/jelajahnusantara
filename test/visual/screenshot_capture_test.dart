// Opt-in visual capture (NOT a pixel-perfect device screenshot): renders the
// real app (real bootstrap, assets, SQLite) in the flutter_test engine with
// the SDK's Roboto/MaterialIcons fonts and writes PNGs to build/screenshots/.
//
//   flutter test test/visual --dart-define=CAPTURE_SCREENSHOTS=true
import 'dart:io';
import 'dart:ui' as ui;

import 'package:eduquest/app/app.dart';
import 'package:eduquest/app/bootstrap/app_bootstrap.dart';
import 'package:eduquest/app/router/app_router.dart';
import 'package:eduquest/core/audio/audio_service.dart';
import 'package:eduquest/core/settings/settings_store.dart';
import 'package:eduquest/domain/engine/engine_api.dart';
import 'package:eduquest/domain/ids/id_generator.dart';
import 'package:eduquest/domain/time/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/test_database.dart';

const _capture = bool.fromEnvironment('CAPTURE_SCREENSHOTS');
const _sdkFonts =
    '/home/dev/.local/share/flutter/bin/cache/artifacts/material_fonts';

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final file = File(f);
    if (!file.existsSync()) continue;
    loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await loader.load();
}

void main() {
  testWidgets('capture main screens', skip: !_capture, (tester) async {
    await tester.runAsync(() async {
      await _loadFont('Roboto', [
        '$_sdkFonts/Roboto-Regular.ttf',
        '$_sdkFonts/Roboto-Medium.ttf',
        '$_sdkFonts/Roboto-Bold.ttf',
        '$_sdkFonts/Roboto-Black.ttf',
      ]);
      await _loadFont('MaterialIcons', [
        '$_sdkFonts/MaterialIcons-Regular.otf',
      ]);
      await _loadFont('NotoColorEmoji', [
        '/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf',
      ]);
    });

    final dir = createTempDbDir();
    addTearDown(() => dir.deleteSync(recursive: true));
    final r = (await tester.runAsync(
      () => GameBootstrap.run(
        openDatabase: (_) => openFileDb(File('${dir.path}/shots.sqlite')),
        clock: FakeClock(DateTime(2026, 10, 2, 8, 27, 50)),
        ids: SequentialIdGenerator(prefix: 'shot'),
        settings: InMemorySettingsStore(),
        audioFactory: (_) => SilentAudioService(),
        strictContent: true,
      ),
    ))!;
    final e = r.engine;

    // Seed realistic progress through the real engine: clear 3 levels.
    String? lastSession;
    await tester.runAsync(() async {
      await e.completeOnboarding(nickname: 'Bima', avatarId: 'avatar_bima');
      for (final id in ['level_hist_001', 'level_hist_002', 'level_hist_003']) {
        final s = (await e.startLevelQuiz(id) as QuizStarted).session;
        for (final q in s.questions) {
          await e.submitAnswer(
            sessionId: s.sessionId,
            questionId: q.id,
            optionId: q.correctOptionId,
          );
        }
        await e.completeSession(s.sessionId);
        lastSession = s.sessionId;
      }
    });

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final boundary = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: ProviderScope(
          overrides: [
            ...r.overrides,
            initialLocationProvider.overrideWithValue('/'),
          ],
          child: const EduQuestApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final router = ProviderScope.containerOf(
      tester.element(find.byType(EduQuestApp)),
    ).read(appRouterProvider);

    final out = Directory('build/screenshots')..createSync(recursive: true);
    Future<void> shot(String name) async {
      await tester.pumpAndSettle();
      // Asset images decode via real async I/O; let it finish before capture.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)),
      );
      await tester.pumpAndSettle();
      final ro =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final img = await ro.toImage();
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        File(
          '${out.path}/$name.png',
        ).writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    Future<void> go(String loc) async {
      router.go(loc);
      await tester.pumpAndSettle();
    }

    await shot('01_splash');
    await go('/home');
    await shot('02_home');
    await go('/chapter/chapter_hist_01');
    await shot('03_chapter_map');
    await go('/lesson/level_hist_004');
    await shot('04_lesson');

    final s =
        ((await tester.runAsync(() => e.startLevelQuiz('level_hist_004')))!
                as QuizStarted)
            .session;
    await go('/quiz/${s.sessionId}');
    await shot('05_quiz');
    final q = s.questions.first;
    await tester.tap(find.byKey(ValueKey('option-${q.correctOptionId}')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Periksa Jawaban'));
    await shot('06_quiz_feedback_correct');

    await go('/result/$lastSession');
    await shot('07_result');
    await go('/profile');
    await shot('08_profile');
    await go('/achievements');
    await shot('09_achievements');
    await go('/daily');
    await shot('10_daily');
    await go('/settings');
    await shot('11_settings');

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => r.database.close());
  });
}
