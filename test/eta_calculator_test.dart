import 'package:flutter_test/flutter_test.dart';

import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/services/eta_calculator.dart';

BusStop _stop(int? id, int order, int mins) => BusStop(
  id: id,
  lineId: 1,
  name: 'Arrêt $order',
  stopOrder: order,
  minsFromPrev: mins,
);

Report _report(int stopId, DateTime at) => Report(
  lineId: 1,
  stopId: stopId,
  status: 'PASSAGE',
  crowdLevel: 2,
  createdAt: at,
);

void main() {
  // Arrêt 1 (départ), puis 6, 8 et 4 minutes entre les arrêts suivants.
  final stops = [_stop(1, 1, 0), _stop(2, 2, 6), _stop(3, 3, 8), _stop(4, 4, 4)];

  test('signalement à 08h10 au premier arrêt : 08h16, 08h24, 08h28', () {
    final etas = EtaCalculator.compute(
      stops,
      _report(1, DateTime(2026, 1, 1, 8, 10)),
    );

    expect(etas, {
      2: DateTime(2026, 1, 1, 8, 16),
      3: DateTime(2026, 1, 1, 8, 24),
      4: DateTime(2026, 1, 1, 8, 28),
    });
  });

  test('signalement au dernier arrêt : aucun ETA', () {
    final etas = EtaCalculator.compute(
      stops,
      _report(4, DateTime(2026, 1, 1, 8, 10)),
    );

    expect(etas, isEmpty);
  });

  test('liste d\'arrêts vide : aucun ETA', () {
    final etas = EtaCalculator.compute(
      const [],
      _report(1, DateTime(2026, 1, 1, 8, 10)),
    );

    expect(etas, isEmpty);
  });

  test('signalement à un arrêt intermédiaire : arrêts dépassés ignorés', () {
    final etas = EtaCalculator.compute(
      stops,
      _report(2, DateTime(2026, 1, 1, 8, 10)),
    );

    expect(etas, {
      3: DateTime(2026, 1, 1, 8, 18),
      4: DateTime(2026, 1, 1, 8, 22),
    });
    expect(etas.containsKey(1), isFalse);
    expect(etas.containsKey(2), isFalse);
  });

  test('passage de minuit : les ETA passent au jour suivant', () {
    final etas = EtaCalculator.compute(
      stops,
      _report(1, DateTime(2026, 1, 1, 23, 50)),
    );

    expect(etas, {
      2: DateTime(2026, 1, 1, 23, 56),
      3: DateTime(2026, 1, 2, 0, 4),
      4: DateTime(2026, 1, 2, 0, 8),
    });
  });

  test('arrêt signalé absent de la liste : aucun ETA', () {
    final etas = EtaCalculator.compute(
      stops,
      _report(99, DateTime(2026, 1, 1, 8, 10)),
    );

    expect(etas, isEmpty);
  });

  test('arrêts reçus dans le désordre : triés par stopOrder', () {
    final shuffled = [stops[3], stops[1], stops[0], stops[2]];

    final etas = EtaCalculator.compute(
      shuffled,
      _report(1, DateTime(2026, 1, 1, 8, 10)),
    );

    expect(etas, {
      2: DateTime(2026, 1, 1, 8, 16),
      3: DateTime(2026, 1, 1, 8, 24),
      4: DateTime(2026, 1, 1, 8, 28),
    });
  });

  test('arrêt sans id : absent du résultat mais sa durée reste comptée', () {
    final withNullId = [
      _stop(1, 1, 0),
      _stop(null, 2, 6), // pas d'id : pas de clé possible
      _stop(3, 3, 8),
    ];

    final etas = EtaCalculator.compute(
      withNullId,
      _report(1, DateTime(2026, 1, 1, 8, 10)),
    );

    expect(etas, {3: DateTime(2026, 1, 1, 8, 24)});
  });
}
