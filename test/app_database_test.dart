import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/data/local/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  test('creates players table with expected columns', () async {
    final db = await AppDatabase.open(inMemoryDatabasePath,
        factory: databaseFactoryFfi);
    final cols = (await db.rawQuery('PRAGMA table_info(players)'))
        .map((c) => c['name'])
        .toList();
    expect(cols,
        ['id', 'nickname', 'email', 'is_guest', 'streak', 'last_played']);
    expect(await db.getVersion(), AppDatabase.version);
    await db.close();
  });
}
