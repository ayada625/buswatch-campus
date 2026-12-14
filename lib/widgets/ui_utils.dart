import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/bus_line.dart';

/// Petits outils d'affichage partagés par les écrans et les widgets.

/// Infos d'affichage d'une ligne, calculées à partir du modèle [BusLine]
/// (qui ne contient que `id` et `name`).
extension BusLineUi on BusLine {
  /// Numéro court de la ligne : "Ligne 1 : Gare — ..." -> "1".
  /// Si le nom ne suit pas ce format, on utilise l'id.
  String get code {
    final match = RegExp(r'^Ligne\s+(\w+)').firstMatch(name);
    return match?.group(1) ?? '${id ?? '?'}';
  }

  /// Couleur de la ligne (choisie dans une palette selon l'id).
  String get colorHex {
    const palette = ['#1E6BB8', '#2E9E5B', '#E8852B', '#8E44AD', '#D63B3B', '#16A2B8'];
    final index = ((id ?? 1) - 1) % palette.length;
    return palette[index < 0 ? 0 : index];
  }
}

/// Convertit "#RRGGBB" en [Color]. Couleur par défaut si le format est faux.
Color lineColor(String? hex) {
  final clean = (hex ?? '').replaceAll('#', '');
  final value = int.tryParse(clean, radix: 16);
  if (clean.length != 6 || value == null) return const Color(0xFF1E6BB8);
  return Color(0xFF000000 | value);
}

/// Heure au format 08:16.
String formatHm(DateTime t) => DateFormat('HH:mm').format(t);

/// Durée d'un compte à rebours : 102 secondes -> "1:42".
String formatCountdown(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// Temps écoulé en texte : "à l'instant", "il y a 5 min", "il y a 2 h"...
String relativeTime(
  DateTime t, {
  DateTime? now,
  AppStrings strings = const FrStrings(),
}) {
  final diff = (now ?? DateTime.now()).difference(t);
  if (diff.inMinutes < 1) return strings.justNow;
  if (diff.inMinutes < 60) return strings.minutesAgo(diff.inMinutes);
  if (diff.inHours < 24) return strings.hoursAgo(diff.inHours);
  return strings.daysAgo(diff.inDays);
}
