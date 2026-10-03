import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart';
import '../../../../domain/engine/engine_api.dart';
import '../../../common/refresh.dart';

/// Coin refill of lives. State = request in flight.
final livesControllerProvider =
    NotifierProvider.autoDispose<LivesController, bool>(LivesController.new);

class LivesController extends Notifier<bool> {
  @override
  bool build() => false;

  /// null when a refill is already in flight.
  Future<RefillResult?> refill() async {
    if (state) return null;
    state = true;
    try {
      final result = await ref.read(engineProvider).refillLivesWithCoins();
      if (result is RefillSucceeded && ref.mounted) refreshProgress(ref);
      return result;
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
