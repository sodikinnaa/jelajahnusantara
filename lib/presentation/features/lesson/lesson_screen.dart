import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/engine/engine_api.dart';
import '../../common/providers_util.dart';
import '../../theme/app_theme.dart';
import '../../widgets/async_views.dart';
import '../../widgets/decor.dart';
import '../../widgets/game_button.dart';
import '../../widgets/navigation_widgets.dart';
import '../../widgets/out_of_lives_dialog.dart';
import '../../widgets/stat_widgets.dart';
import 'controllers/lesson_controller.dart';

/// Lesson reader. Always readable (also with 0 lives); lives are only
/// checked by the engine when starting the quiz.
class LessonScreen extends ConsumerWidget {
  const LessonScreen({super.key, required this.levelId});
  final String levelId;

  Future<void> _startQuiz(BuildContext context, WidgetRef ref) async {
    StartQuizResult? result;
    try {
      result = await ref
          .read(lessonQuizStarterProvider(levelId).notifier)
          .start();
    } catch (_) {
      if (context.mounted) {
        showGameSnack(context, 'Gagal memulai kuis. Coba lagi.');
      }
      return;
    }
    if (result == null || !context.mounted) return;
    switch (result) {
      case QuizStarted(:final session):
        context.go('/quiz/${session.sessionId}');
      case QuizBlockedNoLives(:final lives):
        final outcome = await showOutOfLivesDialog(context, lives);
        if (outcome == OutOfLivesOutcome.refilled && context.mounted) {
          await _startQuiz(context, ref);
        }
      case QuizBlockedContent(:final block):
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            icon: Icon(
              Icons.system_update_rounded,
              size: 48,
              color: context.brand.orange,
            ),
            title: Text(
              block.code == 'unsupported_question_type'
                  ? 'Level ini membutuhkan pembaruan aplikasi'
                  : 'Kuis level ini belum bisa dimainkan',
              textAlign: TextAlign.center,
            ),
            content: Text(
              '${block.code == 'unsupported_question_type' ? 'Kuis level ini memakai jenis soal yang belum didukung versi aplikasi ini.' : 'Konten kuis level ini bermasalah dan perlu pembaruan konten.'}'
              ' Materi pelajaran tetap bisa kamu baca.\n\n'
              '(${block.message})',
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Mengerti'),
              ),
            ],
          ),
        );
      case QuizBlockedLocked(:final requiredLevelTitle):
        showGameSnack(
          context,
          requiredLevelTitle == null
              ? 'Selesaikan level sebelumnya untuk membuka level ini!'
              : 'Selesaikan $requiredLevelTitle untuk membuka level ini!',
        );
      case QuizBlockedDailyDone():
        showGameSnack(context, 'Tantangan hari ini sudah selesai.');
      case QuizBlockedFeatureDisabled():
        showGameSnack(context, 'Fitur ini tidak tersedia.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(lessonControllerProvider(levelId));
    final busy = ref.watch(lessonQuizStarterProvider(levelId));
    final lesson = value.value;
    return Scaffold(
      appBar: gameAppBar(
        context,
        title: lesson == null
            ? 'Materi'
            : 'Level ${lesson.chapter.order}.${lesson.level.order}',
        onBack: () => goBackOr(context, '/home'),
      ),
      bottomNavigationBar: lesson == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: GameButton(
                  label: 'Lanjut ke Kuis',
                  variant: GameButtonVariant.blue,
                  icon: Icons.quiz_rounded,
                  busy: busy,
                  onPressed: busy ? null : () => _startQuiz(context, ref),
                ),
              ),
            ),
      body: AsyncBody<LessonView>(
        value: value,
        onRetry: () => ref.invalidate(lessonControllerProvider(levelId)),
        onHome: () => context.go('/home'),
        data: (v) => _LessonBody(view: v),
      ),
    );
  }
}

class _LessonBody extends StatelessWidget {
  const _LessonBody({required this.view});
  final LessonView view;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    final lesson = view.lesson;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: InfoChip(
              icon: Icons.menu_book_rounded,
              label: view.chapter.title,
            ),
          ),
          const SizedBox(height: 10),
          CardPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  lesson.title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: b.navy,
                  ),
                ),
                if (lesson.subtitle.isNotEmpty)
                  Text(
                    lesson.subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: b.navyLight,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                const SizedBox(height: 12),
                LessonIllustration(imagePath: lesson.image),
                const SizedBox(height: 12),
                for (final p in lesson.paragraphs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      p,
                      style: const TextStyle(fontSize: 15, height: 1.45),
                    ),
                  ),
              ],
            ),
          ),
          if (lesson.funFact != null) ...[
            const SizedBox(height: 12),
            CardPanel(
              color: b.parchment,
              borderColor: b.gold,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb_rounded, color: b.goldDark),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Fakta Menarik',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: b.goldDark,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lesson.funFact!,
                    style: const TextStyle(fontSize: 14, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
          if (lesson.highlights.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final h in lesson.highlights)
                  InfoChip(
                    label: h,
                    icon: Icons.star_rounded,
                    color: b.navy,
                    textColor: Colors.white,
                  ),
              ],
            ),
          ],
          if (!lesson.review.isApproved) ...[
            const SizedBox(height: 12),
            _Notice(
              icon: Icons.rate_review_rounded,
              color: b.orange,
              title: 'Konten menunggu tinjauan ahli',
              body:
                  'Materi ini belum ditinjau oleh ahli sejarah. Isi dapat '
                  'berubah.',
            ),
          ],
          if (view.levelBlock != null) ...[
            const SizedBox(height: 12),
            _Notice(
              icon: Icons.system_update_rounded,
              color: b.red,
              title: 'Kuis belum tersedia',
              body:
                  'Kuis level ini membutuhkan pembaruan aplikasi. Materi '
                  'tetap bisa dibaca.',
            ),
          ],
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });
  final IconData icon;
  final Color color;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => CardPanel(
    color: color.withValues(alpha: 0.12),
    borderColor: color,
    padding: const EdgeInsets.all(12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
              const SizedBox(height: 2),
              Text(body, style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
      ],
    ),
  );
}
