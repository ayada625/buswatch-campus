import '../data/bus_repository.dart';
import '../models/report.dart';
import 'report_form_gateway.dart';

/// Branche le formulaire de signalement sur le vrai [BusRepository] (SQLite).
class RepositoryReportFormGateway implements ReportFormGateway {
  RepositoryReportFormGateway([BusRepository? repository])
    : _repository = repository ?? BusRepository();

  final BusRepository _repository;

  /// Les lignes sans identifiant (jamais enregistrées) sont ignorées : elles
  /// ne peuvent pas être sélectionnées ni référencées par un signalement.
  @override
  Future<List<LineOption>> getLines() async {
    final lines = await _repository.getAllLines();
    return [
      for (final line in lines)
        if (line.id case final id?) LineOption(id: id, name: line.name),
    ];
  }

  /// Arrêts de la ligne dans l'ordre du trajet (tri fait par le repository).
  /// Les arrêts sans identifiant sont ignorés, comme pour les lignes.
  @override
  Future<List<StopOption>> getStopsForLine(int lineId) async {
    final stops = await _repository.getStopsByLine(lineId);
    return [
      for (final stop in stops)
        if (stop.id case final id?) StopOption(id: id, name: stop.name),
    ];
  }

  /// Date du dernier signalement de la ligne, utilisée par l'anti-spam.
  @override
  Future<DateTime?> getLastReportForLine(int lineId) async {
    final report = await _repository.getLastReportForLine(lineId);
    return report?.createdAt;
  }

  /// Le statut est stocké sous forme de texte (`PASSAGE`, `COMPLET`,
  /// `RETARD`, `PANNE`), comme le prévoit le modèle `Report`.
  @override
  Future<void> addReport(ReportDraft draft) async {
    await _repository.insertReport(
      Report(
        lineId: draft.lineId,
        stopId: draft.stopId,
        status: draft.status.label,
        crowdLevel: draft.crowdLevel,
        createdAt: draft.createdAt,
      ),
    );
  }
}
