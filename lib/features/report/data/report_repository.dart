import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../profile/data/profile_repository.dart';
import '../../progress/data/progress_repository.dart';
import '../../progress/domain/muscle_sets.dart';
import '../../progress/domain/progress_math.dart' show ChartRange;
import '../../workout/data/session_repository.dart';
import '../domain/report.dart';

/// Totales de un período: lo que comparan el informe y Progreso.
class PeriodStats {
  const PeriodStats({
    required this.sessions,
    required this.duration,
    required this.volumeKg,
    required this.sets,
    required this.muscleSets,
  });

  final int sessions;
  final Duration duration;
  final double volumeKg;
  final int sets;

  /// Series del período por grupo muscular (id → series; secundarios 0,5).
  final Map<String, double> muscleSets;
}

/// Reúne los datos del informe desde la base de datos.
class ReportRepository {
  ReportRepository(this._db, this._profiles, this._sessions, this._progress);
  final AppDatabase _db;
  final ProfileRepository _profiles;
  final SessionRepository _sessions;
  final ProgressRepository _progress;

  /// Totales del período (sesiones terminadas).
  Future<PeriodStats> stats(ReportPeriod period) async {
    final current = [
      for (final s in await _sessions.history())
        if (period.contains(s.session.startedAt.toLocal())) s,
    ];
    return PeriodStats(
      sessions: current.length,
      duration: current.fold(Duration.zero, (a, s) => a + (s.duration ?? Duration.zero)),
      volumeKg: current.fold(0.0, (a, s) => a + s.volumeKg),
      sets: current.fold(0, (a, s) => a + s.setCount),
      muscleSets: await _muscleTotals(period),
    );
  }

  Future<Map<String, double>> _muscleTotals(ReportPeriod period, {String? routineId}) async {
    final se = _db.sessionExercises, s = _db.sessions, ws = _db.workoutSets;
    final emg = _db.exerciseMuscleGroups;
    final count = ws.id.count();
    final rows = await (_db.selectOnly(ws).join([
      innerJoin(se, se.id.equalsExp(ws.sessionExerciseId)),
      innerJoin(s, s.id.equalsExp(se.sessionId)),
      innerJoin(emg, emg.exerciseId.equalsExp(se.exerciseId)),
    ])
          ..addColumns([emg.muscleGroupId, emg.isPrimary, count])
          ..where(ws.completed.equals(true) &
              ws.isWarmup.equals(false) &
              (routineId == null ? const Constant(true) : s.routineId.equals(routineId)) &
              s.endedAt.isNotNull() &
              s.startedAt.isBiggerOrEqualValue(period.from.toUtc()) &
              s.startedAt.isSmallerThanValue(period.to.toUtc()))
          ..groupBy([emg.muscleGroupId, emg.isPrimary]))
        .get();
    return muscleSets([
      for (final r in rows)
        (muscleGroupId: r.read(emg.muscleGroupId)!, isPrimary: r.read(emg.isPrimary)!, sets: r.read(count)!),
    ]);
  }

  /// [routineId] limita el informe a una rutina; si no se entrenó en el
  /// período, se incluye todo.
  Future<ReportData> build(ReportPeriod period, {required DateTime now, String? routineId}) async {
    final profile = await _profiles.getProfile();
    final prev = period.previous;

    // Sesiones terminadas de los dos períodos.
    final history = await _sessions.history();
    final trained = <String, String>{
      for (final s in history)
        if (period.contains(s.session.startedAt.toLocal()))
          if ((s.session.routineId, s.routineName) case (final String id, final String name)) id: name,
    };
    final routines = [for (final e in trained.entries) (id: e.key, name: e.value)]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final routine = routines.where((r) => r.id == routineId).firstOrNull;
    final all = routine == null ? history : [for (final s in history) if (s.session.routineId == routine.id) s];
    final sessionIds = {for (final s in all) s.session.id};
    List<SessionSummary> within(ReportPeriod p) => [
      for (final s in all)
        if (p.contains(s.session.startedAt.toLocal())) s,
    ];
    final current = within(period)..sort((a, b) => a.session.startedAt.compareTo(b.session.startedAt));
    final previous = within(prev);

    // Series por grupo muscular del período, promedio por semana.
    final se = _db.sessionExercises, s = _db.sessions;
    final totals = await _muscleTotals(period, routineId: routine?.id);
    final weekly = {for (final e in totals.entries) e.key: e.value / period.weeks};

    // Ejercicios hechos en el período, comparados con el anterior.
    final exRows =
        await (_db.selectOnly(se, distinct: true).join([innerJoin(s, s.id.equalsExp(se.sessionId))])
              ..addColumns([se.exerciseId])
              ..where(
                s.endedAt.isNotNull() &
                    (routine == null ? const Constant(true) : s.routineId.equals(routine.id)) &
                    s.startedAt.isBiggerOrEqualValue(period.from.toUtc()) &
                    s.startedAt.isSmallerThanValue(period.to.toUtc()),
              ))
            .get();
    final changes = <ExerciseChange>[];
    for (final r in exRows) {
      final id = r.read(se.exerciseId)!;
      final exercise = await (_db.select(_db.exercises)..where((t) => t.id.equals(id))).getSingle();
      final history = [
        for (final h in await _progress.exerciseHistory(id))
          if (sessionIds.contains(h.sessionId)) h,
      ];
      final c = compareExercise(
        exerciseId: id,
        measure: exercise.measureType,
        previous: history.where((h) => prev.contains(h.date.toLocal())),
        current: history.where((h) => period.contains(h.date.toLocal())),
      );
      if (c != null) changes.add(c);
    }

    final weights =
        await (_db.select(_db.bodyWeightEntries)
              ..where(
                (t) =>
                    t.date.isBiggerOrEqualValue(period.from.toUtc()) &
                    t.date.isSmallerThanValue(period.to.toUtc()),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.date)]))
            .get();

    // Tipo de división de cada rutina entrenada (en orden de aparición).
    final splitTypes = <SplitType>[];
    final routineIds = {for (final x in current) ?x.session.routineId};
    if (routineIds.isNotEmpty) {
      final rows = await (_db.select(_db.routines).join([
        innerJoin(_db.splits, _db.splits.id.equalsExp(_db.routines.splitId)),
      ])..where(_db.routines.id.isIn(routineIds)))
          .get();
      final typeOf = {for (final r in rows) r.readTable(_db.routines).id: r.readTable(_db.splits).type};
      for (final x in current) {
        final t = typeOf[x.session.routineId];
        if (t != null && !splitTypes.contains(t)) splitTypes.add(t);
      }
    }

    final name = [
      profile?.firstName ?? '',
      profile?.lastName ?? '',
    ].where((x) => x.trim().isNotEmpty).join(' ');
    return ReportData(
      period: period,
      generatedAt: now,
      fullName: name,
      age: profile?.birthDate == null ? null : ageOn(profile!.birthDate!.toLocal(), now),
      heightCm: profile?.heightCm,
      goal: profile?.goal,
      photo: profile?.photo,
      sessions: [
        for (final x in current)
          (
            date: x.session.startedAt.toLocal(),
            routineName: x.routineName,
            duration: x.duration ?? Duration.zero,
            exercises: x.exerciseCount,
            sets: x.setCount,
            volumeKg: x.volumeKg,
          ),
      ],
      previousVolumeKg: previous.fold(0.0, (a, x) => a + x.volumeKg),
      previousSessions: previous.length,
      weeklyMuscleSets: weekly,
      changes: changes,
      splitTypes: splitTypes,
      routines: routines,
      routine: routine,
      details: [
        for (final x in current) ?await _sessions.getSession(x.session.id),
      ],
      bodyWeights: [
        for (final w in weights)
          (
            date: w.date.toLocal(),
            weightKg: w.weightKg,
            muscleMassKg: w.muscleMassKg,
            bodyFatPct: w.bodyFatPct,
            skeletalMassKg: w.skeletalMassKg,
          ),
      ],
    );
  }
}

final reportRepositoryProvider = Provider(
  (ref) => ReportRepository(
    ref.watch(databaseProvider),
    ref.watch(profileRepositoryProvider),
    ref.watch(sessionRepositoryProvider),
    ref.watch(progressRepositoryProvider),
  ),
);

/// Totales de un período y del anterior de igual duración. Se recalcula
/// cuando cambia el historial.
final periodComparisonProvider =
    FutureProvider.family<(PeriodStats, PeriodStats), ({DateTime from, DateTime to})>((ref, key) async {
  ref.watch(historyProvider);
  final repo = ref.watch(reportRepositoryProvider);
  final period = ReportPeriod(ChartRange.custom, key.from, key.to);
  return (await repo.stats(period), await repo.stats(period.previous));
});
