import '../config/game_config.dart';

class LivesState {
  const LivesState({
    required this.current,
    this.regenAnchor,
    this.lastKnownWallClock,
  });

  final int current;

  /// Time from which the next life regenerates; null when full/not counting.
  final DateTime? regenAnchor;

  /// Latest wall-clock seen; never moved backwards (rollback heuristic).
  final DateTime? lastKnownWallClock;

  LivesState copyWith({
    int? current,
    DateTime? Function()? regenAnchor,
    DateTime? Function()? lastKnownWallClock,
  }) => LivesState(
    current: current ?? this.current,
    regenAnchor: regenAnchor != null ? regenAnchor() : this.regenAnchor,
    lastKnownWallClock: lastKnownWallClock != null
        ? lastKnownWallClock()
        : this.lastKnownWallClock,
  );
}

class LivesSnapshot {
  const LivesSnapshot({
    required this.state,
    required this.rollbackDetected,
    required this.secondsToNextLife,
  });
  final LivesState state;
  final bool rollbackDetected;
  final int? secondsToNextLife;
}

/// Pure lives rules: lazy regeneration from an anchor, clamping, and a
/// wall-clock rollback guard (regen frozen while now < lastKnownWallClock).
class LivesEngine {
  const LivesEngine(this.policy, {required this.enabled});
  final LivesPolicy policy;
  final bool enabled;

  LivesState initial(DateTime now) {
    final start = policy.startingLives.clamp(0, policy.maxLives);
    return LivesState(
      current: start,
      regenAnchor: start < policy.maxLives ? now : null,
      lastKnownWallClock: now,
    );
  }

  LivesSnapshot refresh(LivesState s, DateTime now) {
    final max = policy.maxLives;
    final last = s.lastKnownWallClock;
    if (last != null && now.isBefore(last)) {
      return LivesSnapshot(
        state: s.copyWith(current: s.current.clamp(0, max)),
        rollbackDetected: true,
        secondsToNextLife: null,
      );
    }
    var current = s.current.clamp(0, max);
    DateTime? anchor = s.regenAnchor;
    int? secondsToNext;
    final regen = policy.regenerationSeconds;
    if (current >= max) {
      anchor = null;
    } else if (regen != null) {
      anchor ??= now;
      final elapsed = now.difference(anchor).inSeconds;
      final gained = elapsed ~/ regen;
      if (gained > 0) {
        current = (current + gained).clamp(0, max);
        anchor = anchor.add(Duration(seconds: gained * regen));
      }
      if (current >= max) {
        anchor = null;
      } else {
        secondsToNext = regen - now.difference(anchor).inSeconds;
      }
    }
    return LivesSnapshot(
      state: LivesState(
        current: current,
        regenAnchor: anchor,
        lastKnownWallClock: now,
      ),
      rollbackDetected: false,
      secondsToNextLife: secondsToNext,
    );
  }

  /// Call on a refreshed state. Starts the regen anchor when leaving max.
  LivesState loseOne(LivesState s, DateTime now) {
    if (s.current <= 0) return s;
    final last = s.lastKnownWallClock;
    final ref = (last != null && now.isBefore(last)) ? last : now;
    return LivesState(
      current: s.current - 1,
      regenAnchor: s.regenAnchor ?? ref,
      lastKnownWallClock: s.lastKnownWallClock,
    );
  }

  LivesState refillToMax(LivesState s) => LivesState(
    current: policy.maxLives,
    regenAnchor: null,
    lastKnownWallClock: s.lastKnownWallClock,
  );
}
