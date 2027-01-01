import 'dart:convert';

import '../../../data/db/database.dart';
import '../../workout/data/session_repository.dart';

/// Qué secciones adicionales lleva el informe (se eligen en "Personalizar").
class ReportOptions {
  const ReportOptions({
    this.exercisesByMuscle = true,
    this.totalReps = true,
    this.maxWeight = true,
    this.maxReps = true,
    this.distances = true,
    this.rest = true,
    this.generalSummary = true,
    this.distanceSummary = true,
  });

  /// Recuadros del resumen inicial: el general (sesiones, tiempo, volumen y
  /// series) y el de recorridos (distancia, tiempo y velocidad promedio).
  final bool generalSummary, distanceSummary;

  /// Ejercicios hechos, agrupados por grupo muscular.
  final bool exercisesByMuscle;

  /// Columnas de esa tabla.
  final bool totalReps, maxWeight, maxReps;

  /// Recorridos (running, ciclismo, natación), cada uno por su lado.
  final bool distances;

  /// En el detalle del día, el tiempo real entre una serie y la siguiente.
  final bool rest;

  factory ReportOptions.fromJson(String? text) {
    if (text == null || text.isEmpty) return const ReportOptions();
    final m = jsonDecode(text) as Map<String, dynamic>;
    bool b(String k) => m[k] as bool? ?? true;
    return ReportOptions(
      exercisesByMuscle: b('exercisesByMuscle'),
      totalReps: b('totalReps'),
      maxWeight: b('maxWeight'),
      maxReps: b('maxReps'),
      distances: b('distances'),
      rest: b('rest'),
      generalSummary: b('generalSummary'),
      distanceSummary: b('distanceSummary'),
    );
  }

  String toJson() => jsonEncode({
        'exercisesByMuscle': exercisesByMuscle,
        'totalReps': totalReps,
        'maxWeight': maxWeight,
        'maxReps': maxReps,
        'distances': distances,
        'rest': rest,
        'generalSummary': generalSummary,
        'distanceSummary': distanceSummary,
      });

  ReportOptions copyWith({
    bool? exercisesByMuscle,
    bool? totalReps,
    bool? maxWeight,
    bool? maxReps,
    bool? distances,
    bool? rest,
    bool? generalSummary,
    bool? distanceSummary,
  }) =>
      ReportOptions(
        exercisesByMuscle: exercisesByMuscle ?? this.exercisesByMuscle,
        totalReps: totalReps ?? this.totalReps,
        maxWeight: maxWeight ?? this.maxWeight,
        maxReps: maxReps ?? this.maxReps,
        distances: distances ?? this.distances,
        rest: rest ?? this.rest,
        generalSummary: generalSummary ?? this.generalSummary,
        distanceSummary: distanceSummary ?? this.distanceSummary,
      );
}

/// Resumen de un ejercicio en el período (series de trabajo hechas).
class ExerciseReportRow {
  ExerciseReportRow(this.exercise);
  final Exercise exercise;
  int sets = 0, totalReps = 0, maxReps = 0, maxHoldS = 0;
  double maxWeightKg = 0;

  /// Recorridos: distancia total y la de los tramos con tiempo.
  double distanceM = 0, timedDistanceM = 0;
  int durationS = 0, sessions = 0;

  /// Natación: metros nadados y los que tienen tiempo.
  double swimM = 0, swimTimedM = 0;
  int swimS = 0;

  bool get isDistance => distanceM > 0 || swimM > 0;
}

/// Una fila por ejercicio, en el orden en que aparecen.
List<ExerciseReportRow> exerciseRows(List<SessionDetail> details) {
  final rows = <String, ExerciseReportRow>{};
  for (final d in details) {
    final seen = <String>{};
    for (final e in d.exercises) {
      final r = rows.putIfAbsent(e.exercise.id, () => ExerciseReportRow(e.exercise));
      var did = false;
      for (final s in e.sets) {
        if (!s.completed || s.isWarmup) continue;
        did = true;
        r.sets++;
        final reps = s.reps ?? 0;
        r.totalReps += reps;
        if (reps > r.maxReps) r.maxReps = reps;
        if ((s.weightKg ?? 0) > r.maxWeightKg) r.maxWeightKg = s.weightKg!;
        if ((s.holdS ?? 0) > r.maxHoldS) r.maxHoldS = s.holdS!;
      }
      for (final g in e.segments) {
        did = true;
        r.sets++;
        r.distanceM += g.distanceM;
        if (g.durationS != null) {
          r.durationS += g.durationS!;
          r.timedDistanceM += g.distanceM;
        }
      }
      for (final w in e.swims) {
        if (!w.completed) continue;
        did = true;
        r.sets++;
        r.swimM += w.reps * w.distanceM;
        if (w.timeS != null) {
          r.swimS += w.timeS! * w.reps;
          r.swimTimedM += w.reps * w.distanceM;
        }
      }
      if (did && seen.add(e.exercise.id)) r.sessions++;
    }
  }
  return [for (final r in rows.values) if (r.sets > 0) r];
}

/// Tiempo real (s) entre cada serie hecha y la anterior del mismo ejercicio,
/// según la hora en que se marcaron; null si no hay dato (la primera serie o
/// series de antes de guardar la hora).
List<int?> restGaps(List<WorkoutSet> sets) {
  final out = <int?>[];
  DateTime? prev;
  for (final s in sets) {
    final at = s.completed ? s.completedAt : null;
    final gap = at != null && prev != null ? at.difference(prev).inSeconds : null;
    out.add(gap != null && gap > 0 ? gap : null);
    if (at != null) prev = at;
  }
  return out;
}

/// Fechas (locales, por día) del último ciclo de una división: desde el
/// entrenamiento más reciente hacia atrás, hasta tener uno de cada rutina
/// ([routineIds]). Null si no hay ninguno.
({DateTime from, DateTime to})? lastCycle(List<SessionSummary> history, List<String> routineIds) {
  final wanted = routineIds.toSet();
  final seen = <String>{};
  final picked = <DateTime>[];
  // [history] viene del más reciente al más antiguo.
  for (final s in history) {
    final id = s.session.routineId;
    if (id == null || !wanted.contains(id) || seen.contains(id)) {
      if (id != null && seen.contains(id)) break; // ya empezó el ciclo anterior
      continue;
    }
    seen.add(id);
    picked.add(s.session.startedAt.toLocal());
    if (seen.length == wanted.length) break;
  }
  if (picked.isEmpty) return null;
  DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
  return (from: day(picked.last), to: day(picked.first));
}

/// Totales de distancia de [rows]: recorridos (carrera, ciclismo…) y
/// natación, con la parte que tiene tiempo para sacar la velocidad.
({double cardioM, double cardioTimedM, int cardioS, double swimM, double swimTimedM, int swimS}) distanceTotals(
    List<ExerciseReportRow> rows) {
  var cardioM = 0.0, cardioTimedM = 0.0, swimM = 0.0, swimTimedM = 0.0;
  var cardioS = 0, swimS = 0;
  for (final r in rows) {
    cardioM += r.distanceM;
    cardioTimedM += r.timedDistanceM;
    cardioS += r.durationS;
    swimM += r.swimM;
    swimTimedM += r.swimTimedM;
    swimS += r.swimS;
  }
  return (
    cardioM: cardioM,
    cardioTimedM: cardioTimedM,
    cardioS: cardioS,
    swimM: swimM,
    swimTimedM: swimTimedM,
    swimS: swimS,
  );
}
