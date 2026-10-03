import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart';
import '../../../../domain/engine/engine_api.dart';

class OnboardingState {
  const OnboardingState({
    required this.avatarId,
    this.submitting = false,
    this.error,
  });
  final String avatarId;
  final bool submitting;
  final String? error;
}

final onboardingControllerProvider =
    NotifierProvider.autoDispose<OnboardingController, OnboardingState>(
      OnboardingController.new,
    );

class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() {
    final ids = ref.read(engineProvider).config.policy.onboarding.avatarIds;
    return OnboardingState(avatarId: ids.isEmpty ? '' : ids.first);
  }

  List<String> get avatarIds =>
      ref.read(engineProvider).config.policy.onboarding.avatarIds;

  void selectAvatar(String id) {
    if (state.submitting) return;
    state = OnboardingState(avatarId: id, error: state.error);
  }

  void clearError() {
    if (state.error != null) state = OnboardingState(avatarId: state.avatarId);
  }

  /// True when the profile was created.
  Future<bool> submit(String nickname) async {
    if (state.submitting) return false;
    state = OnboardingState(avatarId: state.avatarId, submitting: true);
    try {
      await ref
          .read(engineProvider)
          .completeOnboarding(nickname: nickname, avatarId: state.avatarId);
      await ref.read(settingsStoreProvider).setOnboardingCompleted(true);
      if (ref.mounted) state = OnboardingState(avatarId: state.avatarId);
      return true;
    } on NicknameInvalid catch (e) {
      if (ref.mounted) {
        state = OnboardingState(avatarId: state.avatarId, error: e.message);
      }
      return false;
    } catch (_) {
      if (ref.mounted) {
        state = OnboardingState(
          avatarId: state.avatarId,
          error: 'Gagal menyimpan profil. Coba lagi.',
        );
      }
      return false;
    }
  }
}
