import 'package:flutter_test/flutter_test.dart';

import 'package:buswatch_campus/services/anti_spam.dart';

void main() {
  const antiSpam = AntiSpam();
  final lastReport = DateTime(2026, 1, 1, 12, 0, 0);

  test('aucun signalement précédent : autorisé, 0 seconde restante', () {
    final now = DateTime(2026, 1, 1, 12, 0, 0);

    expect(antiSpam.canReport(null, now: now), isTrue);
    expect(antiSpam.remainingSeconds(null, now: now), 0);
  });

  test('après 1 minute : bloqué, 60 secondes restantes', () {
    final now = lastReport.add(const Duration(minutes: 1));

    expect(antiSpam.canReport(lastReport, now: now), isFalse);
    expect(antiSpam.remainingSeconds(lastReport, now: now), 60);
  });

  test('exactement 2 minutes : autorisé, 0 seconde restante', () {
    final now = lastReport.add(const Duration(minutes: 2));

    expect(antiSpam.canReport(lastReport, now: now), isTrue);
    expect(antiSpam.remainingSeconds(lastReport, now: now), 0);
  });

  test('après 3 minutes : autorisé, 0 seconde restante', () {
    final now = lastReport.add(const Duration(minutes: 3));

    expect(antiSpam.canReport(lastReport, now: now), isTrue);
    expect(antiSpam.remainingSeconds(lastReport, now: now), 0);
  });

  test('les secondes restantes sont arrondies à la seconde supérieure', () {
    final now = lastReport.add(const Duration(seconds: 119, milliseconds: 500));

    expect(antiSpam.canReport(lastReport, now: now), isFalse);
    expect(antiSpam.remainingSeconds(lastReport, now: now), 1);
  });

  test('sans paramètre now, utilise l\'heure actuelle', () {
    final justNow = DateTime.now();

    expect(antiSpam.canReport(justNow), isFalse);
    expect(antiSpam.remainingSeconds(justNow), inInclusiveRange(1, 120));
  });
}
