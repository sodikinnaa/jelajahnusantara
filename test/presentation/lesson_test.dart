import 'package:eduquest/presentation/widgets/game_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_engine.dart';
import 'support/test_app.dart';

final _adsPattern = RegExp('iklan|ads', caseSensitive: false);

void main() {
  testWidgets('lesson readable with 0 lives; quiz CTA opens out-of-lives '
      'dialog without ads and with coin refill', (tester) async {
    final engine = FakeEngine(lives: 0, secondsToNextLife: 754);
    await pumpApp(tester, engine, location: '/lesson/l2');

    expect(find.text('Kerajaan Majapahit'), findsWidgets);
    expect(find.text('Level 1.2'), findsOneWidget);
    expect(find.text('Fakta Menarik'), findsOneWidget);
    expect(find.text('Konten menunggu tinjauan ahli'), findsOneWidget);
    // Image path is invalid -> fallback illustration, no crash.
    expect(find.byKey(const ValueKey('lesson-fallback-image')), findsOneWidget);
    // Fully scrollable to the last highlight chip.
    await tester.scrollUntilVisible(find.text('UNESCO'), 200);
    expect(find.text('UNESCO'), findsOneWidget);

    await tapVisible(tester, find.text('Lanjut ke Kuis'));
    expect(find.text('Nyawa Kamu Habis!'), findsOneWidget);
    expect(find.textContaining('12:34'), findsOneWidget);
    expect(find.text('Gunakan 50 Koin'), findsOneWidget);
    expect(find.text('Kembali'), findsOneWidget);
    expect(find.textContaining(_adsPattern), findsNothing);
    expect(currentPath(tester), '/lesson/l2');

    await tester.tap(find.text('Gunakan 50 Koin'));
    await tester.pumpAndSettle();
    expect(engine.count('refillLivesWithCoins'), 1);
    expect(engine.coins, 1200);
    // After refill the quiz starts automatically.
    expect(currentPath(tester), startsWith('/quiz/'));
  });

  testWidgets('refill disabled when coins insufficient', (tester) async {
    final engine = FakeEngine(lives: 0, coins: 10);
    await pumpApp(tester, engine, location: '/lesson/l2');
    await tapVisible(tester, find.text('Lanjut ke Kuis'));
    expect(find.text('Koin tidak cukup'), findsOneWidget);
    final button = tester.widget<GameButton>(
      find.ancestor(
        of: find.text('Gunakan 50 Koin'),
        matching: find.byType(GameButton),
      ),
    );
    expect(button.onPressed, isNull);
    await tester.tap(find.text('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Nyawa Kamu Habis!'), findsNothing);
    expect(find.text('Fakta Menarik'), findsOneWidget);
  });

  testWidgets('no refill button when refill disabled by policy', (
    tester,
  ) async {
    final engine = FakeEngine(lives: 0, refillCostCoins: null);
    await pumpApp(tester, engine, location: '/lesson/l2');
    await tapVisible(tester, find.text('Lanjut ke Kuis'));
    expect(find.text('Nyawa Kamu Habis!'), findsOneWidget);
    expect(find.textContaining('Gunakan'), findsNothing);
  });

  testWidgets('blocked content level shows update-needed message', (
    tester,
  ) async {
    final engine = FakeEngine();
    await pumpApp(tester, engine, location: '/lesson/l4');
    expect(find.text('Perang Diponegoro'), findsWidgets);
    await tapVisible(tester, find.text('Lanjut ke Kuis'));
    expect(
      find.text('Level ini membutuhkan pembaruan aplikasi'),
      findsOneWidget,
    );
    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();
    expect(currentPath(tester), '/lesson/l4');
    expect(find.text('Fakta Menarik'), findsOneWidget);
  });

  testWidgets('lesson CTA starts quiz when lives available', (tester) async {
    final engine = FakeEngine();
    await pumpApp(tester, engine, location: '/lesson/l2');
    await tapVisible(tester, find.text('Lanjut ke Kuis'));
    expect(currentPath(tester), startsWith('/quiz/'));
    expect(find.text('Pertanyaan 1 / 2'), findsOneWidget);
  });
}
