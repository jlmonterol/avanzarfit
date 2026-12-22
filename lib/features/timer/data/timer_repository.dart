import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../data/db/tables.dart' show nowUtc;
import '../../profile/data/profile_repository.dart';
import '../domain/timer_config.dart';
import '../domain/timer_engine.dart';

/// Configuración guardada con nombre.
class TimerPresetEntry {
  const TimerPresetEntry(this.preset, this.config);
  final TimerPreset preset;
  final TimerConfig config;
}

class TimerRepository {
  TimerRepository(this._db, this._profiles);
  final AppDatabase _db;
  final ProfileRepository _profiles;

  Stream<List<TimerPresetEntry>> watchPresets() =>
      (_db.select(_db.timerPresets)..orderBy([(t) => OrderingTerm.asc(t.name)])).watch().map(
        (rows) => [
          for (final r in rows)
            TimerPresetEntry(
              r,
              TimerConfig.fromJson((jsonDecode(r.configJson) as Map).cast<String, Object?>()),
            ),
        ],
      );

  Future<String> savePreset({String? id, required String name, required TimerConfig config}) async {
    final companion = TimerPresetsCompanion(
      name: Value(name.trim()),
      methodology: Value(config.methodology),
      configJson: Value(jsonEncode(config.toJson())),
      updatedAt: Value(nowUtc()),
    );
    if (id == null) {
      return (await _db.into(_db.timerPresets).insertReturning(companion)).id;
    }
    await (_db.update(_db.timerPresets)..where((t) => t.id.equals(id))).write(companion);
    return id;
  }

  Future<void> deletePreset(String id) => (_db.delete(_db.timerPresets)..where((t) => t.id.equals(id))).go();

  /// Guarda lo hecho con un solo bloque. Ver [saveChain].
  Future<String> saveAsSession({
    required TimerConfig config,
    required List<TimerPhase> completedWork,
    required DateTime startedAt,
    required DateTime endedAt,
    int amrapRounds = 0,
    int? chipperDone,
  }) => saveChain(
    chain: config,
    blocks: [
      TimerBlockResult(
        config: config.single,
        completedWork: completedWork,
        amrapRounds: amrapRounds,
        chipperDone: chipperDone,
      ),
    ],
    startedAt: startedAt,
    endedAt: endedAt,
  );

  /// Guarda lo hecho con el temporizador (uno o varios bloques encadenados)
  /// como una sesión terminada. Cada fase de trabajo completa es una serie
  /// del ejercicio que tocaba; en AMRAP, cada ronda sumada es una serie de
  /// cada ejercicio. Si un bloque salió de una rutina, la sesión queda
  /// asociada a la primera. Si la secuencia se repitió, [blocks] trae las
  /// partes de cada repetición en orden y las series de una misma parte se
  /// juntan en el mismo ejercicio. Devuelve el id de la sesión.
  Future<String> saveChain({
    required TimerConfig chain,
    required List<TimerBlockResult> blocks,
    required DateTime startedAt,
    required DateTime endedAt,
  }) {
    return _db.transaction(() async {
      String? routineId;
      for (final b in blocks) {
        final id = b.config.routineId;
        if (id == null) continue;
        final exists = await (_db.select(_db.routines)..where((t) => t.id.equals(id))).getSingleOrNull();
        if (exists != null) {
          routineId = id;
          break;
        }
      }
      final session = await _db
          .into(_db.sessions)
          .insertReturning(
            SessionsCompanion.insert(
              source: const Value(SessionSource.timer),
              routineId: Value(routineId),
              startedAt: startedAt.toUtc(),
              endedAt: Value(endedAt.toUtc()),
              bodyweightKg: Value(await _profiles.bodyWeightAt(startedAt)),
              timerConfigJson: Value(jsonEncode(chain.toJson())),
            ),
          );
      var position = 0;
      final parts = chain.then.length + 1;
      for (var p = 0; p < parts && p < blocks.length; p++) {
        position = await _savePart(session.id, [for (var i = p; i < blocks.length; i += parts) blocks[i]], position);
      }
      return session.id;
    });
  }

  /// Series de un bloque por ejercicio, en el orden de la configuración.
  Map<int, List<({int? reps, int? holdS})>> _setsOf(TimerBlockResult b) {
    final config = b.config;
    final completedWork = b.completedWork;
    final setsByExercise = <int, List<({int? reps, int? holdS})>>{};
    final ex = config.exercises;
    if (config.methodology == TimerMethodology.amrap) {
      for (var i = 0; i < ex.length; i++) {
        setsByExercise[i] = [for (var r = 0; r < b.amrapRounds; r++) (reps: ex[i].reps, holdS: null)];
      }
    } else if (config.methodology == TimerMethodology.afap ||
        config.methodology == TimerMethodology.chipper) {
      if (completedWork.isNotEmpty) {
        // En Chipper solo los ejercicios a los que se llegó a terminar.
        final upTo = b.chipperDone ?? ex.length;
        for (var i = 0; i < ex.length && i < upTo; i++) {
          setsByExercise[i] = [(reps: ex[i].reps, holdS: null)];
        }
      }
    } else {
      for (final p in completedWork) {
        final i = p.exerciseIndex;
        if (i == null) continue;
        (setsByExercise[i] ??= []).add((
          reps: p.reps ?? ex[i].reps,
          holdS: p.kind == PhaseKind.work ? p.durationS : null,
        ));
      }
    }
    return setsByExercise;
  }

  /// Guarda una parte con las series de todas sus repeticiones.
  Future<int> _savePart(String sessionId, List<TimerBlockResult> repetitions, int position) async {
    final ex = repetitions.first.config.exercises;
    final done = [for (final r in repetitions) _setsOf(r)];
    for (var i = 0; i < ex.length; i++) {
      final sets = [for (final d in done) ...?d[i]];
      final exercise = await (_db.select(
        _db.exercises,
      )..where((t) => t.id.equals(ex[i].exerciseId))).getSingleOrNull();
      if (exercise == null) continue;
      final entry = await _db
          .into(_db.sessionExercises)
          .insertReturning(
            SessionExercisesCompanion.insert(
              sessionId: sessionId,
              exerciseId: exercise.id,
              position: position++,
            ),
          );
      if (exercise.measureType == MeasureType.distanceTime || exercise.measureType == MeasureType.swim) continue;
      final hold = exercise.measureType == MeasureType.holdTime;
      for (var k = 0; k < sets.length; k++) {
        await _db
            .into(_db.workoutSets)
            .insert(
              WorkoutSetsCompanion.insert(
                sessionExerciseId: entry.id,
                position: k,
                reps: Value(hold ? null : sets[k].reps),
                holdS: Value(hold ? sets[k].holdS : null),
                weightKg: Value(ex[i].weightKg),
                completed: const Value(true),
              ),
            );
      }
    }
    return position;
  }

  /// Ejercicios de una rutina listos para un temporizador: repeticiones y
  /// peso objetivo de cada uno, en el orden de la rutina.
  Future<List<TimerExercise>> exercisesFromRoutine(String routineId) async {
    final items =
        await (_db.select(_db.routineItems)
              ..where((t) => t.routineId.equals(routineId))
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    return [
      for (final i in items)
        TimerExercise(
          exerciseId: i.exerciseId,
          reps: i.targetRepsMax ?? i.targetRepsMin,
          weightKg: i.targetWeightKg,
        ),
    ];
  }
}

/// Lo hecho en un bloque de la cadena, para guardarlo.
class TimerBlockResult {
  const TimerBlockResult({
    required this.config,
    required this.completedWork,
    this.amrapRounds = 0,
    this.chipperDone,
    this.workS = 0,
  });

  /// El bloque tal como se hizo (con las repeticiones y el peso que la
  /// persona confirmó al terminar).
  final TimerConfig config;
  final List<TimerPhase> completedWork;
  final int amrapRounds;
  final int? chipperDone;

  /// Segundos que duró el bloque, sin la preparación.
  final int workS;

  TimerBlockResult withExercises(List<TimerExercise> exercises) => TimerBlockResult(
    config: config.copyWith(exercises: exercises),
    completedWork: completedWork,
    amrapRounds: amrapRounds,
    chipperDone: chipperDone,
    workS: workS,
  );
}

final timerRepositoryProvider = Provider(
  (ref) => TimerRepository(ref.watch(databaseProvider), ref.watch(profileRepositoryProvider)),
);

final timerPresetsProvider = StreamProvider<List<TimerPresetEntry>>(
  (ref) => ref.watch(timerRepositoryProvider).watchPresets(),
);
