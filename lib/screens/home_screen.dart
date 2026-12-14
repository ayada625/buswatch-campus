import 'package:material_ui/material_ui.dart';
import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../widgets/line_card.dart';
import '../widgets/report_tile.dart';
import '../widgets/ui_utils.dart';
import 'add_report_screen.dart';
import 'line_detail_screen.dart';

class _HomeData {
  final List<BusLine> lines;
  final Map<int, List<BusStop>> stopsByLine;
  final List<Report> reports;
  _HomeData(this.lines, this.stopsByLine, this.reports);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repo = BusRepository();
  final _searchCtrl = TextEditingController();
  late Future<_HomeData> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = _loadData();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<_HomeData> _loadData() async {
    final lines = await _repo.searchLines('');
    final stops = <int, List<BusStop>>{};
    for (final l in lines) {
      stops[l.id!] = await _repo.getStopsByLine(l.id!);
    }
    final reports = await _repo.getLatestReports(limit: 5);
    return _HomeData(lines, stops, reports);
  }

  Future<void> _refresh() async {
    final f = _loadData();
    setState(() => _future = f);
    try {
      await f;
    } catch (_) {}
  }

  /// Recherche par code/nom de ligne OU nom d'arrêt.
  List<BusLine> _filter(_HomeData d) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return d.lines;
    return d.lines.where((l) {
      final inLine = l.code.toLowerCase().contains(q) || l.name.toLowerCase().contains(q);
      final inStops =
      (d.stopsByLine[l.id] ?? []).any((s) => s.name.toLowerCase().contains(q));
      return inLine || inStops;
    }).toList();
  }

  Future<void> _openLine(BusLine line) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LineDetailScreen(line: line)),
    );
    _refresh();
  }

  Future<void> _openReportForm() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddReportScreen()),
    );
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.directions_bus),
            SizedBox(width: 10),
            Text('BusWatch Campus', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openReportForm,
        icon: const Icon(Icons.add_circle_outline),
        label: const Text('Signaler un bus'),
      ),
      body: Column(
        children: [
          Container(
            color: Theme.of(context).appBarTheme.backgroundColor,
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Rechercher une ligne ou un arrêt',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() => _query = '');
                  },
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<_HomeData>(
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
                        const Text('Erreur de chargement des données'),
                        TextButton(onPressed: _refresh, child: const Text('Réessayer')),
                      ],
                    ),
                  );
                }
                final data = snap.data!;
                final lines = _filter(data);

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 90),
                    children: [
                      _SectionTitle('Lignes de bus'),
                      if (lines.isEmpty)
                        const _EmptyMessage(
                          icon: Icons.search_off,
                          text: 'Aucun résultat pour cette recherche',
                        )
                      else
                        for (final l in lines)
                          LineCard(
                            line: l,
                            stopCount: data.stopsByLine[l.id]?.length,
                            onTap: () => _openLine(l),
                          ),
                      const SizedBox(height: 8),
                      _SectionTitle('Derniers signalements'),
                      if (data.reports.isEmpty)
                        const _EmptyMessage(
                          icon: Icons.inbox_outlined,
                          text: 'Aucun signalement récent',
                        )
                      else
                        for (final r in data.reports) _buildReportTile(data, r),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportTile(_HomeData d, Report r) {
    final line = d.lines.where((l) => l.id == r.lineId).firstOrNull;
    final stop = (d.stopsByLine[r.lineId] ?? []).where((s) => s.id == r.stopId).firstOrNull;
    return ReportTile(
      report: r,
      lineCode: line?.code ?? '?',
      stopName: stop?.name ?? 'Arrêt inconnu',
      lineColorHex: line?.colorHex,
      onTap: line == null ? null : () => _openLine(line),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
    child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
  );
}

class _EmptyMessage extends StatelessWidget {
  final IconData icon;
  final String text;
  const _EmptyMessage({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      children: [
        Icon(icon, size: 40, color: Colors.grey),
        const SizedBox(height: 8),
        Text(text, style: const TextStyle(color: Colors.grey)),
      ],
    ),
  );
}
