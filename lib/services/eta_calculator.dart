/// Vue minimale d'un arrêt, telle que nécessaire au calcul de l'ETA.
///
/// Interface TEMPORAIRE : le modèle `BusStop` du membre 2 pourra
/// l'implémenter (`implements EtaStop`) ou être adapté, sans changer
/// [EtaCalculator].
abstract interface class EtaStop {
  /// Identifiant de l'arrêt.
  int get id;

  /// Durée de trajet, en minutes, depuis l'arrêt précédent de la ligne.
  int get minsFromPrev;
}

/// Vue minimale d'un signalement, telle que nécessaire au calcul de l'ETA.
///
/// Interface TEMPORAIRE : le modèle `Report` du membre 2 pourra
/// l'implémenter ou être adapté.
abstract interface class EtaReport {
  /// Identifiant de l'arrêt où le bus a été signalé.
  int get stopId;

  /// Date et heure du signalement.
  DateTime get reportedAt;
}

/// Calcule les heures estimées d'arrivée (ETA) aux arrêts suivant
/// l'arrêt du dernier signalement. Sans état et sans accès au stockage.
class EtaCalculator {
  const EtaCalculator();

  /// Retourne `arrêt -> heure estimée` pour chaque arrêt situé APRÈS
  /// l'arrêt signalé.
  ///
  /// - [stops] : arrêts de la ligne, dans l'ordre du parcours.
  /// - [report] : dernier signalement (arrêt + heure).
  ///
  /// L'ETA d'un arrêt est l'heure du signalement plus la somme cumulée des
  /// `minsFromPrev` de tous les arrêts situés entre l'arrêt signalé
  /// (exclu) et cet arrêt (inclus). L'arrêt signalé et les arrêts déjà
  /// dépassés n'ont pas d'ETA. Si la liste est vide ou si l'arrêt signalé
  /// n'en fait pas partie, le résultat est vide. L'ordre d'insertion de la
  /// map suit l'ordre du parcours.
  Map<int, DateTime> compute(List<EtaStop> stops, EtaReport report) {
    final reportedIndex = stops.indexWhere((s) => s.id == report.stopId);
    if (reportedIndex == -1) return {};

    final etas = <int, DateTime>{};
    var elapsed = Duration.zero;
    for (var i = reportedIndex + 1; i < stops.length; i++) {
      elapsed += Duration(minutes: stops[i].minsFromPrev);
      etas[stops[i].id] = report.reportedAt.add(elapsed);
    }
    return etas;
  }
}
