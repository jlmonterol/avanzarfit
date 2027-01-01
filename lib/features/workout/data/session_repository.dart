import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supersets.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../data/db/tables.dart' show nowUtc;
import '../../profile/data/profile_repository.dart';
import '../domain/progression.dart';

/// Un ejercicio dentro de una sesión, con sus series o tramos.
class SessionExerciseDetail {
  const SessionExerciseDetail({
    required this.entry,
    required this.exercise,
    required this.sets,
    required this.segments,
    required this.previousSets,
    this.swims = const [],
    this.previousDate,
    this.target,
    this.history = const [],
    this.startedAt,
    this.inBilbo = false,
  });

  final SessionExercise entry;
  final Exercise exercise;
  final List<WorkoutSet> sets;
  final List<CardioSegment> segments;

  /// Series de natación (bloques de repeticiones × distancia).
  final List<SwimSet> swims;

  /// Series de la última vez que se hizo este ejercicio (otra sesión).
  final List<WorkoutSet> previousSets;

  /// Cuándo fue esa última vez.
  final DateTime? previousDate;

  /// Objetivo de la rutina para este ejercicio, si vino de una.
  final RoutineItem? target;

  /// Últimas veces, de la más reciente a la más antigua (solo si la sesión
  /// está en curso): para la sugerencia de progresión.
  final List<PastEntry> history;

  /// Inicio de esta sesión.
  final DateTime? startedAt;

  /// Tiene un plan Bilbo activo, que ya dice qué peso toca.
  final bool inBilbo;

  String get id => entry.id;

  /// Descanso automático al marcar una serie: el elegido en este
  /// entrenamiento o, si no se eligió, el de la rutina. Sin él (o en 0) no
  /// hay cuenta atrás automática.
  int? get restS {
    final s = configuredRestS ?? 0;
    return s > 0 ? s : null;
  }

  /// Lo configurado tal cual: null = nada; 0 = sin descanso a propósito.
  int? get configuredRestS => entry.restS ?? target?.restS;
}

class SessionDetail {
  const SessionDetail(this.session, this.routineName, this.exercises);
  final Session session;
  final String? routineName;
  final List<SessionExerciseDetail> exercises;

  bool get isActive => session.endedAt == null;

  /// Disciplina del entrenamiento (la de la mayoría de sus ejercicios).
  Discipline get discipline => dominantDiscipline(exercises.map((e) => e.exercise.discipline));
}

/// Resumen de una sesión para el historial y para Inicio.
class SessionSummary {
  const SessionSummary({
    required this.session,
    required this.routineName,
    required this.exerciseCount,
    required this.setCount,
    required this.volumeKg,
    required this.distanceM,
    this.swimDistanceM = 0,
    this.discipline = Discipline.gym,
  });

  /// Disciplina del entrenamiento (la de la mayoría de sus ejercicios).
  final Discipline discipline;

  final Session session;
  final String? routineName;
  final int exerciseCount;
  final int setCount;
  final double volumeKg;
  final double distanceM;

  /// Metros nadados (series de natación hechas); aparte de [distanceM]
  /// porque se muestran en la unidad de la piscina.
  final double swimDistanceM;

  Duration? get duration => session.endedAt?.difference(session.startedAt);
}

/// Volumen de una serie: peso × repeticiones. En calistenia con peso
/// corporal se suma el peso corporal vigente al lastre.
double setVolumeKg(WorkoutSet s, Exercise e, double? bodyweightKg) {
  final reps = s.reps ?? 0;
  if (reps == 0 || s.isWarmup) return 0;
  final load = (s.weightKg ?? 0) + (e.usesBodyweight ? (bodyweightKg ?? 0) : 0);
  return load * reps;
}

class SessionRepository {
  SessionRepository(this._db, this._profiles);
  final AppDatabase _db;
  final ProfileRepository _profiles;

  // -------------------------------------------------------------------------
  // Crear y terminar
  // -------------------------------------------------------------------------

  /// Empieza una sesión. Si viene de una rutina, crea sus ejercicios con las
  /// series prellenadas: valores de la última vez y, si no hay, el objetivo.
  /// Con [startedAt] y [finished] registra un entrenamiento pasado.
  Future<String> startSession({
    String? routineId,
    DateTime? startedAt,
    bool finished = false,
  }) {
    return _db.transaction(() async {
      final start = (startedAt ?? DateTime.now()).toUtc();
      final session = await _db.into(_db.sessions).insertReturning(SessionsCompanion.insert(
        routineId: Value(routineId),
        startedAt: start,
        endedAt: Value(finished ? start.add(const Duration(hours: 1)) : null),
        bodyweightKg: Value(await _profiles.bodyWeightAt(start.toLocal())),
      ));
      if (routineId != null) {
        final items = await (_db.select(_db.routineItems)
              ..where((t) => t.routineId.equals(routineId))
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
        for (final item in items) {
          await _addExercise(session.id, item.exerciseId, item: item, completed: finished);
        }
      }
      return session.id;
    });
  }

  Future<void> _addExercise(
    String sessionId,
    String exerciseId, {
    RoutineItem? item,
    required bool completed,
  }) async {
    final exercise =
        await (_db.select(_db.exercises)..where((t) => t.id.equals(exerciseId))).getSingle();
    final entry = await _db.into(_db.sessionExercises).insertReturning(
          SessionExercisesCompanion.insert(
            sessionId: sessionId,
            exerciseId: exerciseId,
            position: await _nextExercisePosition(sessionId),
            supersetGroup: Value(item?.supersetGroup),
          ),
        );
    if (exercise.measureType == MeasureType.distanceTime) return;
    if (exercise.measureType == MeasureType.swim) {
      await _addSwimSets(entry.id, exerciseId, item, sessionId, completed);
      return;
    }

    final previous = await previousSets(exerciseId, excludeSessionId: sessionId);
    final count = item?.targetSets ?? (previous.isNotEmpty ? previous.length : 1);
    for (var i = 0; i < count; i++) {
      final prev = i < previous.length ? previous[i] : (previous.isEmpty ? null : previous.last);
      await _db.into(_db.workoutSets).insert(WorkoutSetsCompanion.insert(
            sessionExerciseId: entry.id,
            position: i,
            reps: Value(prev?.reps ?? item?.targetRepsMin ?? item?.targetRepsMax),
            weightKg: Value(prev?.weightKg ?? item?.targetWeightKg),
            holdS: Value(prev?.holdS ?? item?.targetHoldS),
            completed: Value(completed),
          ));
    }
  }

  /// Natación: la serie de la rutina (repeticiones × distancia, salida,
  /// descanso y bloque) o, sin rutina, las series de la última vez.
  Future<void> _addSwimSets(
      String entryId, String exerciseId, RoutineItem? item, String sessionId, bool completed) async {
    final List<SwimSet?> rows = item != null
        ? [null]
        : await previousSwims(exerciseId, excludeSessionId: sessionId);
    for (var i = 0; i < (rows.isEmpty ? 1 : rows.length); i++) {
      final p = rows.isEmpty ? null : rows[i];
      await _db.into(_db.swimSets).insert(SwimSetsCompanion.insert(
            sessionExerciseId: entryId,
            position: i,
            block: Value(item?.swimBlock ?? p?.block ?? SwimBlock.main),
            reps: Value(item?.targetSets ?? p?.reps ?? 1),
            distanceM: item?.targetDistanceM ?? p?.distanceM ?? 100,
            sendOffS: Value(item != null ? item.targetDurationS : p?.sendOffS),
            restS: Value(item != null ? item.restS : p?.restS),
            completed: Value(completed),
          ));
    }
  }

  /// Series de natación de la última sesión terminada con el ejercicio.
  Future<List<SwimSet>> previousSwims(String exerciseId, {String? excludeSessionId}) async {
    final se = _db.sessionExercises;
    final s = _db.sessions;
    final last = await (_db.select(se).join([innerJoin(s, s.id.equalsExp(se.sessionId))])
          ..where(se.exerciseId.equals(exerciseId) &
              s.endedAt.isNotNull() &
              (excludeSessionId == null ? const Constant(true) : s.id.equals(excludeSessionId).not()))
          ..orderBy([OrderingTerm.desc(s.startedAt)])
          ..limit(1))
        .getSingleOrNull();
    if (last == null) return const [];
    return _swimsOf(last.readTable(se).id);
  }

  Future<List<SwimSet>> _swimsOf(String entryId) => (_db.select(_db.swimSets)
        ..where((t) => t.sessionExerciseId.equals(entryId))
        ..orderBy([(t) => OrderingTerm.asc(t.position)]))
      .get();

  /// Agrega una serie de natación copiando la última.
  Future<void> addSwimSet(String entryId) => _db.transaction(() async {
        final swims = await _swimsOf(entryId);
        final last = swims.isEmpty ? null : swims.last;
        final session = await _sessionOfEntry(entryId);
        await _db.into(_db.swimSets).insert(SwimSetsCompanion.insert(
              sessionExerciseId: entryId,
              position: last == null ? 0 : last.position + 1,
              block: Value(last?.block ?? SwimBlock.main),
              reps: Value(last?.reps ?? 1),
              distanceM: last?.distanceM ?? 100,
              sendOffS: Value(last?.sendOffS),
              restS: Value(last?.restS),
              completed: Value(session.endedAt != null),
            ));
      });

  Future<void> updateSwimSet(
    String id, {
    required SwimBlock block,
    required int reps,
    required double distanceM,
    int? sendOffS,
    int? restS,
    int? timeS,
  }) =>
      (_db.update(_db.swimSets)..where((t) => t.id.equals(id))).write(SwimSetsCompanion(
        block: Value(block),
        reps: Value(reps),
        distanceM: Value(distanceM),
        sendOffS: Value(sendOffS),
        restS: Value(restS),
        timeS: Value(timeS),
        updatedAt: Value(nowUtc()),
      ));

  Future<void> setSwimCompleted(String id, bool completed) =>
      (_db.update(_db.swimSets)..where((t) => t.id.equals(id)))
          .write(SwimSetsCompanion(completed: Value(completed), updatedAt: Value(nowUtc())));

  Future<void> deleteSwimSet(String id) =>
      (_db.delete(_db.swimSets)..where((t) => t.id.equals(id))).go();

  Future<int> _nextExercisePosition(String sessionId) async {
    final max = _db.sessionExercises.position.max();
    final row = await (_db.selectOnly(_db.sessionExercises)
          ..addColumns([max])
          ..where(_db.sessionExercises.sessionId.equals(sessionId)))
        .getSingle();
    return (row.read(max) ?? -1) + 1;
  }

  /// Termina la sesión. Las series sin marcar se marcan como hechas
  /// ([keepUnmarked]) o se borran.
  /// Recorrido confirmado al terminar ([entryId] es el ejercicio de
  /// distancia): sin tramos crea uno; con uno, lo ajusta; con varios, da el
  /// tiempo que falta al único tramo sin tiempo.
  Future<void> confirmRoute(String entryId, {required double distanceM, required int durationS}) async {
    final segs = await (_db.select(_db.cardioSegments)
          ..where((t) => t.sessionExerciseId.equals(entryId))
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .get();
    if (segs.isEmpty) {
      if (distanceM > 0) await addSegment(entryId, distanceM: distanceM, durationS: durationS);
    } else if (segs.length == 1) {
      await updateSegment(segs.single.id, distanceM: distanceM > 0 ? distanceM : segs.single.distanceM, durationS: durationS);
    } else {
      final missing = segs.where((s) => s.durationS == null).toList();
      final known = segs.fold<int>(0, (a, s) => a + (s.durationS ?? 0));
      if (missing.length == 1 && durationS > known) {
        await updateSegment(missing.single.id, distanceM: missing.single.distanceM, durationS: durationS - known);
      }
    }
  }

  /// Termina la sesión. [endedAt] fija la hora de fin (p. ej. inicio + el
  /// tiempo confirmado de una carrera); si no, ahora.
  Future<void> finishSession(String id, {required bool keepUnmarked, String? notes, DateTime? endedAt}) =>
      _db.transaction(() async {
        final entryIds = _db.selectOnly(_db.sessionExercises)
          ..addColumns([_db.sessionExercises.id])
          ..where(_db.sessionExercises.sessionId.equals(id));
        final unmarked = _db.workoutSets.completed.equals(false) &
            _db.workoutSets.sessionExerciseId.isInQuery(entryIds);
        final unmarkedSwims = _db.swimSets.completed.equals(false) &
            _db.swimSets.sessionExerciseId.isInQuery(entryIds);
        if (keepUnmarked) {
          await (_db.update(_db.workoutSets)..where((_) => unmarked))
              .write(const WorkoutSetsCompanion(completed: Value(true)));
          await (_db.update(_db.swimSets)..where((_) => unmarkedSwims))
              .write(const SwimSetsCompanion(completed: Value(true)));
        } else {
          await (_db.delete(_db.workoutSets)..where((_) => unmarked)).go();
          await (_db.delete(_db.swimSets)..where((_) => unmarkedSwims)).go();
        }
        await (_db.update(_db.sessions)..where((t) => t.id.equals(id))).write(SessionsCompanion(
          endedAt: Value(endedAt?.toUtc() ?? nowUtc()),
          notes: Value(notes == null || notes.trim().isEmpty ? null : notes.trim()),
          updatedAt: Value(nowUtc()),
        ));
      });

  /// Borra la sesión con todo lo registrado.
  Future<void> deleteSession(String id) =>
      (_db.delete(_db.sessions)..where((t) => t.id.equals(id))).go();

  Future<void> updateSession(
    String id, {
    DateTime? startedAt,
    DateTime? endedAt,
    Value<String?> notes = const Value.absent(),
  }) async {
    await (_db.update(_db.sessions)..where((t) => t.id.equals(id))).write(SessionsCompanion(
      startedAt: startedAt == null ? const Value.absent() : Value(startedAt.toUtc()),
      endedAt: endedAt == null ? const Value.absent() : Value(endedAt.toUtc()),
      notes: notes,
      updatedAt: Value(nowUtc()),
    ));
    if (startedAt != null) {
      await (_db.update(_db.sessions)..where((t) => t.id.equals(id))).write(SessionsCompanion(
          bodyweightKg: Value(await _profiles.bodyWeightAt(startedAt.toLocal()))));
    }
  }

  // -------------------------------------------------------------------------
  // Ejercicios, series y tramos
  // -------------------------------------------------------------------------

  Future<void> addExercise(String sessionId, String exerciseId) => _db.transaction(() async {
        final session =
            await (_db.select(_db.sessions)..where((t) => t.id.equals(sessionId))).getSingle();
        await _addExercise(sessionId, exerciseId, completed: session.endedAt != null);
      });

  Future<void> removeExercise(String entryId) =>
      (_db.delete(_db.sessionExercises)..where((t) => t.id.equals(entryId))).go();

  Future<List<SessionExercise>> _entriesOf(String sessionId) => (_db.select(_db.sessionExercises)
        ..where((t) => t.sessionId.equals(sessionId))
        ..orderBy([(t) => OrderingTerm.asc(t.position)]))
      .get();

  /// Une (o separa) un ejercicio con el siguiente en una superserie.
  Future<void> linkNextExercise(String sessionId, String entryId, {required bool linked}) =>
      _db.transaction(() async {
        final list = await _entriesOf(sessionId);
        final i = list.indexWhere((e) => e.id == entryId);
        if (i < 0) return;
        final groups = linkNext([for (final e in list) e.supersetGroup], i, linked: linked);
        for (var k = 0; k < list.length; k++) {
          if (list[k].supersetGroup == groups[k]) continue;
          await (_db.update(_db.sessionExercises)..where((t) => t.id.equals(list[k].id)))
              .write(SessionExercisesCompanion(supersetGroup: Value(groups[k]), updatedAt: Value(nowUtc())));
        }
      });

  /// Mueve un ejercicio arriba (-1) o abajo (+1). Dentro de su superserie
  /// cambia de lugar; en el borde, se mueve la superserie completa. Las otras
  /// superseries se saltan enteras.
  Future<void> moveExercise(String sessionId, String entryId, int delta) =>
      _db.transaction(() async {
        var list = await _entriesOf(sessionId);
        final i = list.indexWhere((e) => e.id == entryId);
        final j = i + delta;
        if (i < 0 || j < 0 || j >= list.length) return;
        final group = list[i].supersetGroup;
        if (group != null && list[j].supersetGroup == group) {
          list.insert(j, list.removeAt(i));
        } else {
          final blocks = [
            for (final r in supersetRuns([for (final e in list) e.supersetGroup]))
              list.sublist(r.start, r.start + r.size),
          ];
          final b = blocks.indexWhere((x) => x.any((e) => e.id == entryId));
          blocks.insert(b + delta, blocks.removeAt(b));
          list = [for (final x in blocks) ...x];
        }
        for (var k = 0; k < list.length; k++) {
          await (_db.update(_db.sessionExercises)..where((t) => t.id.equals(list[k].id)))
              .write(SessionExercisesCompanion(position: Value(k)));
        }
      });

  /// Agrega una serie copiando los valores de la última.
  Future<void> addSet(String entryId) => _db.transaction(() async {
        final sets = await _setsOf(entryId);
        final last = sets.isEmpty ? null : sets.last;
        final session = await _sessionOfEntry(entryId);
        await _db.into(_db.workoutSets).insert(WorkoutSetsCompanion.insert(
              sessionExerciseId: entryId,
              position: last == null ? 0 : last.position + 1,
              reps: Value(last?.reps),
              weightKg: Value(last?.weightKg),
              holdS: Value(last?.holdS),
              completed: Value(session.endedAt != null),
            ));
      });

  /// Cambia el peso de una serie. Con [propagate], las series siguientes aún
  /// sin marcar toman el mismo peso (ej. bajar de 100 a 80 kg en la serie 3).
  Future<void> setWeight(String setId, double? kg, {bool propagate = true}) =>
      _db.transaction(() async {
        final set =
            await (_db.select(_db.workoutSets)..where((t) => t.id.equals(setId))).getSingle();
        await _writeSet(setId, WorkoutSetsCompanion(weightKg: Value(kg)));
        if (!propagate) return;
        await (_db.update(_db.workoutSets)
              ..where((t) =>
                  t.sessionExerciseId.equals(set.sessionExerciseId) &
                  t.position.isBiggerThanValue(set.position) &
                  t.completed.equals(false) &
                  t.isWarmup.equals(false)))
            .write(WorkoutSetsCompanion(weightKg: Value(kg), updatedAt: Value(nowUtc())));
      });

  Future<void> setReps(String setId, int? reps) =>
      _writeSet(setId, WorkoutSetsCompanion(reps: Value(reps)));

  Future<void> setHold(String setId, int? seconds) =>
      _writeSet(setId, WorkoutSetsCompanion(holdS: Value(seconds)));

  /// Descanso automático de un ejercicio en este entrenamiento (0 = ninguno).
  Future<void> setEntryRest(String entryId, int restS) =>
      (_db.update(_db.sessionExercises)..where((t) => t.id.equals(entryId)))
          .write(SessionExercisesCompanion(restS: Value(restS), updatedAt: Value(nowUtc())));

  Future<void> setCompleted(String setId, bool completed) => _writeSet(setId,
      WorkoutSetsCompanion(completed: Value(completed), completedAt: Value(completed ? nowUtc() : null)));

  Future<void> setWarmup(String setId, bool warmup) =>
      _writeSet(setId, WorkoutSetsCompanion(isWarmup: Value(warmup)));

  /// Al fallo es lo mismo que 0 repeticiones en reserva.
  Future<void> setFailure(String setId, bool failure) => setRir(setId, failure ? 0 : null);

  /// Repeticiones en reserva (0 a 4; 4 = 4 o más; null = sin anotar).
  Future<void> setRir(String setId, int? rir) =>
      _writeSet(setId, WorkoutSetsCompanion(rir: Value(rir), isFailure: Value(rir == 0)));

  /// Pone las metas de una sugerencia en las series sin marcar. Devuelve cómo
  /// estaban, para deshacer con [restoreSets].
  Future<List<WorkoutSet>> applyGoals(Map<String, SetGoal> goals) => _db.transaction(() async {
        final before = await (_db.select(_db.workoutSets)
              ..where((t) => t.id.isIn(goals.keys) & t.completed.equals(false)))
            .get();
        for (final s in before) {
          final g = goals[s.id]!;
          await _writeSet(
              s.id,
              WorkoutSetsCompanion(
                weightKg: g.weightKg == null ? const Value.absent() : Value(g.weightKg),
                reps: g.reps == null ? const Value.absent() : Value(g.reps),
                holdS: g.holdS == null ? const Value.absent() : Value(g.holdS),
              ));
        }
        return before;
      });

  Future<void> deleteSet(String setId) =>
      (_db.delete(_db.workoutSets)..where((t) => t.id.equals(setId))).go();

  /// Borra las repeticiones (o segundos) de todas las series de un
  /// ejercicio y las desmarca; el peso se conserva. Devuelve cómo estaban,
  /// para poder deshacer con [restoreSets].
  Future<List<WorkoutSet>> clearCounts(String entryId) => _db.transaction(() async {
        final before = await (_db.select(_db.workoutSets)
              ..where((t) => t.sessionExerciseId.equals(entryId)))
            .get();
        await (_db.update(_db.workoutSets)..where((t) => t.sessionExerciseId.equals(entryId))).write(
            WorkoutSetsCompanion(
                reps: const Value(null),
                holdS: const Value(null),
                completed: const Value(false),
                isFailure: const Value(false),
                rir: const Value(null),
                updatedAt: Value(nowUtc())));
        return before;
      });

  /// Vuelve a poner en todas las series las repeticiones (o segundos) que
  /// pide la rutina. Devuelve cómo estaban, para deshacer.
  Future<List<WorkoutSet>> resetCounts(String entryId, {int? reps, int? holdS}) =>
      _db.transaction(() async {
        final before = await (_db.select(_db.workoutSets)
              ..where((t) => t.sessionExerciseId.equals(entryId)))
            .get();
        await (_db.update(_db.workoutSets)..where((t) => t.sessionExerciseId.equals(entryId))).write(
            WorkoutSetsCompanion(
                reps: reps == null ? const Value.absent() : Value(reps),
                holdS: holdS == null ? const Value.absent() : Value(holdS),
                updatedAt: Value(nowUtc())));
        return before;
      });

  /// Deja las series como estaban antes de [clearCounts].
  /// Las cifras de peso escritas estaban en otra unidad: multiplica los kg
  /// guardados por [factor] (ej. de kg a lb, 0.45359237). Devuelve cómo
  /// estaban, para deshacer con [restoreSets].
  Future<List<WorkoutSet>> rescaleWeights(String entryId, double factor) => _db.transaction(() async {
        final before = await (_db.select(_db.workoutSets)
              ..where((t) => t.sessionExerciseId.equals(entryId)))
            .get();
        for (final s in before.where((s) => s.weightKg != null)) {
          await _writeSet(s.id, WorkoutSetsCompanion(weightKg: Value(s.weightKg! * factor)));
        }
        return before;
      });

  Future<void> restoreSets(List<WorkoutSet> sets) => _db.transaction(() async {
        for (final s in sets) {
          await _writeSet(
              s.id,
              WorkoutSetsCompanion(
                  reps: Value(s.reps),
                  holdS: Value(s.holdS),
                  weightKg: Value(s.weightKg),
                  completed: Value(s.completed),
                  isFailure: Value(s.isFailure),
                  rir: Value(s.rir)));
        }
      });

  Future<void> _writeSet(String setId, WorkoutSetsCompanion c) =>
      (_db.update(_db.workoutSets)..where((t) => t.id.equals(setId)))
          .write(c.copyWith(updatedAt: Value(nowUtc())));

  Future<void> addSegment(String entryId, {required double distanceM, int? durationS}) async {
    final max = _db.cardioSegments.position.max();
    final row = await (_db.selectOnly(_db.cardioSegments)
          ..addColumns([max])
          ..where(_db.cardioSegments.sessionExerciseId.equals(entryId)))
        .getSingle();
    await _db.into(_db.cardioSegments).insert(CardioSegmentsCompanion.insert(
          sessionExerciseId: entryId,
          position: (row.read(max) ?? -1) + 1,
          distanceM: distanceM,
          durationS: Value(durationS),
        ));
  }

  Future<void> updateSegment(String id, {required double distanceM, int? durationS}) =>
      (_db.update(_db.cardioSegments)..where((t) => t.id.equals(id))).write(CardioSegmentsCompanion(
        distanceM: Value(distanceM),
        durationS: Value(durationS),
        updatedAt: Value(nowUtc()),
      ));

  Future<void> deleteSegment(String id) =>
      (_db.delete(_db.cardioSegments)..where((t) => t.id.equals(id))).go();

  Future<List<WorkoutSet>> _setsOf(String entryId) => (_db.select(_db.workoutSets)
        ..where((t) => t.sessionExerciseId.equals(entryId))
        ..orderBy([(t) => OrderingTerm.asc(t.position)]))
      .get();

  Future<Session> _sessionOfEntry(String entryId) async {
    final entry = await (_db.select(_db.sessionExercises)..where((t) => t.id.equals(entryId)))
        .getSingle();
    return (_db.select(_db.sessions)..where((t) => t.id.equals(entry.sessionId))).getSingle();
  }

  // -------------------------------------------------------------------------
  // Lectura
  // -------------------------------------------------------------------------

  /// Series de la última sesión terminada (distinta de [excludeSessionId])
  /// en la que se hizo el ejercicio.
  Future<List<WorkoutSet>> previousSets(String exerciseId, {String? excludeSessionId}) async =>
      (await previousTime(exerciseId, excludeSessionId: excludeSessionId))?.sets ?? const [];

  /// La última vez que se hizo el ejercicio: cuándo y con qué series.
  Future<({DateTime date, List<WorkoutSet> sets})?> previousTime(String exerciseId,
      {String? excludeSessionId}) async {
    final se = _db.sessionExercises;
    final s = _db.sessions;
    final last = await (_db.select(se).join([innerJoin(s, s.id.equalsExp(se.sessionId))])
          ..where(se.exerciseId.equals(exerciseId) &
              s.endedAt.isNotNull() &
              (excludeSessionId == null ? const Constant(true) : s.id.equals(excludeSessionId).not()))
          ..orderBy([OrderingTerm.desc(s.startedAt)])
          ..limit(1))
        .getSingleOrNull();
    if (last == null) return null;
    return (date: last.readTable(s).startedAt, sets: await _setsOf(last.readTable(se).id));
  }

  /// Las últimas [limit] veces que se hizo el ejercicio en otra sesión, de la
  /// más reciente a la más antigua.
  Future<List<PastEntry>> pastEntries(String exerciseId, {String? excludeSessionId, required int limit}) async {
    final se = _db.sessionExercises;
    final s = _db.sessions;
    final rows = await (_db.select(se).join([innerJoin(s, s.id.equalsExp(se.sessionId))])
          ..where(se.exerciseId.equals(exerciseId) &
              s.endedAt.isNotNull() &
              (excludeSessionId == null ? const Constant(true) : s.id.equals(excludeSessionId).not()))
          ..orderBy([OrderingTerm.desc(s.startedAt)])
          ..limit(limit))
        .get();
    final ids = [for (final r in rows) r.readTable(se).id];
    if (ids.isEmpty) return const [];
    final sets = await (_db.select(_db.workoutSets)
          ..where((t) => t.sessionExerciseId.isIn(ids))
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .get();
    final segments =
        await (_db.select(_db.cardioSegments)..where((t) => t.sessionExerciseId.isIn(ids))).get();
    final swims = await (_db.select(_db.swimSets)..where((t) => t.sessionExerciseId.isIn(ids))).get();
    return [
      for (final r in rows)
        PastEntry(
          date: r.readTable(s).startedAt,
          sets: [for (final x in sets) if (x.sessionExerciseId == r.readTable(se).id) x],
          segments: [for (final x in segments) if (x.sessionExerciseId == r.readTable(se).id) x],
          swims: [for (final x in swims) if (x.sessionExerciseId == r.readTable(se).id) x],
        ),
    ];
  }

  Stream<void> _changes() => _db
      .tableUpdates(TableUpdateQuery.onAllTables([
        _db.sessions,
        _db.sessionExercises,
        _db.workoutSets,
        _db.cardioSegments,
        _db.swimSets,
        // La unidad de peso del ejercicio (kg o lb) también.
        _db.exercises,
      ]))
      .map((_) {});

  Stream<T> _watch<T>(Future<T> Function() load) async* {
    yield await load();
    await for (final _ in _changes()) {
      yield await load();
    }
  }

  Stream<SessionDetail?> watchSession(String id) => _watch(() => getSession(id));

  Future<SessionDetail?> getSession(String id) async {
    final session =
        await (_db.select(_db.sessions)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (session == null) return null;
    final routine = session.routineId == null
        ? null
        : await (_db.select(_db.routines)..where((t) => t.id.equals(session.routineId!)))
            .getSingleOrNull();
    final items = routine == null
        ? const <RoutineItem>[]
        : await (_db.select(_db.routineItems)..where((t) => t.routineId.equals(routine.id))).get();

    final se = _db.sessionExercises;
    final ex = _db.exercises;
    final rows = await (_db.select(se).join([innerJoin(ex, ex.id.equalsExp(se.exerciseId))])
          ..where(se.sessionId.equals(id))
          ..orderBy([OrderingTerm.asc(se.position)]))
        .get();
    final entryIds = [for (final r in rows) r.readTable(se).id];
    final sets = await (_db.select(_db.workoutSets)
          ..where((t) => t.sessionExerciseId.isIn(entryIds))
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .get();
    final segments = await (_db.select(_db.cardioSegments)
          ..where((t) => t.sessionExerciseId.isIn(entryIds))
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .get();
    final swims = await (_db.select(_db.swimSets)
          ..where((t) => t.sessionExerciseId.isIn(entryIds))
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .get();

    final active = session.endedAt == null;
    final bilbo = {
      if (active)
        for (final p in await (_db.select(_db.bilboPlans)..where((t) => t.archived.equals(false))).get())
          p.exerciseId,
    };
    final exercises = <SessionExerciseDetail>[];
    for (final r in rows) {
      final entry = r.readTable(se);
      final exercise = r.readTable(ex);
      final target = items.where((i) => i.exerciseId == exercise.id);
      final cardio = exercise.measureType == MeasureType.distanceTime ||
          exercise.measureType == MeasureType.swim;
      // En cardio hacen falta más para comparar con las semanas pasadas.
      final history = await pastEntries(exercise.id,
          excludeSessionId: id, limit: !active ? 1 : (cardio ? 12 : stallSessions + 1));
      final previous = cardio || history.isEmpty ? null : history.first;
      exercises.add(SessionExerciseDetail(
        entry: entry,
        exercise: exercise,
        sets: [for (final s in sets) if (s.sessionExerciseId == entry.id) s],
        segments: [for (final s in segments) if (s.sessionExerciseId == entry.id) s],
        swims: [for (final s in swims) if (s.sessionExerciseId == entry.id) s],
        previousSets: previous?.sets ?? const [],
        previousDate: previous?.date,
        target: target.isEmpty ? null : target.first,
        history: active ? history : const [],
        startedAt: session.startedAt,
        inBilbo: bilbo.contains(exercise.id),
      ));
    }
    return SessionDetail(session, routine?.name, exercises);
  }

  /// Sesión en curso (sin terminar), si hay.
  SimpleSelectStatement<$SessionsTable, Session> _active() => _db.select(_db.sessions)
    ..where((t) => t.endedAt.isNull())
    ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
    ..limit(1);

  Stream<Session?> watchActiveSession() => _active().watchSingleOrNull();
  Future<Session?> getActiveSession() => _active().getSingleOrNull();

  /// Cuánto duró la última vez que se hizo la rutina.
  Stream<Duration?> watchLastDuration(String routineId) => (_db.select(_db.sessions)
        ..where((t) => t.routineId.equals(routineId) & t.endedAt.isNotNull())
        ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
        ..limit(1))
      .watchSingleOrNull()
      .map((s) => s?.endedAt?.difference(s.startedAt));

  /// Sesiones terminadas, de la más reciente a la más antigua.
  Stream<List<SessionSummary>> watchHistory({int? limit}) => _watch(() => history(limit: limit));

  Future<List<SessionSummary>> history({int? limit}) async {
    final query = _db.select(_db.sessions)
      ..where((t) => t.endedAt.isNotNull())
      ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]);
    if (limit != null) query.limit(limit);
    final sessions = await query.get();
    final result = <SessionSummary>[];
    for (final s in sessions) {
      final detail = await _summaryRows(s.id);
      final routine = s.routineId == null
          ? null
          : await (_db.select(_db.routines)..where((t) => t.id.equals(s.routineId!)))
              .getSingleOrNull();
      var volume = 0.0, distance = 0.0, swim = 0.0, setCount = 0;
      for (final e in detail) {
        for (final set in e.sets.where((x) => x.completed)) {
          setCount++;
          volume += setVolumeKg(set, e.exercise, s.bodyweightKg);
        }
        for (final seg in e.segments) {
          distance += seg.distanceM;
        }
        for (final sw in e.swims.where((x) => x.completed)) {
          setCount++;
          swim += sw.reps * sw.distanceM;
        }
      }
      result.add(SessionSummary(
        session: s,
        routineName: routine?.name,
        exerciseCount: detail.length,
        setCount: setCount,
        volumeKg: volume,
        distanceM: distance,
        swimDistanceM: swim,
        discipline: dominantDiscipline(detail.map((e) => e.exercise.discipline)),
      ));
    }
    return result;
  }

  Future<List<_SummaryRow>> _summaryRows(String sessionId) async {
    final se = _db.sessionExercises;
    final ex = _db.exercises;
    final rows = await (_db.select(se).join([innerJoin(ex, ex.id.equalsExp(se.exerciseId))])
          ..where(se.sessionId.equals(sessionId)))
        .get();
    final out = <_SummaryRow>[];
    for (final r in rows) {
      final id = r.readTable(se).id;
      out.add((
        exercise: r.readTable(ex),
        sets: await _setsOf(id),
        segments: await (_db.select(_db.cardioSegments)
              ..where((t) => t.sessionExerciseId.equals(id)))
            .get(),
        swims: await _swimsOf(id),
      ));
    }
    return out;
  }
}

typedef _SummaryRow = ({
  Exercise exercise,
  List<WorkoutSet> sets,
  List<CardioSegment> segments,
  List<SwimSet> swims,
});

final sessionRepositoryProvider = Provider((ref) => SessionRepository(
      ref.watch(databaseProvider),
      ref.watch(profileRepositoryProvider),
    ));

final sessionDetailProvider = StreamProvider.family<SessionDetail?, String>(
    (ref, id) => ref.watch(sessionRepositoryProvider).watchSession(id));

final activeSessionProvider = StreamProvider<Session?>(
    (ref) => ref.watch(sessionRepositoryProvider).watchActiveSession());

final routineLastDurationProvider = StreamProvider.family<Duration?, String>(
    (ref, id) => ref.watch(sessionRepositoryProvider).watchLastDuration(id));

final historyProvider = StreamProvider<List<SessionSummary>>(
    (ref) => ref.watch(sessionRepositoryProvider).watchHistory());

final lastSessionProvider = StreamProvider<SessionSummary?>((ref) => ref
    .watch(sessionRepositoryProvider)
    .watchHistory(limit: 1)
    .map((list) => list.isEmpty ? null : list.first));
