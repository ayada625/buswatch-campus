import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:buswatch_campus/data/bus_repository.dart';
import 'package:buswatch_campus/models/bus_line.dart';
import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/screens/history_screen.dart';
import 'package:buswatch_campus/screens/home_screen.dart';
import 'package:buswatch_campus/screens/line_detail_screen.dart';
import 'package:buswatch_campus/screens/statistics_screen.dart';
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

  final Set<int> favorites = {};
  Map<String, int> statusCounts = {'PASSAGE': 2, 'RETARD': 1, 'COMPLET': 1};

  /// Âge du signalement renvoyé pour l'écran de détail.
  Duration lastReportAge = const Duration(minutes: 5);

  @override
  Future<Set<int>> getFavoriteLineIds() async => {...favorites};

  @override
  Future<void> setFavorite(int lineId, bool favorite) async {
    favorite ? favorites.add(lineId) : favorites.remove(lineId);
  }

  @override
  Future<Map<String, int>> getStatusCounts() async => statusCounts;

  @override
  Future<Report?> getLastReportForLine(int lineId) async => Report(
    id: 9,
    lineId: 1,
    stopId: 10,
    status: 'PASSAGE',
    crowdLevel: 1,
    createdAt: DateTime.now().subtract(lastReportAge),
  );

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

Future<void> _pump(WidgetTester tester, Widget home, {ThemeData? theme}) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppTheme.dark(),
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

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  const line1 = 'Ligne 1 : Gare — Centre-Ville';
  const line2 = 'Ligne 2 : Selouane — FPN';

  group('Favoris', () {
    testWidgets('l\'étoile place la ligne en premier', (tester) async {
      final repo = _FakeRepository();
      await _pump(tester, HomeScreen(repository: repo));
      expect(top(tester, line1), lessThan(top(tester, line2)));

      await tester.tap(find.byTooltip('Ajouter aux favoris').last);
      await tester.pumpAndSettle();

      expect(repo.favorites, {2});
      expect(top(tester, line2), lessThan(top(tester, line1)));
      // Toucher l'étoile n'ouvre pas la ligne.
      expect(find.byType(LineDetailScreen), findsNothing);

      await tester.tap(find.byTooltip('Retirer des favoris'));
      await tester.pumpAndSettle();

      expect(repo.favorites, isEmpty);
      expect(top(tester, line1), lessThan(top(tester, line2)));
    });

    testWidgets('les favoris enregistrés sont affichés en premier', (tester) async {
      await _pump(tester, HomeScreen(repository: _FakeRepository()..favorites.add(2)));

      expect(top(tester, line2), lessThan(top(tester, line1)));
    });
  });

  group('Signalements périmés (30 min)', () {
    testWidgets('l\'accueil masque un signalement périmé', (tester) async {
      await _pump(tester, HomeScreen(repository: _FakeRepository()));

      expect(find.text('1 • Bibliothèque'), findsOneWidget); // 5 min
      expect(find.text('2 • FPN'), findsNothing); // 1 jour
    });

    testWidgets('détail : signalement récent utilisé pour l\'ETA', (tester) async {
      final repo = _FakeRepository()..lastReportAge = const Duration(minutes: 29);
      final line = (await repo.getAllLines()).first;
      await _pump(tester, LineDetailScreen(line: line, repository: repo));

      expect(find.text('Bus vu à Gare'), findsOneWidget);
      expect(find.textContaining('ETA '), findsWidgets);
    });

    testWidgets('détail : après 30 min, plus d\'ETA', (tester) async {
      final repo = _FakeRepository()..lastReportAge = const Duration(minutes: 31);
      final line = (await repo.getAllLines()).first;
      await _pump(tester, LineDetailScreen(line: line, repository: repo));

      expect(find.text('Aucun signalement récent pour cette ligne'), findsOneWidget);
      expect(find.textContaining('ETA '), findsNothing);
    });
  });

  group('StatisticsScreen', () {
    testWidgets('total, légende et pourcentages', (tester) async {
      await _pump(tester, StatisticsScreen(repository: _FakeRepository()));

      expect(find.text('4'), findsOneWidget);
      expect(find.text('signalements'), findsOneWidget);
      expect(find.text('50 %'), findsOneWidget);
      expect(find.text('25 %'), findsNWidgets(2));
      expect(find.text('0 %'), findsOneWidget); // Panne

      // Toucher la légende met l'état au centre de l'anneau.
      await tester.tap(find.text('Passage'));
      await tester.pumpAndSettle();
      expect(find.text('50 %'), findsNWidgets(2));
      expect(find.text('signalements'), findsNothing);
    });

    testWidgets('sans signalement : message dédié', (tester) async {
      final repo = _FakeRepository()..statusCounts = {};
      await _pump(tester, StatisticsScreen(repository: repo));

      expect(find.text('Aucun signalement pour le moment'), findsOneWidget);
    });

    testWidgets('accessible depuis le menu', (tester) async {
      await _pump(tester, HomeScreen(repository: _FakeRepository()));

      tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Statistiques'));
      await tester.pumpAndSettle();

      expect(find.byType(StatisticsScreen), findsOneWidget);
    });
  });

  group('Mode clair', () {
    testWidgets('les écrans s\'affichent sans erreur', (tester) async {
      final repo = _FakeRepository();
      final line = (await repo.getAllLines()).first;

      for (final screen in <Widget>[
        HomeScreen(repository: repo),
        LineDetailScreen(line: line, repository: repo),
        HistoryScreen(repository: repo),
        StatisticsScreen(repository: repo),
      ]) {
        await _pump(tester, screen, theme: AppTheme.light());
        expect(tester.takeException(), isNull);
        expect(find.byType(screen.runtimeType), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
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
