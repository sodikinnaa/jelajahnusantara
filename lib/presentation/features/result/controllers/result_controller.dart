import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart';
import '../../../../core/audio/audio_service.dart';
import '../../../../domain/engine/engine_api.dart';
import '../../../common/providers_util.dart';

/// Completes (idempotently) and returns the session result. Safe on
/// rebuild/re-entry: the engine returns the stored result with
/// alreadyApplied=true and balances are never changed twice.
final resultControllerProvider = FutureProvider.autoDispose
    .family<SessionResult, String>((ref, sessionId) async {
      final result = await ref.read(engineProvider).completeSession(sessionId);
      if (!result.alreadyApplied) {
        ref
            .read(audioServiceProvider)
            .play(
              result.leveledUp
                  ? SfxEvent.playerLevelUp
                  : SfxEvent.levelComplete,
            );
      }
      return result;
    }, retry: noRetry);
