class Report {
  final int? id;
  final int lineId;
  final int stopId;
  final String status;
  final int crowdLevel;
  final DateTime createdAt;

  const Report({
    this.id,
    required this.lineId,
    required this.stopId,
    required this.status,
    required this.crowdLevel,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'line_id': lineId,
      'stop_id': stopId,
      'status': status,
      'crowd_level': crowdLevel,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Report.fromMap(Map<String, dynamic> map) {
    return Report(
      id: map['id'] as int?,
      lineId: map['line_id'] as int,
      stopId: map['stop_id'] as int,
      status: map['status'] as String,
      crowdLevel: map['crowd_level'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
