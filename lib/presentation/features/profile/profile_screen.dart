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
import 'controllers/profile_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(profileControllerProvider);
    return Scaffold(
      appBar: gameAppBar(
        context,
        title: 'Profil Pemain',
        onBack: () => goBackOr(context, '/home'),
      ),
      bottomNavigationBar: const AppBottomNav(current: NavTab.profile),
      body: AsyncBody<ProfileSummary>(
        value: value,
        onRetry: () => ref.invalidate(profileControllerProvider),
        data: (p) => _ProfileBody(summary: p),
      ),
    );
  }
}

class _StatItem {
  const _StatItem(this.icon, this.value, this.label);
  final Widget icon;
  final String value;
  final String label;
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.summary});
  final ProfileSummary summary;

  List<_StatItem> _stats(BuildContext context, WidgetRef ref) {
    final b = context.brand;
    final config = ref.read(engineProvider).config;
    final p = summary;
    return [
      _StatItem(
        const CoinIcon(size: 26),
        formatNumber(p.profile.coins),
        config.currencyName,
      ),
      _StatItem(
        Icon(Icons.flag_rounded, color: b.green, size: 28),
        '${p.levelsCompleted}/${p.totalLevels}',
        'Level Selesai',
      ),
      _StatItem(
        Icon(Icons.star_rounded, color: b.gold, size: 28),
        formatNumber(p.totalStars),
        'Bintang',
      ),
      if (config.features.streakEnabled) ...[
        _StatItem(const FlameIcon(size: 28), '${p.currentStreak}', 'Streak'),
        _StatItem(
          Icon(Icons.whatshot_rounded, color: b.red, size: 28),
          '${p.longestStreak}',
          'Streak Terpanjang',
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = context.brand;
    final brand = ref.watch(brandThemeProvider);
    final p = summary;
    final stats = _stats(context, ref);
    final features = ref.watch(engineProvider).config.features;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: b.navy,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: b.navyLight, width: 2),
            ),
            child: Row(
              children: [
                AvatarBadge(
                  avatar: avatarFor(
                    brand,
                    p.profile.avatarId,
                    index: p.availableAvatarIds
                        .indexOf(p.profile.avatarId)
                        .clamp(0, p.availableAvatarIds.length),
                  ),
                  size: 72,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.profile.nickname,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Level ${p.playerLevel.level}',
                        style: TextStyle(
                          color: b.gold,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 6),
                      XpBar(
                        fraction: p.playerLevel.fraction,
                        totalXp: p.playerLevel.totalXp,
                        nextLevelXp: p.playerLevel.nextLevelXp,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, c) {
              final w = (c.maxWidth - 16) / 3;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in stats)
                    SizedBox(
                      width: w,
                      child: _StatTile(item: s),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          _LinkTile(
            icon: Icons.manage_accounts_rounded,
            label: 'Ubah Profil',
            onTap: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              showDragHandle: true,
              builder: (_) => _EditProfileSheet(summary: p),
            ),
          ),
          _LinkTile(
            icon: Icons.bar_chart_rounded,
            label: 'Statistik',
            onTap: () => showModalBottomSheet<void>(
              context: context,
              showDragHandle: true,
              builder: (_) => SafeArea(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    for (final s in stats)
                      ListTile(
                        leading: s.icon,
                        title: Text(s.label),
                        trailing: Text(
                          s.value,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (features.achievementEnabled)
            _LinkTile(
              icon: Icons.emoji_events_rounded,
              label: 'Pencapaian',
              onTap: () => context.push('/achievements'),
            ),
          _LinkTile(
            icon: Icons.settings_rounded,
            label: 'Pengaturan',
            onTap: () => context.push('/settings'),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.item});
  final _StatItem item;

  @override
  Widget build(BuildContext context) => CardPanel(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
    child: Column(
      children: [
        item.icon,
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            item.value,
            maxLines: 1,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
          ),
        ),
        Text(
          item.label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11),
        ),
      ],
    ),
  );
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: CardPanel(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: context.brand.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    ),
  );
}

class _EditProfileSheet extends ConsumerStatefulWidget {
  const _EditProfileSheet({required this.summary});
  final ProfileSummary summary;

  @override
  ConsumerState<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<_EditProfileSheet> {
  late final _name = TextEditingController(
    text: widget.summary.profile.nickname,
  );
  late String _avatar = widget.summary.profile.avatarId;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final error = await ref
        .read(profileEditorProvider.notifier)
        .save(nickname: _name.text, avatarId: _avatar);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
    } else {
      setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    final brand = ref.watch(brandThemeProvider);
    final busy = ref.watch(profileEditorProvider);
    final ids = widget.summary.availableAvatarIds;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Ubah Profil',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: b.navy,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _name,
                maxLength: 20,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                decoration: InputDecoration(
                  labelText: 'Nama panggilan',
                  errorText: _error,
                  errorMaxLines: 3,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 14,
                runSpacing: 10,
                children: [
                  for (var i = 0; i < ids.length; i++)
                    GestureDetector(
                      key: ValueKey('edit-avatar-${ids[i]}'),
                      onTap: () => setState(() => _avatar = ids[i]),
                      child: AvatarBadge(
                        avatar: avatarFor(brand, ids[i], index: i),
                        size: 60,
                        selected: _avatar == ids[i],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              GameButton(
                label: 'Simpan',
                variant: GameButtonVariant.green,
                busy: busy,
                onPressed: busy ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
