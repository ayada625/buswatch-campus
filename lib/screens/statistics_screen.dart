import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../data/bus_repository.dart';
import '../l10n/app_strings.dart';
import '../theme/app_palette.dart';
import '../widgets/app_background.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/glass_card.dart';
import '../widgets/pressable.dart';
import '../widgets/status_badge.dart';

/// Répartition de tous les signalements enregistrés par état (camembert).
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key, this.repository});

  final BusRepository? repository;

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  /// Ordre fixe : chaque état garde toujours la même couleur.
  static const _statuses = ['PASSAGE', 'COMPLET', 'RETARD', 'PANNE'];

  late final BusRepository _repo = widget.repository ?? BusRepository();
  late Future<Map<String, int>> _future;

  /// État mis en avant (touché sur le graphique ou dans la légende).
  String? _selected;

  @override
  void initState() {
    super.initState();
    _future = _repo.getStatusCounts();
  }

  Future<void> _refresh() async {
    final f = _repo.getStatusCounts();
    setState(() {
      _future = f;
    });
    try {
      await f;
    } catch (_) {}
  }

  void _select(String status) {
    setState(() => _selected = _selected == status ? null : status);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GradientScaffold(
      appBar: AppBar(title: Text(context.tr.statistics)),
      body: FutureBuilder<Map<String, int>>(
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
                    color: palette.danger,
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
          return RefreshIndicator(
            onRefresh: _refresh,
            color: palette.accent,
            backgroundColor: palette.menu,
            child: ListView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: _content(context, snap.data!),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _content(BuildContext context, Map<String, int> counts) {
    final palette = context.palette;
    final values = [for (final s in _statuses) counts[s] ?? 0];
    final total = values.fold(0, (sum, v) => sum + v);

    if (total == 0) {
      return [
        Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(
                Icons.pie_chart_outline_rounded,
                size: 48,
                color: palette.textLow,
              ),
              const SizedBox(height: 10),
              Text(
                context.tr.noReportYet,
                style: TextStyle(color: palette.textLow),
              ),
            ],
          ),
        ),
      ];
    }

    int percent(int value) => (value * 100 / total).round();

    final selectedIndex = _selected == null
        ? -1
        : _statuses.indexOf(_selected!);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return [
      FadeSlideIn(
        child: GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr.statesBreakdown,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                context.tr.allReports,
                style: TextStyle(fontSize: 12, color: palette.textLow),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 240,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    _Center(
                      value: selectedIndex < 0
                          ? '$total'
                          : '${percent(values[selectedIndex])} %',
                      label: selectedIndex < 0
                          ? context.tr.reportNoun(total)
                          : context.tr.status(_statuses[selectedIndex]),
                    ),
                    PieChart(
                      PieChartData(
                        startDegreeOffset: -90,
                        sectionsSpace: 2,
                        centerSpaceRadius: 68,
                        pieTouchData: PieTouchData(
                          touchCallback: (event, response) {
                            if (event is! FlTapUpEvent) return;
                            final i =
                                response?.touchedSection?.touchedSectionIndex;
                            if (i == null || i < 0) return;
                            // Les états à zéro n'ont pas de part.
                            final shown = [
                              for (var j = 0; j < values.length; j++)
                                if (values[j] > 0) _statuses[j],
                            ];
                            if (i < shown.length) _select(shown[i]);
                          },
                        ),
                        sections: [
                          for (var i = 0; i < _statuses.length; i++)
                            if (values[i] > 0)
                              PieChartSectionData(
                                value: values[i].toDouble(),
                                color: palette.chart[i],
                                radius: i == selectedIndex ? 48 : 40,
                                showTitle: false,
                              ),
                        ],
                      ),
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      FadeSlideIn(
        index: 1,
        child: GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            children: [
              for (var i = 0; i < _statuses.length; i++)
                _LegendRow(
                  color: palette.chart[i],
                  status: _statuses[i],
                  count: values[i],
                  percent: percent(values[i]),
                  selected: i == selectedIndex,
                  onTap: values[i] == 0 ? null : () => _select(_statuses[i]),
                ),
            ],
          ),
        ),
      ),
    ];
  }
}

/// Valeur affichée au centre de l'anneau.
class _Center extends StatelessWidget {
  const _Center({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: context.palette.textMid),
          ),
        ],
      ),
    );
  }
}

/// Une ligne de la légende : couleur, état, nombre et pourcentage.
class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.status,
    required this.count,
    required this.percent,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String status;
  final int count;
  final int percent;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.18) : null,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 10),
            Icon(StatusBadge.iconFor(status), size: 18, color: palette.textMid),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context.tr.status(status),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            Text('$count', style: const TextStyle(fontWeight: FontWeight.w800)),
            SizedBox(
              width: 56,
              child: Text(
                '$percent %',
                textAlign: TextAlign.end,
                style: TextStyle(color: palette.textMid),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
