/// Pure scoring rules for a quiz run. No Flutter imports so it is trivially
/// testable.
abstract final class Scoring {
  static const basePoints = 100;
  static const pointsPerSecondLeft = 5;

  /// Combo multiplier for the current streak of consecutive correct answers
  /// (the streak includes the answer being scored).
  static double comboMultiplier(int streak) {
    if (streak >= 5) return 2.0;
    if (streak >= 3) return 1.5;
    return 1.0;
  }

  /// Points for one correct answer.
  static int pointsFor({required int secondsLeft, required int streak}) {
    final raw = basePoints + secondsLeft.clamp(0, 999) * pointsPerSecondLeft;
    return (raw * comboMultiplier(streak)).round();
  }

  /// Stars for a finished level.
  ///
  /// * fewer than 60% correct (or out of hearts) → 0 stars (level failed)
  /// * 60% or more → 1 star
  /// * 80% or more → 2 stars
  /// * 100% with an average answer time within half of the timer → 3 stars
  ///   (a perfect but slow run earns 2 stars)
  static int stars({
    required int correct,
    required int total,
    required double averageSeconds,
    required int secondsPerQuestion,
    bool outOfHearts = false,
  }) {
    if (total <= 0 || outOfHearts) return 0;
    final ratio = correct / total;
    if (ratio >= 1.0) {
      return averageSeconds <= secondsPerQuestion / 2 ? 3 : 2;
    }
    if (ratio >= 0.8) return 2;
    if (ratio >= 0.6) return 1;
    return 0;
  }
}

/// Mutable state of a single run through a level.
class RunState {
  RunState({required this.total, required this.hearts});

  final int total;
  int hearts;
  int index = 0;
  int score = 0;
  int correct = 0;
  int streak = 0;
  int bestStreak = 0;
  double secondsSpent = 0;
  int answered = 0;

  bool get outOfHearts => hearts <= 0;
  bool get finished => outOfHearts || index >= total;
  double get averageSeconds => answered == 0 ? 0 : secondsSpent / answered;

  /// Records an answer and returns the points it earned.
  int answer({required bool isCorrect, required int secondsLeft, required double secondsTaken}) {
    answered++;
    secondsSpent += secondsTaken;
    if (isCorrect) {
      correct++;
      streak++;
      if (streak > bestStreak) bestStreak = streak;
      final points = Scoring.pointsFor(secondsLeft: secondsLeft, streak: streak);
      score += points;
      return points;
    }
    streak = 0;
    hearts--;
    return 0;
  }

  void next() => index++;
}
