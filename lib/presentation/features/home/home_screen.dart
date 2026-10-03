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
import '../../widgets/navigation_widgets.dart';
import '../../widgets/stat_widgets.dart';
import 'controllers/home_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeControllerProvider);
    return Scaffold(
      bottomNavigationBar: const AppBottomNav(current: NavTab.home),
      body: AdventureBackdrop(
        child: AsyncBody<HomeSummary>(
          value: home,
          onRetry: () => ref.invalidate(homeControllerProvider),
          data: (s) => _HomeBody(summary: s),
        ),
      ),
    );
  }
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody({required this.summary});
  final HomeSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = context.brand;
    final brand = ref.watch(brandThemeProvider);
    final s = summary;
    final ids = ref.watch(engineProvider).config.policy.onboarding.avatarIds;
    final avatar = avatarFor(
      brand,
      s.profile.avatarId,
      index: ids.indexOf(s.profile.avatarId).clamp(0, ids.length),
    );
    final cont = s.continueLevel;

    final tiles = <Widget>[
      _MenuTile(
        label: 'Peta Chapter',
        icon: Icons.map_rounded,
        slot: IconSlots.tileChapter,
        color: b.green,
        onTap: () => context.push('/chapters'),
      ),
      if (s.features.dailyChallengeEnabled)
        _MenuTile(
          label: 'Tantangan Harian',
          icon: Icons.event_available_rounded,
          color: b.red,
          badge: s.dailyChallengeAvailable ? '!' : null,
          onTap: () => context.push('/daily'),
        ),
      if (s.features.achievementEnabled)
        _MenuTile(
          label: 'Pencapaian',
          icon: Icons.emoji_events_rounded,
          color: b.goldDark,
          badge: s.claimableAchievements > 0
              ? '${s.claimableAchievements}'
              : null,
          onTap: () => context.push('/achievements'),
        ),
      _MenuTile(
        label: 'Profil',
        icon: Icons.person_rounded,
        slot: IconSlots.tileProfile,
        color: b.blue,
        onTap: () => context.push('/profile'),
      ),
    ];

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () => ref.refresh(homeControllerProvider.future),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---- profile header (navy)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: b.navy,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: b.navyLight, width: 2),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 8),
                  ],
                ),
                child: Row(
                  children: [
                    AvatarBadge(avatar: avatar, size: 58),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.profile.nickname,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'Level ${s.playerLevel.level}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: b.gold,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          XpBar(
                            fraction: s.playerLevel.fraction,
                            totalXp: s.playerLevel.totalXp,
                            nextLevelXp: s.playerLevel.nextLevelXp,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton.filled(
                      tooltip: 'Pengaturan',
                      style: IconButton.styleFrom(backgroundColor: b.blue),
                      onPressed: () => context.push('/settings'),
                      icon: const Icon(
                        Icons.settings_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // ---- stat pills
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatPill(
                    key: const ValueKey('stat-coins'),
                    icon: const CoinIcon(),
                    value: formatNumber(s.profile.coins),
                  ),
                  if (s.lives.enabled)
                    StatPill(
                      key: const ValueKey('stat-hearts'),
                      icon: const HeartIcon(),
                      value: '${s.lives.current}/${s.lives.max}',
                    ),
                  if (s.streak.enabled)
                    StatPill(
                      key: const ValueKey('stat-streak'),
                      icon: const FlameIcon(),
                      value: '${s.streak.current}',
                    ),
                ],
              ),
              if (s.policyIsProvisional) ...[
                const SizedBox(height: 8),
                const Center(
                  child: InfoChip(
                    icon: Icons.science_rounded,
                    label: 'Nilai gameplay demo (sementara)',
                  ),
                ),
              ],
              // ---- scenery
              const SizedBox(
                height: 96,
                child: Center(
                  child: FittedBox(
                    child: Text('🌋 🛕 🏯 🌴', style: TextStyle(fontSize: 54)),
                  ),
                ),
              ),
              // ---- main CTA
              if (cont != null) ...[
                GameButton(
                  label: 'Lanjutkan Petualangan',
                  icon: Icons.explore_rounded,
                  leading: b.iconAsset(IconSlots.continueAdventure) == null
                      ? null
                      : BrandIcon(
                          IconSlots.continueAdventure,
                          fallback: Icons.explore_rounded,
                          fallbackColor: b.navy,
                          size: 34,
                        ),
                  large: true,
                  onPressed: () => context.push('/lesson/${cont.level.id}'),
                ),
                const SizedBox(height: 6),
                Text(
                  'Berikutnya: ${cont.level.title}',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: b.navy, fontWeight: FontWeight.w800),
                ),
              ] else
                CardPanel(
                  color: b.cream,
                  child: Column(
                    children: [
                      const Text('🏆', style: TextStyle(fontSize: 40)),
                      Text(
                        'Semua level selesai',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: b.navy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Hebat! Main ulang level favoritmu untuk mengumpulkan '
                        'bintang.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              // ---- overall progress
              CardPanel(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Progres Petualangan',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        Text(
                          '${(s.overallProgress * 100).round()}%',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: b.greenDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    GameProgressBar(
                      value: s.overallProgress,
                      height: 12,
                      background: const Color(0xFFE3E8EF),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // ---- menu tiles (2 per row)
              for (var i = 0; i < tiles.length; i += 2)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: tiles[i]),
                        const SizedBox(width: 10),
                        Expanded(
                          child: i + 1 < tiles.length
                              ? tiles[i + 1]
                              : const SizedBox(),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.badge,
    this.slot,
  });
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String? badge;

  /// Optional brand-pack icon slot; when the active brand configures it, the
  /// brand art replaces the Material [icon] bubble.
  final String? slot;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    final art = slot != null && b.iconAsset(slot!) != null
        ? BrandIcon(
            slot!,
            fallback: icon,
            fallbackColor: Colors.white,
            size: 52,
          )
        : Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Icon(icon, color: Colors.white, size: 30),
          );
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [b.navyLight, b.navy],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white38, width: 2),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    art,
                    const SizedBox(height: 6),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              if (badge != null)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 24),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: b.red,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Text(
                      badge!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
