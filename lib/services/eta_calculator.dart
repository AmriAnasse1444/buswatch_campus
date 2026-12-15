import '../models/bus_stop.dart';
import '../models/report.dart';

class EtaCalculator {
  static Map<int, DateTime> calculate(List<BusStop> stops, Report report) {
    final result = <int, DateTime>{};
    if (report.status == 'PANNE') return result;
    final ordered = stops.where((s) => s.lineId == report.lineId).toList();
    ordered.sort((a, b) => a.stopOrder.compareTo(b.stopOrder));
    final index = ordered.indexWhere((s) => s.id == report.stopId);
    if (index == -1) return result;
    DateTime time = report.createdAt;
    for (int i = index + 1; i < ordered.length; i++) {
      final stop = ordered[i];
      time = time.add(Duration(minutes: stop.minsFromPrev));
      if (stop.id != null) result[stop.id!] = time;
    }
    return result;
  }
}
