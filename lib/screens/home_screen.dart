import 'package:flutter/material.dart';
import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../widgets/bus_line_card.dart';
import '../widgets/report_card.dart';
import 'line_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final ReportPageBuilder? reportBuilder;
  final EtaFunction? calculateEta;

  const HomeScreen({
    super.key,
    this.reportBuilder,
    this.calculateEta,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final repository = BusRepository();
  final searchController = TextEditingController();

  List<BusLine> lines = [];
  List<BusStop> stops = [];
  List<Report> reports = [];
  String search = '';
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final newLines = await repository.getAllLines();
      final newStops = <BusStop>[];
      for (final line in newLines) {
        if (line.id != null) {
          newStops.addAll(await repository.getStopsByLine(line.id!));
        }
      }
      final newReports = await repository.getRecentReports();

      if (!mounted) return;
      setState(() {
        lines = newLines;
        stops = newStops;
        reports = newReports;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = 'Erreur de chargement des données.';
      });
    }
  }

  Future<void> openLine(BusLine line) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LineDetailScreen(
          line: line,
          reportBuilder: widget.reportBuilder,
          calculateEta: widget.calculateEta,
        ),
      ),
    );

    if (mounted) await loadData();
  }

  Future<void> openReport() async {
    final builder = widget.reportBuilder;
    if (builder == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => builder(null)),
    );

    if (mounted) await loadData();
  }

  @override
  Widget build(BuildContext context) {
    final query = search.trim().toLowerCase();
    final filtered = lines.where((line) {
      return line.code.toLowerCase().contains(query) ||
          line.name.toLowerCase().contains(query) ||
          stops.any((stop) =>
              stop.lineId == line.id &&
              stop.name.toLowerCase().contains(query));
    }).toList();

    final lineCodes = {for (final line in lines) line.id: line.code};
    final stopNames = {for (final stop in stops) stop.id: stop.name};

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        title: const Text('BusWatch Campus'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: loading || error != null || widget.reportBuilder == null
            ? null
            : openReport,
        icon: const Icon(Icons.add),
        label: const Text('Signaler un bus'),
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
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                    children: [
                      TextField(
                        controller: searchController,
                        decoration: const InputDecoration(
                          hintText: 'Rechercher une ligne ou un arrêt',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) =>
                            setState(() => search = value),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Lignes de bus',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (filtered.isEmpty) const Text('Aucun résultat'),
                      ...filtered.map(
                        (line) => BusLineCard(
                          line: line,
                          stopCount: stops
                              .where((s) => s.lineId == line.id)
                              .length,
                          onTap: () => openLine(line),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Derniers signalements',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (reports.isEmpty)
                        const Text('Aucun signalement disponible'),
                      ...reports.map(
                        (report) => ReportCard(
                          report: report,
                          lineCode: lineCodes[report.lineId] ??
                              'Ligne inconnue',
                          stopName: stopNames[report.stopId] ??
                              'Arrêt inconnu',
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
