import 'package:flutter_test/flutter_test.dart';
import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/services/eta_calculator.dart';

void main() {
  final time = DateTime(2026, 12, 15, 8);
  const stops = [
    BusStop(id: 1, lineId: 1, name: 'A', stopOrder: 1, minsFromPrev: 0),
    BusStop(id: 2, lineId: 1, name: 'B', stopOrder: 2, minsFromPrev: 5),
    BusStop(id: 3, lineId: 1, name: 'C', stopOrder: 3, minsFromPrev: 10),
  ];
  Report report(String status, int stopId) => Report(lineId: 1, stopId: stopId, status: status, crowdLevel: 1, createdAt: time);
  test('Calcul des prochains arrêts', () {
    final eta = EtaCalculator.calculate(stops, report('PASSAGE', 1));
    expect(eta[2], time.add(const Duration(minutes: 5)));
    expect(eta[3], time.add(const Duration(minutes: 15)));
    expect(eta.containsKey(1), isFalse);
  });
  test('Bus en panne', () {
    expect(EtaCalculator.calculate(stops, report('PANNE', 1)), isEmpty);
  });
  test('Arrêt inconnu', () {
    expect(EtaCalculator.calculate(stops, report('PASSAGE', 99)), isEmpty);
  });
}
