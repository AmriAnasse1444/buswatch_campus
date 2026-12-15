import 'package:flutter/material.dart';
import '../models/bus_stop.dart';

class StopTile extends StatelessWidget {
  final BusStop stop;
  final String description;
  final bool current;
  final bool passed;

  const StopTile({
    super.key,
    required this.stop,
    required this.description,
    this.current = false,
    this.passed = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = current
        ? Colors.green
        : passed ? Colors.grey : Colors.blue;
    final icon = current
        ? Icons.directions_bus
        : passed ? Icons.check : Icons.location_on;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(stop.name),
        subtitle: Text(description),
        trailing: Text('${stop.stopOrder}'),
      ),
    );
  }
}
