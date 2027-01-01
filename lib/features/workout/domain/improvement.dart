import '../../../data/db/enums.dart';
import '../../progress/domain/progress_math.dart';
import '../../report/domain/report.dart' show bestOf, reportMetric;

/// Mejora de un ejercicio en un entrenamiento frente a la vez anterior.
typedef Improvement = ({ProgressMetric metric, double before, double after, bool record});

/// Compara el entrenamiento [sessionId] con la última vez que se hizo el
/// ejercicio (según la métrica principal: 1RM estimado, repeticiones, tiempo
/// sostenido o ritmo). Devuelve null si no mejoró o si es la primera vez.
/// [record] indica que supera el mejor valor de todas las veces anteriores.
Improvement? improvementIn(List<ExerciseSessionStat> history, String sessionId, MeasureType measure) {
  final i = history.indexWhere((s) => s.sessionId == sessionId);
  if (i <= 0) return null;
  final m = reportMetric(measure);
  final after = metricValue(history[i], m);
  if (after <= 0) return null;
  final previous = history.sublist(0, i);
  final last = previous.lastWhere((s) => metricValue(s, m) > 0, orElse: () => previous.last);
  final before = metricValue(last, m);
  if (before <= 0) return null;
  bool better(double a, double b) => lowerIsBetter(m) ? a < b : a > b;
  // Diferencias mínimas (redondeo) no cuentan como mejora.
  if (!better(after, before) || (after - before).abs() < 0.0005 * before) return null;
  final best = bestOf(previous, m);
  return (metric: m, before: before, after: after, record: best == null || better(after, best));
}
