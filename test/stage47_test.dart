import 'package:avanzarfit/app/theme.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/achievements/data/achievement_repository.dart';
import 'package:avanzarfit/features/achievements/domain/achievements.dart';
import 'package:avanzarfit/features/achievements/presentation/achievement_texts.dart';
import 'package:avanzarfit/features/goals/data/goal_repository.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/progress/data/progress_repository.dart';
import 'package:avanzarfit/features/progress/domain/progress_math.dart';
import 'package:avanzarfit/features/report/data/report_repository.dart';
import 'package:avanzarfit/features/report/domain/report.dart';
import 'package:avanzarfit/features/report/presentation/report_palette.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:avanzarfit/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Informe por rutina y con el color de la app; logros nuevos de calistenia.
void main() {
  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key)).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
  }

  /// Dos rutinas, cada una entrenada hoy con una serie. Devuelve sus ids.
  Future<(String, String)> seed(AppDatabase db) async {
    final sessions = SessionRepository(db, ProfileRepository(db));
    Future<String> train(String name, String key, double kg) async {
      final e = await (db.select(db.exercises)..where((t) => t.builtinKey.equals(key))).getSingle();
      final id = await RoutineRepository(db).saveRoutine(name: name, items: [
        RoutineItemDraft(exerciseId: e.id, targetSets: 1, targetRepsMin: 5, targetWeightKg: kg, restS: 60),
      ]);
      final s = await sessions.startSession(routineId: id);
      await db.update(db.workoutSets).write(const WorkoutSetsCompanion(completed: Value(true)));
      await sessions.finishSession(s, keepUnmarked: false);
      return id;
    }

    return (await train('Torso A', 'gym_bench_press', 60), await train('Pierna A', 'gym_back_squat', 80));
  }

  testWidgets('detalle: se puede ver una sola rutina', (tester) async {
    final db = await pumpApp(tester, const Size(400, 860));
    final (torso, _) = await inApp(tester, () => seed(db));
    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'progress.report');
    expect(find.text('Informe'), findsWidgets);
    expect(find.text('Informe completo'), findsNothing);
    expect(find.byKey(const Key('report.routine')), findsNothing);

    await tapKey(tester, 'report.view.detail');
    expect(find.text('TORSO A'), findsOneWidget);
    expect(find.text('PIERNA A'), findsOneWidget);

    await tapKey(tester, 'report.routine');
    await tapKey(tester, 'report.routine.$torso');
    expect(find.text('TORSO A'), findsOneWidget);
    expect(find.text('PIERNA A'), findsNothing);
    expect(find.textContaining('· Torso A · '), findsOneWidget);

    // Las otras vistas siguen con todo; al volver se conserva la elección.
    await tapKey(tester, 'report.view.full');
    expect(find.textContaining('· Torso A · '), findsNothing);
    await tapKey(tester, 'report.view.detail');
    expect(find.text('PIERNA A'), findsNothing);
    await tapKey(tester, 'report.routine');
    await tapKey(tester, 'report.routine.all');
    expect(find.text('PIERNA A'), findsOneWidget);
  });

  testWidgets('con una rutina, todos los datos son de ella', (tester) async {
    final db = await pumpApp(tester, const Size(400, 860));
    final (all, one, other) = await inApp(tester, () async {
      final (torso, _) = await seed(db);
      final repo = ReportRepository(
          db, ProfileRepository(db), SessionRepository(db, ProfileRepository(db)), ProgressRepository(db));
      final now = DateTime.now();
      final period = reportPeriod(const ChartPeriod(ChartRange.month), DateTime(now.year, now.month, now.day));
      return (
        await repo.build(period, now: now),
        await repo.build(period, now: now, routineId: torso),
        await repo.build(period, now: now, routineId: 'otra'),
      );
    });
    expect([for (final r in all.routines) r.name], ['Pierna A', 'Torso A']);
    expect((all.routine, all.sessions.length, all.volumeKg), (null, 2, 700));
    expect((one.routine?.name, one.sessions.length, one.details.length, one.volumeKg), ('Torso A', 1, 1, 300));
    expect(one.routines, hasLength(2));
    expect(one.weeklyMuscleSets.length, lessThan(all.weeklyMuscleSets.length));
    // Una rutina que no se entrenó en el período no deja el informe vacío.
    expect(other.sessions, hasLength(2));
  });

  testWidgets('el encabezado del informe usa el color de la app', (tester) async {
    final db = await pumpApp(tester, const Size(400, 860));
    await inApp(tester, () => seed(db));
    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'progress.report');
    Color? header() => tester.widget<Container>(find.byKey(const Key('report.header'))).color;
    expect(header(), const Color(0xFFE8F5E9));
    await inApp(tester, () => db.updateSettings(const AppSettingsCompanion(appColor: Value('raspberry'))));
    await tester.pumpAndSettle();
    expect(header(), ReportPalette.from(AppColor.raspberry).header);
  });

  test('en todos los colores los títulos del informe se leen bien', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
    }

    for (final c in AppColor.values) {
      final p = ReportPalette.from(c);
      expect(contrast(p.main, Colors.white), greaterThan(4.5), reason: c.name);
      expect(contrast(p.header, const Color(0xFF5F6B78)), greaterThan(4.5), reason: c.name);
      expect(contrast(p.accent, const Color(0xFF1C2939)), greaterThan(4.5), reason: c.name);
    }
    expect({for (final c in AppColor.values) ReportPalette.from(c).header}, hasLength(AppColor.values.length));
  });

  test('muscle-up, dominada a una mano y figuras', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final now = DateTime(2026, 12, 30, 18);
    await db.select(db.appSettings).get();
    await db.into(db.profiles).insert(ProfilesCompanion.insert(sex: const Value(Sex.male)));
    final session = await db.into(db.sessions).insertReturning(
        SessionsCompanion.insert(startedAt: now.toUtc(), endedAt: Value(now.add(const Duration(hours: 1)).toUtc())));
    Future<void> set(String key, {int? reps, int? holdS, bool done = true}) async {
      final e = await db.into(db.exercises).insertReturning(ExercisesCompanion.insert(
          builtinKey: Value(key),
          name: key,
          discipline: Discipline.calisthenics,
          measureType: holdS == null ? MeasureType.bodyweightReps : MeasureType.holdTime));
      final entry = await db.into(db.sessionExercises).insertReturning(
          SessionExercisesCompanion.insert(sessionId: session.id, exerciseId: e.id, position: 0));
      await db.into(db.workoutSets).insert(WorkoutSetsCompanion.insert(
          sessionExerciseId: entry.id, position: 0, reps: Value(reps), holdS: Value(holdS), completed: Value(done)));
    }

    await set('cal_bar_muscle_up', reps: 2);
    await set('cal_ring_muscle_up', reps: 3);
    await set('cal_one_arm_pull_up', reps: 1);
    await set('cal_handstand', holdS: 4);
    await set('cal_tuck_front_lever', holdS: 30); // progresión: no cuenta
    await set('cal_full_planche', holdS: 5, done: false);
    final state = await AchievementRepository(db, GoalRepository(db, () => now), () => now).load();
    expect({for (final a in state.all) if (a.earned) a.key},
        {'days.1', 'muscleUps.1', 'muscleUps.3', 'oneArmPullUps.1', 'handstand.1'});

    final l = lookupAppLocalizations(const Locale('es'));
    final settings = await db.select(db.appSettings).getSingle();
    String how(String key) => achievementHow(l, state.all.firstWhere((a) => a.key == key), settings);
    expect(state.all, hasLength(75));
    expect(how('run.5'), 'Corre 5 km en un entrenamiento.');
    expect(how('run.21.1'), 'Corre 21,1 km en una competencia o entrenamiento.');
    expect(how('run.42.2'), 'Corre 42,2 km en una competencia o entrenamiento.');
    expect(how('ride.50'), 'Recorre 50 km en bicicleta en un entrenamiento.');
    expect(how('ride.100'), 'Recorre 100 km en bicicleta en una competencia o entrenamiento.');
    expect(achievementFamilyName(l, AchievementFamily.plank), 'Plancha abdominal');
    expect(achievementFamilyName(l, AchievementFamily.planche), 'Planche');
  });
}
