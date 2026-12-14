import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:buswatch_campus/models/bus_line.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/services/report_freshness.dart';
import 'package:buswatch_campus/widgets/line_card.dart';
import 'package:buswatch_campus/widgets/ui_utils.dart';

void main() {
  test('code de ligne extrait du nom', () {
    expect(BusLine(id: 1, name: 'Ligne 1 : Gare — EST Nador').code, '1');
    expect(BusLine(id: 7, name: 'Navette campus').code, '7');
  });

  test('formatHm et relativeTime', () {
    final now = DateTime(2026, 12, 14, 8, 30);
    expect(formatHm(DateTime(2026, 12, 14, 8, 5)), '08:05');
    expect(relativeTime(now, now: now), "à l'instant");
    expect(relativeTime(now.subtract(const Duration(minutes: 5)), now: now),
        'il y a 5 min');
  });

  test('compte à rebours au format m:ss', () {
    expect(formatCountdown(102), '1:42');
    expect(formatCountdown(9), '0:09');
    expect(formatCountdown(120), '2:00');
  });

  test('un signalement expire après 30 minutes', () {
    final now = DateTime(2026, 12, 14, 9, 0);
    Report at(Duration age) => Report(
        lineId: 1,
        stopId: 1,
        status: 'PASSAGE',
        crowdLevel: 1,
        createdAt: now.subtract(age));

    expect(isReportRecent(at(const Duration(minutes: 30)), now: now), isTrue);
    expect(isReportRecent(at(const Duration(minutes: 30, seconds: 1)), now: now),
        isFalse);
  });

  testWidgets('LineCard affiche le code et le nom de la ligne', (tester) async {
    var tapped = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: LineCard(
          line: BusLine(id: 2, name: 'Ligne 2 : Selouane — FPN'),
          stopCount: 6,
          onTap: () => tapped = true,
        ),
      ),
    ));
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Ligne 2 : Selouane — FPN'), findsOneWidget);
    expect(find.text('6 arrêts'), findsOneWidget);
    await tester.tap(find.byType(LineCard));
    expect(tapped, isTrue);
  });
}
