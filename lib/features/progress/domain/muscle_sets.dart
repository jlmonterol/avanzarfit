/// Series semanales por grupo muscular.
///
/// Cada serie hecha (no de calentamiento) suma 1 a los músculos principales
/// del ejercicio y 0,5 a los secundarios.
library;

/// Una serie hecha y el papel del músculo en ese ejercicio.
typedef MuscleSetRow = ({String muscleGroupId, bool isPrimary, int sets});

const secondaryWeight = 0.5;

Map<String, double> muscleSets(Iterable<MuscleSetRow> rows) {
  final out = <String, double>{};
  for (final r in rows) {
    out[r.muscleGroupId] = (out[r.muscleGroupId] ?? 0) + r.sets * (r.isPrimary ? 1 : secondaryWeight);
  }
  return out;
}

enum SetsStatus { none, low, optimal, high }

SetsStatus setsStatus(double sets, int min, int max) {
  if (sets <= 0) return SetsStatus.none;
  if (sets < min) return SetsStatus.low;
  if (sets > max) return SetsStatus.high;
  return SetsStatus.optimal;
}

/// Lunes de la semana de [day] (hora local, a medianoche).
DateTime weekStart(DateTime day) {
  final d = DateTime(day.year, day.month, day.day);
  return d.subtract(Duration(days: d.weekday - DateTime.monday));
}
