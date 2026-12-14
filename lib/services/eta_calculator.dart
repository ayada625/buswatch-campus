import '../models/bus_stop.dart';
import '../models/report.dart';

/// Calcule les heures estimées d'arrivée (ETA) aux arrêts suivant l'arrêt
/// du dernier signalement. Sans état et sans accès au stockage.
abstract final class EtaCalculator {
  /// Retourne `id de l'arrêt -> heure estimée` pour chaque arrêt situé APRÈS
  /// l'arrêt signalé.
  ///
  /// - [stops] : arrêts de la ligne ; ils sont triés par `stopOrder`, quel
  ///   que soit l'ordre reçu.
  /// - [report] : dernier signalement de la ligne.
  ///
  /// L'ETA d'un arrêt est `report.createdAt` plus la somme cumulée des
  /// `minsFromPrev` des arrêts situés entre l'arrêt signalé (exclu) et cet
  /// arrêt (inclus). L'arrêt signalé et les arrêts déjà dépassés n'ont pas
  /// d'ETA.
  ///
  /// Cas particuliers :
  /// - liste vide, ou arrêt signalé absent de la liste : map vide ;
  /// - arrêt dont l'`id` est null : il ne peut pas servir de clé, donc il
  ///   n'apparaît pas dans le résultat, mais sa durée reste comptée dans le
  ///   cumul pour ne pas fausser les arrêts suivants.
  static Map<int, DateTime> compute(List<BusStop> stops, Report report) {
    final ordered = [...stops]
      ..sort((a, b) => a.stopOrder.compareTo(b.stopOrder));

    final reportedIndex = ordered.indexWhere((s) {
      final id = s.id;
      return id != null && id == report.stopId;
    });
    if (reportedIndex == -1) return {};

    final etas = <int, DateTime>{};
    var elapsed = Duration.zero;
    for (var i = reportedIndex + 1; i < ordered.length; i++) {
      final stop = ordered[i];
      elapsed += Duration(minutes: stop.minsFromPrev);

      final id = stop.id;
      if (id == null) continue;
      etas[id] = report.createdAt.add(elapsed);
    }
    return etas;
  }
}
