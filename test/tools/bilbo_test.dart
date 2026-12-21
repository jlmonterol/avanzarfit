import 'package:avanzarfit/features/tools/domain/bilbo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  BilboSet set(int day, double w, int reps, {int cycle = 1}) =>
      (date: DateTime(2026, 12, day), cycle: cycle, weightKg: w, reps: reps);

  BilboStatus status(List<BilboSet> sets, {int cycle = 1}) =>
      bilboStatus(cycle: cycle, startWeightKg: 50, incrementKg: 2.5, minReps: 15, sets: sets);

  test('empieza con el peso inicial y sube en cada sesión', () {
    expect(status([]).nextWeightKg, 50);
    expect(status([set(1, 50, 30)]).nextWeightKg, 52.5);
    expect(status([set(1, 50, 30), set(4, 52.5, 15)]).nextWeightKg, 55);
  });

  test('con menos del mínimo termina el ciclo', () {
    final s = status([set(1, 50, 30), set(4, 52.5, 14)]);
    expect(s.cycleEnded, isTrue);
    expect(s.nextWeightKg, isNull);
  });

  test('el ciclo nuevo empieza de nuevo con el peso inicial', () {
    final sets = [set(1, 50, 30), set(4, 52.5, 12), set(8, 50, 33, cycle: 2)];
    expect(status(sets, cycle: 2).nextWeightKg, 52.5);
    expect(status(sets, cycle: 2).sets, hasLength(1));
  });

  test('resumen de ciclos', () {
    final cycles = bilboCycles([
      set(1, 50, 30), set(4, 52.5, 20), set(8, 55, 13),
      set(11, 50, 34, cycle: 2),
    ], 15);
    expect([for (final c in cycles) c.cycle], [2, 1]);
    final c1 = cycles.last;
    expect((c1.sessions, c1.startWeightKg, c1.lastWeightKg, c1.bestWeightKg, c1.firstReps), (3, 50.0, 55.0, 52.5, 30));
  });

  test('peso inicial sugerido y descanso de 48 h', () {
    expect(bilboSuggestedStart(114.3, 2.5), 57.5);
    expect(bilboSuggestedStart(3, 2.5), 2.5);
    final now = DateTime(2026, 12, 21, 18);
    expect(bilboTooSoon(DateTime(2026, 12, 20, 18), now), isTrue);
    expect(bilboTooSoon(DateTime(2026, 12, 19, 18), now), isFalse);
    expect(bilboTooSoon(null, now), isFalse);
  });
}
