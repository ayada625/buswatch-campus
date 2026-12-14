import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/bus_repository.dart';
import '../l10n/app_strings.dart';
import '../models/bus_line.dart';
import '../models/report.dart';
import '../theme/app_palette.dart';
import '../widgets/app_background.dart';
import '../widgets/app_route.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/report_tile.dart';
import '../widgets/status_badge.dart';
import '../widgets/ui_utils.dart';
import 'line_detail_screen.dart';

class _HistoryData {
  final List<BusLine> lines;
  final Map<int, String> stopNames;
  final List<Report> reports;
  _HistoryData(this.lines, this.stopNames, this.reports);
}

/// Historique de tous les signalements enregistrés dans SQLite, du plus
/// récent au plus ancien, regroupés par jour et filtrables par état.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.repository});

  final BusRepository? repository;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const _statuses = ['PASSAGE', 'COMPLET', 'RETARD', 'PANNE'];

  late final BusRepository _repo = widget.repository ?? BusRepository();
  late Future<_HistoryData> _future;
  String? _statusFilter; // null = tous

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_HistoryData> _load() async {
    final lines = await _repo.getAllLines();
    final stopNames = <int, String>{};
    for (final line in lines) {
      final lineId = line.id;
      if (lineId == null) continue;
      for (final stop in await _repo.getStopsByLine(lineId)) {
        final stopId = stop.id;
        if (stopId != null) stopNames[stopId] = stop.name;
      }
    }
    final reports = await _repo.getLatestReports(limit: 200);
    return _HistoryData(lines, stopNames, reports);
  }

  Future<void> _refresh() async {
    final f = _load();
    setState(() {
      _future = f;
    });
    try {
      await f;
    } catch (_) {}
  }

  static String _dayLabel(DateTime day, AppStrings tr) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return tr.today;
    if (diff == 1) return tr.yesterday;
    return DateFormat('dd/MM/yyyy').format(day);
  }

  /// Aplatit les signalements en une liste « en-tête de jour / signalement ».
  List<Object> _rows(List<Report> reports) {
    final rows = <Object>[];
    DateTime? currentDay;
    for (final r in reports) {
      final day = DateTime(
        r.createdAt.year,
        r.createdAt.month,
        r.createdAt.day,
      );
      if (day != currentDay) {
        currentDay = day;
        rows.add(day);
      }
      rows.add(r);
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(title: Text(context.tr.history)),
      body: FutureBuilder<_HistoryData>(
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
          return _buildList(snap.data!);
        },
      ),
    );
  }

  Widget _buildList(_HistoryData data) {
    final filtered = _statusFilter == null
        ? data.reports
        : data.reports
              .where((r) => r.status.toUpperCase() == _statusFilter)
              .toList();
    final rows = _rows(filtered);

    return Column(
      children: [
        _buildFilters(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              context.tr.reportCount(filtered.length),
              style: TextStyle(color: context.palette.textLow, fontSize: 13),
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refresh,
            color: context.palette.accent,
            backgroundColor: context.palette.menu,
            child: rows.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(40),
                        child: Column(
                          children: [
                            Icon(
                              Icons.history_toggle_off_rounded,
                              size: 48,
                              color: context.palette.textLow,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _statusFilter == null
                                  ? context.tr.emptyHistory
                                  : context.tr.emptyFilter,
                              style: TextStyle(color: context.palette.textLow),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                    itemCount: rows.length,
                    itemBuilder: (context, i) {
                      final row = rows[i];
                      if (row is DateTime) {
                        return FadeSlideIn(
                          index: i,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
                            child: Text(
                              _dayLabel(row, context.tr),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: context.palette.accent,
                              ),
                            ),
                          ),
                        );
                      }
                      return FadeSlideIn(
                        index: i,
                        child: _buildTile(data, row as Report),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: ChoiceChip(
              label: Text(context.tr.all),
              selected: _statusFilter == null,
              onSelected: (_) => setState(() => _statusFilter = null),
            ),
          ),
          for (final status in _statuses)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                avatar: Icon(
                  StatusBadge.iconFor(status),
                  size: 16,
                  color: _statusFilter == status
                      ? Colors.white
                      : StatusBadge.colorFor(status, context.palette),
                ),
                label: Text(context.tr.status(status)),
                selected: _statusFilter == status,
                showCheckmark: false,
                onSelected: (_) => setState(() => _statusFilter = status),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTile(_HistoryData data, Report r) {
    final line = data.lines.where((l) => l.id == r.lineId).firstOrNull;
    return ReportTile(
      report: r,
      lineCode: line?.code ?? '?',
      stopName: data.stopNames[r.stopId] ?? context.tr.unknownStop,
      lineColorHex: line?.colorHex,
      timeLabel: formatHm(r.createdAt),
      onTap: line == null
          ? null
          : () => Navigator.push(
              context,
              appRoute<void>(
                LineDetailScreen(line: line, repository: _repo),
              ),
            ),
    );
  }
}
