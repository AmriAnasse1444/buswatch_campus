import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/report.dart';

class ReportCard extends StatelessWidget {
  final Report report;
  final String lineCode;
  final String stopName;

  const ReportCard({
    super.key,
    required this.report,
    required this.lineCode,
    required this.stopName,
  });

  @override
  Widget build(BuildContext context) {
    final colors = {
      'PASSAGE': Colors.green,
      'COMPLET': Colors.orange,
      'RETARD': Colors.deepOrange,
      'PANNE': Colors.red,
    };
    final time = DateFormat('dd/MM HH:mm').format(report.createdAt.toLocal());

    return Card(
      child: ListTile(
        leading: Icon(Icons.directions_bus, color: colors[report.status]),
        title: Text('$lineCode - ${report.status}'),
        subtitle: Text(
          '$stopName\n'
          'Affluence : ${report.crowdLevel}/3\n'
          'Signalé le $time',
        ),
        isThreeLine: true,
      ),
    );
  }
}
