import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/game/scoring.dart';
import 'package:quiz_arena/data/models/question.dart';

/// Rules: a correct answer earns the tile value, a time bonus of value ×
/// seconds left ÷ 50 and 50 per earlier answer in the streak (max +200).
/// Wrong or timed out costs the value. Skip earns 0. Only correct keeps the
/// streak going.
void main() {
  group('scoreTile', () {
    TileScore score(
      AnswerOutcome outcome, {
      int value = 300,
      int secondsLeft = 0,
      int streakBefore = 0,
    }) => scoreTile(
      outcome: outcome,
      value: value,
      secondsLeft: secondsLeft,
      streakBefore: streakBefore,
    );

    test('a correct answer with no time left earns the tile value', () {
      expect(score(.correct, value: 300), (points: 300, streak: 1));
    });

    test('an instant correct answer earns a 40% time bonus', () {
      expect(score(.correct, value: 300, secondsLeft: 20).points, 420);
    });

    test('the time bonus shrinks with the seconds left', () {
      expect(score(.correct, value: 200, secondsLeft: 10).points, 240);
      expect(score(.correct, value: 500, secondsLeft: 1).points, 510);
    });

    test('the first correct answer of a streak earns no streak bonus', () {
      expect(score(.correct, value: 100, streakBefore: 0).points, 100);
    });

    test('each earlier correct answer in the streak adds 50', () {
      expect(
        score(.correct, value: 100, secondsLeft: 5, streakBefore: 2),
        (points: 210, streak: 3),
      );
    });

    test('the streak bonus stops growing at 200', () {
      expect(score(.correct, value: 100, streakBefore: 4).points, 300);
      expect(
        score(.correct, value: 100, streakBefore: 9),
        (points: 300, streak: 10),
      );
    });

    test('a wrong answer costs the tile value and ends the streak', () {
      expect(
        score(.wrong, value: 400, secondsLeft: 15, streakBefore: 3),
        (points: -400, streak: 0),
      );
    });

    test('a timeout costs the same as a wrong answer', () {
      expect(
        score(.timeout, value: 400, streakBefore: 3),
        (points: -400, streak: 0),
      );
    });

    test('a skip earns nothing and ends the streak', () {
      expect(
        score(.skipped, value: 500, secondsLeft: 18, streakBefore: 3),
        (points: 0, streak: 0),
      );
    });
  });

  group('fiftyFiftyHidden', () {
    Question withCorrectAt(int index) {
      final options = ['w1', 'w2', 'w3']..insert(index, 'right');
      return Question(
        id: 'q$index',
        category: 'Science',
        difficulty: Difficulty.easy,
        text: 'Which one is right?',
        correctAnswer: 'right',
        options: options,
      );
    }

    test('always hides exactly two wrong options, never the correct one', () {
      for (var correct = 0; correct < 4; correct++) {
        final q = withCorrectAt(correct);
        for (var seed = 0; seed < 50; seed++) {
          final hidden = fiftyFiftyHidden(q, Random(seed));
          expect(hidden, hasLength(2));
          expect(hidden, isNot(contains(correct)));
          expect(hidden.every((i) => i >= 0 && i < 4), isTrue);
        }
      }
    });

    test('can leave any of the three wrong options visible', () {
      final q = withCorrectAt(2);
      final pairs = {
        for (var seed = 0; seed < 200; seed++)
          (fiftyFiftyHidden(q, Random(seed)).toList()..sort()).join(','),
      };
      expect(pairs, {'0,1', '0,3', '1,3'});
    });
  });
}
