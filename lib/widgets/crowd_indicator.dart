import 'package:material_ui/material_ui.dart';

class CrowdIndicator extends StatelessWidget {
  final int level; // 1..3
  const CrowdIndicator({super.key, required this.level});

  static const _labels = {1: 'Faible', 2: 'Moyenne', 3: 'Élevée'};

  Color get _color {
    switch (level) {
      case 1:
        return const Color(0xFF2E9E5B);
      case 2:
        return const Color(0xFFEF8A17);
      default:
        return const Color(0xFFD63B3B);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 3; i++)
          Container(
            width: 6,
            height: 8.0 + i * 3,
            margin: const EdgeInsets.only(right: 2),
            decoration: BoxDecoration(
              color: i <= level ? _color : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        const SizedBox(width: 4),
        Text(
          _labels[level] ?? '?',
          style: TextStyle(fontSize: 12, color: _color, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
