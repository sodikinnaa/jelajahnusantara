import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart';
import '../../../../domain/engine/engine_api.dart';
import '../../../common/providers_util.dart';

final chaptersControllerProvider =
    FutureProvider.autoDispose<List<ChapterView>>(
      (ref) => ref.watch(engineProvider).loadChapters(),
      retry: noRetry,
    );

final chapterMapControllerProvider = FutureProvider.autoDispose
    .family<ChapterView, String>(
      (ref, chapterId) => ref.watch(engineProvider).loadChapter(chapterId),
      retry: noRetry,
    );
