import '../config/game_config.dart';

class QuizScore {
  const QuizScore({
    required this.correct,
    required this.total,
    required this.stars,
    required this.passed,
    required this.perfect,
  });
  final int correct;
  final int total;
  final int stars;
  final bool passed;
  final bool perfect;
}

/// Stars & pass decided with integer math via [Fraction.isMetBy].
class ScoreService {
  const ScoreService({required this.stars, required this.pass});
  final StarPolicy stars;
  final PassPolicy pass;

  QuizScore score({required int correct, required int total}) {
    bool met(Fraction f) => f.isMetBy(correct: correct, total: total);
    final s = met(stars.threeStars)
        ? 3
        : met(stars.twoStars)
        ? 2
        : met(stars.oneStar)
        ? 1
        : 0;
    return QuizScore(
      correct: correct,
      total: total,
      stars: s,
      passed: met(pass.minRatio),
      perfect: total > 0 && correct == total,
    );
  }
}
