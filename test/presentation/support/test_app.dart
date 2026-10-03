import 'package:eduquest/app/app.dart';
import 'package:eduquest/app/di/providers.dart';
import 'package:eduquest/app/router/app_router.dart';
import 'package:eduquest/core/audio/audio_service.dart';
import 'package:eduquest/core/settings/settings_store.dart';
import 'package:eduquest/core/theme/brand_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'fake_engine.dart';

/// Pumps the full app (real router + screens) on top of a [FakeEngine].
Future<void> pumpApp(
  WidgetTester tester,
  FakeEngine engine, {
  String location = '/home',
  SettingsStore? settings,
  AudioService? audio,
  Size size = const Size(390, 844),
  BrandTheme? brand,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        engineProvider.overrideWithValue(engine),
        settingsStoreProvider.overrideWithValue(
          settings ?? InMemorySettingsStore(),
        ),
        audioServiceProvider.overrideWithValue(audio ?? SilentAudioService()),
        brandThemeProvider.overrideWithValue(brand ?? BrandTheme.fallback),
        initialLocationProvider.overrideWithValue(location),
      ],
      child: const EduQuestApp(),
    ),
  );
  await tester.pumpAndSettle();
}

GoRouter routerOf(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(EduQuestApp)),
).read(appRouterProvider);

/// Path of the top-most route (includes imperatively pushed routes).
String currentPath(WidgetTester tester) => routerOf(tester).state.uri.path;

/// Taps the widget after scrolling it into view.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
