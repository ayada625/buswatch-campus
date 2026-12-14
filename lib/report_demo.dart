// FICHIER TEMPORAIRE DE DÉMONSTRATION : à ne pas inclure dans le commit final.
//
// Point d'entrée indépendant de main.dart pour tester AddReportScreen avec
// la vraie base SQLite :
//   flutter run -d emulator-5554 -t lib/report_demo.dart
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'data/bus_repository.dart';
import 'data/demo_seeder.dart';
import 'screens/add_report_screen.dart';
import 'screens/repository_report_form_gateway.dart';
import 'services/anti_spam.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? startupError;
  try {
    await DemoSeeder.seedIfEmpty();
  } catch (e) {
    startupError = 'Initialisation SQLite impossible : $e';
  }

  runApp(ReportDemoApp(startupError: startupError));
}

class ReportDemoApp extends StatelessWidget {
  const ReportDemoApp({super.key, this.startupError});

  final String? startupError;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BusWatch – démo SQLite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: startupError == null
          ? const _DemoHome()
          : Scaffold(
              appBar: AppBar(title: const Text('Erreur')),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(startupError!),
                ),
              ),
            ),
    );
  }
}

/// Ligne de la liste « signalements enregistrés ».
class _ReportRow {
  const _ReportRow(this.id, this.text);
  final int? id;
  final String text;
}

/// État anti-spam d'une ligne, calculé depuis SQLite.
class _LineState {
  const _LineState(this.name, this.lastReportAt);
  final String name;
  final DateTime? lastReportAt;
}

class _DemoHome extends StatefulWidget {
  const _DemoHome();

  @override
  State<_DemoHome> createState() => _DemoHomeState();
}

class _DemoHomeState extends State<_DemoHome> {
  final _repository = BusRepository();
  late final _gateway = RepositoryReportFormGateway(_repository);
  final _antiSpam = const AntiSpam();

  List<_ReportRow> _reports = const [];
  Map<int, _LineState> _lines = const {};
  String? _error;
  bool _loading = true;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _refresh();
    // Fait avancer les comptes à rebours anti-spam.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _lines.isNotEmpty) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _format(DateTime t) =>
      '${_two(t.day)}/${_two(t.month)} '
      '${_two(t.hour)}:${_two(t.minute)}:${_two(t.second)}';

  Future<void> _refresh() async {
    try {
      final lines = await _repository.getAllLines();
      final lineStates = <int, _LineState>{};
      final stopNames = <int, String>{};

      for (final line in lines) {
        final lineId = line.id;
        if (lineId == null) continue;
        final last = await _repository.getLastReportForLine(lineId);
        lineStates[lineId] = _LineState(line.name, last?.createdAt);
        for (final stop in await _repository.getStopsByLine(lineId)) {
          final stopId = stop.id;
          if (stopId != null) stopNames[stopId] = stop.name;
        }
      }

      final latest = await _repository.getLatestReports(limit: 30);
      final rows = [
        for (final r in latest)
          _ReportRow(
            r.id,
            '${_format(r.createdAt)} · ${lineStates[r.lineId]?.name ?? 'ligne ${r.lineId}'}'
            ' · ${stopNames[r.stopId] ?? 'arrêt ${r.stopId}'}'
            ' · ${r.status} · affluence ${r.crowdLevel}',
          ),
      ];

      if (!mounted) return;
      setState(() {
        _lines = lineStates;
        _reports = rows;
        _error = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Lecture SQLite impossible : $e';
        _loading = false;
      });
    }
  }

  Future<void> _open({int? lineId}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddReportScreen(gateway: _gateway, lineId: lineId),
      ),
    );
    // Simule le rafraîchissement de l'écran précédent après pop(true).
    if (saved == true) await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Démo SQLite : signalement'),
        actions: [
          IconButton(
            tooltip: 'Relire la base',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        _error!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  FilledButton.icon(
                    onPressed: _open,
                    icon: const Icon(Icons.add),
                    label: const Text('Nouveau signalement'),
                  ),
                  const SizedBox(height: 24),
                  Text('Anti-spam par ligne', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  for (final entry in _lines.entries) _lineTile(entry),
                  const SizedBox(height: 24),
                  Text(
                    'Signalements dans SQLite (${_reports.length}, '
                    'les plus récents d\'abord)',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  if (_reports.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Text('Aucun signalement dans la base.'),
                    ),
                  for (final row in _reports)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Text('#${row.id ?? '?'}'),
                      title: Text(row.text),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _lineTile(MapEntry<int, _LineState> entry) {
    final state = entry.value;
    final seconds = _antiSpam.remainingSeconds(state.lastReportAt);
    final blocked = seconds > 0;
    final scheme = Theme.of(context).colorScheme;

    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        blocked ? Icons.timer_outlined : Icons.check_circle_outline,
        color: blocked ? scheme.error : scheme.primary,
      ),
      title: Text(state.name),
      subtitle: Text(
        state.lastReportAt == null
            ? 'Aucun signalement'
            : 'Dernier : ${_format(state.lastReportAt!)}',
      ),
      trailing: Text(blocked ? 'Bloquée ${seconds}s' : 'Libre'),
      onTap: () => _open(lineId: entry.key),
    );
  }
}
