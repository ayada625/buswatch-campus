import 'package:material_ui/material_ui.dart';
import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/eta_calculator.dart';
import '../widgets/crowd_indicator.dart';
import '../widgets/status_badge.dart';
import '../widgets/stop_timeline_tile.dart';
import '../widgets/ui_utils.dart';
import 'add_report_screen.dart';

/// Un signalement plus vieux que ça n'est plus considéré comme "récent".
/// Mettre Duration(days: 365) pour désactiver (utile pour la démo).
const Duration kReportMaxAge = Duration(minutes: 90);

class _DetailData {
  final List<BusStop> stops;
  final Report? report;
  final Map<int, DateTime> etas;
  _DetailData(this.stops, this.report, this.etas);
}

class LineDetailScreen extends StatefulWidget {
  final BusLine line;
  const LineDetailScreen({super.key, required this.line});

  @override
  State<LineDetailScreen> createState() => _LineDetailScreenState();
}

class _LineDetailScreenState extends State<LineDetailScreen> {
  final _repo = BusRepository();
  late Future<_DetailData> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadData();
  }

  Future<_DetailData> _loadData() async {
    final stops = [...await _repo.getStopsByLine(widget.line.id!)]
      ..sort((a, b) => a.stopOrder.compareTo(b.stopOrder));

    var report = await _repo.getLastReportForLine(widget.line.id!);
    if (report != null) {
      final tooOld = DateTime.now().difference(report.createdAt) > kReportMaxAge;
      final unknownStop = !stops.any((s) => s.id == report!.stopId);
      if (tooOld || unknownStop) report = null;
    }

    final etas = report == null ? <int, DateTime>{} : EtaCalculator.compute(stops, report);
    return _DetailData(stops, report, etas);
  }

  Future<void> _refresh() async {
    final f = _loadData();
    setState(() => _future = f);
    try {
      await f;
    } catch (_) {}
  }

  Future<void> _openReportForm() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddReportScreen(lineId: widget.line.id)),
    );
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final color = lineColor(widget.line.colorHex);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: color,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ligne ${widget.line.code}', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(widget.line.name, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openReportForm,
        icon: const Icon(Icons.add_circle_outline),
        label: const Text('Signaler un bus'),
      ),
      body: FutureBuilder<_DetailData>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 8),
                  const Text('Erreur de chargement'),
                  TextButton(onPressed: _refresh, child: const Text('Réessayer')),
                ],
              ),
            );
          }
          final d = snap.data!;
          if (d.stops.isEmpty) {
            return const Center(child: Text('Aucun arrêt pour cette ligne'));
          }

          final reportedStop =
          d.report == null ? null : d.stops.firstWhere((s) => s.id == d.report!.stopId);

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 90),
              itemCount: d.stops.length + 1,
              itemBuilder: (context, i) {
                if (i == 0) return _NextBusCard(data: d, reportedStop: reportedStop);

                final stop = d.stops[i - 1];
                final isFirst = i - 1 == 0;
                final isLast = i - 1 == d.stops.length - 1;

                StopState state = StopState.unknown;
                String? trailing;
                String? subtitle;

                if (reportedStop != null) {
                  if (stop.stopOrder < reportedStop.stopOrder) {
                    state = StopState.passed;
                    trailing = 'Passé';
                  } else if (stop.id == reportedStop.id) {
                    state = StopState.current;
                    trailing = formatHm(d.report!.createdAt);
                    subtitle = 'Bus signalé ici';
                  } else {
                    state = StopState.upcoming;
                    final eta = d.etas[stop.id];
                    if (eta != null) trailing = 'ETA ${formatHm(eta)}';
                    subtitle = '+${stop.minsFromPrev} min depuis l\'arrêt précédent';
                  }
                }

                return Card(
                  margin: EdgeInsets.zero,
                  elevation: 0,
                  color: Colors.transparent,
                  child: StopTimelineTile(
                    name: stop.name,
                    state: state,
                    color: color,
                    trailing: trailing,
                    subtitle: subtitle,
                    isFirst: isFirst,
                    isLast: isLast,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _NextBusCard extends StatelessWidget {
  final _DetailData data;
  final BusStop? reportedStop;
  const _NextBusCard({required this.data, required this.reportedStop});

  @override
  Widget build(BuildContext context) {
    final r = data.report;

    // Aucun signalement récent
    if (r == null || reportedStop == null) {
      return const Card(
        margin: EdgeInsets.fromLTRB(12, 12, 12, 8),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: Colors.grey, size: 32),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Aucun signalement récent pour cette ligne',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('Soyez le premier à signaler un bus !',
                        style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final next = data.stops.where((s) => s.stopOrder > reportedStop!.stopOrder).firstOrNull;
    final nextEta = next == null ? null : data.etas[next.id];
    final isTerminus = next == null;

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.directions_bus, color: Color(0xFFE8852B)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Bus vu à ${reportedStop!.name}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${formatHm(r.createdAt)} • ${relativeTime(r.createdAt)}',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusBadge(status: r.status),
                CrowdIndicator(level: r.crowdLevel),
              ],
            ),
            const Divider(height: 24),
            if (isTerminus)
              const Text('Le bus est au terminus.', style: TextStyle(fontWeight: FontWeight.w600))
            else
              Text(
                nextEta == null
                    ? 'Prochain arrêt : ${next.name}'
                    : 'Prochain arrêt : ${next.name} • ETA ${formatHm(nextEta)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            if (r.status.toUpperCase() == 'PANNE')
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  '⚠ Bus signalé en panne : les heures affichées sont indicatives.',
                  style: TextStyle(color: Color(0xFFD63B3B)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
