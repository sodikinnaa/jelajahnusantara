import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart';
import '../../../../core/audio/audio_service.dart';
import '../../../../domain/engine/engine_api.dart';
import '../../../../domain/models/content.dart';
import '../../../common/providers_util.dart';

class QuizState {
  const QuizState({
    required this.session,
    required this.index,
    required this.answered,
    required this.lives,
    this.selectedOptionId,
    this.checking = false,
  });

  final QuizSessionView session;
  final int index;
  final Map<String, AnswerFeedback> answered;
  final LivesView lives;
  final String? selectedOptionId;
  final bool checking;

  ChoiceQuestion get question => session.questions[index];
  int get total => session.questions.length;
  bool get isLast => index >= total - 1;

  /// Feedback for the current question (non-null => input locked).
  AnswerFeedback? get feedback => answered[question.id];
  bool get locked => checking || feedback != null;

  QuizState copyWith({
    int? index,
    Map<String, AnswerFeedback>? answered,
    LivesView? lives,
    String? selectedOptionId,
    bool clearSelection = false,
    bool? checking,
  }) => QuizState(
    session: session,
    index: index ?? this.index,
    answered: answered ?? this.answered,
    lives: lives ?? this.lives,
    selectedOptionId: clearSelection
        ? null
        : (selectedOptionId ?? this.selectedOptionId),
    checking: checking ?? this.checking,
  );
}

/// What the screen should do after "Lanjut".
enum QuizStep { nextQuestion, outOfLives, finished }

class QuizSessionNotFound implements Exception {
  const QuizSessionNotFound();
}

final quizControllerProvider = AsyncNotifierProvider.autoDispose
    .family<QuizController, QuizState, String>(
      QuizController.new,
      retry: noRetry,
    );

class QuizController extends AsyncNotifier<QuizState> {
  QuizController(this.sessionId);
  final String sessionId;
  bool _checking = false;

  @override
  Future<QuizState> build() async {
    final session = await ref.read(engineProvider).loadSession(sessionId);
    if (session == null) throw const QuizSessionNotFound();
    if (session.questions.isEmpty) throw StateError('Sesi tanpa soal');
    // Resume at the first unanswered question (or the last one when all
    // questions already have feedback).
    var index = session.questions.indexWhere(
      (q) => !session.answered.containsKey(q.id),
    );
    if (index < 0) index = session.questions.length - 1;
    final current = session.answered[session.questions[index].id];
    return QuizState(
      session: session,
      index: index,
      answered: Map.of(session.answered),
      lives: current?.livesAfter ?? session.lives,
      selectedOptionId: current?.selectedOptionId,
    );
  }

  void select(String optionId) {
    final s = state.value;
    if (s == null || s.locked) return;
    state = AsyncData(s.copyWith(selectedOptionId: optionId));
    ref.read(audioServiceProvider).play(SfxEvent.click);
  }

  /// Submits the selected option once. Re-entrant calls are ignored.
  Future<void> check() async {
    final s = state.value;
    if (_checking || s == null || s.locked || s.selectedOptionId == null) {
      return;
    }
    _checking = true;
    state = AsyncData(s.copyWith(checking: true));
    try {
      final fb = await ref
          .read(engineProvider)
          .submitAnswer(
            sessionId: sessionId,
            questionId: s.question.id,
            optionId: s.selectedOptionId!,
          );
      if (!ref.mounted) return;
      final audio = ref.read(audioServiceProvider);
      audio.play(fb.isCorrect ? SfxEvent.correct : SfxEvent.wrong);
      if (!fb.isCorrect && ref.read(settingsStoreProvider).load().haptics) {
        HapticFeedback.mediumImpact();
      }
      state = AsyncData(
        s.copyWith(
          answered: {...s.answered, s.question.id: fb},
          lives: fb.livesAfter,
          checking: false,
        ),
      );
    } catch (_) {
      if (ref.mounted) state = AsyncData(s.copyWith(checking: false));
      rethrow;
    } finally {
      _checking = false;
    }
  }

  /// Advances after feedback. Does not navigate; the screen reacts.
  QuizStep next() {
    final s = state.value;
    final fb = s?.feedback;
    if (s == null || fb == null) return QuizStep.nextQuestion;
    if (fb.outOfLives) return QuizStep.outOfLives;
    if (fb.isLastQuestion || s.isLast) return QuizStep.finished;
    final nextIndex = s.index + 1;
    final nextFb = s.answered[s.session.questions[nextIndex].id];
    state = AsyncData(
      s.copyWith(
        index: nextIndex,
        selectedOptionId: nextFb?.selectedOptionId,
        clearSelection: nextFb == null,
      ),
    );
    return QuizStep.nextQuestion;
  }

  /// Leaves the quiz early (best effort; never throws).
  Future<void> abandon() async {
    try {
      await ref.read(engineProvider).abandonSession(sessionId);
    } catch (_) {}
  }
}
