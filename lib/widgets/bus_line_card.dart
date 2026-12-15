import 'package:flutter/material.dart';
import '../models/bus_line.dart';

class BusLineCard extends StatelessWidget {
  final BusLine line;
  final int stopCount;
  final VoidCallback onTap;

  const BusLineCard({
    super.key,
    required this.line,
    required this.stopCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hex = int.tryParse(line.colorHex.replaceFirst('#', 'FF'), radix: 16);
    final color = hex == null ? Colors.blue : Color(hex);
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: Text(line.code, style: const TextStyle(color: Colors.white)),
        ),
        title: Text(line.name),
        subtitle: Text('$stopCount arrêts principaux'),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
