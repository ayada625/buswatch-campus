import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:buswatch_campus/data/bus_repository.dart';
import 'package:buswatch_campus/models/bus_line.dart';
import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/screens/history_screen.dart';
import 'package:buswatch_campus/screens/home_screen.dart';
import 'package:buswatch_campus/theme/app_theme.dart';

/// Faux repository : données fixes, sans SQLite.
class _FakeRepository extends BusRepository {
  final _lines = [
    BusLine(id: 1, name: 'Ligne 1 : Gare — Centre-Ville'),
    BusLine(id: 2, name: 'Ligne 2 : Selouane — FPN'),
  ];

  final _stops = {
    1: [
      BusStop(id: 10, lineId: 1, name: 'Gare', stopOrder: 1, minsFromPrev: 0),
      BusStop(id: 11, lineId: 1, name: 'Bibliothèque', stopOrder: 2, minsFromPrev: 5),
    ],
    2: [
      BusStop(id: 20, lineId: 2, name: 'Selouane', stopOrder: 1, minsFromPrev: 0),
      BusStop(id: 21, lineId: 2, name: 'FPN', stopOrder: 2, minsFromPrev: 6),
    ],
  };

  late final _reports = [
    Report(
      id: 1,
      lineId: 1,
      stopId: 11,
      status: 'PASSAGE',
      crowdLevel: 2,
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    Report(
      id: 2,
      lineId: 2,
      stopId: 21,
      status: 'RETARD',
      crowdLevel: 3,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  @override
  Future<List<BusLine>> getAllLines() async => _lines;

  @override
  Future<List<BusLine>> searchLines(String query) async => _lines;

  @override
  Future<List<BusStop>> getStopsByLine(int lineId) async => _stops[lineId] ?? [];

  @override
  Future<List<Report>> getLatestReports({int limit = 5}) async =>
      _reports.take(limit).toList();
}

Future<void> _pump(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      // Animations réduites : vérifie aussi ce mode et permet pumpAndSettle.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapChip(WidgetTester tester, String label) async {
  final chip = find.widgetWithText(ChoiceChip, label);
  await tester.ensureVisible(chip); // les puces défilent horizontalement
  await tester.pumpAndSettle();
  await tester.tap(chip);
  await tester.pumpAndSettle();
}

void main() {
  group('HomeScreen', () {
    testWidgets('affiche les lignes, leurs arrêts et les derniers signalements', (tester) async {
      await _pump(tester, HomeScreen(repository: _FakeRepository()));

      expect(find.text('Lignes de bus'), findsOneWidget);
      expect(find.text('Ligne 1 : Gare — Centre-Ville'), findsOneWidget);
      expect(find.text('Ligne 2 : Selouane — FPN'), findsOneWidget);
      expect(find.text('2 arrêts'), findsNWidgets(2));
      expect(find.text('Derniers signalements'), findsOneWidget);
      expect(find.text('1 • Bibliothèque'), findsOneWidget);
      expect(find.text('Signaler un bus'), findsOneWidget);
    });

    testWidgets('la recherche fonctionne par ARRÊT', (tester) async {
      await _pump(tester, HomeScreen(repository: _FakeRepository()));

      await tester.enterText(find.byType(TextField), 'bibli');
      await tester.pumpAndSettle();

      expect(find.text('Ligne 1 : Gare — Centre-Ville'), findsOneWidget);
      expect(find.text('Ligne 2 : Selouane — FPN'), findsNothing);
    });

    testWidgets('la recherche fonctionne par LIGNE', (tester) async {
      await _pump(tester, HomeScreen(repository: _FakeRepository()));

      await tester.enterText(find.byType(TextField), 'selouane');
      await tester.pumpAndSettle();

      expect(find.text('Ligne 2 : Selouane — FPN'), findsOneWidget);
      expect(find.text('Ligne 1 : Gare — Centre-Ville'), findsNothing);
    });

    testWidgets('recherche sans résultat : message dédié', (tester) async {
      await _pump(tester, HomeScreen(repository: _FakeRepository()));

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();

      expect(find.text('Aucun résultat pour cette recherche'), findsOneWidget);
    });

    testWidgets('le menu ouvre l\'historique', (tester) async {
      await _pump(tester, HomeScreen(repository: _FakeRepository()));

      tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
      await tester.pumpAndSettle();
      expect(find.text('Historique des signalements'), findsOneWidget);

      await tester.tap(find.text('Historique des signalements'));
      await tester.pumpAndSettle();

      expect(find.byType(HistoryScreen), findsOneWidget);
      expect(find.text('2 signalements'), findsOneWidget);
    });
  });

  group('HistoryScreen', () {
    testWidgets('regroupe les signalements par jour', (tester) async {
      await _pump(tester, HistoryScreen(repository: _FakeRepository()));

      expect(find.text('Aujourd\'hui'), findsOneWidget);
      expect(find.text('Hier'), findsOneWidget);
      expect(find.text('1 • Bibliothèque'), findsOneWidget);
      expect(find.text('2 • FPN'), findsOneWidget);
    });

    testWidgets('le filtre par état ne garde que les signalements voulus', (tester) async {
      await _pump(tester, HistoryScreen(repository: _FakeRepository()));

      await _tapChip(tester, 'Retard');

      expect(find.text('1 signalement'), findsOneWidget);
      expect(find.text('2 • FPN'), findsOneWidget);
      expect(find.text('1 • Bibliothèque'), findsNothing);

      await _tapChip(tester, 'Panne');
      expect(find.text('Aucun signalement pour ce filtre'), findsOneWidget);

      await _tapChip(tester, 'Tous');
      expect(find.text('2 signalements'), findsOneWidget);
    });
  });
}
