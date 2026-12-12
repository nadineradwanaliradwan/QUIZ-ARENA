import 'dart:math';

import '../../data/models/question.dart';

enum AnswerOutcome { correct, wrong, timeout, skipped }

/// Points a tile adds to a player's score and the player's streak after it.
typedef TileScore = ({int points, int streak});

/// Correct earns value + time bonus + streak bonus; wrong and timeout cost
/// the value; skip earns nothing. Only correct extends the streak.
TileScore scoreTile({
  required AnswerOutcome outcome,
  required int value,
  required int secondsLeft,
  required int streakBefore,
}) => switch (outcome) {
  AnswerOutcome.correct => (
    points:
        value + value * secondsLeft ~/ 50 + 50 * min(streakBefore, _maxBonusStreak),
    streak: streakBefore + 1,
  ),
  AnswerOutcome.wrong || AnswerOutcome.timeout => (points: -value, streak: 0),
  AnswerOutcome.skipped => (points: 0, streak: 0),
};

const _maxBonusStreak = 4;

/// Indices of two random wrong options of [q].
Set<int> fiftyFiftyHidden(Question q, Random random) {
  final wrong = [
    for (var i = 0; i < q.options.length; i++)
      if (i != q.correctIndex) i,
  ]..shuffle(random);
  return wrong.take(2).toSet();
}
