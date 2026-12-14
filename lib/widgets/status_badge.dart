import 'package:material_ui/material_ui.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge({super.key, required this.status});

  static Color colorFor(String s) {
    switch (s.toUpperCase()) {
      case 'PASSAGE':
        return const Color(0xFF2E9E5B);
      case 'RETARD':
        return const Color(0xFFEF8A17);
      case 'COMPLET':
        return const Color(0xFF5B5BD6);
      case 'PANNE':
        return const Color(0xFFD63B3B);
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

  @override
  Widget build(BuildContext context) {
    final c = colorFor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.5)),
      ),
      child: Text(
        labelFor(status),
        style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}
