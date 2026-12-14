class BusLine {
  final int? id;
  final String name;

  BusLine({this.id, required this.name});

  Map<String, dynamic> toMap() => {'id': id, 'name': name};

  factory BusLine.fromMap(Map<String, dynamic> m) =>
      BusLine(id: m['id'] as int?, name: m['name'] as String);
}