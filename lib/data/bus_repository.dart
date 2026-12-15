import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import 'db_helper.dart';

class BusRepository {
  final DbHelper _dbHelper = DbHelper.instance;

  // Récupérer toutes les lignes
  Future<List<BusLine>> getAllLines() async {
    final db = await _dbHelper.database;

    final rows = await db.query('bus_lines', orderBy: 'code ASC');

    return rows.map(BusLine.fromMap).toList();
  }

  // Récupérer une ligne par son ID
  Future<BusLine?> getLineById(int lineId) async {
    final db = await _dbHelper.database;

    final rows = await db.query(
      'bus_lines',
      where: 'id = ?',
      whereArgs: [lineId],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    return BusLine.fromMap(rows.first);
  }

  // Récupérer les arrêts ordonnés d'une ligne
  Future<List<BusStop>> getStopsByLine(int lineId) async {
    final db = await _dbHelper.database;

    final rows = await db.query(
      'bus_stops',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'stop_order ASC',
    );

    return rows.map(BusStop.fromMap).toList();
  }

  // Récupérer un arrêt par son ID
  Future<BusStop?> getStopById(int stopId) async {
    final db = await _dbHelper.database;

    final rows = await db.query(
      'bus_stops',
      where: 'id = ?',
      whereArgs: [stopId],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    return BusStop.fromMap(rows.first);
  }

  // Rechercher une ligne par code, nom ou arrêt
  Future<List<BusLine>> searchLines(String query) async {
    final db = await _dbHelper.database;
    final keyword = '%${query.trim()}%';

    final rows = await db.rawQuery(
      '''
      SELECT DISTINCT l.*
      FROM bus_lines l
      LEFT JOIN bus_stops s ON l.id = s.line_id
      WHERE l.code LIKE ?
         OR l.name LIKE ?
         OR s.name LIKE ?
      ORDER BY l.code ASC
      ''',
      [keyword, keyword, keyword],
    );

    return rows.map(BusLine.fromMap).toList();
  }

  // Dernier signalement d'une ligne
  Future<Report?> getLatestReport(int lineId) async {
    final db = await _dbHelper.database;

    final rows = await db.query(
      'reports',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'created_at DESC, id DESC',
      limit: 1,
    );

    if (rows.isEmpty) return null;

    return Report.fromMap(rows.first);
  }

  // Récupérer les signalements récents
  Future<List<Report>> getRecentReports({int limit = 10}) async {
    final db = await _dbHelper.database;

    final rows = await db.query(
      'reports',
      orderBy: 'created_at DESC, id DESC',
      limit: limit,
    );

    return rows.map(Report.fromMap).toList();
  }

  // Historique des signalements d'une ligne
  Future<List<Report>> getReportsByLine(int lineId) async {
    final db = await _dbHelper.database;

    final rows = await db.query(
      'reports',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'created_at DESC, id DESC',
    );

    return rows.map(Report.fromMap).toList();
  }

  // Vérification anti-spam : délai de 2 minutes
  Future<bool> canAddReport(int lineId) async {
    final lastReport = await getLatestReport(lineId);

    if (lastReport == null) return true;

    final difference = DateTime.now().difference(lastReport.createdAt);

    return difference.inSeconds >= 120;
  }

  // Ajouter un nouveau signalement
  Future<int> addReport(Report report) async {
    final db = await _dbHelper.database;

    return db.transaction((txn) async {
      final now = DateTime.now();

      final rows = await txn.query(
        'reports',
        where: 'line_id = ?',
        whereArgs: [report.lineId],
        orderBy: 'created_at DESC, id DESC',
        limit: 1,
      );

      if (rows.isNotEmpty) {
        final lastReport = Report.fromMap(rows.first);

        final difference = now.difference(lastReport.createdAt);

        if (difference.inSeconds < 120) {
          throw StateError(
            'Veuillez patienter 2 minutes avant '
            'de signaler à nouveau cette ligne.',
          );
        }
      }

      final values = report.toMap();
      values.remove('id');
      values['created_at'] = now.toIso8601String();

      return txn.insert('reports', values);
    });
  }
}
