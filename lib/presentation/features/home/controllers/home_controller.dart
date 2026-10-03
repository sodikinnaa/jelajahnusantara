import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart';
import '../../../../domain/engine/engine_api.dart';
import '../../../common/providers_util.dart';

/// Home dashboard read model, straight from the engine.
final homeControllerProvider = FutureProvider.autoDispose<HomeSummary>(
  (ref) => ref.watch(engineProvider).loadHome(),
  retry: noRetry,
);
