import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../widgets/report_card.dart';
import '../widgets/stop_tile.dart';

// Points de raccordement avec la partie logique.
typedef EtaFunction = Map<int, DateTime> Function(
  List<BusStop> stops,
  Report report,
);
typedef ReportPageBuilder = Widget Function(int? initialLineId);

class LineDetailScreen extends StatefulWidget {
  final BusLine line;
  final EtaFunction? calculateEta;
  final ReportPageBuilder? reportBuilder;

  const LineDetailScreen({
    super.key,
    required this.line,
    this.calculateEta,
    this.reportBuilder,
  });

  @override
  State<LineDetailScreen> createState() => _LineDetailScreenState();
}

class _LineDetailScreenState extends State<LineDetailScreen> {
  final repository = BusRepository();
  List<BusStop> stops = [];
  Report? report;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final lineId = widget.line.id;
      if (lineId == null) throw StateError('Ligne sans identifiant');

      final newStops = await repository.getStopsByLine(lineId);
      final lastReport = await repository.getLatestReport(lineId);

      if (!mounted) return;
      setState(() {
        stops = newStops;
        report = lastReport;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = 'Erreur de chargement.';
      });
    }
  }

  Future<void> openReport() async {
    final builder = widget.reportBuilder;
    if (builder == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => builder(widget.line.id)),
    );

    if (mounted) await loadData();
  }

  @override
  Widget build(BuildContext context) {
    final last = report;
    final index = last == null
        ? -1
        : stops.indexWhere((s) => s.id == last.stopId);

    final recent = last != null &&
        DateTime.now().difference(last.createdAt) <=
            const Duration(hours: 1);

    final calculator = widget.calculateEta;
    final eta = last != null && recent && last.status != 'PANNE' &&
            calculator != null
        ? calculator(stops, last)
        : <int, DateTime>{};

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        title: Text('Ligne ${widget.line.code}'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: loading || error != null || widget.reportBuilder == null
            ? null
            : openReport,
        icon: const Icon(Icons.add),
        label: const Text('Signaler'),
        tooltip: widget.reportBuilder == null
            ? 'Formulaire en attente d’intégration'
            : 'Ajouter un signalement',
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(error!),
                      TextButton(
                        onPressed: loadData,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadData,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                    itemCount: stops.length + 1,
                    itemBuilder: (context, i) {
                      if (i == 0) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.line.name,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (last == null)
                              const Card(
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Text('Aucun signalement disponible'),
                                ),
                              )
                            else ...[
                              ReportCard(
                                report: last,
                                lineCode: widget.line.code,
                                stopName: index == -1
                                    ? 'Arrêt inconnu'
                                    : stops[index].name,
                              ),
                              if (!recent)
                                const Text('Signalement ancien : ETA indisponible.'),
                              if (last.status == 'PANNE')
                                const Text('Bus en panne : ETA indisponible.'),
                              if (recent && last.status != 'PANNE' &&
                                  calculator == null)
                                const Text('Calcul ETA en attente d’intégration.'),
                            ],
                            const SizedBox(height: 16),
                            const Text(
                              'Liste des arrêts',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        );
                      }

                      final stop = stops[i - 1];
                      final isCurrent = index == i - 1;
                      final isPassed = recent && index >= 0 && i - 1 < index;
                      final time = eta[stop.id];
                      String description = 'ETA indisponible';

                      if (isCurrent) {
                        description = 'Dernière position signalée';
                      } else if (isPassed) {
                        description = 'Déjà passé au moment du signalement';
                      } else if (time != null) {
                        final formatted =
                            DateFormat('HH:mm').format(time.toLocal());
                        description = 'ETA : $formatted';
                        if (time.isBefore(DateTime.now())) {
                          description += ' (heure dépassée)';
                        }
                      }

                      return StopTile(
                        stop: stop,
                        description: description,
                        current: isCurrent,
                        passed: isPassed,
                      );
                    },
                  ),
                ),
    );
  }
}
