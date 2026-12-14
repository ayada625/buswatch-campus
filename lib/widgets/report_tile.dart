import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/report.dart';
import '../theme/app_palette.dart';
import '../theme/app_theme.dart';
import 'bus_mark.dart';
import 'crowd_indicator.dart';
import 'glass_card.dart';
import 'status_badge.dart';
import 'ui_utils.dart';

/// Carte d'un signalement (accueil et historique).
class ReportTile extends StatelessWidget {
  final Report report;
  final String lineCode;
  final String stopName;
  final String? lineColorHex;
  final VoidCallback? onTap;

  /// Texte d'heure à droite ; par défaut « il y a 5 min ».
  final String? timeLabel;

  const ReportTile({
    super.key,
    required this.report,
    required this.lineCode,
    required this.stopName,
    this.lineColorHex,
    this.onTap,
    this.timeLabel,
  });

  @override
  Widget build(BuildContext context) {
    final color = lineColorHex == null ? AppColors.electric : lineColor(lineColorHex!);
    return GlassCard(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.all(12),
      glow: color,
      radius: 22,
      onTap: onTap,
      child: Row(
        children: [
          BusLogoTile(size: 46, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$lineCode • ${context.tr.stopName(stopName)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge(status: report.status),
                    CrowdIndicator(level: report.crowdLevel),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            timeLabel ?? relativeTime(report.createdAt, strings: context.tr),
            style: TextStyle(fontSize: 12, color: context.palette.textLow),
          ),
        ],
      ),
    );
  }
}
