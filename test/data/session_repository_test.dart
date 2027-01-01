import 'dart:io';

import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/data/seed/catalog_seed.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late SessionRepository sessions;
  late RoutineRepository routines;
  late ProfileRepository profiles;
  late Map<String, Exercise> byKey;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await applySeed(db, SeedCatalog.parse(File(SeedCatalog.assetPath).readAsStringSync()));
    profiles = ProfileRepository(db);
    sessions = SessionRepository(db, profiles);
    routines = RoutineRepository(db);
    byKey = {for (final e in await db.select(db.exercises).get()) e.builtinKey!: e};
  });
  tearDown(() => db.close());

  Exercise ex(String key) => byKey[key]!;

  Future<String> benchRoutine() => routines.saveRoutine(name: 'Torso A', items: [
        RoutineItemDraft(
          exerciseId: ex('gym_bench_press').id,
          targetSets: 3,
          targetRepsMin: 8,
          targetRepsMax: 10,
          targetWeightKg: 100,
          restS: 120,
        ),
        RoutineItemDraft(exerciseId: ex('run_outdoor').id, targetDistanceM: 5000),
      ]);

  test('desde una rutina prellena las series con el objetivo', () async {
    final id = await sessions.startSession(routineId: await benchRoutine());
    final d = (await sessions.getSession(id))!;
    expect(d.isActive, isTrue);
    expect(d.routineName, 'Torso A');
    expect(d.exercises, hasLength(2));
    final bench = d.exercises.first;
    expect(bench.sets.map((s) => (s.weightKg, s.reps, s.completed)),
        List.filled(3, (100.0, 8, false)));
    expect(bench.restS, 120);
    expect(d.exercises.last.sets, isEmpty, reason: 'cardio usa tramos');
  });

  test('bajar el peso en la serie 3 lo propaga a las siguientes sin marcar', () async {
    final id = await sessions.startSession(routineId: await benchRoutine());
    var bench = (await sessions.getSession(id))!.exercises.first;
    await sessions.addSet(bench.id); // serie 4, copia de la 3
    bench = (await sessions.getSession(id))!.exercises.first;
    await sessions.setCompleted(bench.sets[0].id, true);
    await sessions.setCompleted(bench.sets[1].id, true);
    await sessions.setWeight(bench.sets[2].id, 80);
    bench = (await sessions.getSession(id))!.exercises.first;
    expect(bench.sets.map((s) => s.weightKg), [100, 100, 80, 80]);

    // Cambiar una serie ya hecha no toca las demás hechas.
    await sessions.setWeight(bench.sets[0].id, 95);
    bench = (await sessions.getSession(id))!.exercises.first;
    expect(bench.sets.map((s) => s.weightKg), [95, 100, 95, 95]);
  });

  test('terminar descarta o conserva las series sin marcar', () async {
    final routineId = await benchRoutine();
    final a = await sessions.startSession(routineId: routineId);
    var bench = (await sessions.getSession(a))!.exercises.first;
    await sessions.setCompleted(bench.sets[0].id, true);
    await sessions.finishSession(a, keepUnmarked: false, notes: ' bien ');
    var d = (await sessions.getSession(a))!;
    expect(d.isActive, isFalse);
    expect(d.session.notes, 'bien');
    expect(d.exercises.first.sets, hasLength(1));

    final b = await sessions.startSession(routineId: routineId);
    await sessions.finishSession(b, keepUnmarked: true);
    d = (await sessions.getSession(b))!;
    expect(d.exercises.first.sets.every((s) => s.completed), isTrue);
  });

  test('la siguiente sesión prellena con lo de la última vez', () async {
    final routineId = await benchRoutine();
    final a = await sessions.startSession(routineId: routineId);
    final bench = (await sessions.getSession(a))!.exercises.first;
    await sessions.setReps(bench.sets[2].id, 6);
    await sessions.setWeight(bench.sets[2].id, 90);
    await sessions.finishSession(a, keepUnmarked: true);

    final b = await sessions.startSession(routineId: routineId);
    final next = (await sessions.getSession(b))!.exercises.first;
    expect(next.sets.map((s) => (s.weightKg, s.reps)), [(100.0, 8), (100.0, 8), (90.0, 6)]);
    expect(next.previousSets.map((s) => s.reps), [8, 8, 6]);
  });

  test('entrenamiento libre: agregar ejercicios y tramos', () async {
    final id = await sessions.startSession();
    await sessions.addExercise(id, ex('cal_push_up').id);
    await sessions.addExercise(id, ex('run_outdoor').id);
    var d = (await sessions.getSession(id))!;
    expect(d.routineName, isNull);
    expect(d.exercises.first.sets, hasLength(1));
    final run = d.exercises.last;
    await sessions.addSegment(run.id, distanceM: 1000, durationS: 330);
    await sessions.addSegment(run.id, distanceM: 1000, durationS: 320);
    d = (await sessions.getSession(id))!;
    expect(d.exercises.last.segments.map((s) => s.durationS), [330, 320]);

    await sessions.moveExercise(id, run.id, -1);
    d = (await sessions.getSession(id))!;
    expect(d.exercises.first.exercise.builtinKey, 'run_outdoor');

    await sessions.removeExercise(run.id);
    expect((await sessions.getSession(id))!.exercises, hasLength(1));
  });

  test('historial con volumen (suma peso corporal en calistenia) y distancia', () async {
    await profiles.addBodyWeight(DateTime(2026, 12, 1), 70);
    final id = await sessions.startSession(startedAt: DateTime(2026, 12, 10, 18), finished: true);
    await sessions.addExercise(id, ex('cal_pull_up').id);
    await sessions.addExercise(id, ex('gym_bench_press').id);
    await sessions.addExercise(id, ex('run_outdoor').id);
    final d = (await sessions.getSession(id))!;
    expect(d.session.bodyweightKg, 70);
    final pull = d.exercises[0].sets.single;
    expect(pull.completed, isTrue, reason: 'en una sesión pasada las series cuentan hechas');
    await sessions.setReps(pull.id, 10);
    await sessions.setWeight(pull.id, 10); // lastre
    final bench = d.exercises[1].sets.single;
    await sessions.setReps(bench.id, 5);
    await sessions.setWeight(bench.id, 100);
    await sessions.addSegment(d.exercises[2].id, distanceM: 3000, durationS: 900);

    final h = await sessions.history();
    expect(h.single.volumeKg, (70 + 10) * 10 + 100 * 5);
    expect(h.single.distanceM, 3000);
    expect(h.single.setCount, 2);
    expect(h.single.duration, const Duration(hours: 1));
  });

  test('solo hay sesión activa mientras no se termine; borrar la elimina', () async {
    expect(await sessions.watchActiveSession().first, isNull);
    final id = await sessions.startSession();
    expect((await sessions.watchActiveSession().first)!.id, id);
    await sessions.deleteSession(id);
    expect(await sessions.watchActiveSession().first, isNull);
  });

  test('la rotación ve la última rutina entrenada', () async {
    final a = await routines.saveRoutine(name: 'Torso A', items: []);
    final b = await routines.saveRoutine(name: 'Pierna A', items: []);
    expect(await routines.watchLastTrained([a, b]).first, isNull);
    final s1 = await sessions.startSession(routineId: a, startedAt: DateTime(2026, 12, 1, 18));
    await sessions.finishSession(s1, keepUnmarked: true);
    final s2 = await sessions.startSession(routineId: b, startedAt: DateTime(2026, 12, 3, 18));
    await sessions.finishSession(s2, keepUnmarked: true);
    expect(await routines.watchLastTrained([a, b]).first, b);
  });
}
