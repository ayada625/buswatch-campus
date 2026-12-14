class Report {
  final int? id;
  final int lineId;
  final int stopId;
  final String status;     // PASSAGE, COMPLET, RETARD, PANNE
  final int crowdLevel;    // 1 = Faible, 2 = Moyen, 3 = Élevé
  final DateTime createdAt;

  Report({this.id, required this.lineId, required this.stopId,
    required this.status, required this.crowdLevel, required this.createdAt});

  Map<String, dynamic> toMap() => {
    'id': id,
    'line_id': lineId,
    'stop_id': stopId,
    'status': status,
    'crowd_level': crowdLevel,
    'created_at': createdAt.toIso8601String(),
  };

  factory Report.fromMap(Map<String, dynamic> m) => Report(
    id: m['id'] as int?,
    lineId: m['line_id'] as int,
    stopId: m['stop_id'] as int,
    status: m['status'] as String,
    crowdLevel: m['crowd_level'] as int,
    createdAt: DateTime.parse(m['created_at'] as String),
  );
}