import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart';
import '../../../../core/settings/settings_store.dart';
import '../../../../domain/engine/engine_api.dart';
import '../../../common/providers_util.dart';
import '../../../common/refresh.dart';

final settingsControllerProvider =
    NotifierProvider.autoDispose<SettingsController, AppSettings>(
      SettingsController.new,
    );

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(settingsStoreProvider).load();

  Future<void> setSoundFx(bool value) async {
    ref.read(audioServiceProvider).sfxEnabled = value;
    await _save(state.copyWith(soundFx: value));
  }

  Future<void> setMusic(bool value) => _save(state.copyWith(music: value));

  Future<void> setHaptics(bool value) => _save(state.copyWith(haptics: value));

  Future<void> _save(AppSettings next) async {
    state = next;
    await ref.read(settingsStoreProvider).save(next);
  }

  /// Wipes progress (engine) and the onboarding mirror flag (prefs).
  Future<void> resetGameData() async {
    await ref.read(engineProvider).resetProgress();
    await ref.read(settingsStoreProvider).setOnboardingCompleted(false);
    if (ref.mounted) refreshProgress(ref);
  }
}

final contentInfoProvider = FutureProvider.autoDispose<ContentInfo>(
  (ref) async => ref.watch(engineProvider).contentInfo(),
  retry: noRetry,
);
