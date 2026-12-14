import 'package:material_ui/material_ui.dart';
import '../models/bus_line.dart';
import 'ui_utils.dart';

class LineCard extends StatelessWidget {
  final BusLine line;
  final int? stopCount;
  final VoidCallback onTap;
  const LineCard({super.key, required this.line, required this.onTap, this.stopCount});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: lineColor(line.colorHex),
          child: Text(
            line.code,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(line.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: stopCount == null ? null : Text('$stopCount arrêts'),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
