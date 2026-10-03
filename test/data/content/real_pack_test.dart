import 'package:eduquest/data/content/file_content_source.dart';
import 'package:eduquest/domain/models/content.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('real history_id pack loads in strict mode with zero errors', () async {
    final loaded = await ContentPackLoader(
      FileContentSource('assets/content'),
    ).load('history_id', strict: true);
    final p = loaded.pack;
    final c = loaded.config;

    expect(c.gameId, 'history_id');
    expect(c.features.adsEnabled, isFalse);
    expect(p.chapters, hasLength(1));
    expect(p.levels, hasLength(10));
    expect(p.questions.length, inInclusiveRange(25, 40));
    expect(
      p.issues.where((i) => i.severity == ContentIssueSeverity.error),
      isEmpty,
    );
    expect(p.blockedLevels, isEmpty);
    for (final q in p.questions.values) {
      expect(q, isA<ChoiceQuestion>(), reason: q.id);
      expect(['multiple_choice', 'true_false'], contains(q.type));
    }
    expect(p.review.status, isNotEmpty);
    expect(c.policy.status, isNotEmpty);
    for (final l in p.levels) {
      expect(p.lessons[l.lessonId], isNotNull, reason: l.id);
    }
  });
}
