import 'dart:convert';

import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/catalog/data/catalog_repository.dart';
import 'package:avanzarfit/features/goals/data/goal_repository.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/routines/domain/plan_balance.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Equilibrio semanal, y eliminar o reemplazar ejercicios propios.
void main() {
  const phone = Size(400, 900);

  Future<String> builtin(AppDatabase db, String key) async =>
      (await (db.select(db.exercises)..where((e) => e.builtinKey.equals(key))).getSingle()).id;

  Future<String> group(AppDatabase db, String key) async =>
      (await (db.select(db.muscleGroups)..where((g) => g.builtinKey.equals(key))).getSingle()).id;

  Text text(WidgetTester t, String key) => t.widget<Text>(find.byKey(Key(key)));

  test('suma 1 al principal y 0,5 a los secundarios, por las veces a la semana', () {
    PlannedExercise item(String routine, String ex, int sets, String? main, [List<String> others = const []]) =>
        (routineId: routine, exerciseId: ex, sets: sets, primaryGroupId: main, otherGroupIds: others);
    final b = planBalance([
      item('a', 'banca', 4, 'pecho', ['triceps', 'hombros']),
      item('a', 'fondos', 3, 'triceps', ['pecho']),
      item('b', 'aperturas', 3, 'pecho'),
      item('c', 'nunca', 9, 'pecho'),
    ], {
      'a': 2,
      'b': 1,
      'c': 0,
    });
    expect(totalSets(b['pecho']), 8 + 3 + 3);
    expect(totalSets(b['triceps']), 6 + 4);
    expect(totalSets(b['hombros']), 4);
    expect([for (final c in b['pecho']!) c.item.exerciseId].first, 'banca');
    expect(b.containsKey('espalda'), isFalse);
  });

  /// Dos rutinas de fuerza y una de correr.
  Future<(String, String)> routines(WidgetTester tester, AppDatabase db) => inApp(tester, () async {
        final repo = RoutineRepository(db);
        final bench = await builtin(db, 'gym_bench_press');
        final curl = await builtin(db, 'gym_lying_leg_curl');
        final run = await db.select(db.exercises).get();
        final a = await repo.saveRoutine(name: 'Torso A', items: [RoutineItemDraft(exerciseId: bench, targetSets: 7)]);
        final b = await repo.saveRoutine(name: 'Pierna', items: [RoutineItemDraft(exerciseId: curl, targetSets: 4)]);
        await repo.saveRoutine(name: 'Correr', items: [
          RoutineItemDraft(exerciseId: run.firstWhere((e) => e.measureType == MeasureType.distanceTime).id),
        ]);
        return (a, b);
      });

  Future<void> openBalance(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();
    await tapKeyIn(tester, 'routines.balance');
  }

  testWidgets('sin Programación empieza en cero y la persona pone las veces', (tester) async {
    final db = await pumpApp(tester, phone);
    final (a, b) = await routines(tester, db);
    await openBalance(tester);
    expect(text(tester, 'balance.source').data, startsWith('No tienes días programados'));
    expect(text(tester, 'balance.times.$a').data, '0');
    expect(find.byKey(const Key('balance.nothing')), findsOneWidget);
    // Correr no se cuenta por series.
    expect(find.text('Correr'), findsNothing);

    await tapKeyIn(tester, 'balance.more.$a');
    expect(text(tester, 'balance.sets.chest').data, '7');
    expect(text(tester, 'balance.status.chest').data, '5 por debajo de tu rango');
    await tapKeyIn(tester, 'balance.more.$a');
    expect(text(tester, 'balance.status.chest').data, 'En tu rango');
    await tapKeyIn(tester, 'balance.more.$b');
    expect(text(tester, 'balance.workouts').data, '3 entrenamientos a la semana');

    // Pasar del rango va en rojo, pero sin decir que sobran.
    await tapKeyIn(tester, 'balance.more.$a');
    final above = text(tester, 'balance.status.chest');
    expect(above.data, '+1 sobre tu rango');
    final scheme = Theme.of(tester.element(find.byKey(const Key('balance.status.chest')))).colorScheme;
    expect(above.style!.color, scheme.error);

    // Qué ejercicios suman.
    await tapKeyIn(tester, 'balance.row.chest');
    expect(find.text('Press de banca con barra'), findsOneWidget);
    expect(find.text('Torso A · 7 series · 3 veces a la semana'), findsOneWidget);

    // Nada de esto programa días.
    expect(await inApp(tester, () => db.select(db.routineWeekdays).get()), isEmpty);
    await tester.drag(find.byKey(const Key('balance.list')), const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tapKeyIn(tester, 'balance.reset');
    expect(find.byKey(const Key('balance.nothing')), findsOneWidget);
  });

  testWidgets('con Programación carga los días, y se puede volver a ella', (tester) async {
    final db = await pumpApp(tester, phone);
    final (a, b) = await routines(tester, db);
    await inApp(tester, () async {
      final repo = RoutineRepository(db);
      await repo.setScheduledRoutine(1, a);
      await repo.setScheduledRoutine(4, a);
      await repo.setScheduledRoutine(2, b);
    });
    await openBalance(tester);
    expect(text(tester, 'balance.source').data, startsWith('Tomadas de tu Programación'));
    expect(text(tester, 'balance.times.$a').data, '2');
    expect(text(tester, 'balance.times.$b').data, '1');
    expect(text(tester, 'balance.sets.chest').data, '14');
    expect(find.byKey(const Key('balance.reset')), findsNothing);
    await tapKeyIn(tester, 'balance.less.$a');
    expect(text(tester, 'balance.sets.chest').data, '7');
    await tapKeyIn(tester, 'balance.reset');
    expect(text(tester, 'balance.times.$a').data, '2');
    expect((await inApp(tester, () => db.select(db.routineWeekdays).get())).length, 3);
  });

  for (final (size, scale, lang) in [
    (const Size(320, 640), 1.6, 'es'),
    (const Size(320, 640), 1.6, 'en'),
    (const Size(1200, 760), 1.0, 'es'),
  ]) {
    testWidgets('cabe en ${size.width.toInt()} px ($lang)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final db = await pumpApp(tester, size);
      final (a, _) = await routines(tester, db);
      await inApp(tester, () => db.updateSettings(AppSettingsCompanion(language: Value(lang))));
      await tester.pumpAndSettle();
      await tester.tap(find.text(lang == 'es' ? 'Rutinas' : 'Routines').last);
      await tester.pumpAndSettle();
      await tapKeyIn(tester, 'routines.balance');
      await tapKeyIn(tester, 'balance.more.$a');
      if (size.width < 840) {
        await tester.dragUntilVisible(find.byKey(const Key('balance.row.chest')),
            find.byKey(const Key('balance.list')), const Offset(0, -150));
      }
      await tapKeyIn(tester, 'balance.row.chest');
      expect(tester.takeException(), isNull);
      if (size.width < 840) {
        await tester.drag(find.byKey(const Key('balance.list')), const Offset(0, -2000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }

  Future<String> own(AppDatabase db, [String name = 'Banca casera']) async => CatalogRepository(db).saveExercise(
      name: name,
      discipline: Discipline.gym,
      measureType: MeasureType.weightReps,
      usesBodyweight: false,
      primaryGroupId: await group(db, 'chest'));

  Future<void> openExercise(WidgetTester tester, String id) async {
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ejercicios').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'casera');
    await tester.pumpAndSettle();
    await tapKeyIn(tester, 'exercise.$id');
  }

  testWidgets('un ejercicio propio sin usar se elimina después de confirmar', (tester) async {
    final db = await pumpApp(tester, phone);
    final id = await inApp(tester, () => own(db));
    await openExercise(tester, id);
    await tapKeyIn(tester, 'exercise.delete');
    await tester.tap(find.text('Cancelar').last);
    await tester.pumpAndSettle();
    expect(await inApp(tester, () => CatalogRepository(db).getExercise(id)), isNotNull);
    await tapKeyIn(tester, 'exercise.delete');
    await tapKeyIn(tester, 'exerciseDelete.confirm');
    expect(find.text('«Banca casera» eliminado.'), findsOneWidget);
    expect(await inApp(tester, () => CatalogRepository(db).getExercise(id)), isNull);
    final links = await inApp(
        tester, () => (db.select(db.exerciseMuscleGroups)..where((t) => t.exerciseId.equals(id))).get());
    expect(links, isEmpty);
  });

  testWidgets('en uso: se reemplaza en rutinas, historial, metas, Bilbo y temporizadores', (tester) async {
    final db = await pumpApp(tester, phone);
    late String id, bench, session;
    await inApp(tester, () async {
      id = await own(db);
      bench = await builtin(db, 'gym_bench_press');
      final routine = await RoutineRepository(db)
          .saveRoutine(name: 'Torso', items: [RoutineItemDraft(exerciseId: id, targetSets: 3, targetRepsMin: 8)]);
      session = await SessionRepository(db, ProfileRepository(db))
          .startSession(routineId: routine, startedAt: DateTime(2026, 12, 20, 18), finished: true);
      await GoalRepository(db, () => DateTime(2026, 12, 21))
          .create(kind: GoalKind.strength, target: 80, exerciseId: id, minReps: 5);
      await db.into(db.bilboPlans).insert(BilboPlansCompanion.insert(exerciseId: id, startWeightKg: 30));
      final config = jsonEncode({
        'exercises': [
          {'exerciseId': id, 'reps': 10},
        ],
      });
      await db.into(db.timerPresets).insert(
          TimerPresetsCompanion.insert(name: 'Mío', methodology: TimerMethodology.emom, configJson: config));
      await (db.update(db.sessions)..where((s) => s.id.equals(session)))
          .write(SessionsCompanion(timerConfigJson: Value(config)));
    });
    final sets = await inApp(tester, () => db.select(db.workoutSets).get());
    await openExercise(tester, id);
    await tapKeyIn(tester, 'exercise.delete');
    expect(find.textContaining('1 rutina\n1 entrenamiento del historial\n3 metas, planes Bilbo o temporizadores'),
        findsOneWidget);
    await tapKeyIn(tester, 'exerciseDelete.confirm');
    expect(find.text('Reemplazar por…'), findsOneWidget);
    // Ni él mismo ni los que se miden distinto.
    await tester.enterText(find.byType(TextField).last, 'casera');
    await tester.pumpAndSettle();
    expect(find.byKey(Key('exercise.$id')).hitTestable(), findsNothing);
    await tester.enterText(find.byType(TextField).last, 'dominadas');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('exercise.cal_pull_up')), findsNothing);
    await tester.enterText(find.byType(TextField).last, 'press de banca con barra');
    await tester.pumpAndSettle();
    await tapKeyIn(tester, 'exercise.gym_bench_press');
    expect(find.text('¿Reemplazar por «Press de banca con barra»?'), findsOneWidget);
    await tapKeyIn(tester, 'exerciseDelete.confirm');
    expect(find.text('«Banca casera» se reemplazó por «Press de banca con barra».'), findsOneWidget);

    Future<T> read<T>(Future<T> Function() f) => inApp(tester, f);
    final changed = allOf(contains(bench), isNot(contains(id)));
    expect(await read(() => CatalogRepository(db).getExercise(id)), isNull);
    expect((await read(() => db.select(db.routineItems).getSingle())).exerciseId, bench);
    expect((await read(() => db.select(db.sessionExercises).getSingle())).exerciseId, bench);
    expect((await read(() => db.select(db.userGoals).getSingle())).exerciseId, bench);
    expect((await read(() => db.select(db.bilboPlans).getSingle())).exerciseId, bench);
    expect((await read(() => db.select(db.timerPresets).getSingle())).configJson, changed);
    expect((await read(() => db.select(db.sessions).getSingle())).timerConfigJson, changed);
    // Las series quedan como estaban.
    expect(await read(() => db.select(db.workoutSets).get()), sets);
    expect(await read(() => db.customSelect('PRAGMA foreign_key_check').get()), isEmpty);
  });

  testWidgets('los del catálogo no se eliminan, y los propios también desde Archivados', (tester) async {
    final db = await pumpApp(tester, phone);
    late String id, bench;
    var refused = 0;
    await inApp(tester, () async {
      final repo = CatalogRepository(db);
      id = await own(db);
      bench = await builtin(db, 'gym_bench_press');
      for (final f in [() => repo.deleteExercise(bench), () => repo.replaceExercise(bench, id)]) {
        try {
          await f();
        } on StateError {
          refused++;
        }
      }
      await repo.setArchived(id, true);
      await repo.setArchived(bench, true);
    });
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustes').last);
    await tester.pumpAndSettle();
    expect(refused, 2);
    expect(await inApp(tester, () => CatalogRepository(db).getExercise(bench)), isNotNull);
    await tapKeyIn(tester, 'settings.archived');
    expect(find.byKey(Key('archived.delete.$bench')), findsNothing);
    await tapKeyIn(tester, 'archived.delete.$id');
    await tapKeyIn(tester, 'exerciseDelete.confirm');
    expect(find.byKey(Key('archived.$id')), findsNothing);
    expect(await inApp(tester, () => CatalogRepository(db).getExercise(id)), isNull);
  });
}
