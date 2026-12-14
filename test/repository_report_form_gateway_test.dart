import 'package:flutter_test/flutter_test.dart';

import 'package:buswatch_campus/data/bus_repository.dart';
import 'package:buswatch_campus/models/bus_line.dart';
import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/screens/report_form_gateway.dart';
import 'package:buswatch_campus/screens/repository_report_form_gateway.dart';

/// Faux repository : surcharge les accès SQLite, sans base de données.
class _FakeRepository extends BusRepository {
  Report? lastReport;
  final inserted = <Report>[];

  @override
  Future<List<BusLine>> getAllLines() async => [
    BusLine(id: 1, name: 'Ligne 1'),
    BusLine(name: 'Sans id'),
    BusLine(id: 2, name: 'Ligne 2'),
  ];

  @override
  Future<List<BusStop>> getStopsByLine(int lineId) async => [
    BusStop(id: 10, lineId: lineId, name: 'A', stopOrder: 1, minsFromPrev: 0),
    BusStop(lineId: lineId, name: 'Sans id', stopOrder: 2, minsFromPrev: 3),
    BusStop(id: 12, lineId: lineId, name: 'C', stopOrder: 3, minsFromPrev: 4),
  ];

  @override
  Future<Report?> getLastReportForLine(int lineId) async => lastReport;

  @override
  Future<int> insertReport(Report report) async {
    inserted.add(report);
    return inserted.length;
  }
}

void main() {
  late _FakeRepository repository;
  late RepositoryReportFormGateway gateway;

  setUp(() {
    repository = _FakeRepository();
    gateway = RepositoryReportFormGateway(repository);
  });

  test('getLines : convertit les lignes et ignore celles sans id', () async {
    final lines = await gateway.getLines();

    expect(lines.map((l) => (l.id, l.name)), [(1, 'Ligne 1'), (2, 'Ligne 2')]);
  });

  test('getStopsForLine : convertit les arrêts et ignore ceux sans id', () async {
    final stops = await gateway.getStopsForLine(1);

    expect(stops.map((s) => (s.id, s.name)), [(10, 'A'), (12, 'C')]);
  });

  test('getLastReportForLine : aucun signalement -> null', () async {
    expect(await gateway.getLastReportForLine(1), isNull);
  });

  test('getLastReportForLine : renvoie createdAt pour l\'anti-spam', () async {
    final at = DateTime(2026, 1, 1, 12, 0);
    repository.lastReport = Report(
      lineId: 1,
      stopId: 10,
      status: 'PASSAGE',
      crowdLevel: 1,
      createdAt: at,
    );

    expect(await gateway.getLastReportForLine(1), at);
  });

  test('addReport : insère un Report avec le statut en texte', () async {
    final at = DateTime(2026, 1, 1, 12, 0);

    await gateway.addReport(
      ReportDraft(
        lineId: 1,
        stopId: 10,
        status: ReportStatus.panne,
        crowdLevel: 3,
        createdAt: at,
      ),
    );

    final report = repository.inserted.single;
    expect(report.id, isNull);
    expect(report.lineId, 1);
    expect(report.stopId, 10);
    expect(report.status, 'PANNE');
    expect(report.crowdLevel, 3);
    expect(report.createdAt, at);
  });
}
