import 'dart:async';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';

import '../core/game/scoring.dart';
import '../data/models/game_config.dart';
import '../data/models/match.dart';
import '../data/models/question.dart';
import '../data/repositories/board_repository.dart';

typedef TileRef = ({int column, int row});
typedef PlayerState = ({
  String name,
  int score,
  int streak,
  bool hasFiftyFifty,
  bool hasSkip,
});

sealed class GamePhase {
  const GamePhase();
}

/// The board is loading.
class GameSetup extends GamePhase {
  const GameSetup();
}

/// A game in progress, with [player] to move.
sealed class GamePlaying extends GamePhase {
  const GamePlaying({required this.player});

  /// Seat of the player to move.
  final int player;
}

/// [player] is choosing a tile.
class Picking extends GamePlaying {
  const Picking({required super.player});
}

/// [player] is answering [question], the question behind [tile].
class Answering extends GamePlaying {
  const Answering({
    required super.player,
    required this.tile,
    required this.question,
    required this.value,
    required this.hidden,
    required this.startedAt,
  });

  final TileRef tile;
  final Question question;
  final int value;

  /// Option indices removed by 50/50.
  final Set<int> hidden;
  final DateTime startedAt;

  Answering withHidden(Set<int> hidden) => Answering(
    player: player,
    tile: tile,
    question: question,
    value: value,
    hidden: hidden,
    startedAt: startedAt,
  );
}

class GameFinished extends GamePhase {
  const GameFinished();
}

/// A pass-and-play game: turns, the answer timer, lifelines and scoring.
class GameViewModel extends ChangeNotifier {
  GameViewModel({
    required this.config,
    required this._boards,
    Random? random,
    DateTime Function()? now,
    this.questionTime = const Duration(seconds: 20),
  }) : _random = random ?? Random(),
       _now = now ?? (() => clock.now()),
       _scores = List.filled(config.playerNames.length, 0),
       _streaks = List.filled(config.playerNames.length, 0),
       _fiftyFifty = List.filled(config.playerNames.length, true),
       _skips = List.filled(config.playerNames.length, true);

  static const _tick = Duration(milliseconds: 250);

  final GameConfig config;
  final BoardRepository _boards;
  final Random _random;
  final DateTime Function() _now;

  /// Time allowed to answer one question.
  final Duration questionTime;

  final List<int> _scores;
  final List<int> _streaks;
  final List<bool> _fiftyFifty;
  final List<bool> _skips;
  final List<MatchAnswer> _answers = [];
  final Set<TileRef> _played = {};

  List<List<Question>> _board = const [];
  GamePhase _phase = const GameSetup();
  TileScore? _lastOutcome;
  Timer? _timer;
  bool _loading = false;
  bool _disposed = false;

  GamePhase get phase => _phase;

  List<PlayerState> get players => [
    for (final (seat, name) in config.playerNames.indexed)
      (
        name: name,
        score: _scores[seat],
        streak: _streaks[seat],
        hasFiftyFifty: _fiftyFifty[seat],
        hasSkip: _skips[seat],
      ),
  ];

  /// Every tile answered, skipped or timed out so far, in play order.
  List<MatchAnswer> get answers => List.unmodifiable(_answers);

  /// Points and streak from the most recent tile, or null before the first.
  TileScore? get lastOutcome => _lastOutcome;

  bool isPlayed(TileRef tile) => _played.contains(tile);

  /// Whole seconds left on the open question, or 0 when none is open.
  int get secondsLeft => switch (_phase) {
    Answering(:final startedAt) => max(
      0,
      ((questionTime - _now().difference(startedAt)).inMilliseconds / 1000)
          .ceil(),
    ),
    _ => 0,
  };

  /// Loads the board and gives the first turn to the first player.
  Future<void> start() async {
    if (_phase is! GameSetup || _loading) return;
    _loading = true;
    try {
      _board = await _boards.fetchBoard(config);
    } finally {
      _loading = false;
    }
    if (_disposed) return;
    _phase = const Picking(player: 0);
    notifyListeners();
  }

  void pickTile(TileRef tile) {
    final phase = _phase;
    if (phase is! Picking || isPlayed(tile)) return;
    _phase = Answering(
      player: phase.player,
      tile: tile,
      question: _board[tile.column][tile.row],
      value: config.values[tile.row],
      hidden: const {},
      startedAt: _now(),
    );
    _timer = Timer.periodic(_tick, (_) => _onTick());
    notifyListeners();
  }

  void answer(int optionIndex) {
    final phase = _phase;
    if (phase is! Answering || phase.hidden.contains(optionIndex)) return;
    if (secondsLeft == 0) return _resolve(phase, AnswerOutcome.timeout);
    _resolve(
      phase,
      optionIndex == phase.question.correctIndex
          ? AnswerOutcome.correct
          : AnswerOutcome.wrong,
      chosen: phase.question.options[optionIndex],
    );
  }

  void useFiftyFifty() {
    final phase = _phase;
    if (phase is! Answering || !_fiftyFifty[phase.player]) return;
    _fiftyFifty[phase.player] = false;
    _phase = phase.withHidden(fiftyFiftyHidden(phase.question, _random));
    notifyListeners();
  }

  void skip() {
    final phase = _phase;
    if (phase is! Answering || !_skips[phase.player]) return;
    _skips[phase.player] = false;
    _resolve(phase, AnswerOutcome.skipped);
  }

  void _onTick() {
    final phase = _phase;
    if (phase is Answering && secondsLeft == 0) {
      _resolve(phase, AnswerOutcome.timeout);
    } else {
      notifyListeners();
    }
  }

  void _resolve(Answering phase, AnswerOutcome outcome, {String? chosen}) {
    _timer?.cancel();
    _timer = null;
    final seat = phase.player;
    final elapsed = _now().difference(phase.startedAt);
    final result = scoreTile(
      outcome: outcome,
      value: phase.value,
      secondsLeft: secondsLeft,
      streakBefore: _streaks[seat],
    );
    _scores[seat] += result.points;
    _streaks[seat] = result.streak;
    _lastOutcome = result;
    _answers.add(
      MatchAnswer(
        seat: seat,
        questionId: phase.question.id,
        category: phase.question.category,
        question: phase.question.text,
        correct: phase.question.correctAnswer,
        chosen: chosen,
        timeTakenMs: min(elapsed.inMilliseconds, questionTime.inMilliseconds),
        points: result.points,
      ),
    );
    _played.add(phase.tile);
    final tileCount = _board.fold(0, (sum, column) => sum + column.length);
    _phase = _played.length == tileCount
        ? const GameFinished()
        : Picking(player: (seat + 1) % config.playerNames.length);
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
