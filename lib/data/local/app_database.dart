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

  static const version = 1;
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
