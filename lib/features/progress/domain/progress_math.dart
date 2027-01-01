import '../../../data/db/database.dart';

/// 1RM estimado con la fórmula de Epley: peso × (1 + reps / 30).
/// Con una sola repetición es el mismo peso.
double epley1rm(double weightKg, int reps) {
  if (reps <= 0 || weightKg <= 0) return 0;
  if (reps == 1) return weightKg;
  return weightKg * (1 + reps / 30);
}

/// Lo hecho en un ejercicio dentro de una sesión terminada.
class ExerciseSessionStat {
  const ExerciseSessionStat({
    required this.sessionId,
    required this.date,
    required this.sets,
    this.maxWeightKg = 0,
    this.maxReps = 0,
    this.totalReps = 0,
    this.volumeKg = 0,
    this.best1rmKg = 0,
    this.maxHoldS = 0,
    this.totalHoldS = 0,
    this.distanceM = 0,
    this.durationS = 0,
    this.timedDistanceM = 0,
    this.swimDistanceM = 0,
    this.swimTimedDistanceM = 0,
    this.swimTimeS = 0,
  });

  final String sessionId;
  final DateTime date;
  final int sets;

  /// Carga máxima (gimnasio) o lastre máximo (calistenia).
  final double maxWeightKg;
  final int maxReps;
  final int totalReps;

  /// Volumen: suma de carga × reps; en calistenia la carga incluye el peso
  /// corporal.
  final double volumeKg;
  final double best1rmKg;
  final int maxHoldS;
  final int totalHoldS;
  final double distanceM;

  /// Segundos de los tramos con tiempo y su distancia (para el ritmo).
  final int durationS;
  final double timedDistanceM;

  /// Natación: metros nadados (series hechas).
  final double swimDistanceM;

  /// Natación: metros y segundos de las series con tiempo (para el ritmo).
  final double swimTimedDistanceM;
  final int swimTimeS;

  /// Natación: segundos por 100 m (0 si no hay tiempos).
  double get swimPacePer100m => swimTimedDistanceM <= 0 ? 0 : swimTimeS / swimTimedDistanceM * 100;

  /// Segundos por kilómetro (0 si no hay distancia).
  double get paceSPerKm => timedDistanceM <= 0 ? 0 : durationS / (timedDistanceM / 1000);

  /// Calcula la estadística a partir de las series hechas (sin
  /// calentamiento) o los tramos de un ejercicio en una sesión.
  factory ExerciseSessionStat.from({
    required String sessionId,
    required DateTime date,
    required Exercise exercise,
    required List<WorkoutSet> sets,
    required List<CardioSegment> segments,
    List<SwimSet> swims = const [],
    double? bodyweightKg,
  }) {
    final swum = swims.where((s) => s.completed).toList();
    var swimM = 0.0, timedM = 0.0, swimT = 0;
    for (final s in swum) {
      swimM += s.reps * s.distanceM;
      if ((s.timeS ?? 0) > 0) {
        timedM += s.reps * s.distanceM;
        swimT += s.reps * s.timeS!;
      }
    }
    final work = sets.where((s) => s.completed && !s.isWarmup).toList();
    var maxW = 0.0, vol = 0.0, best = 0.0;
    var maxR = 0, totR = 0, maxH = 0, totH = 0;
    final bw = exercise.usesBodyweight ? (bodyweightKg ?? 0) : 0.0;
    for (final s in work) {
      final w = s.weightKg ?? 0;
      final r = s.reps ?? 0;
      if (w > maxW) maxW = w;
      if (r > maxR) maxR = r;
      totR += r;
      final load = w + bw;
      vol += load * r;
      final e = epley1rm(load, r);
      if (e > best) best = e;
      final h = s.holdS ?? 0;
      if (h > maxH) maxH = h;
      totH += h;
    }
    return ExerciseSessionStat(
      sessionId: sessionId,
      date: date,
      sets: work.length + segments.length + swum.length,
      maxWeightKg: maxW,
      maxReps: maxR,
      totalReps: totR,
      volumeKg: vol,
      best1rmKg: best,
      maxHoldS: maxH,
      totalHoldS: totH,
      distanceM: segments.fold(0.0, (a, s) => a + s.distanceM),
      durationS: segments.fold(0, (a, s) => a + (s.durationS ?? 0)),
      timedDistanceM: segments.fold(0.0, (a, s) => a + (s.durationS == null ? 0 : s.distanceM)),
      swimDistanceM: swimM,
      swimTimedDistanceM: timedM,
      swimTimeS: swimT,
    );
  }
}

/// Qué se mide en las gráficas y comparaciones.
enum ProgressMetric { weight, reps, volume, oneRm, hold, distance, pace, swimDistance, swimPace }

double metricValue(ExerciseSessionStat s, ProgressMetric m) => switch (m) {
      ProgressMetric.weight => s.maxWeightKg,
      ProgressMetric.reps => s.maxReps.toDouble(),
      ProgressMetric.volume => s.volumeKg,
      ProgressMetric.oneRm => s.best1rmKg,
      ProgressMetric.hold => s.maxHoldS.toDouble(),
      ProgressMetric.distance => s.distanceM,
      ProgressMetric.pace => s.paceSPerKm,
      ProgressMetric.swimDistance => s.swimDistanceM,
      ProgressMetric.swimPace => s.swimPacePer100m,
    };

/// En el ritmo, menos es mejor.
bool lowerIsBetter(ProgressMetric m) => m == ProgressMetric.pace || m == ProgressMetric.swimPace;

List<ProgressMetric> metricsFor(MeasureType m) => switch (m) {
      MeasureType.weightReps => const [
          ProgressMetric.weight,
          ProgressMetric.reps,
          ProgressMetric.volume,
          ProgressMetric.oneRm,
        ],
      MeasureType.bodyweightReps => const [
          ProgressMetric.reps,
          ProgressMetric.volume,
          ProgressMetric.weight,
          ProgressMetric.oneRm,
        ],
      MeasureType.holdTime => const [ProgressMetric.hold, ProgressMetric.weight],
      MeasureType.distanceTime => const [ProgressMetric.distance, ProgressMetric.pace],
      MeasureType.swim => const [ProgressMetric.swimDistance, ProgressMetric.swimPace],
    };

/// Momentos contra los que se compara.
enum ComparePeriod { week, fortnight, month, quarter, half, year }

DateTime referenceDate(DateTime today, ComparePeriod p) {
  final d = DateTime(today.year, today.month, today.day);
  return switch (p) {
    ComparePeriod.week => d.subtract(const Duration(days: 7)),
    ComparePeriod.fortnight => d.subtract(const Duration(days: 15)),
    ComparePeriod.month => DateTime(d.year, d.month - 1, d.day),
    ComparePeriod.quarter => DateTime(d.year, d.month - 3, d.day),
    ComparePeriod.half => DateTime(d.year, d.month - 6, d.day),
    ComparePeriod.year => DateTime(d.year - 1, d.month, d.day),
  };
}

/// Una fila de comparación: la sesión de referencia (la más reciente en o
/// antes de la fecha) frente a la última.
class Comparison<T> {
  const Comparison(this.period, this.reference);
  final ComparePeriod period;
  final T? reference;
}

/// Para cada período, la entrada más reciente con fecha (local) en o antes
/// de la fecha de referencia, sin contar la última. [items] en orden
/// cronológico.
List<Comparison<T>> comparisons<T>(
  List<T> items,
  DateTime Function(T) dateOf,
  DateTime today,
) {
  final candidates = items.isEmpty ? <T>[] : items.sublist(0, items.length - 1);
  return [
    for (final p in ComparePeriod.values)
      Comparison(p, _lastOnOrBefore(candidates, dateOf, referenceDate(today, p))),
  ];
}

T? _lastOnOrBefore<T>(List<T> items, DateTime Function(T) dateOf, DateTime ref) {
  final limit = DateTime(ref.year, ref.month, ref.day + 1); // fin del día
  T? found;
  for (final i in items) {
    if (dateOf(i).toLocal().isBefore(limit)) found = i;
  }
  return found;
}

/// Cambio porcentual de [from] a [to] (null si no se puede calcular).
double? percentChange(double from, double to) => from == 0 ? null : (to - from) / from * 100;

/// Récord con la sesión y fecha en que se logró.
class RecordEntry {
  const RecordEntry(this.value, this.stat);
  final double value;
  final ExerciseSessionStat stat;
}

/// Mejor valor de cada métrica en todo el historial.
Map<ProgressMetric, RecordEntry> records(List<ExerciseSessionStat> history, List<ProgressMetric> metrics) {
  final out = <ProgressMetric, RecordEntry>{};
  for (final m in metrics) {
    for (final s in history) {
      final v = metricValue(s, m);
      if (v <= 0) continue;
      final cur = out[m];
      final better = cur == null || (lowerIsBetter(m) ? v < cur.value : v > cur.value);
      if (better) out[m] = RecordEntry(v, s);
    }
  }
  return out;
}

/// Filtro de período para las gráficas.
enum ChartRange { today, week, fortnight, month, quarter, half, year, all, custom }

DateTime? rangeStart(DateTime today, ChartRange r) => switch (r) {
      ChartRange.today => DateTime(today.year, today.month, today.day),
      ChartRange.week => DateTime(today.year, today.month, today.day - 7),
      ChartRange.fortnight => DateTime(today.year, today.month, today.day - 15),
      ChartRange.month => DateTime(today.year, today.month - 1, today.day),
      ChartRange.quarter => DateTime(today.year, today.month - 3, today.day),
      ChartRange.half => DateTime(today.year, today.month - 6, today.day),
      ChartRange.year => DateTime(today.year - 1, today.month, today.day),
      ChartRange.all || ChartRange.custom => null,
    };

/// Período elegido: uno fijo o uno personalizado entre dos fechas
/// (ambas incluidas).
class ChartPeriod {
  const ChartPeriod(this.range, {this.from, this.to});
  final ChartRange range;
  final DateTime? from, to;

  /// Si [moment] (hora local) cae dentro del período.
  bool contains(DateTime moment, DateTime today) {
    if (range == ChartRange.custom) {
      final f = from, t = to;
      if (f != null && moment.isBefore(DateTime(f.year, f.month, f.day))) return false;
      if (t != null && !moment.isBefore(DateTime(t.year, t.month, t.day + 1))) return false;
      return true;
    }
    final start = rangeStart(today, range);
    return start == null || !moment.isBefore(start);
  }
}
