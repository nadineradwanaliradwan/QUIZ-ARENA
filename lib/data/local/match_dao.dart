import 'package:sqflite/sqflite.dart';

import '../models/match.dart';

/// Reads and writes finished games in `matches`, `match_players` and
/// `match_answers`.
class MatchDao {
  const MatchDao(this._db);

  final Database _db;

  /// Saves [match] with its players and [answers] in one transaction.
  Future<void> save(SavedMatch match, List<MatchAnswer> answers) =>
      _db.transaction((txn) async {
        await txn.insert('matches', {
          'id': match.id,
          'mode': match.mode.name,
          'player_id': match.playerId,
          'score': match.score,
          'started_at': _iso(match.startedAt),
          'finished_at': _iso(match.finishedAt),
          'board_size': match.boardSize,
        });
        for (final (seat, p) in match.players.indexed) {
          await txn.insert('match_players', {
            'match_id': match.id,
            'seat': seat,
            'name': p.name,
            'score': p.score,
          });
        }
        for (final a in answers) {
          await txn.insert('match_answers', {
            'match_id': match.id,
            'seat': a.seat,
            'question_id': a.questionId,
            'category': a.category,
            'question': a.question,
            'correct': a.correct,
            'chosen': a.chosen,
            'is_correct': a.isCorrect ? 1 : 0,
            'time_taken_ms': a.timeTakenMs,
            'points': a.points,
          });
        }
      });

  /// [playerId]'s matches, newest first, optionally only those of [mode].
  Future<List<SavedMatch>> history(String playerId, {MatchMode? mode}) async {
    final rows = await _db.query(
      'matches',
      where: mode == null ? 'player_id = ?' : 'player_id = ? AND mode = ?',
      whereArgs: [playerId, ?mode?.name],
      orderBy: 'started_at DESC',
    );
    return [
      for (final r in rows)
        SavedMatch(
          id: r['id'] as String,
          mode: MatchMode.values.byName(r['mode'] as String),
          playerId: r['player_id'] as String,
          startedAt: DateTime.parse(r['started_at'] as String),
          finishedAt: DateTime.parse(r['finished_at'] as String),
          boardSize: r['board_size'] as int,
          players: await _players(r['id'] as String),
        ),
    ];
  }

  /// [matchId]'s answers in the order they were played.
  Future<List<MatchAnswer>> answers(String matchId) async {
    final rows = await _db.query(
      'match_answers',
      where: 'match_id = ?',
      whereArgs: [matchId],
      orderBy: 'id',
    );
    return [
      for (final r in rows)
        MatchAnswer(
          seat: r['seat'] as int,
          questionId: r['question_id'] as String,
          category: r['category'] as String,
          question: r['question'] as String,
          correct: r['correct'] as String,
          chosen: r['chosen'] as String?,
          timeTakenMs: r['time_taken_ms'] as int,
          points: r['points'] as int,
        ),
    ];
  }

  /// UTC ISO-8601 at millisecond precision, so text order is time order.
  static String _iso(DateTime t) => DateTime.fromMillisecondsSinceEpoch(
    t.millisecondsSinceEpoch,
    isUtc: true,
  ).toIso8601String();

  Future<List<MatchPlayer>> _players(String matchId) async {
    final rows = await _db.query(
      'match_players',
      where: 'match_id = ?',
      whereArgs: [matchId],
      orderBy: 'seat',
    );
    return [
      for (final r in rows)
        MatchPlayer(name: r['name'] as String, score: r['score'] as int),
    ];
  }
}
