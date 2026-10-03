import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/di/providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/decor.dart';
import '../../widgets/game_button.dart';
import 'controllers/splash_controller.dart';

/// Title screen: brand title + tagline + "Mulai" (-> /home or /onboarding).
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(engineProvider).config;
    final b = context.brand;
    final destination = ref.watch(splashDestinationProvider);
    return Scaffold(
      body: AdventureBackdrop(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 24,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(height: 12),
                      _TitleLogo(title: config.appName),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: b.navy.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          config.tagline,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        b.mascotEmoji,
                        style: const TextStyle(fontSize: 96, height: 1),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Petualangan seru menjelajahi sejarah, budaya, '
                        'dan keajaiban Indonesia!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          shadows: [
                            Shadow(color: Colors.black54, blurRadius: 4),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      GameButton(
                        label: 'Mulai',
                        large: true,
                        busy: destination.isLoading,
                        onPressed: () {
                          final to = destination.value ?? '/onboarding';
                          context.go(to);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Chunky outlined game-logo style title (vector, no raster logo).
class _TitleLogo extends StatelessWidget {
  const _TitleLogo({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    const size = 42.0;
    final words = title.toUpperCase();
    return Stack(
      children: [
        Text(
          words,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: size,
            fontWeight: FontWeight.w900,
            height: 1.05,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 8
              ..color = b.navy,
          ),
        ),
        Text(
          words,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: size,
            fontWeight: FontWeight.w900,
            height: 1.05,
            color: b.gold,
            shadows: [Shadow(color: b.orange, offset: const Offset(0, 3))],
          ),
        ),
      ],
    );
  }
}
