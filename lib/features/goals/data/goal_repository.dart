import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/feedback.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../data/db/tables.dart' show nowUtc;
import '../../profile/data/profile_repository.dart' show dateOnly;
import '../domain/goal_progress.dart';

/// Meta con su ejercicio (si tiene) y su avance.
class GoalStatus {
  const GoalStatus(this.goal, this.exercise, this.progress);
  final UserGoal goal;
  final Exercise? exercise;
  final GoalProgress progress;
}

class GoalRepository {
  GoalRepository(this._db, this._now);
  final AppDatabase _db;
  final DateTime Function() _now;

  /// Cuántas metas en curso se muestran en Inicio.
  static const maxOnHome = 2;

  Stream<List<GoalStatus>> watchStatuses() async* {
    yield await statuses();
    await for (final _ in _db.tableUpdates(TableUpdateQuery.onAllTables([
      _db.userGoals,
      _db.sessions,
      _db.sessionExercises,
      _db.workoutSets,
      _db.cardioSegments,
      _db.swimSets,
      _db.exercises,
      _db.bodyWeightEntries,
      _db.bodyMeasurements,
    ]))) {
      yield await statuses();
    }
  }

  /// Todas las metas con su avance, en el orden en que se crearon.
  Future<List<GoalStatus>> statuses() async {
    final goals = await (_db.select(_db.userGoals)..orderBy([(t) => OrderingTerm.asc(t.createdAt)])).get();
    final out = <GoalStatus>[];
    for (final g in goals) {
      final exercise = g.exerciseId == null
          ? null
          : await (_db.select(_db.exercises)..where((t) => t.id.equals(g.exerciseId!))).getSingleOrNull();
      final p = await points(g.kind,
          exerciseId: g.exerciseId, site: g.site, minReps: g.minReps, distanceM: g.distanceM);
      out.add(GoalStatus(g, exercise, goalProgress(g, p, _now())));
    }
    return out;
  }

  /// Registros que cuentan para una meta, en orden cronológico. De los
  /// entrenamientos, solo los terminados y las series hechas sin
  /// calentamiento.
  Future<List<GoalPoint>> points(
    GoalKind kind, {
    String? exerciseId,
    BodySite? site,
    int? minReps,
    double? distanceM,
  }) async {
    DateTime plain(DateTime d) => DateTime(d.year, d.month, d.day);
    switch (kind) {
      case GoalKind.bodyWeight || GoalKind.bodyFat:
        final rows = await (_db.select(_db.bodyWeightEntries)
              ..orderBy([(t) => OrderingTerm.asc(t.date), (t) => OrderingTerm.asc(t.createdAt)]))
            .get();
        return [
          for (final r in rows)
            if ((kind == GoalKind.bodyWeight ? r.weightKg : r.bodyFatPct) case final v?)
              GoalPoint(plain(r.date), v),
        ];
      case GoalKind.measure:
        if (site == null) return const [];
        final rows = await (_db.select(_db.bodyMeasurements)
              ..where((t) => t.site.equalsValue(site))
              ..orderBy([(t) => OrderingTerm.asc(t.date), (t) => OrderingTerm.asc(t.createdAt)]))
            .get();
        return [for (final r in rows) GoalPoint(plain(r.date), r.valueCm)];
      case GoalKind.consistency:
        final rows = await (_db.select(_db.sessions)
              ..where((t) => t.endedAt.isNotNull())
              ..orderBy([(t) => OrderingTerm.asc(t.startedAt)]))
            .get();
        return [for (final s in rows) GoalPoint(plain(s.startedAt.toLocal()), 1, sessionId: s.id)];
      case GoalKind.strength || GoalKind.reps || GoalKind.hold:
        if (exerciseId == null) return const [];
        final ws = _db.workoutSets;
        final rows = await _ofExercise(ws, ws.sessionExerciseId, exerciseId,
            where: ws.completed.equals(true) & ws.isWarmup.equals(false));
        return [
          for (final (r, s) in rows)
            if (switch (kind) {
              GoalKind.strength => (r.reps ?? 0) >= (minReps ?? 1) ? r.weightKg : null,
              GoalKind.reps => r.reps?.toDouble(),
              _ => r.holdS?.toDouble(),
            } case final v? when v > 0)
              GoalPoint(plain(s.startedAt.toLocal()), v, sessionId: s.id),
        ];
      case GoalKind.distance || GoalKind.distanceTime:
        if (exerciseId == null) return const [];
        // Se suma lo hecho en cada sesión.
        final sessions = <String, Session>{};
        final meters = <String, double>{}, timedM = <String, double>{}, seconds = <String, int>{};
        void add(Session s, double m, int? t) {
          sessions[s.id] = s;
          meters[s.id] = (meters[s.id] ?? 0) + m;
          if (t == null || t <= 0) return;
          timedM[s.id] = (timedM[s.id] ?? 0) + m;
          seconds[s.id] = (seconds[s.id] ?? 0) + t;
        }

        final cs = _db.cardioSegments, sw = _db.swimSets;
        for (final (r, s) in await _ofExercise(cs, cs.sessionExerciseId, exerciseId)) {
          add(s, r.distanceM, r.durationS);
        }
        for (final (r, s)
            in await _ofExercise(sw, sw.sessionExerciseId, exerciseId, where: sw.completed.equals(true))) {
          add(s, r.reps * r.distanceM, null);
        }
        final list = sessions.values.toList()..sort((a, b) => a.startedAt.compareTo(b.startedAt));
        if (kind == GoalKind.distance) {
          return [
            for (final s in list)
              if (meters[s.id]! > 0) GoalPoint(plain(s.startedAt.toLocal()), meters[s.id]!, sessionId: s.id),
          ];
        }
        // Tiempo que tomó la distancia, al ritmo medio de la sesión. Solo
        // sirven las sesiones que la completaron (con 5 m de tolerancia, por
        // los redondeos de las millas).
        final d = distanceM ?? 0;
        return [
          if (d > 0)
            for (final s in list)
              if ((timedM[s.id] ?? 0) >= d - 5)
                GoalPoint(plain(s.startedAt.toLocal()),
                    (seconds[s.id]! * (d / timedM[s.id]!).clamp(0.0, 1.0)).roundToDouble(),
                    sessionId: s.id),
        ];
    }
  }

  Future<List<(R, Session)>> _ofExercise<T extends Table, R>(
    TableInfo<T, R> table,
    GeneratedColumn<String> sessionExerciseId,
    String exerciseId, {
    Expression<bool>? where,
  }) async {
    final se = _db.sessionExercises, s = _db.sessions;
    var cond = se.exerciseId.equals(exerciseId) & s.endedAt.isNotNull();
    if (where != null) cond = cond & where;
    final rows = await (_db.select(table).join([
      innerJoin(se, se.id.equalsExp(sessionExerciseId)),
      innerJoin(s, s.id.equalsExp(se.sessionId)),
    ])
          ..where(cond)
          ..orderBy([OrderingTerm.asc(s.startedAt)]))
        .get();
    return [for (final r in rows) (r.readTable(table), r.readTable(s))];
  }

  Future<UserGoal?> byId(String id) =>
      (_db.select(_db.userGoals)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Metas en curso que ya están en Inicio.
  Future<int> _onHomeCount() async =>
      (await statuses()).where((s) => s.goal.onHome && !s.progress.achieved).length;

  /// Crea una meta desde hoy. Va a Inicio si queda lugar.
  Future<String> create({
    required GoalKind kind,
    required double target,
    String? exerciseId,
    BodySite? site,
    int? minReps,
    double? distanceM,
    int? weeks,
    DateTime? deadline,
  }) async {
    final p = await points(kind, exerciseId: exerciseId, site: site, minReps: minReps, distanceM: distanceM);
    final row = await _db.into(_db.userGoals).insertReturning(UserGoalsCompanion.insert(
          kind: kind,
          target: target,
          exerciseId: Value(exerciseId),
          site: Value(site),
          minReps: Value(minReps),
          distanceM: Value(distanceM),
          weeks: Value(weeks),
          startValue: Value(goalBaseline(kind, p, _now())),
          startDate: dateOnly(_now()),
          deadline: Value(deadline == null ? null : dateOnly(deadline)),
          onHome: Value(await _onHomeCount() < maxOnHome),
        ));
    return row.id;
  }

  /// Cambia lo que se quiere alcanzar y la fecha; el punto de partida sigue
  /// siendo el mismo.
  Future<void> update(String id, {required double target, int? weeks, DateTime? deadline}) =>
      (_db.update(_db.userGoals)..where((t) => t.id.equals(id))).write(UserGoalsCompanion(
        target: Value(target),
        weeks: Value(weeks),
        deadline: Value(deadline == null ? null : dateOnly(deadline)),
        updatedAt: Value(nowUtc()),
      ));

  /// Muestra o quita la meta de Inicio. Devuelve false si ya no caben más.
  Future<bool> setOnHome(String id, bool value) async {
    if (value && await _onHomeCount() >= maxOnHome) return false;
    await (_db.update(_db.userGoals)..where((t) => t.id.equals(id)))
        .write(UserGoalsCompanion(onHome: Value(value), updatedAt: Value(nowUtc())));
    return true;
  }

  Future<void> delete(String id) => (_db.delete(_db.userGoals)..where((t) => t.id.equals(id))).go();

  Future<void> restore(UserGoal g) => _db.into(_db.userGoals).insertOnConflictUpdate(g);
}

final goalRepositoryProvider =
    Provider((ref) => GoalRepository(ref.watch(databaseProvider), ref.watch(clockProvider)));

final goalStatusesProvider =
    StreamProvider<List<GoalStatus>>((ref) => ref.watch(goalRepositoryProvider).watchStatuses());
