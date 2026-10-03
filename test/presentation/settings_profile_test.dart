import 'package:eduquest/core/audio/audio_service.dart';
import 'package:eduquest/core/settings/settings_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_engine.dart';
import 'support/test_app.dart';

void main() {
  testWidgets('settings toggles persist and update audio immediately', (
    tester,
  ) async {
    final engine = FakeEngine();
    final settings = InMemorySettingsStore();
    final audio = SilentAudioService()..sfxEnabled = true;
    await pumpApp(
      tester,
      engine,
      location: '/settings',
      settings: settings,
      audio: audio,
    );

    expect(find.text('Belum ada musik latar di V1'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('switch-sfx')));
    expect(settings.load().soundFx, isFalse);
    expect(audio.sfxEnabled, isFalse);

    await tapVisible(tester, find.byKey(const ValueKey('switch-haptics')));
    expect(settings.load().haptics, isFalse);
    expect(settings.load().music, isTrue);
  });

  testWidgets('settings shows about, provisional policy and licences', (
    tester,
  ) async {
    final engine = FakeEngine();
    await pumpApp(tester, engine, location: '/settings');
    await tester.scrollUntilVisible(find.textContaining('nilai DEMO'), 200);
    expect(find.textContaining('history_id'), findsWidgets);
    await tester.scrollUntilVisible(find.textContaining('Kenney'), 200);
    expect(find.textContaining('CC0'), findsWidgets);
    expect(find.text('Tanpa iklan di V1'), findsOneWidget);
  });

  testWidgets('reset requires confirmation then goes to onboarding', (
    tester,
  ) async {
    final engine = FakeEngine();
    final settings = InMemorySettingsStore();
    await settings.setOnboardingCompleted(true);
    await pumpApp(tester, engine, location: '/settings', settings: settings);

    await tester.scrollUntilVisible(find.text('Hapus Data Permainan'), 200);
    await tapVisible(tester, find.text('Hapus Data Permainan'));
    expect(find.text('Hapus semua data?'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(engine.count('resetProgress'), 0);

    await tapVisible(tester, find.text('Hapus Data Permainan'));
    await tester.tap(find.text('Ya, Hapus'));
    await tester.pumpAndSettle();
    expect(engine.count('resetProgress'), 1);
    expect(settings.onboardingCompleted, isFalse);
    expect(currentPath(tester), '/onboarding');
  });

  testWidgets('profile shows stats and edits nickname with validation', (
    tester,
  ) async {
    final engine = FakeEngine();
    await pumpApp(tester, engine, location: '/profile');
    expect(find.text('Profil Pemain'), findsOneWidget);
    expect(find.text('Bima'), findsOneWidget);
    expect(find.text('1/4'), findsOneWidget); // Level Selesai
    expect(find.text('Streak Terpanjang'), findsOneWidget);

    await tapVisible(tester, find.text('Ubah Profil'));
    await tester.enterText(find.byType(TextField), 'xy');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Nama harus 3–20 karakter.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Gatotkaca');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(engine.nickname, 'Gatotkaca');
    expect(find.text('Gatotkaca'), findsOneWidget);
  });
}
