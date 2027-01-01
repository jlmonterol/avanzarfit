import 'dart:math' as math;

import '../../../data/db/database.dart';

/// Sugerencia de progresión: qué intentar hoy en un ejercicio según las
/// últimas veces. Solo propone; nunca cambia nada sin que la persona lo pida.

/// Una sesión anterior de un ejercicio.
class PastEntry {
  const PastEntry({required this.date, this.sets = const [], this.segments = const [], this.swims = const []});
  final DateTime date;
  final List<WorkoutSet> sets;
  final List<CardioSegment> segments;
  final List<SwimSet> swims;

  /// Series que cuentan: con algo anotado y sin calentamiento.
  List<WorkoutSet> get work =>
      [for (final s in sets) if (!s.isWarmup && ((s.reps ?? 0) > 0 || (s.holdS ?? 0) > 0)) s];
}

/// Qué hacer hoy.
enum HintAction { weight, reps, completeSets, hold, deload, repeat, distance, pace, swimPace, swimReps }

/// Por qué.
enum HintReason { topReached, reserve, belowTop, stalled, failure, layoff, missingSets, hold, moreDistance, betterPace, weekly, swimPace, swimReps }

/// Valores que [ProgressionHint] propone para una serie.
typedef SetGoal = ({double? weightKg, int? reps, int? holdS});

class ProgressionHint {
  const ProgressionHint(
    this.action,
    this.reason, {
    this.goals = const [],
    this.deltaKg = 0,
    this.targetReps = 0,
    this.targetSets = 0,
    this.days = 0,
    this.distanceM = 0,
    this.durationS = 0,
    this.swimReps = 0,
    this.assumedRange,
    this.someAtTop = false,
  });

  final HintAction action;
  final HintReason reason;

  /// Una meta por serie; vacío = no hay nada que aplicar.
  final List<SetGoal> goals;

  /// Cuánto sube el peso.
  final double deltaKg;

  /// Tope del rango de repeticiones.
  final int targetReps;
  final int targetSets;

  /// Días sin hacer el ejercicio.
  final int days;
  final double distanceM;
  final int durationS;
  final int swimReps;

  /// Rango de repeticiones que usó la app porque la rutina no fija uno.
  final RepRange? assumedRange;

  /// Alguna serie ya llegó al tope: solo faltan las demás.
  final bool someAtTop;

  /// Todas las series con la misma meta.
  bool get uniform => goals.isNotEmpty && goals.every((g) => g == goals.first);
}

/// Días sin hacer un ejercicio a partir de los cuales conviene retomar igual.
const layoffDays = 21;

/// Sesiones seguidas sin mejorar para proponer bajar el peso.
const stallSessions = 3;

/// Paso por defecto: 2,5 kg o 5 lb; la mitad (o menos) con pesos livianos.
double defaultStepKg(double weightKg, WeightUnit unit) => unit == WeightUnit.kg
    ? (weightKg < 20 ? 1 : 2.5)
    : (weightKg < 45 * _kgPerLb ? 2.5 : 5) * _kgPerLb;

const _kgPerLb = 0.45359237;

/// Repeticiones en reserva de una serie; 0 si fue al fallo; null si no se anotó.
int? effectiveRir(WorkoutSet s) => s.isFailure ? 0 : s.rir;

typedef RepRange = ({int min, int max});

/// Rango fijado en la rutina; null si no tiene.
RepRange? routineRange(int? min, int? max) {
  if (min == null && max == null) return null;
  final a = min ?? max!, b = max ?? min!;
  return (min: math.min(a, b), max: math.max(a, b));
}

/// Rango cuando la rutina no fija uno: 8 a 12, salvo que se entrene claramente
/// con pocas o con muchas repeticiones. Hacer alguna repetición de más nunca
/// lo cambia: superar la meta no puede alejarla.
///
/// [past] va de la sesión más reciente a la más antigua, con sus series que cuentan.
RepRange inferredRange(List<List<WorkoutSet>> past) {
  bool allLow(List<WorkoutSet> sets) => sets.every((s) => (s.reps ?? 0) <= 5);
  bool allHigh(List<WorkoutSet> sets) => sets.every((s) => (s.reps ?? 0) >= 15);
  final last = past.first, before = past.skip(1);
  final top = _top(last);
  final best = last.fold(0, (a, s) => math.max(a, s.reps ?? 0));
  // Con este mismo peso se venía de hasta 5: pasar a 6 no cambia el rango.
  if (allLow(last) || before.any((b) => (_top(b) - top).abs() <= 0.01 && allLow(b))) return (min: 3, max: 5);
  // De 13 a 15 tras subir de peso se sigue en el rango alto que ya se traía.
  if (allHigh(last) || (best >= 13 && before.any(allHigh))) return (min: 15, max: 20);
  return (min: 8, max: 12);
}

/// [history] va de la más reciente a la más antigua, sin la de hoy.
ProgressionHint? progressionHint({
  required MeasureType measure,
  required List<PastEntry> history,
  required DateTime now,
  required WeightUnit unit,
  Discipline discipline = Discipline.gym,
  double? stepKg,
  RoutineItem? target,
}) {
  // Paso 0: la persona apagó las sugerencias de este ejercicio.
  if (stepKg == 0) return null;
  return switch (measure) {
    MeasureType.weightReps || MeasureType.bodyweightReps =>
      _strength(measure, discipline, history, now, unit, stepKg, target),
    MeasureType.holdTime => _hold(history, now),
    MeasureType.distanceTime => _cardio(history, now, discipline, target),
    MeasureType.swim => _swim(history, now),
  };
}

ProgressionHint? _layoff(DateTime last, DateTime now) {
  final days = now.difference(last).inDays;
  return days > layoffDays ? ProgressionHint(HintAction.repeat, HintReason.layoff, days: days) : null;
}

double _top(List<WorkoutSet> sets) => sets.fold(0.0, (a, s) => math.max(a, s.weightKg ?? 0));
int _reps(List<WorkoutSet> sets) => sets.fold(0, (a, s) => a + (s.reps ?? 0));

ProgressionHint? _strength(MeasureType measure, Discipline discipline, List<PastEntry> history, DateTime now,
    WeightUnit unit, double? stepKg, RoutineItem? target) {
  final past = [for (final h in history) if (_reps(h.work) > 0) h];
  if (past.isEmpty) return null;
  final last = [for (final s in past.first.work) if ((s.reps ?? 0) > 0) s];
  final top = _top(last);
  final unweightedBand = discipline == Discipline.bands && top <= 0;
  // En el gimnasio, sin peso anotado no hay cómo sugerir.
  if (measure == MeasureType.weightReps && !unweightedBand && top <= 0) return null;
  final layoff = _layoff(past.first.date, now);
  if (layoff != null) return layoff;

  // Sin peso ni rutina: en calistenia se sube de 5 a 12 (o a 20 si todas pasan de 15); en bandas, de 10 a 15.
  final fixed = routineRange(target?.targetRepsMin, target?.targetRepsMax);
  final RepRange range = fixed ??
      (top > 0
          ? inferredRange([for (final h in past) h.work])
          : measure == MeasureType.bodyweightReps
              ? (min: 5, max: last.every((s) => s.reps! >= 15) ? 20 : 12)
              : (min: 10, max: 15));
  final assumed = fixed == null ? range : null;
  final step = stepKg ?? defaultStepKg(top, unit);
  final efforts = [for (final s in last) effectiveRir(s)];
  final failed = efforts.contains(0);
  final enoughSets = last.length >= (target?.targetSets ?? 1);
  final allTop = last.every((s) => s.reps! >= range.max);
  final reserve = efforts.every((r) => r != null && r >= 3) && last.every((s) => s.reps! >= range.min);

  if (enoughSets && (allTop || reserve)) {
    // Con repeticiones fijas, llegar al fallo indica que aún no sobra nada.
    if (failed && range.min == range.max) {
      return const ProgressionHint(HintAction.repeat, HintReason.failure);
    }
    return ProgressionHint(
      HintAction.weight,
      allTop ? HintReason.topReached : HintReason.reserve,
      deltaKg: unweightedBand ? 0 : step,
      targetReps: range.max,
      assumedRange: assumed,
      goals: [
        for (final s in last)
          (weightKg: unweightedBand ? null : (s.weightKg ?? 0) + step, reps: range.min, holdS: null),
      ],
    );
  }

  if (top > 0 && _stalled(past)) {
    // Un 10 % menos, en múltiplos del paso, y al menos un paso.
    double lower(double kg) => math.max(0, math.min((kg * 0.9 / step).round() * step, kg - step));
    if (lower(top) > 0) {
      return ProgressionHint(
        HintAction.deload,
        HintReason.stalled,
        targetReps: range.max,
        assumedRange: assumed,
        goals: [for (final s in last) (weightKg: lower(s.weightKg ?? 0), reps: range.max, holdS: null)],
      );
    }
  }

  if (allTop) {
    return ProgressionHint(HintAction.completeSets, HintReason.missingSets, targetSets: target!.targetSets!);
  }
  return ProgressionHint(
    HintAction.reps,
    HintReason.belowTop,
    targetReps: range.max,
    someAtTop: last.any((s) => s.reps! >= range.max),
    assumedRange: assumed,
    goals: [
      for (final s in last)
        (weightKg: s.weightKg, reps: math.max(s.reps!, math.min(s.reps! + 1, range.max)), holdS: null),
    ],
  );
}

/// Ninguna de las últimas [stallSessions] sesiones superó a la anterior a
/// ellas (más peso, o igual peso con más repeticiones). Si ya se bajó el
/// peso, se está volviendo a subir: no cuenta.
bool _stalled(List<PastEntry> past) {
  if (past.length <= stallSessions) return false;
  final base = past[stallSessions].work;
  final baseTop = _top(base), baseReps = _reps(base);
  for (final h in past.take(stallSessions)) {
    final top = _top(h.work);
    if (top > baseTop + 0.01) return false;
    if ((top - baseTop).abs() <= 0.01 && _reps(h.work) > baseReps) return false;
  }
  return _top(past.first.work) >= baseTop * 0.95;
}

ProgressionHint? _hold(List<PastEntry> history, DateTime now) {
  final past = [for (final h in history) if (h.work.any((s) => (s.holdS ?? 0) > 0)) h];
  if (past.isEmpty) return null;
  final layoff = _layoff(past.first.date, now);
  if (layoff != null) return layoff;
  final last = [for (final s in past.first.work) if ((s.holdS ?? 0) > 0) s];
  // Más de dos minutos ya no aporta: mejor una variante más difícil.
  if (last.every((s) => s.holdS! >= 120)) return null;
  return ProgressionHint(HintAction.hold, HintReason.hold,
      goals: [for (final s in last) (weightKg: s.weightKg, reps: null, holdS: s.holdS! + 5)]);
}

double _distance(PastEntry h) => h.segments.fold(0.0, (a, s) => a + s.distanceM);

ProgressionHint? _cardio(List<PastEntry> history, DateTime now, Discipline discipline, RoutineItem? target) {
  final past = [for (final h in history) if (_distance(h) > 0) h];
  if (past.isEmpty) return null;
  final layoff = _layoff(past.first.date, now);
  if (layoff != null) return layoff;
  final last = past.first;
  final distance = _distance(last);
  final goal = target?.targetDistanceM;

  // La distancia de la rutina ya se cubre: mejorar el tiempo un 1 %.
  if (goal != null && goal > 0 && distance >= goal * 0.99) {
    if (last.segments.any((s) => s.durationS == null)) return null;
    final time = last.segments.fold(0, (a, s) => a + s.durationS!) * goal / distance;
    if (time < 60) return null;
    return ProgressionHint(HintAction.pace, HintReason.betterPace,
        distanceM: goal, durationS: (time * 0.99 / 5).floor() * 5);
  }

  // Un 5 % más, sin pasar en un 10 % lo más largo de antes de esta semana.
  final unit = discipline == Discipline.cycling ? 500 : 100;
  var next = math.max(distance * 1.05, distance + unit);
  if (goal != null && goal > 0) next = math.min(next, goal);
  final before = [
    for (final h in past)
      if (now.difference(h.date).inDays >= 7) _distance(h),
  ];
  if (before.isNotEmpty) {
    final cap = before.reduce(math.max) * 1.10;
    if (distance >= cap - unit / 2) return const ProgressionHint(HintAction.repeat, HintReason.weekly);
    next = math.min(next, cap);
  }
  return ProgressionHint(HintAction.distance, HintReason.moreDistance,
      distanceM: goal != null && next == goal ? goal : (next / unit).round() * unit.toDouble());
}

ProgressionHint? _swim(List<PastEntry> history, DateTime now) {
  // La serie principal: la más larga del bloque principal.
  List<SwimSet> main(PastEntry h) => [for (final s in h.swims) if (s.block == SwimBlock.main) s];
  final past = [for (final h in history) if (main(h).isNotEmpty) h];
  if (past.isEmpty) return null;
  final layoff = _layoff(past.first.date, now);
  if (layoff != null) return layoff;
  final s = main(past.first).reduce((a, b) => b.reps * b.distanceM > a.reps * a.distanceM ? b : a);
  final time = s.timeS;
  if (time != null && time > 10) {
    return ProgressionHint(HintAction.swimPace, HintReason.swimPace,
        swimReps: s.reps, distanceM: s.distanceM, durationS: math.min(time - 1, (time * 0.99).round()));
  }
  return ProgressionHint(HintAction.swimReps, HintReason.swimReps, swimReps: s.reps + 1, distanceM: s.distanceM);
}
