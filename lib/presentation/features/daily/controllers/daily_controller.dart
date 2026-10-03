import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart';
import '../../../../domain/engine/engine_api.dart';
import '../../../common/providers_util.dart';

final dailyStatusProvider = FutureProvider.autoDispose<DailyChallengeStatus>(
  (ref) => ref.watch(engineProvider).loadDailyChallenge(),
  retry: noRetry,
);

/// Starts today's challenge. State = request in flight.
final dailyStarterProvider = NotifierProvider.autoDispose<DailyStarter, bool>(
  DailyStarter.new,
);

class DailyStarter extends Notifier<bool> {
  @override
  bool build() => false;

  Future<StartQuizResult?> start() async {
    if (state) return null;
    state = true;
    try {
      return await ref.read(engineProvider).startDailyChallenge();
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
