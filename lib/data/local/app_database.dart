import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// The app's single SQLite database. Open it once with [AppDatabase.instance].
///
/// How to add a table:
/// 1. Bump [version] by 1.
/// 2. Add its CREATE TABLE statement to [_migrations] under the new version.
///    Version 1 is the base schema; never edit an entry that has shipped,
///    add a new version instead.
/// 3. That's it: fresh installs run every version in order in `onCreate`,
///    existing installs run only the versions they are missing in `onUpgrade`.
class AppDatabase {
  AppDatabase._();

  static const version = 2;
  static const fileName = 'quiz_arena.db';

  /// SQL statements to run when moving up to each schema version.
  static const Map<int, List<String>> _migrations = {
    1: [
      '''
      CREATE TABLE players (
        id TEXT PRIMARY KEY,
        nickname TEXT NOT NULL UNIQUE,
        email TEXT UNIQUE,
        is_guest INTEGER NOT NULL DEFAULT 0 CHECK (is_guest IN (0, 1)),
        streak INTEGER NOT NULL DEFAULT 0,
        last_played TEXT
      )
      ''',
    ],
    2: [
      '''
      CREATE TABLE matches (
        id TEXT PRIMARY KEY,
        mode TEXT NOT NULL,
        player_id TEXT NOT NULL REFERENCES players(id) ON DELETE CASCADE,
        score INTEGER NOT NULL,
        started_at TEXT NOT NULL,
        finished_at TEXT NOT NULL,
        board_size INTEGER NOT NULL CHECK (board_size > 0)
      )
      ''',
      '''
      CREATE TABLE match_players (
        match_id TEXT NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
        seat INTEGER NOT NULL CHECK (seat BETWEEN 0 AND 3),
        name TEXT NOT NULL,
        score INTEGER NOT NULL,
        PRIMARY KEY (match_id, seat)
      )
      ''',
      '''
      CREATE TABLE match_answers (
        id INTEGER PRIMARY KEY,
        match_id TEXT NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
        seat INTEGER NOT NULL DEFAULT 0,
        question_id TEXT NOT NULL,
        category TEXT NOT NULL,
        question TEXT NOT NULL,
        correct TEXT NOT NULL,
        chosen TEXT,
        is_correct INTEGER NOT NULL
          CHECK (is_correct = COALESCE(chosen = correct, 0)),
        time_taken_ms INTEGER NOT NULL CHECK (time_taken_ms >= 0),
        points INTEGER NOT NULL,
        FOREIGN KEY (match_id, seat) REFERENCES match_players(match_id, seat)
      )
      ''',
      'CREATE INDEX idx_match_answers_match_id ON match_answers(match_id)',
      'CREATE INDEX idx_matches_player_started '
          'ON matches(player_id, started_at)',
    ],
  };

  static Future<Database>? _db;

  /// Opens the database on first call; later calls reuse the same connection.
  static Future<Database> get instance => _db ??= () async {
        return open(join(await getDatabasesPath(), fileName));
      }();

  /// Opens the database at [path]. Exposed for tests (pass `inMemoryDatabasePath`).
  static Future<Database> open(String path, {DatabaseFactory? factory}) =>
      (factory ?? databaseFactory).openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: version,
          onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
          onCreate: (db, v) => _migrate(db, 0, v),
          onUpgrade: _migrate,
        ),
      );

  static Future<void> _migrate(Database db, int from, int to) async {
    for (var v = from + 1; v <= to; v++) {
      for (final sql in _migrations[v]!) {
        await db.execute(sql);
      }
    }
  }
}
