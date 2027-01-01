/// Informe de progreso de un período: totales, series por grupo muscular y
/// ejercicios que mejoraron o bajaron frente al período anterior de igual
/// duración.
library;

import '../../../data/db/enums.dart';
import '../../progress/domain/progress_math.dart';
import '../../workout/data/session_repository.dart' show SessionDetail;

/// Cambios menores a este porcentaje cuentan como "sin cambios".
const reportStableThresholdPct = 2.0;

/// Período del informe en hora local: [from] incluido, [to] excluido.
class ReportPeriod {
  const ReportPeriod(this.range, this.from, this.to);
  final ChartRange range;
  final DateTime from, to;

  /// Período anterior de la misma duración, para comparar.
  ReportPeriod get previous => ReportPeriod(range, from.subtract(to.difference(from)), from);

  int get days => to.difference(from).inDays;

  /// Semanas del período (al menos 1), para promediar las series.
  double get weeks => days < 7 ? 1 : days / 7;

  bool contains(DateTime localMoment) => !localMoment.isBefore(from) && localMoment.isBefore(to);

  /// Último día incluido.
  DateTime get lastDay => to.subtract(const Duration(days: 1));
}

/// Pasa el período elegido en los chips a fechas concretas. Los períodos
/// fijos terminan hoy (incluido).
ReportPeriod reportPeriod(ChartPeriod p, DateTime today) {
  final end = DateTime(today.year, today.month, today.day + 1);
  if (p.range == ChartRange.custom && p.from != null && p.to != null) {
    final f = p.from!, t = p.to!;
    return ReportPeriod(p.range, DateTime(f.year, f.month, f.day), DateTime(t.year, t.month, t.day + 1));
  }
  if (p.range == ChartRange.today) return ReportPeriod(p.range, DateTime(today.year, today.month, today.day), end);
  final start = rangeStart(today, p.range) ?? DateTime(today.year, today.month - 1, today.day);
  return ReportPeriod(p.range, DateTime(start.year, start.month, start.day + 1), end);
}

enum Trend { up, down, same }

/// Comparación de un ejercicio entre el período anterior y el actual.
class ExerciseChange {
  const ExerciseChange({
    required this.exerciseId,
    required this.metric,
    required this.before,
    required this.after,
  });

  final String exerciseId;
  final ProgressMetric metric;
  final double before, after;

  /// Cambio en %, positivo si mejoró (en el ritmo, bajar es mejorar).
  double get changePct {
    if (before == 0) return 0;
    final pct = (after - before) / before * 100;
    return lowerIsBetter(metric) ? -pct : pct;
  }

  Trend get trend => changePct >= reportStableThresholdPct
      ? Trend.up
      : changePct <= -reportStableThresholdPct
      ? Trend.down
      : Trend.same;
}

/// Qué se compara según cómo se mide el ejercicio: 1RM estimado con carga,
/// repeticiones sin carga, tiempo sostenido o ritmo.
ProgressMetric reportMetric(MeasureType m) => switch (m) {
  MeasureType.weightReps => ProgressMetric.oneRm,
  MeasureType.bodyweightReps => ProgressMetric.reps,
  MeasureType.holdTime => ProgressMetric.hold,
  MeasureType.distanceTime => ProgressMetric.pace,
  MeasureType.swim => ProgressMetric.swimPace,
};

/// Mejor valor de las sesiones (el menor en el ritmo); null si no hay datos.
double? bestOf(Iterable<ExerciseSessionStat> stats, ProgressMetric m) {
  double? best;
  for (final s in stats) {
    final v = metricValue(s, m);
    if (v <= 0) continue;
    if (best == null || (lowerIsBetter(m) ? v < best : v > best)) best = v;
  }
  return best;
}

/// Compara un ejercicio; null si no tiene datos en alguno de los dos
/// períodos.
ExerciseChange? compareExercise({
  required String exerciseId,
  required MeasureType measure,
  required Iterable<ExerciseSessionStat> previous,
  required Iterable<ExerciseSessionStat> current,
}) {
  final m = reportMetric(measure);
  final before = bestOf(previous, m), after = bestOf(current, m);
  if (before == null || after == null) return null;
  return ExerciseChange(exerciseId: exerciseId, metric: m, before: before, after: after);
}

/// Sesión del período (para la hoja de Excel).
typedef ReportSession = ({
  DateTime date,
  String? routineName,
  Duration duration,
  int exercises,
  int sets,
  double volumeKg,
});

/// Una rutina entrenada en el período.
typedef ReportRoutine = ({String id, String name});

/// Todo lo que muestra el informe.
class ReportData {
  const ReportData({
    required this.period,
    required this.generatedAt,
    required this.fullName,
    required this.age,
    required this.heightCm,
    required this.goal,
    required this.photo,
    required this.sessions,
    required this.previousVolumeKg,
    required this.previousSessions,
    required this.weeklyMuscleSets,
    required this.changes,
    required this.bodyWeights,
    this.details = const [],
    this.splitTypes = const [],
    this.routines = const [],
    this.routine,
  });

  /// Rutinas entrenadas en el período, para elegir una sola.
  final List<ReportRoutine> routines;

  /// La rutina a la que se limita el informe; null: todo el período.
  final ReportRoutine? routine;

  /// Tipos de división de las rutinas entrenadas en el período, sin repetir
  /// (vacío si ninguna rutina pertenece a una división).
  final List<SplitType> splitTypes;

  /// Cada entrenamiento del período con todas sus series (detalle y tablas
  /// por ejercicio).
  final List<SessionDetail> details;

  final ReportPeriod period;
  final DateTime generatedAt;
  final String fullName;
  final int? age;
  final double? heightCm;
  final Goal? goal;

  /// Nombre del archivo de la foto de perfil.
  final String? photo;
  final List<ReportSession> sessions;
  final double previousVolumeKg;
  final int previousSessions;

  /// Series promedio por semana de cada grupo muscular (id → series).
  final Map<String, double> weeklyMuscleSets;
  final List<ExerciseChange> changes;

  /// Pesos corporales del período, en orden.
  final List<({DateTime date, double weightKg, double? muscleMassKg, double? bodyFatPct, double? skeletalMassKg})> bodyWeights;

  Duration get totalDuration => sessions.fold(Duration.zero, (a, s) => a + s.duration);
  double get volumeKg => sessions.fold(0.0, (a, s) => a + s.volumeKg);
  int get setCount => sessions.fold(0, (a, s) => a + s.sets);

  /// Cambio del volumen frente al período anterior en % (null sin datos).
  double? get volumeChangePct =>
      previousVolumeKg <= 0 ? null : (volumeKg - previousVolumeKg) / previousVolumeKg * 100;

  List<ExerciseChange> _by(Trend t) => [
    for (final c in changes)
      if (c.trend == t) c,
  ]..sort((a, b) => b.changePct.abs().compareTo(a.changePct.abs()));

  List<ExerciseChange> get improved => _by(Trend.up);
  List<ExerciseChange> get worsened => _by(Trend.down);
  List<ExerciseChange> get stable => _by(Trend.same);
}

/// Edad cumplida en [on].
int ageOn(DateTime birth, DateTime on) {
  var age = on.year - birth.year;
  if (on.month < birth.month || (on.month == birth.month && on.day < birth.day)) age--;
  return age;
}
