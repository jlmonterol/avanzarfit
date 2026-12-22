import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/tables.dart' show nowUtc;
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../domain/bilbo.dart';

/// Plan Bilbo con sus series registradas.
class BilboPlanWithSets {
  const BilboPlanWithSets(this.plan, this.sets);
  final BilboPlan plan;
  final List<BilboSet> sets;

  BilboStatus get status => bilboStatus(
        cycle: plan.cycle,
        startWeightKg: plan.startWeightKg,
        incrementKg: plan.incrementKg,
        minReps: plan.minReps,
        sets: sets,
      );
}

class BilboRepository {
  BilboRepository(this._db);
  final AppDatabase _db;

  /// Planes activos con sus series, del más reciente al más antiguo.
  Stream<List<BilboPlanWithSets>> watchPlans() {
    // Se vuelve a leer cuando cambian los planes o sus series.
    final trigger = _db.customSelect('SELECT 1', readsFrom: {_db.bilboPlans, _db.bilboEntries}).watch();
    return trigger.asyncMap((_) async {
      final plans = await (_db.select(_db.bilboPlans)
            ..where((t) => t.archived.equals(false))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();
      final entries = await (_db.select(_db.bilboEntries)
            ..where((t) => t.planId.isIn([for (final p in plans) p.id]))
            ..orderBy([(t) => OrderingTerm.asc(t.date)]))
          .get();
      return [
        for (final p in plans)
          BilboPlanWithSets(p, [
            for (final e in entries)
              if (e.planId == p.id) (date: e.date, cycle: e.cycle, weightKg: e.weightKg, reps: e.reps),
          ]),
      ];
    });
  }

  /// Series de un plan con su id (para poder borrarlas).
  Stream<List<BilboEntry>> watchEntries(String planId) => (_db.select(_db.bilboEntries)
        ..where((t) => t.planId.equals(planId))
        ..orderBy([(t) => OrderingTerm.desc(t.date)]))
      .watch();

  Future<String> createPlan({
    required String exerciseId,
    required double startWeightKg,
    required double incrementKg,
    required int minReps,
  }) async =>
      (await _db.into(_db.bilboPlans).insertReturning(BilboPlansCompanion.insert(
        exerciseId: exerciseId,
        startWeightKg: startWeightKg,
        incrementKg: Value(incrementKg),
        minReps: Value(minReps),
      )))
          .id;

  Future<void> updatePlan(String id, {double? startWeightKg, double? incrementKg, int? minReps}) =>
      (_db.update(_db.bilboPlans)..where((t) => t.id.equals(id))).write(BilboPlansCompanion(
        startWeightKg: startWeightKg == null ? const Value.absent() : Value(startWeightKg),
        incrementKg: incrementKg == null ? const Value.absent() : Value(incrementKg),
        minReps: minReps == null ? const Value.absent() : Value(minReps),
        updatedAt: Value(nowUtc()),
      ));

  Future<void> addSet(String planId, {required int cycle, required double weightKg, required int reps, DateTime? date}) =>
      _db.into(_db.bilboEntries).insert(BilboEntriesCompanion.insert(
        planId: planId,
        date: date ?? nowUtc(),
        cycle: cycle,
        weightKg: weightKg,
        reps: reps,
      ));

  Future<void> deleteSet(String id) => (_db.delete(_db.bilboEntries)..where((t) => t.id.equals(id))).go();

  /// Empieza el ciclo siguiente con [startWeightKg].
  Future<void> startNextCycle(String planId, int currentCycle, double startWeightKg) =>
      (_db.update(_db.bilboPlans)..where((t) => t.id.equals(planId))).write(BilboPlansCompanion(
        cycle: Value(currentCycle + 1),
        startWeightKg: Value(startWeightKg),
        updatedAt: Value(nowUtc()),
      ));

  Future<void> archivePlan(String id) =>
      (_db.update(_db.bilboPlans)..where((t) => t.id.equals(id))).write(
          BilboPlansCompanion(archived: const Value(true), updatedAt: Value(nowUtc())));

  Stream<List<BilboPlan>> watchArchivedPlans() => (_db.select(_db.bilboPlans)
        ..where((t) => t.archived.equals(true))
        ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
      .watch();

  Future<void> restorePlan(String id) =>
      (_db.update(_db.bilboPlans)..where((t) => t.id.equals(id))).write(
          BilboPlansCompanion(archived: const Value(false), updatedAt: Value(nowUtc())));

  /// Última vez que se entrenó el ejercicio: en una serie Bilbo o en un
  /// entrenamiento.
  Future<DateTime?> lastTrained(String exerciseId) async {
    final bilbo = await _db.customSelect(
      'SELECT MAX(e.date) AS d FROM bilbo_entries e JOIN bilbo_plans p ON p.id = e.plan_id '
      'WHERE p.exercise_id = ?',
      variables: [Variable.withString(exerciseId)],
      readsFrom: {_db.bilboEntries, _db.bilboPlans},
    ).getSingle();
    final session = await _db.customSelect(
      'SELECT MAX(s.started_at) AS d FROM sessions s JOIN session_exercises se ON se.session_id = s.id '
      'WHERE se.exercise_id = ?',
      variables: [Variable.withString(exerciseId)],
      readsFrom: {_db.sessions, _db.sessionExercises},
    ).getSingle();
    final dates = [
      for (final r in [bilbo, session])
        if (r.data['d'] is String) DateTime.tryParse(r.data['d'] as String),
    ].whereType<DateTime>().toList();
    if (dates.isEmpty) return null;
    return dates.reduce((a, b) => a.isAfter(b) ? a : b).toLocal();
  }
}

final bilboRepositoryProvider = Provider((ref) => BilboRepository(ref.watch(databaseProvider)));

final archivedBilboPlansProvider =
    StreamProvider<List<BilboPlan>>((ref) => ref.watch(bilboRepositoryProvider).watchArchivedPlans());

final bilboPlansProvider =
    StreamProvider<List<BilboPlanWithSets>>((ref) => ref.watch(bilboRepositoryProvider).watchPlans());

final bilboEntriesProvider = StreamProvider.family<List<BilboEntry>, String>(
    (ref, planId) => ref.watch(bilboRepositoryProvider).watchEntries(planId));
