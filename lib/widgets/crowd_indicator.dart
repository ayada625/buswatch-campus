import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';

/// Indicateur d'affluence (1 à 3) : trois barres qui se remplissent avec une
/// petite animation, suivies du libellé.
class CrowdIndicator extends StatelessWidget {
  final int level; // 1..3
  const CrowdIndicator({super.key, required this.level});

  static const _labels = {1: 'Faible', 2: 'Moyenne', 3: 'Élevée'};

  Color _colorIn(AppPalette palette) {
    switch (level) {
      case 1:
        return palette.success;
      case 2:
        return palette.warning;
      default:
        return palette.danger;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = _colorIn(palette);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutBack,
      builder: (context, grow, _) => Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 1; i <= 3; i++)
            Container(
              width: 6,
              height: (8.0 + i * 3) * grow.clamp(0.0, 1.2),
              margin: const EdgeInsets.only(right: 2),
              decoration: BoxDecoration(
                color: i <= level ? color : palette.text.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          const SizedBox(width: 4),
          Text(
            _labels[level] ?? '?',
            style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
