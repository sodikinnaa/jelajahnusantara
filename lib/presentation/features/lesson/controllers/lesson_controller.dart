import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart';
import '../../../../domain/engine/engine_api.dart';
import '../../../common/providers_util.dart';

/// Lesson content (always readable, never blocked by lives).
final lessonControllerProvider = FutureProvider.autoDispose
    .family<LessonView, String>(
      (ref, levelId) => ref.watch(engineProvider).loadLesson(levelId),
      retry: noRetry,
    );

/// Starts the level quiz. State = request in flight (prevents double start).
final lessonQuizStarterProvider = NotifierProvider.autoDispose
    .family<LessonQuizStarter, bool, String>(LessonQuizStarter.new);

class LessonQuizStarter extends Notifier<bool> {
  LessonQuizStarter(this.levelId);
  final String levelId;

  @override
  bool build() => false;

  /// null when a start is already in flight.
  Future<StartQuizResult?> start() async {
    if (state) return null;
    state = true;
    try {
      return await ref.read(engineProvider).startLevelQuiz(levelId);
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
