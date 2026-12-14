import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';

/// Pastille d'état d'un bus : PASSAGE, RETARD, COMPLET ou PANNE.
class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge({super.key, required this.status});

  static Color colorFor(String s, AppPalette palette) {
    switch (s.toUpperCase()) {
      case 'PASSAGE':
        return palette.success;
      case 'RETARD':
        return palette.warning;
      case 'COMPLET':
        return palette.violet;
      case 'PANNE':
        return palette.danger;
      default:
        return Colors.grey;
    }
  }

  static String labelFor(String s) {
    switch (s.toUpperCase()) {
      case 'PASSAGE':
        return 'Passage';
      case 'RETARD':
        return 'Retard';
      case 'COMPLET':
        return 'Complet';
      case 'PANNE':
        return 'Panne';
      default:
        return s;
    }
  }

  static IconData iconFor(String s) {
    switch (s.toUpperCase()) {
      case 'PASSAGE':
        return Icons.directions_bus_filled_rounded;
      case 'RETARD':
        return Icons.schedule_rounded;
      case 'COMPLET':
        return Icons.groups_rounded;
      case 'PANNE':
        return Icons.build_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = colorFor(status, context.palette);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconFor(status), size: 13, color: c),
          const SizedBox(width: 5),
          Text(
            labelFor(status),
            style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
