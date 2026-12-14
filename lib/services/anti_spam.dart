/// Service anti-spam : limite la fréquence des signalements sur une ligne.
///
/// Le service est sans état et indépendant du stockage : l'appelant fournit
/// la date du dernier signalement de la ligne (par exemple récupérée depuis
/// SQLite via `BusRepository.getLastReportForLine(lineId)`), ou `null` s'il
/// n'y en a pas. Un nouveau signalement est refusé pendant [cooldown]
/// (2 minutes par défaut) après ce dernier signalement.
class AntiSpam {
  const AntiSpam({this.cooldown = const Duration(minutes: 2)});

  /// Délai minimal entre deux signalements sur la même ligne.
  final Duration cooldown;

  /// Temps restant avant de pouvoir signaler à nouveau.
  /// Retourne [Duration.zero] si l'envoi est déjà autorisé.
  Duration remaining(DateTime? lastReportAt, {DateTime? now}) {
    if (lastReportAt == null) return Duration.zero;

    final elapsed = (now ?? DateTime.now()).difference(lastReportAt);
    final left = cooldown - elapsed;
    return left.isNegative ? Duration.zero : left;
  }

  /// Vrai si un signalement est autorisé : aucun signalement précédent,
  /// ou délai écoulé (exactement 2 minutes suffisent).
  bool canReport(DateTime? lastReportAt, {DateTime? now}) =>
      remaining(lastReportAt, now: now) == Duration.zero;

  /// Nombre de secondes restantes avant un nouvel envoi, arrondi à la
  /// seconde supérieure. Vaut 0 si l'envoi est autorisé.
  int remainingSeconds(DateTime? lastReportAt, {DateTime? now}) {
    final left = remaining(lastReportAt, now: now);
    if (left == Duration.zero) return 0;
    return (left.inMilliseconds / 1000).ceil();
  }
}
