import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbHelper {
  static final DbHelper instance = DbHelper._init();

  static Database? _database;

  DbHelper._init();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'buswatch_campus.db');

    return await openDatabase(
      path,
      version: 1,
      onConfigure: _onConfigure,
      onCreate: _createDB,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE bus_lines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        color_hex TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE bus_stops (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        line_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        stop_order INTEGER NOT NULL CHECK(stop_order >= 1),
        mins_from_prev INTEGER NOT NULL CHECK(mins_from_prev >= 0),

        UNIQUE(line_id, stop_order),
        UNIQUE(id, line_id),

        FOREIGN KEY (line_id)
          REFERENCES bus_lines(id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE reports (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        line_id INTEGER NOT NULL,
        stop_id INTEGER NOT NULL,
        status TEXT NOT NULL CHECK(
          status IN ('PASSAGE', 'COMPLET', 'RETARD', 'PANNE')
        ),
        crowd_level INTEGER NOT NULL CHECK(
          crowd_level BETWEEN 1 AND 3
        ),
        created_at TEXT NOT NULL,

        FOREIGN KEY (line_id)
          REFERENCES bus_lines(id)
          ON DELETE CASCADE,

        FOREIGN KEY (stop_id, line_id)
          REFERENCES bus_stops(id, line_id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_reports_line_date
      ON reports(line_id, created_at DESC)
    ''');
  }
}
