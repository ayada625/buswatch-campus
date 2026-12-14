import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../theme/app_theme.dart';
import 'bus_mark.dart';
import 'pulse.dart';

enum StopState { passed, current, upcoming, unknown }

/// Un arrêt dans la frise du parcours d'une ligne.
class StopTimelineTile extends StatelessWidget {
  final String name;
  final StopState state;
  final String? trailing; // ex: "ETA 08:16"
  final String? subtitle;
  final bool isFirst;
  final bool isLast;
  final Color color; // couleur de la ligne

  const StopTimelineTile({
    super.key,
    required this.name,
    required this.state,
    required this.color,
    this.trailing,
    this.subtitle,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final passed = state == StopState.passed;
    final current = state == StopState.current;
    final palette = context.palette;
    final dim = palette.text.withValues(alpha: 0.30);
    final lineC = passed ? dim : color.withValues(alpha: 0.9);
    final dotC = passed ? dim : (current ? AppColors.amber : color);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 52,
            child: Column(
              children: [
                Expanded(
                  child: Container(width: 3, color: isFirst ? Colors.transparent : lineC),
                ),
                current
                    ? Pulse(
                        color: AppColors.amber,
                        size: 44,
                        child: const BusLogoTile(size: 32, color: AppColors.amber),
                      )
                    : Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: palette.background[1],
                          shape: BoxShape.circle,
                          border: Border.all(color: dotC, width: 4),
                          boxShadow: passed
                              ? null
                              : [BoxShadow(color: dotC.withValues(alpha: 0.6), blurRadius: 10)],
                        ),
                      ),
                Expanded(
                  child: Container(width: 3, color: isLast ? Colors.transparent : lineC),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: current ? FontWeight.w800 : FontWeight.w600,
                      color: passed ? palette.textLow : palette.text,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: TextStyle(fontSize: 12, color: palette.textLow),
                    ),
                ],
              ),
            ),
          ),
          if (trailing != null)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: passed
                        ? Colors.transparent
                        : (current ? AppColors.amber : color).withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    trailing!,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: passed
                          ? palette.textLow
                          : (current ? palette.amber : palette.text),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
