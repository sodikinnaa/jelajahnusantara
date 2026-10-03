// Pure Dart. Registry of question type handlers. Adding a new question type
// means registering a new [QuestionTypeHandler]; nothing else in the engine
// branches on the type string or on the topic of the content pack.
import '../models/content.dart';

/// Thrown by a handler when a raw question has an invalid shape.
class QuestionFormatException implements Exception {
  const QuestionFormatException(this.message);
  final String message;
  @override
  String toString() => message;
}

abstract interface class QuestionTypeHandler {
  /// The `type` string in questions.json this handler owns.
  String get type;

  /// Parses and validates a raw question. Throws [QuestionFormatException]
  /// when the shape is invalid.
  Question parse(Map<String, Object?> json, ReviewInfo review);

  /// Evaluates a selection. Correctness is decided by option ID, never index.
  bool isCorrect(Question question, String selectedOptionId);
}

/// Handles any single-correct-answer choice question. [exactOptionCount]
/// constrains shapes such as true/false (exactly 2 options).
class ChoiceQuestionHandler implements QuestionTypeHandler {
  const ChoiceQuestionHandler(this.type, {this.exactOptionCount});

  @override
  final String type;
  final int? exactOptionCount;

  @override
  Question parse(Map<String, Object?> json, ReviewInfo review) {
    final id = json['id'];
    if (id is! String || id.trim().isEmpty) {
      throw const QuestionFormatException('missing question id');
    }
    final prompt = json['prompt'];
    if (prompt is! String || prompt.trim().isEmpty) {
      throw const QuestionFormatException('missing or empty prompt');
    }
    final rawOptions = json['options'];
    if (rawOptions is! List) {
      throw const QuestionFormatException('options must be a list');
    }
    final options = <AnswerOption>[];
    final seen = <String>{};
    for (final raw in rawOptions) {
      if (raw is! Map) {
        throw const QuestionFormatException('option must be an object');
      }
      final oid = raw['id'];
      final text = raw['text'];
      if (oid is! String || oid.trim().isEmpty) {
        throw const QuestionFormatException('option with missing/empty id');
      }
      if (text is! String) {
        throw QuestionFormatException('option "$oid" has no text');
      }
      if (!seen.add(oid)) {
        throw QuestionFormatException('duplicate option id "$oid"');
      }
      options.add(AnswerOption(id: oid, text: text));
    }
    if (options.length < 2) {
      throw const QuestionFormatException('needs at least 2 options');
    }
    final exact = exactOptionCount;
    if (exact != null && options.length != exact) {
      throw QuestionFormatException(
        '$type needs exactly $exact options, got ${options.length}',
      );
    }
    final correct = json['correctOptionId'];
    if (correct is! String || !seen.contains(correct)) {
      throw QuestionFormatException(
        'correctOptionId "$correct" is not one of the option ids',
      );
    }
    final explanation = json['explanation'];
    final image = json['image'];
    return ChoiceQuestion(
      id: id,
      type: type,
      review: review,
      prompt: prompt,
      options: List.unmodifiable(options),
      correctOptionId: correct,
      explanation: explanation is String ? explanation : '',
      image: image is String && image.isNotEmpty ? image : null,
    );
  }

  @override
  bool isCorrect(Question question, String selectedOptionId) {
    if (question is! ChoiceQuestion) return false;
    return question.correctOptionId == selectedOptionId;
  }
}

class QuestionTypeRegistry {
  QuestionTypeRegistry([Iterable<QuestionTypeHandler> handlers = const []]) {
    handlers.forEach(register);
  }

  /// V1 built-in types.
  factory QuestionTypeRegistry.defaults() => QuestionTypeRegistry(const [
    ChoiceQuestionHandler('multiple_choice'),
    ChoiceQuestionHandler('true_false', exactOptionCount: 2),
  ]);

  final Map<String, QuestionTypeHandler> _handlers = {};

  void register(QuestionTypeHandler handler) {
    _handlers[handler.type] = handler;
  }

  QuestionTypeHandler? handlerFor(String type) => _handlers[type];

  Iterable<String> get supportedTypes => _handlers.keys;
}
