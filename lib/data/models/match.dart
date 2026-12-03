import 'dart:math';

enum MatchMode { solo, passAndPlay, challenge, daily, pack }

/// One player's name and final score in a match, in seat order.
class MatchPlayer {
  const MatchPlayer({required this.name, required this.score});

  final String name;
  final int score;
}

/// A finished game as stored in the `matches` table.
class SavedMatch {
  const SavedMatch({
    required this.id,
    required this.mode,
    required this.playerId,
    required this.startedAt,
    required this.finishedAt,
    required this.boardSize,
    required this.players,
  });

  /// A device-made id: 32 random hex characters.
  static String newId() {
    final random = Random.secure();
    return [
      for (var i = 0; i < 16; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
  }

  final String id;
  final MatchMode mode;

  /// The device owner's `players.id`.
  final String playerId;
  final DateTime startedAt;
  final DateTime finishedAt;

  /// Number of tiles on the board (columns × rows).
  final int boardSize;

  /// Players in seat order; `players.first` is the device owner.
  final List<MatchPlayer> players;

  /// The device owner's score.
  int get score => players.first.score;
}

/// One answered (or skipped) tile, with a snapshot of its question.
class MatchAnswer {
  const MatchAnswer({
    this.seat = 0,
    required this.questionId,
    required this.category,
    required this.question,
    required this.correct,
    required this.chosen,
    required this.timeTakenMs,
    required this.points,
  });

  /// Index into [SavedMatch.players] of who answered.
  final int seat;
  final String questionId;
  final String category;
  final String question;
  final String correct;

  /// The picked option, or null when skipped or timed out.
  final String? chosen;
  final int timeTakenMs;
  final int points;

  bool get isCorrect => chosen == correct;
}
