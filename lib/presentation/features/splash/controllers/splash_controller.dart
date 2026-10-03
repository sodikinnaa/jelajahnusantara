import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart';
import '../../../common/providers_util.dart';

/// Where "Mulai" leads: /home for an existing player, else /onboarding.
final splashDestinationProvider = FutureProvider.autoDispose<String>((
  ref,
) async {
  final hasPlayer = await ref.watch(engineProvider).hasPlayer();
  return hasPlayer ? '/home' : '/onboarding';
}, retry: noRetry);
