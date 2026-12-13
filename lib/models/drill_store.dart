import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'drill.dart';

class DrillStore {
  DrillStore._(this._db);

  final Database _db;

  static Future<DrillStore> open() async {
    final db = await openDatabase(
      join(await getDatabasesPath(), 'basketrack.db'),
      version: 1,
      onCreate: (db, _) => db.execute('''
CREATE TABLE drills (
  id TEXT PRIMARY KEY,
  shotType TEXT NOT NULL,
  numberOfShots INTEGER NOT NULL,
  numberOfHits INTEGER NOT NULL,
  time INTEGER NOT NULL,
  shootingSpot TEXT NOT NULL,
  date TEXT NOT NULL
)'''),
    );
    return DrillStore._(db);
  }

  /// Newest first. ISO-8601 UTC strings sort chronologically.
  Future<List<Drill>> all() async => [
    for (final m in await _db.query('drills', orderBy: 'date DESC'))
      Drill.fromMap(m),
  ];

  Future<void> insert(Drill drill) => _db.insert(
    'drills',
    drill.toMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  );

  Future<void> delete(String id) =>
      _db.delete('drills', where: 'id = ?', whereArgs: [id]);
}
