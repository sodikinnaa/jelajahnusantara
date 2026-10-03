import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/engine/engine_api.dart';
import '../../common/providers_util.dart';
import '../../theme/app_theme.dart';
import '../../widgets/async_views.dart';
import '../../widgets/navigation_widgets.dart';
import '../../widgets/stat_widgets.dart';
import 'controllers/chapters_controller.dart';

class ChaptersScreen extends ConsumerWidget {
  const ChaptersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chapters = ref.watch(chaptersControllerProvider);
    return Scaffold(
      appBar: gameAppBar(
        context,
        title: 'Peta Chapter',
        onBack: () => goBackOr(context, '/home'),
      ),
      bottomNavigationBar: const AppBottomNav(current: NavTab.chapters),
      body: AsyncBody<List<ChapterView>>(
        value: chapters,
        onRetry: () => ref.invalidate(chaptersControllerProvider),
        data: (list) => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) => _ChapterCard(view: list[i]),
        ),
      ),
    );
  }
}

class _ChapterCard extends StatelessWidget {
  const _ChapterCard({required this.view});
  final ChapterView view;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    final locked = !view.isUnlocked;
    return CardPanel(
      color: locked ? const Color(0xFFEDEFF3) : Colors.white,
      onTap: () {
        if (locked) {
          showGameSnack(
            context,
            'Selesaikan chapter sebelumnya untuk membuka chapter ini!',
          );
        } else {
          context.push('/chapter/${view.chapter.id}');
        }
      },
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: locked ? Colors.grey : b.orange,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 4),
              ],
            ),
            child: locked
                ? const Icon(Icons.lock_rounded, color: Colors.white)
                : Text(
                    '${view.chapter.order}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  view.chapter.title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: b.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  view.chapter.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: GameProgressBar(
                        value: view.progress,
                        height: 12,
                        background: const Color(0xFFE3E8EF),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${view.completedCount}/${view.levels.length}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
