import 'dart:async';

import 'package:eduquest/presentation/widgets/game_button.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_engine.dart';
import 'support/test_app.dart';

void main() {
  testWidgets('achievement claim calls engine once even on double tap', (
    tester,
  ) async {
    final engine = FakeEngine()..claimGate = Completer<void>();
    await pumpApp(tester, engine, location: '/achievements');

    expect(find.text('Pejuang Pemula'), findsOneWidget);
    expect(find.text('10/10'), findsOneWidget);
    expect(find.text('66/100'), findsOneWidget);
    expect(find.text('Klaim'), findsOneWidget);

    await tester.tap(find.text('Klaim'));
    await tester.pump();
    await tester.tap(find.text('Klaim'), warnIfMissed: false);
    await tester.pump();
    engine.claimGate!.complete();
    await tester.pumpAndSettle();

    expect(engine.count('claimAchievement'), 1);
    expect(find.text('Klaim'), findsNothing);
    expect(find.text('Selesai'), findsNWidgets(2));
    expect(find.textContaining('+100 Koin'), findsOneWidget);
  });

  testWidgets('daily challenge shows countdown, rewards and starts quiz', (
    tester,
  ) async {
    final engine = FakeEngine();
    await pumpApp(tester, engine, location: '/daily');
    expect(find.text('Tantangan Harian'), findsWidgets);
    expect(find.textContaining('15:32:10'), findsOneWidget);
    expect(find.text('10 Pertanyaan Random'), findsOneWidget);
    expect(find.text('+100 XP'), findsOneWidget);
    expect(find.text('+50 Koin'), findsOneWidget);
    expect(find.text('Tidak mengurangi nyawa'), findsOneWidget);

    await tapVisible(tester, find.text('Mulai Tantangan'));
    expect(currentPath(tester), startsWith('/quiz/'));
  });

  testWidgets('daily challenge completed disables button', (tester) async {
    final engine = FakeEngine()..dailyCompletedToday = true;
    await pumpApp(tester, engine, location: '/daily');
    const label = 'Tantangan Hari Ini Selesai. Kembali lagi besok!';
    expect(find.text(label), findsOneWidget);
    final button = tester.widget<GameButton>(
      find.ancestor(of: find.text(label), matching: find.byType(GameButton)),
    );
    expect(button.onPressed, isNull);
    await tester.tap(find.text(label), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(engine.count('startDailyChallenge'), 0);
    expect(currentPath(tester), '/daily');
  });
}
