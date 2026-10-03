import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../presentation/theme/app_theme.dart';
import 'di/providers.dart';
import 'router/app_router.dart';

/// Root widget. Must be placed inside a ProviderScope that overrides
/// engineProvider, settingsStoreProvider (and optionally audioServiceProvider
/// / brandThemeProvider).
class EduQuestApp extends ConsumerWidget {
  const EduQuestApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(engineProvider);
    final brand = ref.watch(brandThemeProvider);
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: engine.config.appName,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(brand),
      routerConfig: router,
    );
  }
}
