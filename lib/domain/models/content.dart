// Pure Dart content models (CONTRACT). Parsed from a content pack by the data
// layer. Topic-agnostic: nothing here knows about history/cooking/etc.

class ReviewInfo {
  const ReviewInfo({required this.status, this.notes, this.sources = const []});

  /// e.g. "needs_human_review", "approved". Unknown strings are kept verbatim.
  final String status;
  final String? notes;

  /// Only real, verified references. Empty when none recorded (never invent).
  final List<String> sources;

  bool get isApproved => status == 'approved';
}

class Chapter {
  const Chapter({
    required this.id,
    required this.order,
    required this.title,
    required this.description,
  });
  final String id;
  final int order;
  final String title;
  final String description;
}

class Level {
  const Level({
    required this.id,
    required this.chapterId,
    required this.order,
    required this.title,
    required this.description,
    required this.lessonId,
    required this.questionIds,
    this.xpReward,
    this.coinReward = 0,
    this.unlockRequirement,
  });
  final String id;
  final String chapterId;
  final int order;
  final String title;
  final String description;
  final String lessonId;
  final List<String> questionIds;

  /// Completion XP override; null => policy.rewards.levelCompleteXp.
  final int? xpReward;
  final int coinReward;

  /// Level id that must be completed first; null => first level / always open.
  final String? unlockRequirement;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.paragraphs,
    this.image,
    this.funFact,
    this.highlights = const [],
    required this.review,
  });
  final String id;
  final String title;
  final String subtitle;
  final List<String> paragraphs;

  /// Asset path; UI must show a fallback illustration when missing/unloadable.
  final String? image;
  final String? funFact;
  final List<String> highlights;
  final ReviewInfo review;
}

class AnswerOption {
  const AnswerOption({required this.id, required this.text});

  /// Stable alphanumeric id. NEVER rely on list index.
  final String id;
  final String text;
}

/// Base question. Concrete supported types are produced by registered
/// QuestionTypeHandlers; an unknown `type` becomes [UnsupportedQuestion]
/// which BLOCKS every level that references it (never silently skipped).
sealed class Question {
  const Question({required this.id, required this.type, required this.review});
  final String id;
  final String type;
  final ReviewInfo review;
}

/// A choice question (multiple_choice, true_false, …): one correct option id.
class ChoiceQuestion extends Question {
  const ChoiceQuestion({
    required super.id,
    required super.type,
    required super.review,
    required this.prompt,
    required this.options,
    required this.correctOptionId,
    required this.explanation,
    this.image,
  });
  final String prompt;
  final List<AnswerOption> options;
  final String correctOptionId;
  final String explanation;
  final String? image;
}

class UnsupportedQuestion extends Question {
  const UnsupportedQuestion({
    required super.id,
    required super.type,
    required super.review,
    required this.reason,
  });
  final String reason;
}

class AchievementDef {
  const AchievementDef({
    required this.id,
    required this.title,
    required this.description,
    required this.criteriaType,
    required this.targetCount,
    required this.rewardCoins,
    this.rewardXp = 0,
  });
  final String id;
  final String title;
  final String description;

  /// Generic metric name, e.g. levels_completed, perfect_levels,
  /// correct_answers, streak_days, daily_challenges_completed, total_xp.
  final String criteriaType;
  final int targetCount;
  final int rewardCoins;
  final int rewardXp;
}

enum ContentIssueSeverity { error, warning }

class ContentIssue {
  const ContentIssue({
    required this.severity,
    required this.code,
    required this.message,
    this.entityId,
  });
  final ContentIssueSeverity severity;

  /// e.g. broken_reference, unknown_question_type, malformed_question,
  /// duplicate_id, unknown_criteria.
  final String code;
  final String message;
  final String? entityId;

  @override
  String toString() => '[$code] ${entityId ?? '-'}: $message';
}

/// Why a level cannot be played (quiz). Lesson stays readable regardless.
class LevelBlock {
  const LevelBlock({required this.code, required this.message});

  /// e.g. "unsupported_question_type", "broken_reference", "malformed_question".
  final String code;
  final String message;
}

/// Fully parsed & validated pack. Levels with problems are kept but carry a
/// [LevelBlock] in [blockedLevels]; they are never dropped silently.
class ContentPack {
  const ContentPack({
    required this.packId,
    required this.contentVersion,
    required this.schemaVersion,
    required this.chapters,
    required this.levels,
    required this.lessons,
    required this.questions,
    required this.achievements,
    required this.issues,
    required this.blockedLevels,
    required this.review,
  });
  final String packId;
  final int contentVersion;
  final String schemaVersion;
  final List<Chapter> chapters; // sorted by order
  final List<Level> levels; // sorted by chapter order, then level order
  final Map<String, Lesson> lessons;
  final Map<String, Question> questions;
  final List<AchievementDef> achievements;
  final List<ContentIssue> issues;
  final Map<String, LevelBlock> blockedLevels;

  /// Pack-level editorial status (e.g. needs_human_review).
  final ReviewInfo review;
}
