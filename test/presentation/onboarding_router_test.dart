import 'package:eduquest/core/settings/settings_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_engine.dart';
import 'support/test_app.dart';

void main() {
  testWidgets('route guard redirects to /onboarding when no player', (
    tester,
  ) async {
    final engine = FakeEngine(player: false);
    await pumpApp(tester, engine, location: '/home');
    expect(currentPath(tester), '/onboarding');

    routerOf(tester).go('/achievements');
    await tester.pumpAndSettle();
    expect(currentPath(tester), '/onboarding');
  });

  testWidgets('route guard sends existing player from /onboarding to /home', (
    tester,
  ) async {
    final engine = FakeEngine(player: true);
    await pumpApp(tester, engine, location: '/onboarding');
    expect(currentPath(tester), '/home');
  });

  testWidgets('splash shows brand and Mulai goes to onboarding', (
    tester,
  ) async {
    final engine = FakeEngine(player: false);
    await pumpApp(tester, engine, location: '/');
    expect(
      find.textContaining(RegExp('jelajah nusantara', caseSensitive: false)),
      findsWidgets,
    );
    expect(find.text('Kuis Sejarah Indonesia'), findsOneWidget);
    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    expect(currentPath(tester), '/onboarding');
  });

  testWidgets('onboarding flow validates nickname then lands on home', (
    tester,
  ) async {
    final engine = FakeEngine(player: false);
    final settings = InMemorySettingsStore();
    await pumpApp(tester, engine, location: '/onboarding', settings: settings);

    expect(find.text('Selamat Datang, Petualang!'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Mulai Petualangan'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'ab');
    await tapVisible(tester, find.text('Mulai Petualangan'));
    expect(find.text('Nama harus 3–20 karakter.'), findsOneWidget);
    expect(currentPath(tester), '/onboarding');
    expect(settings.onboardingCompleted, isFalse);

    await tester.enterText(find.byType(TextField), 'Srikandi');
    await tapVisible(
      tester,
      find.byKey(const ValueKey('avatar-avatar_srikandi')),
    );
    await tapVisible(tester, find.text('Mulai Petualangan'));

    expect(currentPath(tester), '/home');
    expect(engine.nickname, 'Srikandi');
    expect(engine.avatarId, 'avatar_srikandi');
    expect(settings.onboardingCompleted, isTrue);
    expect(find.text('Srikandi'), findsOneWidget);
  });
}
