import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/di/providers.dart';
import '../../../domain/engine/engine_api.dart';
import '../../common/format.dart';
import '../../common/providers_util.dart';
import '../../theme/app_theme.dart';
import '../../widgets/async_views.dart';
import '../../widgets/brand_icon.dart';
import '../../widgets/game_button.dart';
import '../../widgets/navigation_widgets.dart';
import '../../widgets/stat_widgets.dart';
import 'controllers/achievements_controller.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  Future<void> _claim(
    BuildContext context,
    WidgetRef ref,
    AchievementView a,
  ) async {
    final currency = ref.read(engineProvider).config.currencyName;
    ClaimResult? result;
    try {
      result = await ref
          .read(achievementsControllerProvider.notifier)
          .claim(a.def.id);
    } catch (_) {
      if (context.mounted) {
        showGameSnack(context, 'Gagal mengklaim hadiah. Coba lagi.');
      }
      return;
    }
    if (result == null || !context.mounted) return;
    switch (result) {
      case ClaimSucceeded(:final coins, :final xp):
        final parts = [
          if (coins > 0) '+${formatNumber(coins)} $currency',
          if (xp > 0) '+$xp XP',
        ];
        showGameSnack(
          context,
          'Hadiah diterima! ${parts.isEmpty ? '' : parts.join(' ')}'.trim(),
        );
      case ClaimAlreadyClaimed():
        showGameSnack(context, 'Hadiah pencapaian ini sudah diklaim.');
      case ClaimNotEligible():
        showGameSnack(context, 'Pencapaian ini belum selesai.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(achievementsControllerProvider);
    return Scaffold(
      appBar: gameAppBar(
        context,
        title: 'Pencapaian',
        onBack: () => goBackOr(context, '/home'),
      ),
      bottomNavigationBar: const AppBottomNav(current: NavTab.achievements),
      body: AsyncBody<AchievementsState>(
        value: value,
        onRetry: () => ref.invalidate(achievementsControllerProvider),
        data: (s) => s.items.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Belum ada pencapaian.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: s.items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final a = s.items[i];
                  return _AchievementCard(
                    view: a,
                    claiming: s.claiming.contains(a.def.id),
                    onClaim: () => _claim(context, ref, a),
                  );
                },
              ),
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({
    required this.view,
    required this.claiming,
    required this.onClaim,
  });
  final AchievementView view;
  final bool claiming;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    final a = view;
    final target = a.def.targetCount <= 0 ? 1 : a.def.targetCount;
    final done = a.state != AchievementState.inProgress;
    final Widget trailing = switch (a.state) {
      AchievementState.claimable => SizedBox(
        width: 112,
        child: GameButton(
          label: 'Klaim',
          expand: false,
          busy: claiming,
          leading: const CoinIcon(size: 16),
          onPressed: claiming ? null : onClaim,
        ),
      ),
      AchievementState.claimed => InfoChip(
        label: 'Selesai',
        icon: Icons.check_rounded,
        color: b.green,
        textColor: Colors.white,
      ),
      AchievementState.inProgress => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CoinIcon(size: 18),
          const SizedBox(width: 4),
          Text(
            formatNumber(a.def.rewardCoins),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    };
    return CardPanel(
      color: a.state == AchievementState.claimable ? b.parchment : Colors.white,
      borderColor: a.state == AchievementState.claimable ? b.gold : null,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          b.iconAsset(IconSlots.trophy) == null
              ? Icon(
                  Icons.emoji_events_rounded,
                  size: 44,
                  color: done ? b.goldDark : const Color(0xFFB0B8C4),
                )
              // Brand art is dimmed (not recoloured) while still in progress.
              : Opacity(
                  opacity: done ? 1 : 0.4,
                  child: BrandIcon(
                    IconSlots.trophy,
                    fallback: Icons.emoji_events_rounded,
                    fallbackColor: done ? b.goldDark : const Color(0xFFB0B8C4),
                    size: 48,
                  ),
                ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a.def.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: b.navy,
                    fontSize: 15,
                  ),
                ),
                Text(a.def.description, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 6),
                GameProgressBar(
                  value: a.current / target,
                  height: 14,
                  label: '${a.current}/${a.def.targetCount}',
                  background: const Color(0xFFB8C2D3),
                ),
                if (a.state == AchievementState.claimable) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Hadiah: ${formatNumber(a.def.rewardCoins)} koin'
                    '${a.def.rewardXp > 0 ? ' + ${a.def.rewardXp} XP' : ''}',
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing,
        ],
      ),
    );
  }
}
