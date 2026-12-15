import 'package:flutter/material.dart';
import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';

class AddReportScreen extends StatefulWidget {
  final int? initialLineId;
  const AddReportScreen({super.key, this.initialLineId});

  @override
  State<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends State<AddReportScreen> {
  final repository = BusRepository();
  List<BusLine> lines = [];
  List<BusStop> stops = [];
  int? lineId;
  int? stopId;
  String status = 'PASSAGE';
  int crowd = 1;
  bool loading = true;
  bool saving = false;
  String? error;

  @override
  void initState() {
    super.initState();
    loadLines();
  }

  Future<void> loadLines() async {
    try {
      final data = await repository.getAllLines();
      if (!mounted) return;
      setState(() { lines = data; loading = false; error = null; });
      if (lines.any((line) => line.id == widget.initialLineId)) {
        await selectLine(widget.initialLineId);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() { loading = false; error = 'Erreur de chargement.'; });
    }
  }

  Future<void> selectLine(int? id) async {
    setState(() { lineId = id; stopId = null; stops = []; loading = true; error = null; });
    try {
      final data = id == null ? <BusStop>[] : await repository.getStopsByLine(id);
      if (!mounted) return;
      setState(() { stops = data; loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { loading = false; error = 'Erreur de chargement des arrêts.'; });
    }
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> save() async {
    if (lineId == null || stopId == null) {
      message('Veuillez choisir une ligne et un arrêt.');
      return;
    }
    setState(() => saving = true);
    try {
      // Le repository vérifie aussi le délai dans une transaction SQLite.
      final allowed = await repository.canAddReport(lineId!);
      if (!mounted) return;
      if (!allowed) {
        message('Veuillez attendre 2 minutes entre deux signalements.');
        return;
      }
      await repository.addReport(Report(
        lineId: lineId!, stopId: stopId!, status: status,
        crowdLevel: crowd, createdAt: DateTime.now(),
      ));
      if (!mounted) return;
      message('Signalement enregistré.');
      Navigator.pop(context, true);
    } on StateError catch (e) {
      if (mounted) message(e.message.toString());
    } catch (e) {
      if (mounted) message('Erreur lors de l’enregistrement.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final disabled = loading || saving;
    return Scaffold(
      appBar: AppBar(title: const Text('Signaler un bus')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (loading) const LinearProgressIndicator(),
          if (error != null) Text(error!),
          const Text('Ligne'),
          DropdownButton<int>(
            isExpanded: true, value: lineId,
            hint: const Text('Choisir une ligne'),
            items: lines.where((l) => l.id != null).map((l) => DropdownMenuItem<int>(value: l.id, child: Text('${l.code} - ${l.name}'))).toList(),
            onChanged: disabled ? null : selectLine,
          ),
          const SizedBox(height: 16),
          const Text('Arrêt'),
          DropdownButton<int>(
            isExpanded: true, value: stopId,
            hint: const Text('Choisir un arrêt'),
            items: stops.where((s) => s.id != null).map((s) => DropdownMenuItem<int>(value: s.id, child: Text(s.name))).toList(),
            onChanged: disabled ? null : (v) => setState(() => stopId = v),
          ),
          const SizedBox(height: 16),
          const Text('État du bus'),
          DropdownButton<String>(
            isExpanded: true, value: status,
            items: ['PASSAGE', 'COMPLET', 'RETARD', 'PANNE'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: disabled ? null : (v) => setState(() => status = v!),
          ),
          const SizedBox(height: 16),
          const Text('Affluence (1 à 3)'),
          DropdownButton<int>(
            value: crowd,
            items: [1, 2, 3].map((n) => DropdownMenuItem(value: n, child: Text('$n'))).toList(),
            onChanged: disabled ? null : (v) => setState(() => crowd = v!),
          ),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: disabled ? null : save, child: const Text('Enregistrer')),
        ],
      ),
    );
  }
}
