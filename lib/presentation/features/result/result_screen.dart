import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/di/providers.dart';
import '../../../domain/engine/engine_api.dart';
import '../../common/format.dart';
import '../../theme/app_theme.dart';
import '../../widgets/async_views.dart';
import '../../widgets/brand_icon.dart';
import '../../widgets/decor.dart';
import '../../widgets/game_button.dart';
import '../../widgets/stat_widgets.dart';
import 'controllers/result_controller.dart';

/// "Level Selesai!" / "Coba Lagi" / "Tantangan Selesai!". Renders exactly
/// what the engine returned (also when alreadyApplied on re-entry).
class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key, required this.sessionId});
  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(resultControllerProvider(sessionId));
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/home');
      },
      child: Scaffold(
        body: AdventureBackdrop(
          child: SafeArea(
            child: AsyncBody<SessionResult>(
              value: value,
              onRetry: () =>
                  ref.invalidate(resultControllerProvider(sessionId)),
              onHome: () => context.go('/home'),
              data: (r) => _ResultBody(result: r),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultBody extends ConsumerWidget {
  const _ResultBody({required this.result});
  final SessionResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = context.brand;
    final r = result;
    final currency = ref.watch(engineProvider).config.currencyName;
    final isDaily = r.kind == SessionKind.dailyChallenge;
    final title = isDaily
        ? 'Tantangan Selesai!'
        : (r.passed ? 'Level Selesai!' : 'Coba Lagi');
    final levelId = r.levelId;
    final next = r.nextLevelId;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: b.gold,
              shadows: [
                Shadow(color: b.navy, offset: const Offset(2, 3)),
                Shadow(color: b.navy, offset: const Offset(-1, -1)),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            r.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: b.navy,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          if (!isDaily)
            Center(child: StarRow(filled: r.stars, size: 52, raiseMiddle: true))
          else
            const Center(child: Text('📜', style: TextStyle(fontSize: 64))),
          const SizedBox(height: 16),
          if (r.leveledUp) ...[
            CardPanel(
              color: b.gold,
              borderColor: b.goldDark,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  const Icon(Icons.military_tech_rounded, size: 32),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Naik Level! Kamu sekarang Level '
                      '${r.playerLevelAfter.level}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          // ---- reward panel (navy)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: b.navy,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: b.navyLight, width: 2),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 8),
              ],
            ),
            child: Column(
              children: [
                _RewardRow(
                  icon: Icon(Icons.star_rounded, color: b.gold, size: 30),
                  text: '+${r.totalXp} XP',
                ),
                _RewardRow(
                  icon: const CoinIcon(size: 26),
                  text: '+${formatNumber(r.totalCoins)} $currency',
                ),
                _RewardRow(
                  icon: BrandIcon(
                    IconSlots.trophy,
                    fallback: Icons.emoji_events_rounded,
                    fallbackColor: b.gold,
                    size: 30,
                  ),
                  text: 'Skor ${r.correct}/${r.total}',
                ),
              ],
            ),
          ),
          if (r.lines.isNotEmpty) ...[
            const SizedBox(height: 10),
            CardPanel(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final line in r.lines)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              line.label,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              '+${line.xp} XP, +${line.coins} $currency',
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (r.isReplay)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text(
                        'Hadiah main ulang (level sudah pernah selesai).',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (r.newlyClaimableAchievements.isNotEmpty) ...[
            const SizedBox(height: 10),
            CardPanel(
              color: b.parchment,
              borderColor: b.gold,
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '🏆 Pencapaian baru siap diklaim!',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  for (final a in r.newlyClaimableAchievements)
                    Text('• ${a.def.title}'),
                  const SizedBox(height: 8),
                  GameButton(
                    label: 'Lihat Pencapaian',
                    variant: GameButtonVariant.neutral,
                    icon: Icons.emoji_events_rounded,
                    onPressed: () => context.go('/achievements'),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          if (!isDaily && r.passed && r.nextLevelUnlocked && next != null) ...[
            GameButton(
              label: 'Level Berikutnya',
              large: true,
              trailingIcon: Icons.play_arrow_rounded,
              onPressed: () => context.go('/lesson/$next'),
            ),
            const SizedBox(height: 12),
          ],
          if (!isDaily && levelId != null) ...[
            GameButton(
              label: 'Main Ulang',
              variant: r.passed
                  ? GameButtonVariant.blue
                  : GameButtonVariant.gold,
              icon: Icons.replay_rounded,
              onPressed: () => context.go('/lesson/$levelId'),
            ),
            const SizedBox(height: 12),
          ],
          GameButton(
            label: 'Beranda',
            variant: isDaily
                ? GameButtonVariant.green
                : GameButtonVariant.neutral,
            icon: Icons.home_rounded,
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
    );
  }
}

class _RewardRow extends StatelessWidget {
  const _RewardRow({required this.icon, required this.text});
  final Widget icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        SizedBox(width: 36, child: Center(child: icon)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    ),
  );
}
