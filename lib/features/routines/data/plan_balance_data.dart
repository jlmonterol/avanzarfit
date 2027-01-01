import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../catalog/data/catalog_repository.dart';
import '../domain/plan_balance.dart';
import 'split_repository.dart';

/// Ejercicios de fuerza de las rutinas activas. La natación y el cardio no se
/// cuentan por series.
final plannedExercisesProvider = Provider<AsyncValue<List<PlannedExercise>>>((ref) {
  final rows = ref.watch(_strengthItemsProvider).value;
  final byId = ref.watch(exerciseByIdProvider).value;
  if (rows == null || byId == null) return const AsyncLoading();
  return AsyncData([
    for (final i in rows)
      (
        routineId: i.routineId,
        exerciseId: i.exerciseId,
        // Sin series escritas, el entrenamiento empieza con una.
        sets: i.targetSets ?? 1,
        primaryGroupId: byId[i.exerciseId]?.primaryGroupId,
        otherGroupIds: byId[i.exerciseId]?.otherGroupIds ?? const [],
      ),
  ]);
});

final _strengthItemsProvider = StreamProvider<List<RoutineItem>>((ref) {
  final db = ref.watch(databaseProvider);
  final i = db.routineItems, r = db.routines, e = db.exercises;
  return (db.select(i).join([
    innerJoin(r, r.id.equalsExp(i.routineId)),
    innerJoin(e, e.id.equalsExp(i.exerciseId)),
  ])
        ..where(r.archived.equals(false) &
            e.measureType.isInValues([MeasureType.weightReps, MeasureType.bodyweightReps, MeasureType.holdTime]))
        ..orderBy([OrderingTerm.asc(i.position)]))
      .watch()
      .map((rows) => [for (final row in rows) row.readTable(i)]);
});

/// Veces por semana que la persona cambió en el simulador. Dura mientras la
/// app está abierta y nunca toca la programación.
class SimulatedTimes extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() => const {};

  void set(String routineId, int times) => state = {...state, routineId: times.clamp(0, 7)};
  void reset() => state = const {};
}

final simulatedTimesProvider =
    NotifierProvider<SimulatedTimes, Map<String, int>>(SimulatedTimes.new);

/// Días programados de cada rutina.
final scheduledTimesProvider = Provider<Map<String, int>>((ref) {
  final out = <String, int>{};
  for (final id in (ref.watch(scheduleProvider).value ?? const <int, String>{}).values) {
    out[id] = (out[id] ?? 0) + 1;
  }
  return out;
});
