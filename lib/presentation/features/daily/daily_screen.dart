import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/di/providers.dart';
import '../../../domain/engine/engine_api.dart';
import '../../common/format.dart';
import '../../common/providers_util.dart';
import '../../theme/app_theme.dart';
import '../../widgets/async_views.dart';
import '../../widgets/decor.dart';
import '../../widgets/game_button.dart';
import '../../widgets/navigation_widgets.dart';
import '../../widgets/stat_widgets.dart';
import 'controllers/daily_controller.dart';

class DailyScreen extends ConsumerWidget {
  const DailyScreen({super.key});

  Future<void> _start(BuildContext context, WidgetRef ref) async {
    StartQuizResult? result;
    try {
      result = await ref.read(dailyStarterProvider.notifier).start();
    } catch (_) {
      if (context.mounted) {
        showGameSnack(context, 'Gagal memulai tantangan. Coba lagi.');
      }
      return;
    }
    if (result == null || !context.mounted) return;
    switch (result) {
      case QuizStarted(:final session):
        context.go('/quiz/${session.sessionId}');
      case QuizBlockedDailyDone():
        ref.invalidate(dailyStatusProvider);
        showGameSnack(context, 'Tantangan hari ini sudah selesai.');
      case QuizBlockedFeatureDisabled():
        showGameSnack(context, 'Tantangan harian tidak tersedia.');
      case QuizBlockedNoLives() || QuizBlockedLocked() || QuizBlockedContent():
        showGameSnack(context, 'Tantangan belum bisa dimulai.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(dailyStatusProvider);
    final busy = ref.watch(dailyStarterProvider);
    final b = context.brand;
    final config = ref.watch(engineProvider).config;
    return Scaffold(
      appBar: gameAppBar(
        context,
        title: 'Tantangan Harian',
        onBack: () => goBackOr(context, '/home'),
      ),
      bottomNavigationBar: const AppBottomNav(current: NavTab.daily),
      body: AsyncBody<DailyChallengeStatus>(
        value: value,
        onRetry: () => ref.invalidate(dailyStatusProvider),
        data: (d) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---- illustration header with countdown
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF8B5A2B), Color(0xFF5C3A1A)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: b.gold, width: 2),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: b.navy.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: CountdownText(
                        seconds: d.secondsUntilReset,
                        onFinished: () => ref.invalidate(dailyStatusProvider),
                        builder: (context, left) => Text(
                          'Reset dalam: ${formatCountdown(left)}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const FittedBox(
                      child: Text('🗺️ 🧭 📚', style: TextStyle(fontSize: 56)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              CardPanel(
                color: b.cream,
                child: Column(
                  children: [
                    Text(
                      '${d.questionCount} Pertanyaan Random',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: b.navy,
                      ),
                    ),
                    const Text(
                      'dari berbagai chapter!',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        _Reward(
                          icon: Icon(
                            Icons.star_rounded,
                            color: b.gold,
                            size: 28,
                          ),
                          text: '+${d.rewardXp} XP',
                        ),
                        _Reward(
                          icon: const CoinIcon(size: 24),
                          text:
                              '+${formatNumber(d.rewardCoins)} ${config.currencyName}',
                        ),
                      ],
                    ),
                    if (!config.policy.dailyChallenge.consumesLives) ...[
                      const SizedBox(height: 10),
                      const InfoChip(
                        icon: Icons.favorite_rounded,
                        label: 'Tidak mengurangi nyawa',
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (!d.enabled)
                const Text(
                  'Tantangan harian tidak tersedia.',
                  textAlign: TextAlign.center,
                )
              else if (d.completedToday)
                const GameButton(
                  label: 'Tantangan Hari Ini Selesai. Kembali lagi besok!',
                  icon: Icons.check_circle_rounded,
                  onPressed: null,
                )
              else
                GameButton(
                  label: 'Mulai Tantangan',
                  large: true,
                  busy: busy,
                  icon: Icons.play_arrow_rounded,
                  onPressed: busy ? null : () => _start(context, ref),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Reward extends StatelessWidget {
  const _Reward({required this.icon, required this.text});
  final Widget icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      icon,
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          text,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
      ),
    ],
  );
}
