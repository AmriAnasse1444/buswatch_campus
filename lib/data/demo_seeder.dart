import 'package:sqflite/sqflite.dart';

import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import 'db_helper.dart';

class DemoSeeder {
  static Future<void> seed() async {
    final db = await DbHelper.instance.database;

    await db.transaction((txn) async {
      final count =
          Sqflite.firstIntValue(
            await txn.rawQuery('SELECT COUNT(*) FROM bus_lines'),
          ) ??
          0;

      if (count > 0) return;

      final lines = [
        const BusLine(
          code: 'L01',
          name: 'Gare - EST Nador',
          colorHex: '#2196F3',
        ),
        const BusLine(
          code: 'L02',
          name: 'Centre-ville - Campus',
          colorHex: '#4CAF50',
        ),
        const BusLine(
          code: 'L03',
          name: 'Selouane - EST Nador',
          colorHex: '#FF9800',
        ),
        const BusLine(
          code: 'L04',
          name: 'Beni Ansar - Campus',
          colorHex: '#9C27B0',
        ),
      ];

      final stops = [
        [
          'Gare',
          'Centre-ville',
          'Bibliothèque',
          'Cité universitaire',
          'Faculté',
          'EST Nador',
        ],
        [
          'Centre-ville',
          'Marché central',
          'Boulevard principal',
          'Hay Al Matar',
          'Cité universitaire',
          'Campus',
        ],
        [
          'Selouane',
          'Centre Selouane',
          'Zone industrielle',
          'Route universitaire',
          'Faculté',
          'EST Nador',
        ],
        [
          'Beni Ansar',
          'Port',
          'Route de Nador',
          'Centre-ville',
          'Cité universitaire',
          'Campus',
        ],
      ];

      final durations = [
        [0, 5, 6, 8, 4, 5],
        [0, 4, 5, 7, 6, 4],
        [0, 5, 8, 6, 5, 3],
        [0, 6, 10, 8, 7, 5],
      ];

      final statuses = ['PASSAGE', 'COMPLET', 'RETARD', 'PANNE'];

      final now = DateTime.now();

      for (int i = 0; i < lines.length; i++) {
        final lineId = await txn.insert('bus_lines', lines[i].toMap());

        final stopIds = <int>[];

        for (int j = 0; j < stops[i].length; j++) {
          final stop = BusStop(
            lineId: lineId,
            name: stops[i][j],
            stopOrder: j + 1,
            minsFromPrev: durations[i][j],
          );

          final stopId = await txn.insert('bus_stops', stop.toMap());

          stopIds.add(stopId);
        }

        final report = Report(
          lineId: lineId,
          stopId: stopIds[1],
          status: statuses[i],
          crowdLevel: (i % 3) + 1,
          createdAt: now.subtract(Duration(minutes: 3 + i)),
        );

        await txn.insert('reports', report.toMap());
      }
    });
  }
}
