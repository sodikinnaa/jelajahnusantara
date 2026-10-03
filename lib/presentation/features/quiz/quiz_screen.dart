import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/di/providers.dart';
import '../../../domain/engine/engine_api.dart';
import '../../../domain/models/content.dart';
import '../../theme/app_theme.dart';
import '../../widgets/async_views.dart';
import '../../widgets/decor.dart';
import '../../widgets/game_button.dart';
import '../../widgets/out_of_lives_dialog.dart';
import '../../widgets/stat_widgets.dart';
import 'controllers/quiz_controller.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key, required this.sessionId});
  final String sessionId;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  final _scroll = ScrollController();
  final _feedbackKey = GlobalKey();

  QuizController get _notifier =>
      ref.read(quizControllerProvider(widget.sessionId).notifier);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  String _exitPath(QuizState? s) {
    final levelId = s?.session.levelId;
    if (s?.session.kind == SessionKind.dailyChallenge) return '/daily';
    return levelId == null ? '/home' : '/lesson/$levelId';
  }

  Future<void> _check() async {
    try {
      await _notifier.check();
    } catch (_) {
      if (mounted) {
        showGameSnack(context, 'Gagal memeriksa jawaban. Coba lagi.');
      }
    }
  }

  Future<void> _continue(QuizState s) async {
    final step = _notifier.next();
    switch (step) {
      case QuizStep.nextQuestion:
        if (_scroll.hasClients) _scroll.jumpTo(0);
      case QuizStep.finished:
        context.go('/result/${widget.sessionId}');
      case QuizStep.outOfLives:
        await showOutOfLivesDialog(context, s.feedback!.livesAfter);
        if (mounted) context.go(_exitPath(s));
    }
  }

  Future<void> _confirmExit(QuizState? s) async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari kuis?'),
        content: const Text(
          'Kuis ini belum selesai. Kamu bisa memulainya lagi dari materi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Lanjut Main'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (leave != true || !mounted) return;
    await _notifier.abandon();
    if (mounted) context.go(_exitPath(s));
  }

  @override
  Widget build(BuildContext context) {
    final provider = quizControllerProvider(widget.sessionId);
    ref.listen(provider, (prev, next) {
      final hadFb = prev?.value?.feedback != null;
      final hasFb = next.value?.feedback != null;
      if (!hadFb && hasFb) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final ctx = _feedbackKey.currentContext;
          if (ctx != null && ctx.mounted) {
            Scrollable.ensureVisible(
              ctx,
              duration: const Duration(milliseconds: 250),
              alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
            );
          }
        });
      }
    });
    final value = ref.watch(provider);
    final s = value.value;
    final b = context.brand;
    final config = ref.watch(engineProvider).config;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit(s);
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.close_rounded),
            onPressed: () => _confirmExit(s),
          ),
          title: Text(
            s?.session.title ?? 'Kuis',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          ),
          actions: [
            if (s != null && s.lives.enabled)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: StatPill(
                  key: const ValueKey('stat-hearts'),
                  icon: const HeartIcon(size: 20),
                  value: '${s.lives.current}/${s.lives.max}',
                ),
              ),
          ],
        ),
        bottomNavigationBar: s == null
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: s.feedback == null
                      ? GameButton(
                          label: 'Periksa Jawaban',
                          icon: Icons.check_circle_rounded,
                          busy: s.checking,
                          onPressed: s.selectedOptionId == null || s.checking
                              ? null
                              : _check,
                        )
                      : GameButton(
                          label: 'Lanjut',
                          variant: GameButtonVariant.green,
                          trailingIcon: Icons.arrow_forward_rounded,
                          onPressed: () => _continue(s),
                        ),
                ),
              ),
        body: AsyncBody<QuizState>(
          value: value,
          onRetry: () => ref.invalidate(provider),
          onHome: () => context.go('/home'),
          data: (s) => SingleChildScrollView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Pertanyaan ${s.index + 1} / ${s.total}',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w900, color: b.navy),
                ),
                const SizedBox(height: 6),
                GameProgressBar(
                  value: (s.index + (s.feedback == null ? 0 : 1)) / s.total,
                  height: 12,
                  background: const Color(0xFFE3E8EF),
                ),
                const SizedBox(height: 14),
                CardPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        s.question.prompt,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: b.textDark,
                          height: 1.3,
                        ),
                      ),
                      if (s.question.image != null) ...[
                        const SizedBox(height: 12),
                        LessonIllustration(
                          imagePath: s.question.image,
                          height: 140,
                          icon: Icons.help_rounded,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < s.question.options.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _OptionCard(
                      key: ValueKey('option-${s.question.options[i].id}'),
                      letter: _letter(i),
                      option: s.question.options[i],
                      selected: s.selectedOptionId == s.question.options[i].id,
                      feedback: s.feedback,
                      onTap: () => _notifier.select(s.question.options[i].id),
                    ),
                  ),
                if (s.feedback == null &&
                    (config.policy.quiz.hintEnabled ||
                        config.policy.quiz.skipEnabled))
                  Row(
                    children: [
                      if (config.policy.quiz.hintEnabled)
                        Expanded(
                          child: GameButton(
                            label: 'Hint',
                            icon: Icons.lightbulb_rounded,
                            onPressed: () =>
                                showGameSnack(context, 'Hint belum tersedia.'),
                          ),
                        ),
                      if (config.policy.quiz.hintEnabled &&
                          config.policy.quiz.skipEnabled)
                        const SizedBox(width: 10),
                      if (config.policy.quiz.skipEnabled)
                        Expanded(
                          child: GameButton(
                            label: 'Skip',
                            variant: GameButtonVariant.blue,
                            icon: Icons.fast_forward_rounded,
                            onPressed: () =>
                                showGameSnack(context, 'Skip belum tersedia.'),
                          ),
                        ),
                    ],
                  ),
                if (s.feedback != null)
                  _FeedbackPanel(
                    key: _feedbackKey,
                    feedback: s.feedback!,
                    question: s.question,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _letter(int i) =>
      i < 26 ? String.fromCharCode(65 + i) : '${i + 1}';
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    super.key,
    required this.letter,
    required this.option,
    required this.selected,
    required this.feedback,
    required this.onTap,
  });
  final String letter;
  final AnswerOption option;
  final bool selected;
  final AnswerFeedback? feedback;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    final fb = feedback;
    Color fill = Colors.white;
    Color border = const Color(0xFFD5DCE6);
    Color badge = b.navyLight;
    IconData? trailing;
    if (fb == null) {
      if (selected) {
        fill = const Color(0xFFE3F0FF);
        border = b.blue;
        badge = b.blue;
      }
    } else if (option.id == fb.correctOptionId) {
      fill = const Color(0xFFDFF5D8);
      border = b.green;
      badge = b.greenDark;
      trailing = Icons.check_circle_rounded;
    } else if (option.id == fb.selectedOptionId) {
      fill = const Color(0xFFFFE1DE);
      border = b.red;
      badge = b.red;
      trailing = Icons.cancel_rounded;
    } else {
      fill = const Color(0xFFF2F4F7);
    }
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: fb == null ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: border.withValues(alpha: 0.6),
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: badge, shape: BoxShape.circle),
                child: Text(
                  letter,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  option.text,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: b.textDark,
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                Icon(trailing, color: border),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedbackPanel extends StatelessWidget {
  const _FeedbackPanel({
    super.key,
    required this.feedback,
    required this.question,
  });
  final AnswerFeedback feedback;
  final ChoiceQuestion question;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    final ok = feedback.isCorrect;
    final color = ok ? b.green : b.red;
    final correctText = question.options
        .where((o) => o.id == feedback.correctOptionId)
        .map((o) => o.text)
        .firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: CardPanel(
        color: ok ? const Color(0xFFEFFAEA) : const Color(0xFFFFF0EE),
        borderColor: color,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: color,
                  size: 34,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    ok ? 'Jawaban Benar!' : 'Belum Tepat',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: ok ? b.greenDark : b.red,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              ok
                  ? 'Hebat! Jawaban kamu benar!'
                  : 'Tidak apa-apa, terus belajar ya!',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            if (!ok && correctText != null) ...[
              const SizedBox(height: 6),
              Text(
                'Jawaban benar: $correctText',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: b.greenDark,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (feedback.xpPreview > 0)
                  InfoChip(
                    label: '+${feedback.xpPreview} XP',
                    icon: Icons.star_rounded,
                    color: b.gold,
                  ),
                if (feedback.livesLost > 0)
                  InfoChip(
                    label: '-${feedback.livesLost} ❤️',
                    color: const Color(0xFFFFD2CC),
                  ),
              ],
            ),
            if (feedback.explanation.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                feedback.explanation,
                style: const TextStyle(fontSize: 14, height: 1.4),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
