import 'package:material_ui/material_ui.dart';
import '../models/report.dart';
import 'crowd_indicator.dart';
import 'status_badge.dart';
import 'ui_utils.dart';

class ReportTile extends StatelessWidget {
  final Report report;
  final String lineCode;
  final String stopName;
  final String? lineColorHex;
  final VoidCallback? onTap;

  const ReportTile({
    super.key,
    required this.report,
    required this.lineCode,
    required this.stopName,
    this.lineColorHex,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: lineColorHex == null ? Colors.blueGrey : lineColor(lineColorHex!),
          child: const Icon(Icons.directions_bus, color: Colors.white, size: 20),
        ),
        title: Text('$lineCode • $stopName', style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Wrap(
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusBadge(status: report.status),
              CrowdIndicator(level: report.crowdLevel),
            ],
          ),
        ),
        trailing: Text(
          relativeTime(report.createdAt),
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ),
    );
  }
}
