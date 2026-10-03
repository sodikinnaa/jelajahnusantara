import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_engine.dart';
import 'support/test_app.dart';

/// Pumps every main screen at common phone sizes and fails on any layout
/// exception (e.g. RenderFlex overflow). Uses the test font, so it proves
/// layout robustness, not visual fidelity.
void main() {
  const sizes = [
    Size(320, 640),
    Size(360, 740),
    Size(390, 844),
    Size(412, 915),
  ];

  FakeEngine stressEngine({bool player = true}) => FakeEngine(
    player: player,
    nickname: 'Petualang Nusantara1',
    coins: 1234567,
    lives: 3,
    secondsToNextLife: 3599,
  )..totalXp = 123456;

  for (final size in sizes) {
    final tag = '${size.width.toInt()}x${size.height.toInt()}';

    for (final route in ['/', '/onboarding']) {
      testWidgets('no overflow $route @ $tag (no player)', (tester) async {
        final engine = stressEngine(player: false);
        await pumpApp(tester, engine, location: route, size: size);
        expect(tester.takeException(), isNull);
        if (route == '/onboarding') {
          for (var i = 0; i < 3; i++) {
            await tester.tap(find.text('Lanjut'));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
        }
      });
    }

    for (final route in [
      '/home',
      '/chapters',
      '/chapter/ch1',
      '/chapter/ch2',
      '/lesson/l1',
      '/profile',
      '/achievements',
      '/daily',
      '/settings',
    ]) {
      testWidgets('no overflow $route @ $tag', (tester) async {
        final engine = stressEngine();
        await pumpApp(tester, engine, location: route, size: size);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('no overflow quiz + feedback @ $tag', (tester) async {
      final engine = stressEngine();
      final id = engine.createSession('l1');
      await engine.submitAnswer(sessionId: id, questionId: 'q1', optionId: 'b');
      await engine.submitAnswer(sessionId: id, questionId: 'q2', optionId: 't');
      await pumpApp(tester, engine, location: '/quiz/$id', size: size);
      expect(tester.takeException(), isNull);
      await tapVisible(tester, find.byKey(const ValueKey('option-x2')));
      await tapVisible(tester, find.text('Periksa Jawaban'));
      expect(find.text('Belum Tepat'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow result @ $tag', (tester) async {
      final engine = stressEngine()..resultOverride = buildResult();
      await pumpApp(tester, engine, location: '/result/s1', size: size);
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow out-of-lives dialog @ $tag', (tester) async {
      final engine = stressEngine()..livesCurrent = 0;
      await pumpApp(tester, engine, location: '/lesson/l2', size: size);
      await tapVisible(tester, find.text('Lanjut ke Kuis'));
      expect(find.text('Nyawa Kamu Habis!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
