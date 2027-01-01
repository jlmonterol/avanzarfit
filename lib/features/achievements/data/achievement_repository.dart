import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/feedback.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../data/db/tables.dart' show nowUtc;
import '../../goals/data/goal_repository.dart';
import '../../progress/domain/progress_math.dart';
import '../../report/domain/report.dart' show reportMetric;
import '../domain/achievements.dart';

/// Logros y la semana en curso.
class AchievementsState {
  const AchievementsState({
    required this.all,
    required this.streak,
    required this.trainedWeekdays,
    required this.plannedWeekdays,
  });
  final List<Achievement> all;

  /// Semanas seguidas hasta hoy.
  final int streak;

  /// Días de esta semana (1 = lunes) entrenados y programados.
  final Set<int> trainedWeekdays, plannedWeekdays;

  bool get hasTrained => all.any((a) => a.family == AchievementFamily.days && a.current > 0);
}

/// Logros recién ganados. [older] indica que vienen del historial (al
/// actualizar la app o importar datos), no de ahora.
/// [level] es el nivel al que se subió con ellos, o null si es el mismo.
typedef NewAchievements = ({List<Achievement> items, bool older, int? level});

/// Los logros se calculan con el historial, así que corregir un dato también
/// los corrige. Solo se guarda cuáles ya se celebraron y qué días había
/// programados cada semana, porque la programación solo conserva la actual.
class AchievementRepository {
  AchievementRepository(this._db, this._goals, this._now);
  final AppDatabase _db;
  final GoalRepository _goals;
  final DateTime Function() _now;

  Stream<AchievementsState> watch() async* {
    yield await load();
    await for (final _ in _db.tableUpdates(TableUpdateQuery.onAllTables([
      _db.sessions,
      _db.sessionExercises,
      _db.workoutSets,
      _db.cardioSegments,
      _db.swimSets,
      _db.exercises,
      _db.routines,
      _db.routineWeekdays,
      _db.userGoals,
      _db.bodyWeightEntries,
      _db.bodyMeasurements,
      _db.seenAchievements,
      _db.profiles,
    ]))) {
      yield await load();
    }
  }

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<AchievementsState> load() async {
    final today = _day(_now());
    final sessions = await _facts();
    final weeks = trainedDaysByWeek(sessions);
    final monday = mondayOf(today);
    final plans = await _plans(monday, weeks[monday]?.length ?? 0);
    final ends = {
      for (final s in await (_db.select(_db.sessions)..where((t) => t.endedAt.isNotNull())).get())
        s.id: s.endedAt!.toLocal(),
    };
    final goalDays = [
      for (final s in await _goals.statuses())
        if (s.progress.achievedOn case final day?) ends[s.progress.achievedSessionId] ?? day,
    ];
    final profile = await _db.select(_db.profiles).getSingleOrNull();
    final seen = await _db.select(_db.seenAchievements).get();
    return AchievementsState(
      all: computeAchievements(
        sessions: sessions,
        plannedDays: {for (final p in plans.entries) p.key: p.value.length},
        goalDays: goalDays,
        // Borrar una meta cumplida no quita su medalla.
        kept: {
          for (final s in seen)
            if (_isGoal(s.id)) s.id: s.createdAt.toLocal(),
        },
        sex: profile?.sex,
      ),
      streak: currentStreak(weeks, today),
      trainedWeekdays: {for (final d in weeks[monday] ?? const <DateTime>[]) d.weekday},
      plannedWeekdays: plans[monday] ?? const {},
    );
  }

  static bool _isGoal(String key) => key.startsWith('${AchievementFamily.goals.name}.');

  /// Lo hecho en cada entrenamiento terminado, en orden. Cuentan las series
  /// hechas que no son de calentamiento.
  Future<List<SessionFacts>> _facts() async {
    final sessions = await (_db.select(_db.sessions)
          ..where((t) => t.endedAt.isNotNull())
          ..orderBy([(t) => OrderingTerm.asc(t.startedAt)]))
        .get();
    if (sessions.isEmpty) return const [];
    final exercises = {for (final e in await _db.select(_db.exercises).get()) e.id: e};
    final entries = <String, List<SessionExercise>>{};
    for (final e in await _db.select(_db.sessionExercises).get()) {
      (entries[e.sessionId] ??= []).add(e);
    }
    final sets = <String, List<WorkoutSet>>{};
    for (final s in await (_db.select(_db.workoutSets)..where((t) => t.completed.equals(true))).get()) {
      (sets[s.sessionExerciseId] ??= []).add(s);
    }
    final segments = <String, List<CardioSegment>>{};
    for (final s in await _db.select(_db.cardioSegments).get()) {
      (segments[s.sessionExerciseId] ??= []).add(s);
    }
    final swims = <String, List<SwimSet>>{};
    for (final s in await (_db.select(_db.swimSets)..where((t) => t.completed.equals(true))).get()) {
      (swims[s.sessionExerciseId] ??= []).add(s);
    }

    final records = <String, double>{};
    return [
      for (final session in sessions)
        _factsOf(session, entries[session.id] ?? const [], exercises, sets, segments, swims, records),
    ];
  }

  SessionFacts _factsOf(
    Session session,
    List<SessionExercise> entries,
    Map<String, Exercise> exercises,
    Map<String, List<WorkoutSet>> sets,
    Map<String, List<CardioSegment>> segments,
    Map<String, List<SwimSet>> swims,
    Map<String, double> records,
  ) {
    final facts = SessionFacts(_day(session.startedAt.toLocal()),
        at: session.endedAt!.toLocal(), trained: session.source == SessionSource.timer);
    var runM = 0.0, rideM = 0.0, swimM = 0.0;
    // Un ejercicio repetido en el mismo entrenamiento se cuenta junto.
    final byExercise = <String, List<SessionExercise>>{};
    for (final e in entries) {
      (byExercise[e.exerciseId] ??= []).add(e);
    }
    for (final MapEntry(key: id, value: rows) in byExercise.entries) {
      final exercise = exercises[id];
      if (exercise == null) continue;
      final work = [for (final r in rows) ...?sets[r.id]];
      final segs = [for (final r in rows) ...?segments[r.id]];
      final swum = [for (final r in rows) ...?swims[r.id]];
      if (work.isNotEmpty || segs.isNotEmpty || swum.isNotEmpty) facts.trained = true;

      final family = achievementExercises[exercise.builtinKey];
      for (final s in work.where((s) => !s.isWarmup)) {
        final reps = s.reps ?? 0;
        facts.volumeKg += (s.weightKg ?? 0) * reps;
        if (family == null) continue;
        facts.offer(
            family,
            family.isLift
                ? (reps > 0 ? s.weightKg ?? 0 : 0)
                : family == AchievementFamily.plank
                    ? (s.holdS ?? 0) / 60
                    // Basta con haberla hecho, sin importar los segundos.
                    : family.isSkill
                        ? (s.holdS == 0 ? 0 : 1)
                        : reps.toDouble());
      }

      final meters = segs.fold(0.0, (a, s) => a + s.distanceM);
      if (exercise.discipline == Discipline.running && !notRunning.contains(exercise.builtinKey)) runM += meters;
      if (exercise.discipline == Discipline.cycling) rideM += meters;
      swimM += swum.fold(0.0, (a, s) => a + s.reps * s.distanceM);

      // Récord: supera la mejor marca de todas las veces anteriores, con la
      // misma medida que el resumen del entrenamiento.
      final metric = reportMetric(exercise.measureType);
      final value = metricValue(
          ExerciseSessionStat.from(
            sessionId: session.id,
            date: session.startedAt,
            exercise: exercise,
            sets: work,
            segments: segs,
            swims: swum,
            bodyweightKg: session.bodyweightKg,
          ),
          metric);
      if (value <= 0) continue;
      final best = records[id];
      if (best == null) {
        records[id] = value;
      } else if ((lowerIsBetter(metric) ? value < best : value > best) &&
          (value - best).abs() >= 0.0005 * best) {
        records[id] = value;
        facts.records++;
      }
    }
    if (runM > 0) facts.offer(AchievementFamily.run, runM / 1000);
    if (rideM > 0) facts.offer(AchievementFamily.ride, rideM / 1000);
    if (swimM > 0) facts.offer(AchievementFamily.swim, swimM);
    return facts;
  }

  static String _weekId(DateTime monday) => monday.toIso8601String().substring(0, 10);

  /// Días programados de cada semana. La de hoy se guarda con la programación
  /// actual hasta que se cumple: preparar la semana siguiente no debe quitar
  /// la que ya se logró.
  Future<Map<DateTime, Set<int>>> _plans(DateTime monday, int trainedDays) async {
    final plans = <DateTime, Set<int>>{};
    for (final p in await _db.select(_db.weekPlans).get()) {
      final week = DateTime.tryParse(p.id);
      if (week != null) plans[week] = {for (final d in p.weekdays.split(',')) ?int.tryParse(d)};
    }
    final saved = plans[monday];
    if (saved != null && saved.isNotEmpty && trainedDays >= saved.length) return plans;

    final w = _db.routineWeekdays, r = _db.routines;
    final live = {
      for (final row in await (_db.select(w).join([innerJoin(r, r.id.equalsExp(w.routineId))])
            ..where(r.archived.equals(false)))
          .get())
        row.readTable(w).weekday,
    };
    if (saved != null && saved.length == live.length && saved.containsAll(live)) return plans;
    if (live.isEmpty) {
      plans.remove(monday);
      if (saved != null) await (_db.delete(_db.weekPlans)..where((t) => t.id.equals(_weekId(monday)))).go();
    } else {
      plans[monday] = live;
      await _db.into(_db.weekPlans).insert(
            WeekPlansCompanion.insert(id: Value(_weekId(monday)), weekdays: (live.toList()..sort()).join(',')),
            onConflict: DoUpdate((_) => WeekPlansCompanion(
                  weekdays: Value((live.toList()..sort()).join(',')),
                  updatedAt: Value(nowUtc()),
                )),
          );
    }
    return plans;
  }

  /// Los ganados que aún no se han celebrado; quedan como vistos. Si un dato
  /// corregido quitó alguno, se olvida para celebrarlo al ganarlo de verdad.
  Future<NewAchievements> takeNew() => _db.transaction(() async {
        final state = await load();
        final seen = {for (final s in await _db.select(_db.seenAchievements).get()) s.id};
        final earned = {for (final a in state.all) if (a.earned) a.key: a};
        final lost = [for (final k in seen) if (!earned.containsKey(k)) k];
        if (lost.isNotEmpty) {
          await (_db.delete(_db.seenAchievements)..where((t) => t.id.isIn(lost))).go();
        }
        final items = [for (final a in earned.values) if (!seen.contains(a.key)) a];
        for (final a in items) {
          await _db.into(_db.seenAchievements).insert(SeenAchievementsCompanion.insert(id: Value(a.key)));
        }
        final disciplines =
            (await _db.select(_db.profiles).getSingleOrNull())?.disciplines ?? const <Discipline>{};
        final visible = visibleAchievements(state.all, disciplines);
        final fresh = {for (final a in items) a.key};
        final level = AchievementLevel.of(visible).number;
        final before = AchievementLevel.of([
          for (final a in visible)
            fresh.contains(a.key) ? Achievement(a.family, a.tier, a.current, null, sex: a.sex) : a,
        ]).number;
        final now = _now();
        final yesterday = DateTime(now.year, now.month, now.day - 1);
        return (
          items: items,
          older: items.any((a) => a.earnedOn!.isBefore(yesterday)),
          level: level > before ? level : null,
        );
      });
}

final achievementRepositoryProvider = Provider((ref) => AchievementRepository(
    ref.watch(databaseProvider), ref.watch(goalRepositoryProvider), ref.watch(clockProvider)));

final achievementsProvider =
    StreamProvider<AchievementsState>((ref) => ref.watch(achievementRepositoryProvider).watch());
