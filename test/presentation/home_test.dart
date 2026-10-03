import 'package:eduquest/domain/engine/engine_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_engine.dart';
import 'support/test_app.dart';

void main() {
  testWidgets('home shows profile, stats, xp and continue CTA', (tester) async {
    final engine = FakeEngine();
    await pumpApp(tester, engine);

    expect(find.text('Bima'), findsOneWidget);
    expect(find.text('Level 12'), findsOneWidget);
    expect(find.text('850/1200 XP'), findsOneWidget);
    expect(find.byKey(const ValueKey('stat-coins')), findsOneWidget);
    expect(find.text('1.250'), findsOneWidget);
    expect(find.byKey(const ValueKey('stat-hearts')), findsOneWidget);
    expect(find.text('5/5'), findsOneWidget);
    expect(find.byKey(const ValueKey('stat-streak')), findsOneWidget);
    expect(find.text('Lanjutkan Petualangan'), findsOneWidget);
    expect(find.text('Nilai gameplay demo (sementara)'), findsOneWidget);
    // Shop is out of V1 scope.
    expect(find.text('Toko'), findsNothing);

    await tapVisible(tester, find.text('Lanjutkan Petualangan'));
    expect(currentPath(tester), '/lesson/l2');
  });

  testWidgets('home hides hearts when lives disabled', (tester) async {
    final engine = FakeEngine(livesEnabled: false, streakEnabled: false);
    await pumpApp(tester, engine);
    expect(find.byKey(const ValueKey('stat-hearts')), findsNothing);
    expect(find.text('5/5'), findsNothing);
    expect(find.byKey(const ValueKey('stat-streak')), findsNothing);
    expect(find.byKey(const ValueKey('stat-coins')), findsOneWidget);
  });

  testWidgets('home shows ErrorView with retry on engine failure', (
    tester,
  ) async {
    final engine = FakeEngine()..homeError = StateError('db rusak');
    await pumpApp(tester, engine);
    expect(find.text('Coba Lagi'), findsOneWidget);
    engine.homeError = null;
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Lanjutkan Petualangan'), findsOneWidget);
  });

  testWidgets('home shows all-completed state', (tester) async {
    final engine = FakeEngine();
    engine.statuses.updateAll((key, value) => LevelStatus.completed);
    await pumpApp(tester, engine);
    expect(find.text('Semua level selesai'), findsOneWidget);
  });
}
