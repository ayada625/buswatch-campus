/// Accès aux données dont a besoin le formulaire de signalement.
///
/// FICHIER TEMPORAIRE : il isole les types et les données de test en
/// attendant les modèles et le `BusRepository` du membre 2. À l'intégration,
/// on remplace [ReportFormGateway] par un adaptateur autour du repository
/// (ou on injecte directement le repository) et on supprime
/// [InMemoryReportFormGateway]. [AddReportScreen] n'a pas à changer.
library;

/// État d'un bus signalé.
enum ReportStatus {
  passage('PASSAGE'),
  complet('COMPLET'),
  retard('RETARD'),
  panne('PANNE');

  const ReportStatus(this.label);

  final String label;
}

/// Ligne proposée dans le formulaire (équivalent temporaire de `BusLine`).
class LineOption {
  const LineOption({required this.id, required this.name});

  final int id;
  final String name;
}

/// Arrêt proposé dans le formulaire (équivalent temporaire de `BusStop`).
class StopOption {
  const StopOption({required this.id, required this.name});

  final int id;
  final String name;
}

/// Signalement saisi, prêt à être enregistré (équivalent temporaire de
/// `Report`).
class ReportDraft {
  const ReportDraft({
    required this.lineId,
    required this.stopId,
    required this.status,
    required this.crowdLevel,
    required this.createdAt,
  });

  final int lineId;
  final int stopId;
  final ReportStatus status;

  /// Affluence : 1 (faible), 2 (moyenne) ou 3 (élevée).
  final int crowdLevel;
  final DateTime createdAt;
}

/// Contrat entre le formulaire et la couche de données.
abstract interface class ReportFormGateway {
  /// Toutes les lignes disponibles.
  Future<List<LineOption>> getLines();

  /// Les arrêts de [lineId], dans l'ordre du parcours.
  Future<List<StopOption>> getStopsForLine(int lineId);

  /// Date du dernier signalement de [lineId], ou null s'il n'y en a pas
  /// (correspond à `BusRepository.getLastReportForLine(int lineId)`).
  Future<DateTime?> getLastReportForLine(int lineId);

  /// Enregistre le signalement. Lève une exception en cas d'échec.
  Future<void> addReport(ReportDraft report);
}

/// Implémentation temporaire en mémoire, avec quelques lignes fictives.
class InMemoryReportFormGateway implements ReportFormGateway {
  InMemoryReportFormGateway({this.latency = Duration.zero});

  /// Délai artificiel pour simuler l'accès à une base de données.
  final Duration latency;

  static const _lines = [
    LineOption(id: 1, name: 'Ligne 1 · Campus – Centre-ville'),
    LineOption(id: 2, name: 'Ligne 2 · Gare – Campus'),
  ];

  static const _stopsByLine = {
    1: [
      StopOption(id: 101, name: 'Campus Nord'),
      StopOption(id: 102, name: 'Bibliothèque'),
      StopOption(id: 103, name: 'Place de la Mairie'),
      StopOption(id: 104, name: 'Centre-ville'),
    ],
    2: [
      StopOption(id: 201, name: 'Gare'),
      StopOption(id: 202, name: 'Résidence universitaire'),
      StopOption(id: 203, name: 'Campus Sud'),
    ],
  };

  final Map<int, DateTime> _lastReportByLine = {};

  /// Signalements enregistrés pendant la session (perdus au redémarrage).
  final List<ReportDraft> reports = [];

  @override
  Future<List<LineOption>> getLines() async {
    await Future<void>.delayed(latency);
    return _lines;
  }

  @override
  Future<List<StopOption>> getStopsForLine(int lineId) async {
    await Future<void>.delayed(latency);
    return _stopsByLine[lineId] ?? const [];
  }

  @override
  Future<DateTime?> getLastReportForLine(int lineId) async {
    await Future<void>.delayed(latency);
    return _lastReportByLine[lineId];
  }

  @override
  Future<void> addReport(ReportDraft report) async {
    await Future<void>.delayed(latency);
    reports.add(report);
    _lastReportByLine[report.lineId] = report.createdAt;
  }
}
