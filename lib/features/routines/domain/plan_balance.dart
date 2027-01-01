/// Equilibrio semanal: las series que suman por músculo las rutinas
/// planeadas, antes de hacerlas. Cuenta igual que Progreso → Series.
library;

import '../../progress/domain/muscle_sets.dart' show secondaryWeight;

/// Un ejercicio de una rutina y los músculos que trabaja.
typedef PlannedExercise = ({
  String routineId,
  String exerciseId,
  int sets,
  String? primaryGroupId,
  List<String> otherGroupIds,
});

/// Lo que un ejercicio de una rutina le suma a un músculo en la semana.
typedef Contribution = ({PlannedExercise item, int times, bool isPrimary, double sets});

/// Músculo → lo que le suma cada ejercicio, de mayor a menor. [times] son las
/// veces por semana de cada rutina.
Map<String, List<Contribution>> planBalance(
    Iterable<PlannedExercise> items, Map<String, int> times) {
  final out = <String, List<Contribution>>{};
  for (final i in items) {
    final n = times[i.routineId] ?? 0;
    if (n <= 0 || i.sets <= 0) continue;
    void add(String group, bool primary) => (out[group] ??= [])
        .add((item: i, times: n, isPrimary: primary, sets: i.sets * n * (primary ? 1 : secondaryWeight)));
    if (i.primaryGroupId case final g?) add(g, true);
    for (final g in i.otherGroupIds) {
      if (g != i.primaryGroupId) add(g, false);
    }
  }
  for (final l in out.values) {
    l.sort((a, b) => b.sets.compareTo(a.sets));
  }
  return out;
}

double totalSets(Iterable<Contribution>? list) =>
    (list ?? const []).fold(0, (sum, c) => sum + c.sets);
