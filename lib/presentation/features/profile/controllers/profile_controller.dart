import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart';
import '../../../../domain/engine/engine_api.dart';
import '../../../common/providers_util.dart';
import '../../../common/refresh.dart';

final profileControllerProvider = FutureProvider.autoDispose<ProfileSummary>(
  (ref) => ref.watch(engineProvider).loadProfile(),
  retry: noRetry,
);

/// Profile edit action. State = save in flight.
final profileEditorProvider = NotifierProvider.autoDispose<ProfileEditor, bool>(
  ProfileEditor.new,
);

class ProfileEditor extends Notifier<bool> {
  @override
  bool build() => false;

  /// Returns null on success, otherwise a user-facing error message.
  Future<String?> save({
    required String nickname,
    required String avatarId,
  }) async {
    if (state) return null;
    state = true;
    try {
      await ref
          .read(engineProvider)
          .updateProfile(nickname: nickname, avatarId: avatarId);
      if (ref.mounted) refreshProgress(ref);
      return null;
    } on NicknameInvalid catch (e) {
      return e.message;
    } catch (_) {
      return 'Gagal menyimpan profil. Coba lagi.';
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
