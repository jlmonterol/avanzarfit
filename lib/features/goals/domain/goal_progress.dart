import 'dart:math' as math;

import '../../../data/db/database.dart';

/// Un registro que cuenta para una meta. [day] es el día local, sin hora.
class GoalPoint {
  const GoalPoint(this.day, this.value, {this.sessionId});
  final DateTime day;
  final double value;
  final String? sessionId;
}

/// Avance de una meta, calculado con los registros.
class GoalProgress {
  const GoalProgress({
    required this.fraction,
    this.current,
    this.achievedOn,
    this.achievedSessionId,
    this.weeksDone = 0,
    this.daysThisWeek = 0,
  });

  /// De 0 a 1.
  final double fraction;

  /// Valor de hoy (el mejor o el último, según la meta); null sin registros.
  final double? current;

  /// Día en que se logró por primera vez.
  final DateTime? achievedOn;
  final String? achievedSessionId;

  /// Constancia: semanas seguidas cumplidas y días de esta semana.
  final int weeksDone, daysThisWeek;

  bool get achieved => achievedOn != null;
}

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// En el peso, la grasa y las medidas cuenta el último valor y se puede
/// querer subir o bajar.
bool isBodyGoal(GoalKind k) =>
    k == GoalKind.bodyWeight || k == GoalKind.bodyFat || k == GoalKind.measure;

/// Días hacia atrás en los que se busca el punto de partida de un ejercicio:
/// quien vuelve tras una pausa larga puede ponerse de meta una marca vieja.
const goalBaselineDays = 90;

/// Valor de partida: el último en las metas de cuerpo; en las demás, el mejor
/// de los últimos [goalBaselineDays] días. [points] en orden cronológico.
double? goalBaseline(GoalKind kind, List<GoalPoint> points, DateTime today) {
  final t = dayOf(today);
  final past = points.where((p) => !p.day.isAfter(t));
  if (kind == GoalKind.consistency || past.isEmpty) return null;
  if (isBodyGoal(kind)) return past.last.value;
  final from = DateTime(t.year, t.month, t.day - goalBaselineDays);
  final recent = [for (final p in past) if (!p.day.isBefore(from)) p.value];
  if (recent.isEmpty) return null;
  return recent.reduce(kind == GoalKind.distanceTime ? math.min : math.max);
}

/// Si [target] tiene sentido partiendo de [baseline].
bool goalTargetIsAhead(GoalKind kind, double target, double? baseline) {
  if (baseline == null || kind == GoalKind.consistency) return true;
  if (isBodyGoal(kind)) return (target - baseline).abs() >= 0.05;
  return kind == GoalKind.distanceTime ? target < baseline : target > baseline + 1e-6;
}

/// Calcula el avance. [points] en orden cronológico; en constancia, un punto
/// por entrenamiento.
GoalProgress goalProgress(UserGoal g, List<GoalPoint> points, DateTime now) {
  final start = dayOf(g.startDate);
  if (g.kind == GoalKind.consistency) return _consistency(g, points, start, dayOf(now));
  final since = [for (final p in points) if (!p.day.isBefore(start)) p];
  final body = isBodyGoal(g.kind);

  // Sin valor de partida: en cuerpo y tiempo se parte del primer registro; en
  // lo demás, de cero.
  final fromFirst = body || g.kind == GoalKind.distanceTime;
  final from = g.startValue ?? (fromFirst ? since.firstOrNull?.value : 0.0);
  if (from == null) return const GoalProgress(fraction: 0);

  final down = g.kind == GoalKind.distanceTime || (body && g.target < from);
  // Tolerancia para los redondeos al convertir lb o pulgadas.
  const eps = 0.005;
  bool reached(double v) => down ? v <= g.target + eps : v >= g.target - eps;
  final hit = since.where((p) => reached(p.value)).firstOrNull;

  double? current = g.startValue;
  for (final p in since) {
    final c = current;
    current = body || c == null ? p.value : (down ? math.min(c, p.value) : math.max(c, p.value));
  }
  final span = g.target - from;
  final fraction = hit != null
      ? 1.0
      : current == null || span.abs() < 1e-9
          ? 0.0
          // Sin llegar no se muestra completa.
          : ((current - from) / span).clamp(0.0, 0.99);
  return GoalProgress(
    fraction: fraction,
    current: current,
    achievedOn: hit?.day,
    achievedSessionId: hit?.sessionId,
  );
}

DateTime _monday(DateTime d) => DateTime(d.year, d.month, d.day - (d.weekday - 1));

/// Días distintos con entrenamiento por semana (lunes a domingo). La semana
/// en curso suma al cumplirse, pero no corta la racha.
GoalProgress _consistency(UserGoal g, List<GoalPoint> points, DateTime start, DateTime today) {
  final perWeek = math.max(1, g.target.round()), weeks = math.max(1, g.weeks ?? 1);
  final byDay = <DateTime, String?>{};
  for (final p in points) {
    byDay.putIfAbsent(p.day, () => p.sessionId);
  }
  final thisWeek = _monday(today);
  var streak = 0, daysThisWeek = 0;
  DateTime? achievedOn;
  for (var w = _monday(start); !w.isAfter(thisWeek); w = DateTime(w.year, w.month, w.day + 7)) {
    final days = [
      for (var i = 0; i < 7; i++)
        if (byDay.containsKey(DateTime(w.year, w.month, w.day + i))) DateTime(w.year, w.month, w.day + i),
    ];
    if (w == thisWeek) daysThisWeek = days.length;
    if (days.length >= perWeek) {
      streak++;
      if (streak == weeks) achievedOn ??= days[perWeek - 1];
    } else if (w != thisWeek) {
      streak = 0;
    }
  }
  final done = achievedOn != null ? weeks : math.min(streak, weeks);
  // La semana en curso, si aún no se cumple, suma en proporción.
  final partial = daysThisWeek < perWeek ? daysThisWeek / perWeek : 0.0;
  return GoalProgress(
    fraction: achievedOn != null ? 1 : ((done + partial) / weeks).clamp(0.0, 0.99),
    current: done.toDouble(),
    achievedOn: achievedOn,
    achievedSessionId: achievedOn == null ? null : byDay[achievedOn],
    weeksDone: done,
    daysThisWeek: daysThisWeek,
  );
}
