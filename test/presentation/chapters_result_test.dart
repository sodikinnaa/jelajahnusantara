import 'package:eduquest/domain/engine/engine_api.dart';
import 'package:eduquest/domain/models/content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_engine.dart';
import 'support/test_app.dart';

void main() {
  testWidgets('chapters list navigates to chapter map', (tester) async {
    final engine = FakeEngine();
    await pumpApp(tester, engine, location: '/chapters');
    expect(find.text('Kerajaan Nusantara'), findsOneWidget);
    await tapVisible(tester, find.text('Kerajaan Nusantara'));
    expect(currentPath(tester), '/chapter/ch1');
    expect(find.text('Peta Petualangan'), findsOneWidget);
  });

  testWidgets('locked map pin shows snackbar and does not navigate', (
    tester,
  ) async {
    final engine = FakeEngine();
    await pumpApp(tester, engine, location: '/chapter/ch1');
    await tapVisible(tester, find.byKey(const ValueKey('pin-l3')));
    expect(
      find.text('Selesaikan Kerajaan Majapahit untuk membuka level ini!'),
      findsOneWidget,
    );
    expect(currentPath(tester), '/chapter/ch1');
    expect(engine.count('loadLesson'), 0);
  });

  testWidgets('unlocked pin opens preview sheet then lesson', (tester) async {
    final engine = FakeEngine();
    await pumpApp(tester, engine, location: '/chapter/ch1');
    await tapVisible(tester, find.byKey(const ValueKey('pin-l2')));
    expect(find.text('Kerajaan besar di Jawa Timur.'), findsOneWidget);
    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    expect(currentPath(tester), '/lesson/l2');
  });

  testWidgets('blocked level pin shows warning badge', (tester) async {
    final engine = FakeEngine();
    await pumpApp(tester, engine, location: '/chapter/ch2');
    expect(find.byKey(const ValueKey('pin-block-l4')), findsOneWidget);
  });

  testWidgets('result renders stars, xp, coins and level up', (tester) async {
    final engine = FakeEngine()
      ..resultOverride = buildResult(
        newlyClaimable: [
          const AchievementView(
            def: AchievementDef(
              id: 'a9',
              title: 'Langkah Pertama',
              description: 'Selesaikan 1 level',
              criteriaType: 'levels_completed',
              targetCount: 1,
              rewardCoins: 10,
            ),
            current: 1,
            state: AchievementState.claimable,
          ),
        ],
      );
    await pumpApp(tester, engine, location: '/result/s1');
    expect(find.text('Level Selesai!'), findsOneWidget);
    expect(find.byKey(const ValueKey('star-filled')), findsNWidgets(3));
    expect(find.text('+50 XP'), findsOneWidget);
    expect(find.text('+25 Koin'), findsOneWidget);
    expect(find.text('Skor 3/3'), findsOneWidget);
    expect(find.textContaining('Naik Level!'), findsOneWidget);
    expect(find.textContaining('Langkah Pertama'), findsOneWidget);
    expect(find.text('Level Berikutnya'), findsOneWidget);
    expect(find.text('Main Ulang'), findsOneWidget);

    await tapVisible(tester, find.text('Level Berikutnya'));
    expect(currentPath(tester), '/lesson/l2');
  });

  testWidgets('failed result shows Coba Lagi without next level', (
    tester,
  ) async {
    final engine = FakeEngine()
      ..resultOverride = buildResult(
        correct: 1,
        stars: 1,
        passed: false,
        xp: 10,
        coins: 0,
        levelAfter: 2,
        nextLevelUnlocked: false,
      );
    await pumpApp(tester, engine, location: '/result/s1');
    expect(find.text('Coba Lagi'), findsOneWidget);
    expect(find.byKey(const ValueKey('star-filled')), findsNWidgets(1));
    expect(find.textContaining('Naik Level!'), findsNothing);
    expect(find.text('Level Berikutnya'), findsNothing);
    await tapVisible(tester, find.text('Main Ulang'));
    expect(currentPath(tester), '/lesson/l1');
  });

  testWidgets('daily challenge result shows reward and Beranda only', (
    tester,
  ) async {
    final engine = FakeEngine()
      ..resultOverride = buildResult(
        kind: SessionKind.dailyChallenge,
        xp: 100,
        coins: 50,
        levelAfter: 2,
      );
    await pumpApp(tester, engine, location: '/result/s1');
    expect(find.text('Tantangan Selesai!'), findsOneWidget);
    expect(find.text('+100 XP'), findsOneWidget);
    expect(find.text('Main Ulang'), findsNothing);
    await tapVisible(tester, find.text('Beranda'));
    expect(currentPath(tester), '/home');
  });
}
