import 'dart:io';

import 'package:eduquest/core/theme/brand_theme.dart';
import 'package:eduquest/presentation/widgets/brand_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_engine.dart';
import 'support/test_app.dart';

/// Wires the real `history` brand pack (concept/demo icons) into the app and
/// checks each icon slot shows up where the per-icon audit placed it.
void main() {
  final brand = BrandTheme.fromJsonString(
    File('assets/brands/history/theme.json').readAsStringSync(),
  );

  Finder slot(String s) => find.byKey(ValueKey('brand-icon-$s'));

  testWidgets('home uses brand HUD, tile and CTA icons', (tester) async {
    await pumpApp(tester, FakeEngine(), brand: brand);
    expect(slot(IconSlots.coin), findsWidgets);
    expect(slot(IconSlots.lives), findsWidgets);
    expect(slot(IconSlots.streak), findsWidgets);
    expect(slot(IconSlots.tileChapter), findsOneWidget);
    expect(slot(IconSlots.tileProfile), findsOneWidget);
    expect(slot(IconSlots.continueAdventure), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home hides lives icon when lives are disabled', (tester) async {
    await pumpApp(tester, FakeEngine(livesEnabled: false), brand: brand);
    expect(slot(IconSlots.lives), findsNothing);
    expect(slot(IconSlots.coin), findsWidgets);
  });

  testWidgets('settings uses brand icons and discloses demo icons', (
    tester,
  ) async {
    await pumpApp(tester, FakeEngine(), location: '/settings', brand: brand);
    expect(slot(IconSlots.settingsMusic), findsOneWidget);
    expect(slot(IconSlots.settingsSound), findsOneWidget);
    expect(slot(IconSlots.settingsVibrate), findsOneWidget);
    expect(slot(IconSlots.settingsAbout), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('konsep demo'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(slot(IconSlots.settingsLicense), findsOneWidget);
    expect(find.textContaining('konsep demo'), findsOneWidget);
    expect(find.textContaining('bukan aset produksi final'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('achievements use brand trophy', (tester) async {
    await pumpApp(
      tester,
      FakeEngine(),
      location: '/achievements',
      brand: brand,
    );
    expect(slot(IconSlots.trophy), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('result uses brand trophy and coin', (tester) async {
    final engine = FakeEngine()..resultOverride = buildResult();
    await pumpApp(tester, engine, location: '/result/s1', brand: brand);
    expect(slot(IconSlots.trophy), findsWidgets);
    expect(slot(IconSlots.coin), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fallback brand keeps Material icons (no brand assets)', (
    tester,
  ) async {
    await pumpApp(tester, FakeEngine());
    expect(find.byKey(const ValueKey('brand-icon-hud.coin')), findsNothing);
    // Tile + bottom nav both show the Material glyph under the fallback brand.
    expect(find.byIcon(Icons.map_rounded), findsNWidgets(2));
    expect(find.byIcon(Icons.person_rounded), findsNWidgets(2));
    expect(find.byIcon(Icons.explore_rounded), findsOneWidget);
  });

  const sizes = [Size(320, 640), Size(412, 915)];
  for (final size in sizes) {
    final tag = '${size.width.toInt()}x${size.height.toInt()}';
    for (final route in ['/home', '/settings', '/achievements']) {
      testWidgets('no overflow with real brand $route @ $tag', (tester) async {
        final engine = FakeEngine(
          nickname: 'Petualang Nusantara1',
          coins: 1234567,
          lives: 3,
          secondsToNextLife: 3599,
        )..totalXp = 123456;
        await pumpApp(
          tester,
          engine,
          location: route,
          size: size,
          brand: brand,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
