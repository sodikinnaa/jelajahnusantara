import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/di/providers.dart';
import '../theme/app_theme.dart';

/// Navy rounded header bar used by inner screens.
PreferredSizeWidget gameAppBar(
  BuildContext context, {
  required String title,
  VoidCallback? onBack,
  List<Widget>? actions,
}) {
  return AppBar(
    automaticallyImplyLeading: false,
    leading: onBack == null
        ? null
        : IconButton(
            tooltip: 'Kembali',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: onBack,
          ),
    title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
    actions: actions,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
    ),
  );
}

enum NavTab { home, chapters, daily, achievements, profile }

/// Bottom navigation: Beranda, Chapter, Tantangan, Pencapaian, Profil.
/// (No "Toko" tab: shop is out of V1 scope.) Feature-disabled tabs hide.
class AppBottomNav extends ConsumerWidget {
  const AppBottomNav({super.key, required this.current});
  final NavTab current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final features = ref.watch(engineProvider).config.features;
    final b = context.brand;
    final items = <(NavTab, String, IconData, String)>[
      (NavTab.home, 'Beranda', Icons.home_rounded, '/home'),
      (NavTab.chapters, 'Chapter', Icons.map_rounded, '/chapters'),
      if (features.dailyChallengeEnabled)
        (NavTab.daily, 'Tantangan', Icons.event_available_rounded, '/daily'),
      if (features.achievementEnabled)
        (
          NavTab.achievements,
          'Pencapaian',
          Icons.emoji_events_rounded,
          '/achievements',
        ),
      (NavTab.profile, 'Profil', Icons.person_rounded, '/profile'),
    ];
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Color(0x2214305C),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              for (final (tab, label, icon, path) in items)
                Expanded(
                  child: InkWell(
                    key: ValueKey('nav-${tab.name}'),
                    onTap: tab == current ? null : () => context.go(path),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            icon,
                            size: 26,
                            color: tab == current ? b.orange : b.navyLight,
                          ),
                          const SizedBox(height: 2),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                label,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: tab == current
                                      ? FontWeight.w900
                                      : FontWeight.w600,
                                  color: tab == current ? b.navy : b.navyLight,
                                ),
                              ),
                            ),
                          ),
                        ],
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
