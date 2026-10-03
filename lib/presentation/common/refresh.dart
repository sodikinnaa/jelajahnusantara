import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/chapters/controllers/chapters_controller.dart';
import '../features/daily/controllers/daily_controller.dart';
import '../features/home/controllers/home_controller.dart';
import '../features/lesson/controllers/lesson_controller.dart';
import '../features/profile/controllers/profile_controller.dart';

/// Marks progress-dependent read models stale after a mutation (claim,
/// refill, profile edit, reset) so screens still in the back stack refetch.
void refreshProgress(Ref ref) {
  ref.invalidate(homeControllerProvider);
  ref.invalidate(chaptersControllerProvider);
  ref.invalidate(chapterMapControllerProvider);
  ref.invalidate(lessonControllerProvider);
  ref.invalidate(profileControllerProvider);
  ref.invalidate(dailyStatusProvider);
}
