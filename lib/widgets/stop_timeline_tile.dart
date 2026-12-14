import 'package:material_ui/material_ui.dart';

enum StopState { passed, current, upcoming, unknown }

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
    final lineC = passed ? Colors.grey.shade400 : color;
    final dotC = passed ? Colors.grey.shade400 : (current ? const Color(0xFFE8852B) : color);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 48,
            child: Column(
              children: [
                Expanded(
                  child: Container(width: 3, color: isFirst ? Colors.transparent : lineC),
                ),
                current
                    ? Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: dotC, shape: BoxShape.circle),
                  child: const Icon(Icons.directions_bus, size: 16, color: Colors.white),
                )
                    : Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: dotC, width: 4),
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
                      fontWeight: current ? FontWeight.bold : FontWeight.w500,
                      color: passed ? Colors.grey : Colors.black87,
                    ),
                  ),
                  if (subtitle != null)
                    Text(subtitle!, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                ],
              ),
            ),
          ),
          if (trailing != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  trailing!,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: passed ? Colors.grey : (current ? dotC : Colors.black87),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
