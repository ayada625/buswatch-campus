import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/bus_repository.dart';
import '../l10n/app_strings.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/eta_calculator.dart';
import '../services/report_freshness.dart';
import '../theme/app_palette.dart';
import '../theme/app_theme.dart';
import '../widgets/app_background.dart';
import '../widgets/app_route.dart';
import '../widgets/crowd_indicator.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/glass_card.dart';
import '../widgets/glow_button.dart';
import '../widgets/line_card.dart';
import '../widgets/pulse.dart';
import '../widgets/status_badge.dart';
import '../widgets/stop_timeline_tile.dart';
import '../widgets/ui_utils.dart';
import 'add_report_screen.dart';
import 'map_screen.dart';

class _DetailData {
  final List<BusStop> stops;
  final Report? report;
  final Map<int, DateTime> etas;
  _DetailData(this.stops, this.report, this.etas);
}

class LineDetailScreen extends StatefulWidget {
  final BusLine line;
  final BusRepository? repository;
  const LineDetailScreen({super.key, required this.line, this.repository});

  @override
  State<LineDetailScreen> createState() => _LineDetailScreenState();
}

class _LineDetailScreenState extends State<LineDetailScreen> {
  late final BusRepository _repo = widget.repository ?? BusRepository();
  late Future<_DetailData> _future;

  /// Recharge l'écran au moment où le signalement affiché expire.
  Timer? _expiry;

  @override
  void initState() {
    super.initState();
    _future = _loadData();
  }

  @override
  void dispose() {
    _expiry?.cancel();
    super.dispose();
  }

  Future<_DetailData> _loadData() async {
    final stops = [...await _repo.getStopsByLine(widget.line.id!)]
      ..sort((a, b) => a.stopOrder.compareTo(b.stopOrder));

    var report = await _repo.getLastReportForLine(widget.line.id!);
    if (report != null) {
      final unknownStop = !stops.any((s) => s.id == report!.stopId);
      if (!isReportRecent(report) || unknownStop) report = null;
    }

    _expiry?.cancel();
    if (report != null && mounted) {
      final left = report.createdAt
          .add(kReportMaxAge)
          .difference(DateTime.now());
      _expiry = Timer(left + const Duration(seconds: 1), _refresh);
    }

    final etas = report == null
        ? <int, DateTime>{}
        : EtaCalculator.compute(stops, report);
    return _DetailData(stops, report, etas);
  }

  Future<void> _refresh() async {
    final f = _loadData();
    setState(() {
      _future = f;
    });
    try {
      await f;
    } catch (_) {}
  }

  Future<void> _openReportForm() async {
    await Navigator.push(
      context,
      appRoute<bool>(AddReportScreen(lineId: widget.line.id)),
    );
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final color = lineColor(widget.line.colorHex);
    return GradientScaffold(
      appBar: AppBar(
        titleSpacing: 0,
        actions: [
          IconButton(
            tooltip: context.tr.map,
            icon: const Icon(Icons.map_rounded),
            onPressed: () => Navigator.push(
              context,
              appRoute<void>(
                MapScreen(repository: _repo, lineId: widget.line.id),
              ),
            ),
          ),
        ],
        title: Row(
          children: [
            LineBadge(
              code: widget.line.code,
              color: color,
              size: 40,
              heroTag: 'line-badge-${widget.line.id}',
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr.lineTitle(widget.line.code),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    context.tr.lineName(widget.line.name),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: context.palette.textMid),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: GlowButton(
        label: context.tr.reportBus,
        icon: Icons.add_location_alt_rounded,
        onPressed: _openReportForm,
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
                  Icon(
                    Icons.error_outline_rounded,
                    size: 48,
                    color: context.palette.danger,
                  ),
                  const SizedBox(height: 8),
                  Text(context.tr.loadError),
                  TextButton(
                    onPressed: _refresh,
                    child: Text(context.tr.retry),
                  ),
                ],
              ),
            );
          }
          final d = snap.data!;
          if (d.stops.isEmpty) {
            return Center(child: Text(context.tr.noStops));
          }

          final reportedStop = d.report == null
              ? null
              : d.stops.firstWhere((s) => s.id == d.report!.stopId);

          return RefreshIndicator(
            onRefresh: _refresh,
            color: context.palette.accent,
            backgroundColor: context.palette.menu,
            child: ListView.builder(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.only(bottom: 110),
              itemCount: d.stops.length + 1,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return FadeSlideIn(
                    child: _NextBusCard(
                      data: d,
                      reportedStop: reportedStop,
                      color: color,
                    ),
                  );
                }

                final stop = d.stops[i - 1];
                final isFirst = i - 1 == 0;
                final isLast = i - 1 == d.stops.length - 1;

                StopState state = StopState.unknown;
                String? trailing;
                String? subtitle;

                if (reportedStop != null) {
                  if (stop.stopOrder < reportedStop.stopOrder) {
                    state = StopState.passed;
                    trailing = context.tr.passed;
                  } else if (stop.id == reportedStop.id) {
                    state = StopState.current;
                    trailing = formatHm(d.report!.createdAt);
                    subtitle = context.tr.seenHere;
                  } else {
                    state = StopState.upcoming;
                    final eta = d.etas[stop.id];
                    if (eta != null) {
                      trailing = context.tr.eta(formatHm(eta));
                    }
                    subtitle = context.tr.minutesFromPrevious(
                      stop.minsFromPrev,
                    );
                  }
                }

                return FadeSlideIn(
                  index: i,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: StopTimelineTile(
                      name: context.tr.stopName(stop.name),
                      state: state,
                      color: color,
                      trailing: trailing,
                      subtitle: subtitle,
                      isFirst: isFirst,
                      isLast: isLast,
                    ),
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
  final Color color;
  const _NextBusCard({
    required this.data,
    required this.reportedStop,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final r = data.report;

    // Aucun signalement récent
    if (r == null || reportedStop == null) {
      return GlassCard(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            Icon(
              Icons.info_outline_rounded,
              color: context.palette.accent,
              size: 34,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr.noRecentReportLine,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.tr.beFirst,
                    style: TextStyle(color: context.palette.textMid),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final next = data.stops
        .where((s) => s.stopOrder > reportedStop!.stopOrder)
        .firstOrNull;
    final nextEta = next == null ? null : data.etas[next.id];
    final isTerminus = next == null;

    return GlassCard(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      glow: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Pulse(
                color: context.palette.success,
                size: 26,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.palette.success,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                context.tr.live,
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w800,
                  color: context.palette.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            context.tr.busSeenAt(context.tr.stopName(reportedStop!.name)),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            '${formatHm(r.createdAt)} • '
            '${relativeTime(r.createdAt, strings: context.tr)}',
            style: TextStyle(color: context.palette.textMid),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusBadge(status: r.status),
              CrowdIndicator(level: r.crowdLevel),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1),
          ),
          if (isTerminus)
            Text(
              context.tr.atTerminus,
              style: const TextStyle(fontWeight: FontWeight.w700),
            )
          else
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr.nextStop(context.tr.stopName(next.name)),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                if (nextEta != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.electric.withValues(alpha: 0.30),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: context.palette.accent.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Text(
                      context.tr.eta(formatHm(nextEta)),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
          if (r.status.toUpperCase() == 'PANNE')
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                context.tr.brokenWarning,
                style: TextStyle(color: context.palette.danger),
              ),
            ),
        ],
      ),
    );
  }
}
