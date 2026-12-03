import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/data/local/app_database.dart';
import 'package:quiz_arena/data/local/match_dao.dart';
import 'package:quiz_arena/data/models/match.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late MatchDao dao;

  setUp(() async {
    db = await AppDatabase.open(
      inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    await db.insert('players', {'id': 'p1', 'nickname': 'Yousif'});
    dao = MatchDao(db);
  });

  tearDown(() => db.close());

  test('a solo match round-trips with every answer field intact', () async {
    final match = SavedMatch(
      id: SavedMatch.newId(),
      mode: MatchMode.solo,
      playerId: 'p1',
      startedAt: DateTime.utc(2026, 12, 3, 10, 0, 0, 123),
      finishedAt: DateTime.utc(2026, 12, 3, 10, 6, 30),
      boardSize: 3,
      players: const [MatchPlayer(name: 'Yousif', score: 250)],
    );
    const answers = [
      MatchAnswer(
        questionId: 'q1',
        category: 'Science',
        question: 'What is "H₂O"?',
        correct: 'Water',
        chosen: 'Water',
        timeTakenMs: 4200,
        points: 350,
      ),
      MatchAnswer(
        questionId: 'q2',
        category: 'History',
        question: "Who's first?",
        correct: 'Ada',
        chosen: 'Grace',
        timeTakenMs: 9000,
        points: -100,
      ),
      MatchAnswer(
        questionId: 'q3',
        category: 'Art',
        question: 'Skipped one',
        correct: 'Monet',
        chosen: null,
        timeTakenMs: 0,
        points: 0,
      ),
    ];

    await dao.save(match, answers);

    final [saved] = await dao.history('p1');
    expect(saved.id, match.id);
    expect(saved.mode, MatchMode.solo);
    expect(saved.score, 250);
    expect(saved.boardSize, 3);
    expect(saved.startedAt.isAtSameMomentAs(match.startedAt), isTrue);
    expect(saved.finishedAt.isAtSameMomentAs(match.finishedAt), isTrue);
    expect(saved.players.single.name, 'Yousif');

    final read = await dao.answers(match.id);
    expect(read.map((a) => a.questionId), ['q1', 'q2', 'q3']);
    expect(read[0].question, 'What is "H₂O"?');
    expect(read[0].isCorrect, isTrue);
    expect(read[1].question, "Who's first?");
    expect(read[1].chosen, 'Grace');
    expect(read[1].isCorrect, isFalse);
    expect(read[1].points, -100);
    expect(read[2].chosen, isNull);
    expect(read[2].isCorrect, isFalse);
    expect(read[2].category, 'Art');
    expect(read[2].timeTakenMs, 0);
  });

  test('a failing answer rolls back the whole match', () async {
    final match = _match(
      players: const [MatchPlayer(name: 'Yousif', score: 0)],
    );

    await expectLater(
      dao.save(match, [_answer(seat: 3)]),
      throwsA(isA<DatabaseException>()),
    );

    expect(await dao.history('p1'), isEmpty);
    expect(await dao.answers(match.id), isEmpty);
  });

  test('a match for an unknown player is refused', () async {
    await expectLater(
      dao.save(_match(playerId: 'nobody'), [_answer()]),
      throwsA(isA<DatabaseException>()),
    );
    expect(await dao.history('nobody'), isEmpty);
  });

  test('pass-and-play keeps every name, score and who answered', () async {
    final match = _match(
      mode: MatchMode.passAndPlay,
      players: const [
        MatchPlayer(name: 'Yousif', score: 300),
        MatchPlayer(name: 'Nadine', score: 500),
        MatchPlayer(name: 'Philo', score: 0),
        MatchPlayer(name: 'Mariam', score: 200),
      ],
    );
    await dao.save(match, [
      _answer(seat: 0),
      _answer(seat: 1),
      _answer(seat: 2),
      _answer(seat: 3),
    ]);

    final [saved] = await dao.history('p1');
    expect(saved.score, 300);
    expect(saved.players.map((p) => (p.name, p.score)), [
      ('Yousif', 300),
      ('Nadine', 500),
      ('Philo', 0),
      ('Mariam', 200),
    ]);
    expect((await dao.answers(match.id)).map((a) => a.seat), [0, 1, 2, 3]);
  });

  test('history is newest first, per player, and filters by mode', () async {
    await db.insert('players', {'id': 'p2', 'nickname': 'Nadine'});
    final old = _match(startedAt: DateTime.utc(2026, 12, 1));
    final mid = _match(
      mode: MatchMode.passAndPlay,
      startedAt: DateTime.utc(2026, 12, 2),
    );
    final latest = _match(startedAt: DateTime.utc(2026, 12, 3));
    final other = _match(playerId: 'p2', startedAt: DateTime.utc(2026, 12, 4));
    for (final m in [mid, old, other, latest]) {
      await dao.save(m, [_answer()]);
    }

    expect((await dao.history('p1')).map((m) => m.id), [
      latest.id,
      mid.id,
      old.id,
    ]);
    expect((await dao.history('p1', mode: MatchMode.solo)).map((m) => m.id), [
      latest.id,
      old.id,
    ]);
    expect((await dao.history('p2')).map((m) => m.id), [other.id]);
  });

  test(
    'saving the same match id twice is refused and keeps one copy',
    () async {
      final match = _match();
      await dao.save(match, [_answer()]);

      await expectLater(
        dao.save(match, [_answer(), _answer()]),
        throwsA(isA<DatabaseException>()),
      );

      expect(await dao.history('p1'), hasLength(1));
      expect(await dao.answers(match.id), hasLength(1));
    },
  );

  test(
    'an existing version 1 database upgrades and keeps its players',
    () async {
      final dir = await Directory.systemTemp.createTemp('quiz_arena_db');
      addTearDown(() => dir.delete(recursive: true));
      final path = '${dir.path}/v1.db';
      final v1 = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) => db.execute('''
          CREATE TABLE players (
            id TEXT PRIMARY KEY,
            nickname TEXT NOT NULL UNIQUE,
            email TEXT UNIQUE,
            is_guest INTEGER NOT NULL DEFAULT 0 CHECK (is_guest IN (0, 1)),
            streak INTEGER NOT NULL DEFAULT 0,
            last_played TEXT
          )
          '''),
        ),
      );
      await v1.insert('players', {'id': 'old', 'nickname': 'Veteran'});
      await v1.close();

      final upgraded = await AppDatabase.open(
        path,
        factory: databaseFactoryFfi,
      );
      addTearDown(upgraded.close);
      final match = _match(playerId: 'old');
      await MatchDao(upgraded).save(match, [_answer()]);

      expect((await MatchDao(upgraded).history('old')).single.id, match.id);
    },
  );

  test('writes the schema and a saved match to build/verification', () async {
    final match = _match(
      mode: MatchMode.passAndPlay,
      players: const [
        MatchPlayer(name: 'Yousif', score: 350),
        MatchPlayer(name: 'Nadine', score: 0),
      ],
    );
    await dao.save(match, [_answer(seat: 0), _answer(seat: 1, chosen: null)]);

    final report = {
      'command':
          'flutter test test/data/match_dao_test.dart '
          '--file-reporter json:build/verification/match_dao_tests.json',
      'schema': await db.rawQuery(
        "SELECT type, name, sql FROM sqlite_master "
        "WHERE name NOT LIKE 'sqlite_%' ORDER BY type, name",
      ),
      'tables': {
        for (final t in ['matches', 'match_players', 'match_answers'])
          t: await db.query(t),
      },
    };
    final file = File('build/verification/match_dao.json')
      ..createSync(recursive: true);
    file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(report));
    expect(file.existsSync(), isTrue);
  });
}

SavedMatch _match({
  String playerId = 'p1',
  MatchMode mode = MatchMode.solo,
  DateTime? startedAt,
  List<MatchPlayer> players = const [MatchPlayer(name: 'Yousif', score: 100)],
}) {
  final start = startedAt ?? DateTime.utc(2026, 12, 3, 9);
  return SavedMatch(
    id: SavedMatch.newId(),
    mode: mode,
    playerId: playerId,
    startedAt: start,
    finishedAt: start.add(const Duration(minutes: 5)),
    boardSize: 9,
    players: players,
  );
}

MatchAnswer _answer({int seat = 0, String? chosen = 'Water'}) => MatchAnswer(
  seat: seat,
  questionId: 'q$seat',
  category: 'Science',
  question: 'What is H2O?',
  correct: 'Water',
  chosen: chosen,
  timeTakenMs: 3000,
  points: chosen == 'Water' ? 300 : 0,
);
