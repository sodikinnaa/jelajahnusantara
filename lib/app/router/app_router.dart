import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/features/achievements/achievements_screen.dart';
import '../../presentation/features/chapters/chapter_map_screen.dart';
import '../../presentation/features/chapters/chapters_screen.dart';
import '../../presentation/features/daily/daily_screen.dart';
import '../../presentation/features/home/home_screen.dart';
import '../../presentation/features/lesson/lesson_screen.dart';
import '../../presentation/features/onboarding/onboarding_screen.dart';
import '../../presentation/features/profile/profile_screen.dart';
import '../../presentation/features/quiz/quiz_screen.dart';
import '../../presentation/features/result/result_screen.dart';
import '../../presentation/features/settings/settings_screen.dart';
import '../../presentation/features/splash/splash_screen.dart';
import '../../presentation/widgets/async_views.dart';
import '../di/providers.dart';

/// Initial location of the router ('/' = splash). Tests may override it.
final initialLocationProvider = Provider<String>((ref) => '/');

/// Guard: without a player only '/' and '/onboarding' are reachable; with a
/// player '/onboarding' redirects to '/home'. The engine DB is the source of
/// truth (not SharedPreferences).
final appRouterProvider = Provider<GoRouter>((ref) {
  final engine = ref.watch(engineProvider);
  final router = GoRouter(
    initialLocation: ref.watch(initialLocationProvider),
    redirect: (context, state) async {
      final loc = state.matchedLocation;
      if (loc == '/') return null;
      bool hasPlayer;
      try {
        hasPlayer = await engine.hasPlayer();
      } catch (_) {
        return null; // screens surface engine errors via ErrorView
      }
      if (!hasPlayer && loc != '/onboarding') return '/onboarding';
      if (hasPlayer && loc == '/onboarding') return '/home';
      return null;
    },
    errorBuilder: (context, state) => Scaffold(
      body: SafeArea(
        child: ErrorView(onHome: () => GoRouter.of(context).go('/home')),
      ),
    ),
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
      GoRoute(path: '/chapters', builder: (_, _) => const ChaptersScreen()),
      GoRoute(
        path: '/chapter/:id',
        builder: (_, s) => ChapterMapScreen(chapterId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/lesson/:levelId',
        builder: (_, s) => LessonScreen(levelId: s.pathParameters['levelId']!),
      ),
      GoRoute(
        path: '/quiz/:sessionId',
        builder: (_, s) =>
            QuizScreen(sessionId: s.pathParameters['sessionId']!),
      ),
      GoRoute(
        path: '/result/:sessionId',
        builder: (_, s) =>
            ResultScreen(sessionId: s.pathParameters['sessionId']!),
      ),
      GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
      GoRoute(
        path: '/achievements',
        builder: (_, _) => const AchievementsScreen(),
      ),
      GoRoute(path: '/daily', builder: (_, _) => const DailyScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
