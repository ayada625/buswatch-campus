import 'package:flutter_test/flutter_test.dart';

import 'package:buswatch_campus/services/eta_calculator.dart';

class _Stop implements EtaStop {
  const _Stop(this.id, this.minsFromPrev);

  @override
  final int id;
  @override
  final int minsFromPrev;
}

class _Report implements EtaReport {
  const _Report(this.stopId, this.reportedAt);

  @override
  final int stopId;
  @override
  final DateTime reportedAt;
}

void main() {
  const calculator = EtaCalculator();

  // Arrêt 1 (départ), puis 6, 8 et 4 minutes entre les arrêts suivants.
  const stops = [_Stop(1, 0), _Stop(2, 6), _Stop(3, 8), _Stop(4, 4)];

  test('signalement à 08h10 au premier arrêt : 08h16, 08h24, 08h28', () {
    final report = _Report(1, DateTime(2026, 1, 1, 8, 10));

    final etas = calculator.compute(stops, report);

    expect(etas, {
      2: DateTime(2026, 1, 1, 8, 16),
      3: DateTime(2026, 1, 1, 8, 24),
      4: DateTime(2026, 1, 1, 8, 28),
    });
  });

  test('signalement au dernier arrêt : aucun ETA', () {
    final report = _Report(4, DateTime(2026, 1, 1, 8, 10));

    expect(calculator.compute(stops, report), isEmpty);
  });

  test('liste d\'arrêts vide : aucun ETA', () {
    final report = _Report(1, DateTime(2026, 1, 1, 8, 10));

    expect(calculator.compute(const [], report), isEmpty);
  });

  test('signalement à un arrêt intermédiaire : arrêts dépassés ignorés', () {
    final report = _Report(2, DateTime(2026, 1, 1, 8, 10));

    final etas = calculator.compute(stops, report);

    expect(etas, {
      3: DateTime(2026, 1, 1, 8, 18),
      4: DateTime(2026, 1, 1, 8, 22),
    });
    expect(etas.containsKey(1), isFalse);
    expect(etas.containsKey(2), isFalse);
  });

  test('passage de minuit : les ETA passent au jour suivant', () {
    final report = _Report(1, DateTime(2026, 1, 1, 23, 50));

    final etas = calculator.compute(stops, report);

    expect(etas, {
      2: DateTime(2026, 1, 1, 23, 56),
      3: DateTime(2026, 1, 2, 0, 4),
      4: DateTime(2026, 1, 2, 0, 8),
    });
  });

  test('arrêt signalé absent de la liste : aucun ETA', () {
    final report = _Report(99, DateTime(2026, 1, 1, 8, 10));

    expect(calculator.compute(stops, report), isEmpty);
  });
}
