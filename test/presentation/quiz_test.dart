import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_engine.dart';
import 'support/test_app.dart';

void main() {
  testWidgets('correct answer shows success feedback and locks input', (
    tester,
  ) async {
    final engine = FakeEngine();
    final id = engine.createSession('l1');
    await pumpApp(tester, engine, location: '/quiz/$id');

    expect(find.text('Pertanyaan 1 / 3'), findsOneWidget);
    expect(
      find.text('Di provinsi manakah Candi Borobudur berada?'),
      findsOneWidget,
    );
    for (final l in ['A', 'B', 'C', 'D']) {
      expect(find.text(l), findsOneWidget);
    }
    // Hint/Skip disabled by policy in V1.
    expect(find.text('Hint'), findsNothing);
    expect(find.text('Skip'), findsNothing);

    await tapVisible(tester, find.byKey(const ValueKey('option-b')));
    // Double tap on check must submit only once.
    await tester.tap(find.text('Periksa Jawaban'));
    await tester.tap(find.text('Periksa Jawaban'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(engine.count('submitAnswer'), 1);

    expect(find.text('Jawaban Benar!'), findsOneWidget);
    expect(find.text('+10 XP'), findsOneWidget);
    expect(find.textContaining('UNESCO pada tahun 1991'), findsOneWidget);
    expect(find.text('Periksa Jawaban'), findsNothing);

    // Input locked: tapping another option changes nothing.
    await tester.tap(
      find.byKey(const ValueKey('option-a')),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(engine.count('submitAnswer'), 1);
    expect(find.text('Jawaban Benar!'), findsOneWidget);

    await tapVisible(tester, find.text('Lanjut'));
    expect(find.text('Pertanyaan 2 / 3'), findsOneWidget);
    // true_false shows two options.
    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('C'), findsNothing);
  });

  testWidgets('wrong answer shows correct option and -1 heart', (tester) async {
    final engine = FakeEngine();
    final id = engine.createSession('l1');
    await pumpApp(tester, engine, location: '/quiz/$id');
    expect(find.text('5/5'), findsOneWidget);

    await tapVisible(tester, find.byKey(const ValueKey('option-a')));
    await tapVisible(tester, find.text('Periksa Jawaban'));

    expect(find.text('Belum Tepat'), findsOneWidget);
    expect(find.text('-1 ❤️'), findsOneWidget);
    expect(find.text('Jawaban benar: Jawa Tengah'), findsOneWidget);
    expect(find.text('4/5'), findsOneWidget);
  });

  testWidgets('out of lives mid-quiz shows dialog then returns to lesson', (
    tester,
  ) async {
    final engine = FakeEngine(lives: 1);
    final id = engine.createSession('l1');
    await pumpApp(tester, engine, location: '/quiz/$id');

    await tapVisible(tester, find.byKey(const ValueKey('option-a')));
    await tapVisible(tester, find.text('Periksa Jawaban'));
    expect(find.text('Belum Tepat'), findsOneWidget);
    await tapVisible(tester, find.text('Lanjut'));

    expect(find.text('Nyawa Kamu Habis!'), findsOneWidget);
    expect(
      find.textContaining(RegExp('iklan|ads', caseSensitive: false)),
      findsNothing,
    );
    await tester.tap(find.text('Kembali'));
    await tester.pumpAndSettle();
    expect(currentPath(tester), '/lesson/l1');
  });

  testWidgets('finishing last question completes session and shows result', (
    tester,
  ) async {
    final engine = FakeEngine();
    final id = engine.createSession('l1');
    await pumpApp(tester, engine, location: '/quiz/$id');

    for (final opt in ['b', 't', 'x1']) {
      await tapVisible(tester, find.byKey(ValueKey('option-$opt')));
      await tapVisible(tester, find.text('Periksa Jawaban'));
      await tapVisible(tester, find.text('Lanjut'));
    }
    expect(currentPath(tester), '/result/$id');
    expect(find.text('Level Selesai!'), findsOneWidget);
    expect(engine.count('completeSession'), greaterThanOrEqualTo(1));
  });

  testWidgets('re-opened session resumes answered state', (tester) async {
    final engine = FakeEngine();
    final id = engine.createSession('l1');
    await engine.submitAnswer(sessionId: id, questionId: 'q1', optionId: 'b');
    await pumpApp(tester, engine, location: '/quiz/$id');
    expect(find.text('Pertanyaan 2 / 3'), findsOneWidget);
  });

  testWidgets('hearts hidden in quiz when lives disabled', (tester) async {
    final engine = FakeEngine(livesEnabled: false);
    final id = engine.createSession('l1');
    await pumpApp(tester, engine, location: '/quiz/$id');
    expect(find.byKey(const ValueKey('stat-hearts')), findsNothing);
  });
}
