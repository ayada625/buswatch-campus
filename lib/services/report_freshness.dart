import '../models/report.dart';

/// Durée de validité d'un signalement. Passé ce délai, il ne sert plus au
/// calcul de l'ETA et n'est plus affiché comme « récent » (il reste visible
/// dans l'historique et compté dans les statistiques).
const Duration kReportMaxAge = Duration(minutes: 30);

/// Vrai tant que [report] n'est pas périmé (30 minutes pile comprises).
bool isReportRecent(Report report, {DateTime? now}) =>
    (now ?? DateTime.now()).difference(report.createdAt) <= kReportMaxAge;
