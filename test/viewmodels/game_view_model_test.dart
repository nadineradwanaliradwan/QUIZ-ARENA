import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/data/fake/fake_categories.dart';
import 'package:quiz_arena/data/models/game_config.dart';
import 'package:quiz_arena/data/models/question.dart';
import 'package:quiz_arena/data/repositories/board_repository.dart';
import 'package:quiz_arena/viewmodels/game_view_model.dart';

/// A board whose correct answer moves around: index (column + row) % 4.
class _Boards implements BoardRepository {
  _Boards({this.fail = false});

  final bool fail;
  List<List<Question>>? served;

  @override
  Future<List<List<Question>>> fetchBoard(GameConfig config) async {
    if (fail) throw Exception('no internet');
    return served = [
      for (final (c, category) in config.categories.indexed)
        [
          for (var r = 0; r < config.rows; r++)
            Question(
              id: 'q$c-$r',
              category: category.name,
              difficulty: Difficulty.easy,
              text: 'Question $c-$r',
              correctAnswer: 'right $c-$r',
              options: ['wrong a', 'wrong b', 'wrong c']
                ..insert((c + r) % 4, 'right $c-$r'),
            ),
        ],
    ];
  }
}

void main() {
  final t0 = DateTime(2026, 12, 12, 10);

  /// A started game of [columns] × [rows] tiles, built inside [async].
  GameViewModel startGame(
    FakeAsync async, {
    List<String> names = const ['Ann', 'Bob'],
    int columns = 2,
    int rows = 3,
    _Boards? boards,
  }) {
    final vm = GameViewModel(
      config: GameConfig(
        categories: fakeCategories.take(columns).toList(),
        rows: rows,
        playerNames: names,
      ),
      boards: boards ?? _Boards(),
      random: Random(1),
      now: () => t0.add(async.elapsed),
    );
    vm.start();
    async.flushMicrotasks();
    return vm;
  }

  Answering answering(GameViewModel vm) => vm.phase as Answering;
  int correct(GameViewModel vm) => answering(vm).question.correctIndex;
  int wrong(GameViewModel vm) {
    final a = answering(vm);
    return [0, 1, 2, 3].firstWhere(
      (i) => i != a.question.correctIndex && !a.hidden.contains(i),
    );
  }

  int currentPlayer(GameViewModel vm) => (vm.phase as GamePlaying).player;
  int scoreOf(GameViewModel vm, int seat) => vm.players[seat].score;

  /// Plays the tile at [column], [row] for whoever's turn it is.
  void play(GameViewModel vm, int column, int row, {required bool right}) {
    vm.pickTile((column: column, row: row));
    vm.answer(right ? correct(vm) : wrong(vm));
  }

  group('setup', () {
    test('starts in setup and ignores picks before the board loads', () {
      final vm = GameViewModel(
        config: GameConfig(
          categories: fakeCategories.take(2).toList(),
          rows: 3,
          playerNames: const ['Ann', 'Bob'],
        ),
        boards: _Boards(),
      );
      expect(vm.phase, isA<GameSetup>());
      vm.pickTile((column: 0, row: 0));
      expect(vm.phase, isA<GameSetup>());
    });

    test('loading the board gives the first turn to the first player', () {
      fakeAsync((async) {
        final vm = startGame(async);
        expect(vm.phase, isA<Picking>());
        expect(currentPlayer(vm), 0);
        expect(vm.players.map((p) => p.score), [0, 0]);
      });
    });

    test('a failed board load keeps the game in setup', () {
      fakeAsync((async) {
        final vm = GameViewModel(
          config: GameConfig(
            categories: fakeCategories.take(2).toList(),
            rows: 3,
            playerNames: const ['Ann', 'Bob'],
          ),
          boards: _Boards(fail: true),
        );
        Object? error;
        vm.start().catchError((Object e) => error = e);
        async.flushMicrotasks();
        expect(error, isNotNull);
        expect(vm.phase, isA<GameSetup>());
      });
    });
  });

  group('turns', () {
    test('picking a tile opens its question, worth its row value', () {
      fakeAsync((async) {
        final boards = _Boards();
        final vm = startGame(async, boards: boards);
        vm.pickTile((column: 1, row: 2));
        final a = answering(vm);
        expect(a.tile, (column: 1, row: 2));
        expect(a.question, boards.served![1][2]);
        expect(a.value, 300);
        expect(a.hidden, isEmpty);
        expect(a.player, 0);
      });
    });

    test('the turn passes to the next player and wraps around', () {
      fakeAsync((async) {
        final vm = startGame(async, names: ['Ann', 'Bob', 'Cy']);
        final turns = [currentPlayer(vm)];
        for (var row = 0; row < 3; row++) {
          play(vm, 0, row, right: row.isEven);
          turns.add(currentPlayer(vm));
        }
        expect(turns, [0, 1, 2, 0]);
      });
    });

    test('a solo game keeps the same player every turn', () {
      fakeAsync((async) {
        final vm = startGame(async, names: ['Solo']);
        play(vm, 0, 0, right: true);
        play(vm, 0, 1, right: false);
        expect(currentPlayer(vm), 0);
      });
    });

    test('points go to the player who answered', () {
      fakeAsync((async) {
        final vm = startGame(async);
        play(vm, 0, 0, right: true);
        expect(scoreOf(vm, 0), 140);
        expect(scoreOf(vm, 1), 0);
      });
    });

    test('a played tile cannot be picked again', () {
      fakeAsync((async) {
        final vm = startGame(async);
        play(vm, 0, 0, right: true);
        expect(vm.isPlayed((column: 0, row: 0)), isTrue);
        expect(vm.isPlayed((column: 0, row: 1)), isFalse);
        vm.pickTile((column: 0, row: 0));
        expect(vm.phase, isA<Picking>());
      });
    });

    test('the game finishes after the last tile and not before', () {
      fakeAsync((async) {
        final vm = startGame(async);
        final tiles = [
          for (var c = 0; c < 2; c++)
            for (var r = 0; r < 3; r++) (c, r),
        ];
        for (final (c, r) in tiles.take(5)) {
          play(vm, c, r, right: true);
        }
        expect(vm.phase, isA<Picking>());
        play(vm, 1, 2, right: true);
        expect(vm.phase, isA<GameFinished>());
      });
    });

    test('a second answer to the same tile is ignored', () {
      fakeAsync((async) {
        final vm = startGame(async);
        vm.pickTile((column: 0, row: 0));
        final index = correct(vm);
        vm.answer(index);
        vm.answer(index);
        expect(vm.answers, hasLength(1));
        expect(scoreOf(vm, 1), 0);
        expect(vm.phase, isA<Picking>());
      });
    });

    test('answers after the game finished are ignored', () {
      fakeAsync((async) {
        final vm = startGame(async, names: ['Solo'], columns: 1, rows: 3);
        for (var r = 0; r < 3; r++) {
          play(vm, 0, r, right: true);
        }
        final score = scoreOf(vm, 0);
        vm.answer(0);
        vm.pickTile((column: 0, row: 0));
        expect(vm.phase, isA<GameFinished>());
        expect(scoreOf(vm, 0), score);
      });
    });
  });

  group('timer', () {
    test('seconds left counts down from 20, rounded up', () {
      fakeAsync((async) {
        final vm = startGame(async);
        vm.pickTile((column: 0, row: 0));
        expect(vm.secondsLeft, 20);
        async.elapse(const Duration(milliseconds: 500));
        expect(vm.secondsLeft, 20);
        async.elapse(const Duration(milliseconds: 500));
        expect(vm.secondsLeft, 19);
        async.elapse(const Duration(milliseconds: 5200));
        expect(vm.secondsLeft, 14);
      });
    });

    test('a faster correct answer earns a bigger time bonus', () {
      fakeAsync((async) {
        final vm = startGame(async);
        vm.pickTile((column: 0, row: 0));
        async.elapse(const Duration(seconds: 2));
        vm.answer(correct(vm));
        vm.pickTile((column: 1, row: 0));
        async.elapse(const Duration(seconds: 15));
        vm.answer(correct(vm));
        expect(scoreOf(vm, 0), 136);
        expect(scoreOf(vm, 1), 110);
      });
    });

    test('running out of time costs the tile value and passes the turn', () {
      fakeAsync((async) {
        final vm = startGame(async);
        vm.pickTile((column: 0, row: 1));
        async.elapse(const Duration(seconds: 20));
        expect(vm.phase, isA<Picking>());
        expect(currentPlayer(vm), 1);
        expect(scoreOf(vm, 0), -200);
        expect(vm.answers.single.chosen, isNull);
        expect(vm.answers.single.points, -200);
      });
    });

    test('a timeout is scored once, however long the board waits', () {
      fakeAsync((async) {
        final vm = startGame(async);
        vm.pickTile((column: 0, row: 0));
        async.elapse(const Duration(seconds: 90));
        expect(vm.answers, hasLength(1));
        expect(scoreOf(vm, 0), -100);
        expect(scoreOf(vm, 1), 0);
      });
    });

    test('an answer stops the timer, so no timeout follows it', () {
      fakeAsync((async) {
        final vm = startGame(async);
        play(vm, 0, 0, right: true);
        async.elapse(const Duration(seconds: 60));
        expect(vm.answers, hasLength(1));
        expect(currentPlayer(vm), 1);
      });
    });

    test('disposing mid-question stops the timer', () {
      fakeAsync((async) {
        final vm = startGame(async);
        vm.pickTile((column: 0, row: 0));
        vm.dispose();
        async.elapse(const Duration(seconds: 30));
        expect(async.pendingTimers, isEmpty);
      });
    });
  });

  group('streaks', () {
    test("another player's miss does not break your streak", () {
      fakeAsync((async) {
        final vm = startGame(async);
        play(vm, 0, 0, right: true); // Ann: 100 + 40
        play(vm, 1, 0, right: false); // Bob: -100
        play(vm, 0, 1, right: true); // Ann: 200 + 80 + 50
        expect(scoreOf(vm, 0), 470);
        expect(vm.players[0].streak, 2);
        expect(scoreOf(vm, 1), -100);
        expect(vm.players[1].streak, 0);
      });
    });
  });

  group('lifelines', () {
    test('50/50 hides two wrong options', () {
      fakeAsync((async) {
        final vm = startGame(async);
        vm.pickTile((column: 0, row: 0));
        vm.useFiftyFifty();
        final a = answering(vm);
        expect(a.hidden, hasLength(2));
        expect(a.hidden, isNot(contains(a.question.correctIndex)));
      });
    });

    test('50/50 works once per player per game', () {
      fakeAsync((async) {
        final vm = startGame(async);
        vm.pickTile((column: 0, row: 0));
        vm.useFiftyFifty();
        vm.answer(correct(vm));
        expect(vm.players[0].hasFiftyFifty, isFalse);
        expect(vm.players[1].hasFiftyFifty, isTrue);
        play(vm, 1, 0, right: true); // Bob
        vm.pickTile((column: 0, row: 1)); // Ann again
        vm.useFiftyFifty();
        expect(answering(vm).hidden, isEmpty);
      });
    });

    test('a correct answer after 50/50 earns full points', () {
      fakeAsync((async) {
        final vm = startGame(async);
        vm.pickTile((column: 0, row: 0));
        vm.useFiftyFifty();
        vm.answer(correct(vm));
        expect(scoreOf(vm, 0), 140);
      });
    });

    test('picking a hidden option does nothing', () {
      fakeAsync((async) {
        final vm = startGame(async);
        vm.pickTile((column: 0, row: 0));
        vm.useFiftyFifty();
        vm.answer(answering(vm).hidden.first);
        expect(vm.phase, isA<Answering>());
        expect(vm.answers, isEmpty);
        expect(scoreOf(vm, 0), 0);
      });
    });

    test('skip ends the tile with no points and resets the streak', () {
      fakeAsync((async) {
        final vm = startGame(async);
        play(vm, 0, 0, right: true); // Ann: 140, streak 1
        play(vm, 1, 0, right: true); // Bob
        vm.pickTile((column: 0, row: 1)); // Ann
        vm.skip();
        expect(scoreOf(vm, 0), 140);
        expect(vm.players[0].streak, 0);
        expect(vm.players[0].hasSkip, isFalse);
        expect(vm.answers.last.chosen, isNull);
        expect(vm.answers.last.points, 0);
        expect(currentPlayer(vm), 1);
      });
    });

    test('skip works once per player per game', () {
      fakeAsync((async) {
        final vm = startGame(async);
        vm.pickTile((column: 0, row: 0));
        vm.skip(); // Ann
        play(vm, 1, 0, right: true); // Bob
        vm.pickTile((column: 0, row: 1)); // Ann
        vm.skip();
        expect(vm.phase, isA<Answering>());
        expect(vm.players[1].hasSkip, isTrue);
      });
    });
  });

  test('every answer is recorded with who answered, what, and how fast', () {
    fakeAsync((async) {
      final boards = _Boards();
      final vm = startGame(async, boards: boards);
      vm.pickTile((column: 0, row: 0));
      async.elapse(const Duration(seconds: 3));
      vm.answer(correct(vm)); // Ann: 100 + 34
      vm.pickTile((column: 1, row: 0));
      final wrongIndex = wrong(vm);
      vm.answer(wrongIndex); // Bob: -100

      final ann = vm.answers[0];
      final q00 = boards.served![0][0];
      expect(ann.seat, 0);
      expect(ann.questionId, q00.id);
      expect(ann.question, q00.text);
      expect(ann.category, q00.category);
      expect(ann.correct, q00.correctAnswer);
      expect(ann.chosen, q00.correctAnswer);
      expect(ann.timeTakenMs, 3000);
      expect(ann.points, 134);

      final bob = vm.answers[1];
      expect(bob.seat, 1);
      expect(bob.chosen, boards.served![1][0].options[wrongIndex]);
      expect(bob.isCorrect, isFalse);
      expect(bob.points, -100);
    });
  });
}
