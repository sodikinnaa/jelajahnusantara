import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart';
import '../../../../core/audio/audio_service.dart';
import '../../../../domain/engine/engine_api.dart';
import '../../../common/providers_util.dart';
import '../../../common/refresh.dart';

class AchievementsState {
  const AchievementsState({required this.items, this.claiming = const {}});
  final List<AchievementView> items;

  /// Achievement ids with a claim request in flight.
  final Set<String> claiming;

  AchievementsState copyWith({
    List<AchievementView>? items,
    Set<String>? claiming,
  }) => AchievementsState(
    items: items ?? this.items,
    claiming: claiming ?? this.claiming,
  );
}

final achievementsControllerProvider =
    AsyncNotifierProvider.autoDispose<
      AchievementsController,
      AchievementsState
    >(AchievementsController.new, retry: noRetry);

class AchievementsController extends AsyncNotifier<AchievementsState> {
  final Set<String> _inFlight = {};

  @override
  Future<AchievementsState> build() async => AchievementsState(
    items: await ref.read(engineProvider).loadAchievements(),
  );

  /// Claims once; concurrent calls for the same id return null.
  Future<ClaimResult?> claim(String achievementId) async {
    if (!_inFlight.add(achievementId)) return null;
    _setClaiming();
    try {
      final engine = ref.read(engineProvider);
      final result = await engine.claimAchievement(achievementId);
      if (result is ClaimSucceeded && ref.mounted) {
        ref.read(audioServiceProvider).play(SfxEvent.achievement);
        refreshProgress(ref);
      }
      final items = await engine.loadAchievements();
      _inFlight.remove(achievementId);
      if (ref.mounted) {
        state = AsyncData(
          AchievementsState(items: items, claiming: Set.of(_inFlight)),
        );
      }
      return result;
    } catch (_) {
      _inFlight.remove(achievementId);
      _setClaiming();
      rethrow;
    }
  }

  void _setClaiming() {
    final s = state.value;
    if (s != null && ref.mounted) {
      state = AsyncData(s.copyWith(claiming: Set.of(_inFlight)));
    }
  }
}
