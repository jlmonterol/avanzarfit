import 'dart:io';

import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/data/seed/catalog_seed.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/timer/data/timer_repository.dart';
import 'package:avanzarfit/features/timer/domain/timer_config.dart';
import 'package:avanzarfit/features/timer/domain/timer_engine.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late TimerRepository timers;
  late SessionRepository sessions;
  late Map<String, String> ids;
  final t0 = DateTime(2026, 12, 21, 7);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await applySeed(db, SeedCatalog.parse(File(SeedCatalog.assetPath).readAsStringSync()));
    final profiles = ProfileRepository(db);
    timers = TimerRepository(db, profiles);
    sessions = SessionRepository(db, profiles);
    ids = {for (final e in await db.select(db.exercises).get()) e.builtinKey!: e.id};
  });
  tearDown(() => db.close());

  Future<SessionDetail> save(TimerConfig c, TimerRun run, {int amrapRounds = 0, int? chipperDone}) async {
    final end = t0.add(const Duration(hours: 2));
    final id = await timers.saveAsSession(
      config: c,
      completedWork: run.completedWork(end),
      startedAt: t0,
      endedAt: t0.add(const Duration(minutes: 20)),
      amrapRounds: amrapRounds,
      chipperDone: chipperDone,
    );
    return (await sessions.getSession(id))!;
  }

  test('circuito completo: una serie por estación y vuelta, con peso', () async {
    final c = TimerConfig.defaults(TimerMethodology.circuit).copyWith(rounds: 3, exercises: [
      TimerExercise(exerciseId: ids['gym_goblet_squat'] ?? ids['cal_squat']!, reps: 12, weightKg: 16),
      TimerExercise(exerciseId: ids['cal_plank']!),
    ]);
    final run = TimerRun(buildPhases(c))..start(t0);
    final d = await save(c, run);
    expect(d.session.source, SessionSource.timer);
    expect(d.isActive, isFalse);
    expect(d.exercises, hasLength(2));
    expect(d.exercises[0].sets.map((s) => (s.reps, s.weightKg)), List.filled(3, (12, 16.0)));
    // Plancha (tiempo sostenido): cada serie dura lo que el trabajo.
    expect(d.exercises[1].sets.map((s) => s.holdS), [45, 45, 45]);

    final h = await sessions.history();
    expect(h.single.duration, const Duration(minutes: 20));
  });

  test('Death By: una serie por minuto completado con repeticiones crecientes', () async {
    final c = TimerConfig.defaults(TimerMethodology.deathBy)
        .copyWith(prepareS: 0, exercises: [TimerExercise(exerciseId: ids['cal_burpee']!)]);
    final run = TimerRun(buildPhases(c))..start(t0);
    run.finish(t0.add(const Duration(minutes: 6, seconds: 20)));
    final d = await save(c, run);
    expect(d.exercises.single.sets.map((s) => s.reps), [1, 2, 3, 4, 5, 6]);
  });

  test('AMRAP: una serie por ronda en cada ejercicio', () async {
    final c = TimerConfig.defaults(TimerMethodology.amrap).copyWith(exercises: [
      TimerExercise(exerciseId: ids['cal_push_up']!, reps: 10),
      TimerExercise(exerciseId: ids['cal_burpee']!, reps: 5),
    ]);
    final run = TimerRun(buildPhases(c))..start(t0);
    final d = await save(c, run, amrapRounds: 4);
    expect(d.exercises.map((e) => e.sets.length), [4, 4]);
    expect(d.exercises[1].sets.first.reps, 5);
  });

  test('Chipper detenido a mitad: solo los ejercicios terminados', () async {
    final c = TimerConfig.defaults(TimerMethodology.chipper).copyWith(exercises: [
      TimerExercise(exerciseId: ids['cal_push_up']!, reps: 50),
      TimerExercise(exerciseId: ids['cal_burpee']!, reps: 40),
      TimerExercise(exerciseId: ids['cal_pull_up']!, reps: 30),
    ]);
    final run = TimerRun(buildPhases(c))..start(t0);
    run.finish(t0.add(const Duration(minutes: 9)));
    final d = await save(c, run, chipperDone: 2);
    expect(d.exercises.map((e) => e.sets.length), [1, 1, 0]);
  });

  test('configuraciones guardadas: crear, renombrar y borrar', () async {
    final c = TimerConfig.defaults(TimerMethodology.emom).copyWith(rounds: 12);
    final id = await timers.savePreset(name: 'EMOM 12', config: c);
    await timers.savePreset(id: id, name: 'EMOM doce', config: c);
    final list = await timers.watchPresets().first;
    expect(list.single.preset.name, 'EMOM doce');
    expect(list.single.config.rounds, 12);
    await timers.deletePreset(id);
    expect(await timers.watchPresets().first, isEmpty);
  });
}
