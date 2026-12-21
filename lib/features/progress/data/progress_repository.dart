import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../domain/muscle_sets.dart';
import '../domain/progress_math.dart';

/// Ejercicio con historial, para la lista de Progreso.
class ExerciseWithHistory {
  const ExerciseWithHistory(this.exercise, this.sessionCount, this.lastDate);
  final Exercise exercise;
  final int sessionCount;
  final DateTime lastDate;
}

class ProgressRepository {
  ProgressRepository(this._db);
  final AppDatabase _db;

  Stream<T> _watch<T>(Future<T> Function() load) async* {
    yield await load();
    await for (final _ in _db.tableUpdates(TableUpdateQuery.onAllTables([
      _db.sessions,
      _db.sessionExercises,
      _db.workoutSets,
      _db.cardioSegments,
      _db.swimSets,
      _db.exercises,
      _db.exerciseMuscleGroups,
    ]))) {
      yield await load();
    }
  }

  /// Ejercicios hechos en sesiones terminadas, del más reciente al más antiguo.
  Stream<List<ExerciseWithHistory>> watchExercises() => _watch(exercisesWithHistory);

  Future<List<ExerciseWithHistory>> exercisesWithHistory() async {
    final rows = await _db.customSelect(
      'SELECT se.exercise_id AS id, COUNT(DISTINCT s.id) AS n, MAX(s.started_at) AS last '
      'FROM session_exercises se JOIN sessions s ON s.id = se.session_id '
      'WHERE s.ended_at IS NOT NULL '
      'AND (EXISTS (SELECT 1 FROM workout_sets w WHERE w.session_exercise_id = se.id AND w.completed = 1) '
      '  OR EXISTS (SELECT 1 FROM cardio_segments c WHERE c.session_exercise_id = se.id)) '
      'GROUP BY se.exercise_id ORDER BY last DESC',
      readsFrom: {_db.sessionExercises, _db.sessions, _db.workoutSets, _db.cardioSegments},
    ).get();
    final ids = [for (final r in rows) r.read<String>('id')];
    final exercises = {
      for (final e in await (_db.select(_db.exercises)..where((t) => t.id.isIn(ids))).get()) e.id: e,
    };
    return [
      for (final r in rows)
        if (exercises[r.read<String>('id')] != null)
          ExerciseWithHistory(
            exercises[r.read<String>('id')]!,
            r.read<int>('n'),
            DateTime.parse(r.read<String>('last')),
          ),
    ];
  }

  Stream<List<ExerciseSessionStat>> watchExerciseHistory(String exerciseId) =>
      _watch(() => exerciseHistory(exerciseId));

  /// Una estadística por sesión terminada, en orden cronológico.
  Future<List<ExerciseSessionStat>> exerciseHistory(String exerciseId) async {
    final exercise =
        await (_db.select(_db.exercises)..where((t) => t.id.equals(exerciseId))).getSingle();
    final se = _db.sessionExercises;
    final s = _db.sessions;
    final rows = await (_db.select(se).join([innerJoin(s, s.id.equalsExp(se.sessionId))])
          ..where(se.exerciseId.equals(exerciseId) & s.endedAt.isNotNull())
          ..orderBy([OrderingTerm.asc(s.startedAt)]))
        .get();
    final entryIds = [for (final r in rows) r.readTable(se).id];
    final sets = await (_db.select(_db.workoutSets)..where((t) => t.sessionExerciseId.isIn(entryIds)))
        .get();
    final segments =
        await (_db.select(_db.cardioSegments)..where((t) => t.sessionExerciseId.isIn(entryIds))).get();
    final swims = await (_db.select(_db.swimSets)..where((t) => t.sessionExerciseId.isIn(entryIds))).get();

    // Un ejercicio repetido en la misma sesión se suma en una sola entrada.
    final bySession = <String, (Session, List<WorkoutSet>, List<CardioSegment>, List<SwimSet>)>{};
    for (final r in rows) {
      final session = r.readTable(s);
      final entryId = r.readTable(se).id;
      final acc = bySession.putIfAbsent(session.id, () => (session, [], [], []));
      acc.$2.addAll(sets.where((x) => x.sessionExerciseId == entryId));
      acc.$3.addAll(segments.where((x) => x.sessionExerciseId == entryId));
      acc.$4.addAll(swims.where((x) => x.sessionExerciseId == entryId));
    }
    final out = <ExerciseSessionStat>[];
    for (final (session, ss, segs, sw) in bySession.values) {
      final stat = ExerciseSessionStat.from(
        sessionId: session.id,
        date: session.startedAt,
        exercise: exercise,
        sets: ss,
        segments: segs,
        swims: sw,
        bodyweightKg: session.bodyweightKg,
      );
      if (stat.sets > 0) out.add(stat);
    }
    return out;
  }

  /// Series por grupo muscular de la semana que empieza en [monday] (hora
  /// local). Cuentan las series hechas que no son de calentamiento, también
  /// las de un entrenamiento en curso.
  Stream<Map<String, double>> watchWeeklyMuscleSets(DateTime monday) => _watch(() async {
        final from = monday.toUtc();
        final to = DateTime(monday.year, monday.month, monday.day + 7).toUtc();
        final se = _db.sessionExercises, s = _db.sessions, ws = _db.workoutSets;
        final emg = _db.exerciseMuscleGroups;
        final count = ws.id.count();
        final q = _db.selectOnly(ws).join([
          innerJoin(se, se.id.equalsExp(ws.sessionExerciseId)),
          innerJoin(s, s.id.equalsExp(se.sessionId)),
          innerJoin(emg, emg.exerciseId.equalsExp(se.exerciseId)),
        ])
          ..addColumns([emg.muscleGroupId, emg.isPrimary, count])
          ..where(ws.completed.equals(true) &
              ws.isWarmup.equals(false) &
              s.startedAt.isBiggerOrEqualValue(from) &
              s.startedAt.isSmallerThanValue(to))
          ..groupBy([emg.muscleGroupId, emg.isPrimary]);
        final rows = await q.get();
        return muscleSets([
          for (final r in rows)
            (
              muscleGroupId: r.read(emg.muscleGroupId)!,
              isPrimary: r.read(emg.isPrimary)!,
              sets: r.read(count)!,
            ),
        ]);
      });

  /// Mejor serie registrada de un ejercicio para estimar el 1RM: la de
  /// mayor 1RM estimado entre las series hechas con peso y de 1 a [maxReps]
  /// repeticiones (sin calentamientos). Null si no hay ninguna.
  Future<({double weightKg, int reps, DateTime date})?> bestSetFor(
    String exerciseId, {
    required int maxReps,
    required double Function(double weightKg, int reps) score,
  }) async {
    final se = _db.sessionExercises, s = _db.sessions, ws = _db.workoutSets;
    final q = _db.select(ws).join([
      innerJoin(se, se.id.equalsExp(ws.sessionExerciseId)),
      innerJoin(s, s.id.equalsExp(se.sessionId)),
    ])
      ..where(se.exerciseId.equals(exerciseId) &
          ws.completed.equals(true) &
          ws.isWarmup.equals(false) &
          ws.weightKg.isBiggerThanValue(0) &
          ws.reps.isBetweenValues(1, maxReps));
    ({double weightKg, int reps, DateTime date})? best;
    var bestScore = 0.0;
    for (final row in await q.get()) {
      final set = row.readTable(ws);
      final sc = score(set.weightKg!, set.reps!);
      if (sc > bestScore) {
        bestScore = sc;
        best = (weightKg: set.weightKg!, reps: set.reps!, date: row.readTable(s).startedAt);
      }
    }
    return best;
  }
}

final progressRepositoryProvider =
    Provider((ref) => ProgressRepository(ref.watch(databaseProvider)));

final progressExercisesProvider = StreamProvider<List<ExerciseWithHistory>>(
    (ref) => ref.watch(progressRepositoryProvider).watchExercises());

final exerciseHistoryProvider = StreamProvider.family<List<ExerciseSessionStat>, String>(
    (ref, id) => ref.watch(progressRepositoryProvider).watchExerciseHistory(id));

final weeklyMuscleSetsProvider = StreamProvider.family<Map<String, double>, DateTime>(
    (ref, monday) => ref.watch(progressRepositoryProvider).watchWeeklyMuscleSets(monday));
