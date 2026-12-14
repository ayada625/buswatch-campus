import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:buswatch_campus/screens/add_report_screen.dart';
import 'package:buswatch_campus/screens/report_form_gateway.dart';

/// Gateway de test : compte les envois et peut retenir `addReport`.
class _FakeGateway extends InMemoryReportFormGateway {
  _FakeGateway({this.lastReport, this.holdAdd});

  final DateTime? lastReport;
  final Completer<void>? holdAdd;
  int addCalls = 0;

  @override
  Future<DateTime?> getLastReportForLine(int lineId) async => lastReport;

  @override
  Future<void> addReport(ReportDraft report) async {
    addCalls++;
    await holdAdd?.future;
    await super.addReport(report);
  }
}

final _now = DateTime(2026, 1, 1, 12, 0, 0);

Future<void> _pumpForm(
  WidgetTester tester,
  _FakeGateway gateway, {
  int? lineId,
  void Function(Object?)? onResult,
  DateTime Function()? clock,
}) async {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                final result = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => AddReportScreen(
                      gateway: gateway,
                      lineId: lineId,
                      clock: clock ?? () => _now,
                    ),
                  ),
                );
                onResult?.call(result);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Future<void> _pick(WidgetTester tester, Key field, String item) async {
  await tester.tap(find.byKey(field));
  await tester.pumpAndSettle();
  await tester.tap(find.text(item).last);
  await tester.pumpAndSettle();
}

Future<void> _fillForm(WidgetTester tester) async {
  await _pick(tester, const ValueKey('line-field'), 'Ligne 1 · Campus – Centre-ville');
  await _pick(tester, const ValueKey('stop-field-1'), 'Bibliothèque');
  await tester.tap(find.text('RETARD'));
  await tester.tap(find.text('2 · Moyenne'));
  await tester.pump();
}

Finder get _submitButton => find.text('Envoyer le signalement');

void main() {
  test('contrat membre 1 : constructeurs sans gateway, lineId nullable', () {
    // Appels tels qu'écrits dans feat/ui-home (home_screen, line_detail).
    const Widget fromHome = AddReportScreen();
    final int? nullableLineId = int.tryParse('3'); // comme BusLine.id : int?
    final Widget fromDetail = AddReportScreen(lineId: nullableLineId);

    expect(fromHome, isA<AddReportScreen>());
    expect((fromDetail as AddReportScreen).lineId, 3);
    expect(fromDetail.gateway, isNull); // repository réel utilisé par défaut
  });

  testWidgets('champs obligatoires : erreurs affichées, rien n\'est envoyé',
      (tester) async {
    final gateway = _FakeGateway();
    await _pumpForm(tester, gateway);

    await tester.tap(_submitButton);
    await tester.pumpAndSettle();

    expect(find.text('Choisissez une ligne'), findsOneWidget);
    expect(find.text('Choisissez un arrêt'), findsOneWidget);
    expect(find.text('Choisissez un état'), findsOneWidget);
    expect(find.text('Choisissez une affluence'), findsOneWidget);
    expect(gateway.addCalls, 0);
  });

  testWidgets('lineId optionnel : la ligne est présélectionnée',
      (tester) async {
    await _pumpForm(tester, _FakeGateway(), lineId: 2);

    expect(find.text('Ligne 2 · Gare – Campus'), findsOneWidget);
  });

  testWidgets('changer de ligne réinitialise l\'arrêt', (tester) async {
    await _pumpForm(tester, _FakeGateway());

    await _pick(tester, const ValueKey('line-field'), 'Ligne 1 · Campus – Centre-ville');
    await _pick(tester, const ValueKey('stop-field-1'), 'Bibliothèque');
    expect(find.text('Bibliothèque'), findsOneWidget);

    await _pick(tester, const ValueKey('line-field'), 'Ligne 2 · Gare – Campus');

    expect(find.text('Bibliothèque'), findsNothing);
    // Seuls les arrêts de la nouvelle ligne sont proposés.
    await tester.tap(find.byKey(const ValueKey('stop-field-2')));
    await tester.pumpAndSettle();
    expect(find.text('Gare'), findsWidgets);
    expect(find.text('Centre-ville'), findsNothing);
  });

  testWidgets('envoi réussi : confirmation et pop(true)', (tester) async {
    final gateway = _FakeGateway();
    Object? result;
    await _pumpForm(tester, gateway, onResult: (r) => result = r);

    await _fillForm(tester);
    await tester.tap(_submitButton);
    await tester.pumpAndSettle();

    expect(gateway.addCalls, 1);
    expect(gateway.reports.single.status, ReportStatus.retard);
    expect(gateway.reports.single.crowdLevel, 2);
    expect(result, isTrue);
    expect(find.text('Signalement enregistré. Merci !'), findsOneWidget);
  });

  testWidgets('anti-spam : « Réessayez dans 1:30 » et rien envoyé',
      (tester) async {
    final gateway = _FakeGateway(
      lastReport: _now.subtract(const Duration(seconds: 30)),
    );
    Object? result;
    await _pumpForm(tester, gateway, onResult: (r) => result = r);

    await _fillForm(tester);
    await tester.tap(_submitButton);
    await tester.pumpAndSettle();

    expect(find.text('Réessayez dans 1:30'), findsOneWidget);
    expect(gateway.addCalls, 0);
    expect(result, isNull); // l'écran reste ouvert
    expect(find.text('Envoyer le signalement'), findsOneWidget);
  });

  testWidgets('anti-spam : le compte à rebours avance puis disparaît',
      (tester) async {
    var now = _now;
    final gateway = _FakeGateway(
      lastReport: _now.subtract(const Duration(seconds: 18)),
    );
    await _pumpForm(tester, gateway, clock: () => now);

    await _fillForm(tester);
    await tester.tap(_submitButton);
    await tester.pumpAndSettle();
    expect(find.text('Réessayez dans 1:42'), findsOneWidget);

    now = now.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Réessayez dans 1:41'), findsOneWidget);

    now = now.add(const Duration(seconds: 101));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Réessayez'), findsNothing);
    expect(gateway.addCalls, 0);
  });

  testWidgets('double soumission : un seul enregistrement', (tester) async {
    final hold = Completer<void>();
    final gateway = _FakeGateway(holdAdd: hold);
    await _pumpForm(tester, gateway);

    await _fillForm(tester);
    await tester.tap(_submitButton);
    await tester.pump();
    await tester.tap(_submitButton, warnIfMissed: false);
    await tester.pump();

    expect(gateway.addCalls, 1);

    hold.complete();
    await tester.pumpAndSettle();
    expect(gateway.addCalls, 1);
  });
}
