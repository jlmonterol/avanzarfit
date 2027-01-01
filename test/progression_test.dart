import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/workout/domain/progression.dart';
import 'package:flutter_test/flutter_test.dart';

final now = DateTime.utc(2026, 12, 21, 18);
DateTime ago(int days) => now.subtract(Duration(days: days));

WorkoutSet s(double? kg, int? reps, {int? rir, bool failure = false, bool warmup = false, int? hold}) => WorkoutSet(
    id: '$kg-$reps',
    createdAt: now,
    updatedAt: now,
    sessionExerciseId: 'e',
    position: 0,
    weightKg: kg,
    reps: reps,
    holdS: hold,
    rir: rir,
    isWarmup: warmup,
    completed: true,
    isFailure: failure);

PastEntry day(int days, List<WorkoutSet> sets) => PastEntry(date: ago(days), sets: sets);

RoutineItem item({int? sets, int? min, int? max, double? distanceM}) => RoutineItem(
    id: 'i',
    createdAt: now,
    updatedAt: now,
    routineId: 'r',
    position: 0,
    exerciseId: 'x',
    targetSets: sets,
    targetRepsMin: min,
    targetRepsMax: max,
    targetDistanceM: distanceM);

ProgressionHint? gym(List<PastEntry> h, {RoutineItem? target, double? step, WeightUnit unit = WeightUnit.kg}) =>
    progressionHint(
        measure: MeasureType.weightReps, history: h, now: now, unit: unit, stepKg: step, target: target);

void main() {
  final t = item(sets: 3, min: 8, max: 10);

  test('doble progresión: primero repeticiones, luego peso', () {
    expect(gym(const []), isNull);
    expect(gym([day(3, [s(null, 10)])], target: t), isNull, reason: 'sin peso anotado');

    final reps = gym([day(3, [s(60, 10), s(60, 9), s(60, 8)])], target: t)!;
    expect((reps.action, reps.reason), (HintAction.reps, HintReason.belowTop));
    expect([for (final g in reps.goals) g.reps], [10, 10, 9]);
    expect(reps.goals.every((g) => g.weightKg == 60), isTrue);

    final up = gym([day(3, [s(20, 5, warmup: true), s(60, 10), s(60, 10), s(60, 11)])], target: t)!;
    expect((up.action, up.reason, up.uniform), (HintAction.weight, HintReason.topReached, true));
    expect(up.goals, List.filled(3, (weightKg: 62.5, reps: 8, holdS: null)));
  });

  test('paso: propio, según el peso y la unidad, o apagado', () {
    final h = [day(3, [s(60, 10), s(60, 10), s(60, 10)])];
    expect(gym(h, target: t, step: 5)!.goals.first.weightKg, 65);
    expect(gym(h, target: t, step: 0), isNull);
    expect(defaultStepKg(8, WeightUnit.kg), 1);
    expect(defaultStepKg(60, WeightUnit.kg), 2.5);
    expect(defaultStepKg(60, WeightUnit.lb), closeTo(2.268, 0.001));
    // Una pirámide sube igual en cada serie.
    final p = gym([day(3, [s(60, 10), s(50, 10), s(40, 10)])], target: t)!;
    expect(p.uniform, isFalse);
    expect([for (final g in p.goals) g.weightKg], [62.5, 52.5, 42.5]);
  });

  test('el esfuerzo cuenta: con reserva sube antes; al fallo con reps fijas espera', () {
    final easy = gym([day(3, [s(60, 8, rir: 3), s(60, 8, rir: 4), s(60, 8, rir: 3)])], target: t)!;
    expect((easy.action, easy.reason), (HintAction.weight, HintReason.reserve));
    // Falta anotar una serie: no se supone nada.
    expect(gym([day(3, [s(60, 8, rir: 3), s(60, 8), s(60, 8, rir: 3)])], target: t)!.action, HintAction.reps);

    final fixed = item(sets: 2, min: 5, max: 5);
    expect(gym([day(3, [s(100, 5), s(100, 5, failure: true)])], target: fixed)!.reason, HintReason.failure);
    expect(gym([day(3, [s(100, 5), s(100, 5)])], target: fixed)!.action, HintAction.weight);
  });

  test('faltaron series, pausa larga y estancamiento', () {
    final missing = gym([day(3, [s(60, 10), s(60, 10)])], target: t)!;
    expect((missing.action, missing.targetSets), (HintAction.completeSets, 3));

    final layoff = gym([day(30, [s(60, 10), s(60, 10), s(60, 10)])], target: t)!;
    expect((layoff.action, layoff.days, layoff.goals.length), (HintAction.repeat, 30, 0));

    List<WorkoutSet> same([int r = 9]) => [s(60, r), s(60, 9), s(60, 8)];
    final stalled = gym([day(3, same()), day(6, same()), day(9, same(8)), day(12, same())], target: t)!;
    expect((stalled.action, stalled.uniform), (HintAction.deload, true));
    expect(stalled.goals.first, (weightKg: 55.0, reps: 10, holdS: null));
    // Tres sesiones no bastan, y mejorar una vez reinicia la cuenta.
    expect(gym([day(3, same()), day(6, same()), day(9, same())], target: t)!.action, HintAction.reps);
    expect(gym([day(3, same()), day(6, same(10)), day(9, same()), day(12, same())], target: t)!.action,
        HintAction.reps);
    // Tras bajar no se vuelve a bajar: con todas al tope, sube.
    final after = gym([
      day(1, [s(55, 10), s(55, 10), s(55, 10)]), day(3, same()), day(6, same()), day(9, same()), //
    ], target: t)!;
    expect((after.action, after.goals.first.weightKg), (HintAction.weight, 57.5));
  });

  test('sin rutina, el rango es estable: al subir de peso no se vuelve a subir enseguida', () {
    for (final top in [5, 12, 20]) {
      final up = gym([day(3, [s(60, top)])])!;
      expect(up.action, HintAction.weight);
      expect(gym([day(3, [s(62.5, up.goals.first.reps)])])!.action, HintAction.reps, reason: '$top');
    }
  });

  test('sin rango en la rutina, superar la meta no la aleja', () {
    ProgressionHint hint(List<(double, List<int>)> past, {int sets = 3}) => gym([
          for (final (i, p) in past.indexed) day(1 + 3 * i, [for (final r in p.$2) s(p.$1, r)]),
        ], target: item(sets: sets))!;
    void expectHint(ProgressionHint h, HintAction action, int top, List<int> reps) {
      expect((h.action, h.targetReps), (action, top));
      expect([for (final g in h.goals) g.reps], reps);
    }

    // Caso real del 30 de diciembre de 2026, Pierna (Tipo B): misma meta en los dos ejercicios.
    final quads = hint([(110, [12, 13, 11]), (110, [12, 14, 12])]);
    expectHint(quads, HintAction.reps, 12, [12, 13, 12]);
    expect((quads.assumedRange, quads.someAtTop), ((min: 8, max: 12), true));
    expect(hint([(45, [10, 11, 9])]).someAtTop, isFalse);
    expectHint(hint([(45, [10, 11, 9]), (45, [11, 11, 10])]), HintAction.reps, 12, [11, 12, 10]);
    // Las sesiones en que ya tocaba subir.
    for (final (kg, reps) in [(110.0, [12, 14, 12]), (90.0, [13, 13, 12]), (90.0, [13, 13, 13]), (110.0, [12, 12, 12])]) {
      final up = hint([(kg, reps)]);
      expectHint(up, HintAction.weight, 12, [8, 8, 8]);
      expect(up.goals.first.weightKg, kg + 2.5);
    }

    // Pocas repeticiones: pasar de 5 a 6 tampoco aleja la meta.
    expectHint(hint([(20, [5, 5, 6]), (20, [5, 5, 5])]), HintAction.weight, 5, [3, 3, 3]);
    // Muchas: al subir de peso se sigue en el mismo rango, aunque baje de 15.
    expectHint(hint([(62.5, [15, 14, 13]), (60, [20, 20, 20])]), HintAction.reps, 20, [16, 15, 14]);
    // Volver a pesos altos sí cambia el rango.
    expectHint(hint([(80, [8, 8, 7]), (60, [20, 20, 20])]), HintAction.reps, 12, [9, 9, 8]);

    // El rango de la rutina manda y no se repite en la sugerencia.
    final own = gym([day(1, [s(110, 12), s(110, 13), s(110, 11)])], target: item(sets: 3, min: 12, max: 15))!;
    expect((own.targetReps, own.assumedRange), (15, null));
  });

  test('mejorar una serie nunca convierte "sube de peso" en "espera"', () {
    for (final measure in [MeasureType.weightReps, MeasureType.bodyweightReps]) {
      for (final kg in [null, 60.0]) {
        for (var reps = 1; reps <= 25; reps++) {
          ProgressionHint? hint(List<int> last) => progressionHint(
              measure: measure,
              discipline: kg == null && measure == MeasureType.weightReps ? Discipline.bands : Discipline.gym,
              history: [
                day(1, [for (final r in last) s(kg, r)]),
                day(4, [for (var i = 0; i < 3; i++) s(kg, reps)]),
              ],
              now: now,
              unit: WeightUnit.kg);
          if (hint([reps, reps, reps])!.action != HintAction.weight) continue;
          expect(hint([reps, reps, reps + 1])!.action, HintAction.weight, reason: '$measure $kg $reps');
        }
      }
    }
  });

  test('calistenia: repeticiones y luego lastre', () {
    ProgressionHint? body(List<PastEntry> h) => progressionHint(
        measure: MeasureType.bodyweightReps, history: h, now: now, unit: WeightUnit.kg);
    expect(body([day(3, [s(null, 5), s(null, 5)])])!.goals.first, (weightKg: null, reps: 6, holdS: null));
    final up = body([day(3, [s(null, 12), s(null, 12)])])!;
    expect((up.action, up.goals.first.weightKg), (HintAction.weight, 1));
  });

  test('bandas: progresa solo con repeticiones o con peso si se anota', () {
    ProgressionHint? band(List<PastEntry> h, {RoutineItem? target}) => progressionHint(
        measure: MeasureType.weightReps,
        discipline: Discipline.bands,
        history: h,
        now: now,
        unit: WeightUnit.kg,
        target: target);
    // Sin peso (bandas por color): sube repeticiones hasta 15 y luego pide banda más fuerte sin inventar kg.
    final more = band([day(2, [s(null, 12), s(null, 12)])])!;
    expect((more.action, more.goals.first), (HintAction.reps, (weightKg: null, reps: 13, holdS: null)));
    final stronger = band([day(2, [s(null, 15), s(null, 15)])])!;
    expect((stronger.action, stronger.deltaKg, stronger.goals.first),
        (HintAction.weight, 0, (weightKg: null, reps: 10, holdS: null)));
    // Con peso anotado en kg: doble progresión normal.
    final weighted = band([day(2, [s(15, 10), s(15, 10), s(15, 10)])], target: t)!;
    expect((weighted.action, weighted.goals.first), (HintAction.weight, (weightKg: 16.0, reps: 8, holdS: null)));
  });

  test('tiempo sostenido: 5 s más, hasta dos minutos', () {
    ProgressionHint? hold(int sec) => progressionHint(
        measure: MeasureType.holdTime,
        history: [day(2, [s(null, null, hold: sec)])],
        now: now,
        unit: WeightUnit.kg);
    expect(hold(30)!.goals.single.holdS, 35);
    expect(hold(120), isNull);
  });

  test('running: más lejos con tope semanal, y al cubrir la distancia, mejor tiempo', () {
    PastEntry run(int days, double m, int? sec) => PastEntry(date: ago(days), segments: [
          CardioSegment(
              id: '$days', createdAt: now, updatedAt: now, sessionExerciseId: 'e', position: 0, distanceM: m, durationS: sec),
        ]);
    ProgressionHint? hint(List<PastEntry> h, [RoutineItem? target]) => progressionHint(
        measure: MeasureType.distanceTime,
        discipline: Discipline.running,
        history: h,
        now: now,
        unit: WeightUnit.kg,
        target: target);
    expect(hint([run(2, 5000, 1800)])!.distanceM, 5300);
    expect(hint([run(2, 5500, 1800), run(9, 5000, 1700)])!.reason, HintReason.weekly);
    expect(hint([run(2, 5000, 1800), run(9, 5000, 1700)])!.distanceM, 5300);
    expect(hint([run(2, 5000, null)], item(distanceM: 5100))!.distanceM, 5100);
    final pace = hint([run(2, 5000, 1800)], item(distanceM: 5000))!;
    expect((pace.action, pace.distanceM, pace.durationS), (HintAction.pace, 5000, 1780));
    expect(hint([run(2, 5000, null)], item(distanceM: 5000)), isNull);
  });

  test('natación: la serie principal, un poco más rápida o una más', () {
    SwimSet sw(SwimBlock b, int reps, double m, int? time) => SwimSet(
        id: '$b$reps',
        createdAt: now,
        updatedAt: now,
        sessionExerciseId: 'e',
        position: 0,
        block: b,
        reps: reps,
        distanceM: m,
        timeS: time,
        completed: true);
    ProgressionHint? hint(List<SwimSet> sets) => progressionHint(
        measure: MeasureType.swim, history: [PastEntry(date: ago(2), swims: sets)], now: now, unit: WeightUnit.kg);
    final fast = hint([sw(SwimBlock.warmup, 1, 800, 900), sw(SwimBlock.main, 8, 50, 50)])!;
    expect((fast.action, fast.swimReps, fast.durationS), (HintAction.swimPace, 8, 49));
    final more = hint([sw(SwimBlock.main, 8, 50, null)])!;
    expect((more.action, more.swimReps), (HintAction.swimReps, 9));
    expect(hint([sw(SwimBlock.warmup, 1, 400, null)]), isNull);
  });
}
