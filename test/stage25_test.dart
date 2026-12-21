import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/report/domain/report_detail.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/tools/domain/nutrition.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:avanzarfit/features/workout/presentation/workout_format.dart';
import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 860);

void main() {
  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key)).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<String> exId(AppDatabase db, String key) async =>
      (await (db.select(db.exercises)..where((t) => t.builtinKey.equals(key))).getSingle()).id;

  String text(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(Key(key))).data!;

  test('velocidad promedio en km/h y mph', () {
    expect(formatSpeed(5000, 1800, DistanceUnit.km), '10 km/h');
    expect(formatSpeed(5000, 1800, DistanceUnit.m), '10 km/h');
    expect(formatSpeed(1609.344 * 6, 3600, DistanceUnit.mi), '6 mph');
  });

  test('los platos preparados se reparten entre proteínas y carbohidratos', () {
    final dish = Food(100, 'Chicken and rice', 'Arroz con pollo', 'prepared_dishes', 'carbohydrate', null,
        {'protein_g': 12.02, 'carbs_g': 20.03});
    final split = mixedDishSplit(dish)!;
    expect(split, closeTo(0.375, 0.001));
    final check = plateCheck([PlateItem(dish, 1, const Measure('1 cup', '1 taza', 141))], PlateModel.minsa)!;
    expect(check.grams[PlatePart.proteins], closeTo(141 * split, 0.01));
    expect(check.grams[PlatePart.carbohydrates], closeTo(141 * (1 - split), 0.01));
    // Un alimento simple no se reparte.
    expect(mixedDishSplit(Food(1, 'Rice', 'Arroz', 'grains_and_starchy_roots', 'carbohydrate', null, {})), isNull);
  });

  test('opciones del informe, descanso real y último ciclo de una división', () {
    const o = ReportOptions(totalReps: false, rest: false);
    final back = ReportOptions.fromJson(o.toJson());
    expect((back.totalReps, back.rest, back.maxWeight), (false, false, true));
    expect(ReportOptions.fromJson(null).exercisesByMuscle, isTrue);

    final t0 = DateTime.utc(2026, 12, 20, 10);
    WorkoutSet set(int pos, DateTime? at) => WorkoutSet(
        id: '$pos',
        createdAt: t0,
        updatedAt: t0,
        sessionExerciseId: 'e',
        position: pos,
        isWarmup: false,
        completed: at != null,
        isFailure: false,
        completedAt: at);
    expect(restGaps([set(0, t0), set(1, t0.add(const Duration(seconds: 95))), set(2, null)]), [null, 95, null]);

    SessionSummary s(String id, String? routine, DateTime d) => SessionSummary(
        session: Session(
            id: id,
            createdAt: d,
            updatedAt: d,
            routineId: routine,
            source: SessionSource.manual,
            startedAt: d,
            endedAt: d),
        routineName: null,
        exerciseCount: 1,
        setCount: 1,
        volumeKg: 0,
        distanceM: 0);
    // Más reciente primero: B (día 20), A (día 19), libre, B (día 17)…
    final history = [
      s('4', 'B', DateTime(2026, 12, 20, 9)),
      s('3', 'A', DateTime(2026, 12, 19, 9)),
      s('2', null, DateTime(2026, 12, 18, 9)),
      s('1', 'B', DateTime(2026, 12, 17, 9)),
    ];
    expect(lastCycle(history, ['A', 'B']), (from: DateTime(2026, 12, 19), to: DateTime(2026, 12, 20)));
    expect(lastCycle(history, ['C']), isNull);
  });

  test('confirmar el recorrido: crea el tramo o completa el que no tiene tiempo', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final exId = await db.into(db.exercises).insertReturning(ExercisesCompanion.insert(
        name: 'Correr', measureType: MeasureType.distanceTime, discipline: Discipline.running));
    final repo = SessionRepository(db, ProfileRepository(db));
    final session = await repo.startSession();
    await repo.addExercise(session, exId.id);
    final entry = (await db.select(db.sessionExercises).getSingle()).id;
    await repo.confirmRoute(entry, distanceM: 5000, durationS: 1800);
    var segs = await db.select(db.cardioSegments).get();
    expect((segs.single.distanceM, segs.single.durationS), (5000.0, 1800));

    // Dos tramos y uno sin tiempo: se le da lo que falta.
    await repo.addSegment(entry, distanceM: 2000);
    await repo.confirmRoute(entry, distanceM: 7000, durationS: 2600);
    segs = await (db.select(db.cardioSegments)..orderBy([(t) => OrderingTerm.asc(t.position)])).get();
    expect(segs.map((s) => s.durationS), [1800, 800]);
  });

  testWidgets('carrera: tramo sin tiempo, confirmar el recorrido y resumen con velocidad', (tester) async {
    final db = await pumpApp(tester, phone);
    final run = await inApp(tester, () => exId(db, 'run_outdoor'));
    await inApp(tester, () async {
      final repo = RoutineRepository(db);
      final id = await repo.saveRoutine(name: 'Running', items: [RoutineItemDraft(exerciseId: run)]);
      await repo.setScheduledRoutine(DateTime.now().weekday, id);
    });
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');

    // El tiempo del tramo es opcional.
    await tapKey(tester, 'log.addSegment.run_outdoor');
    await tester.enterText(find.byKey(const Key('segment.distance')), '5');
    await tester.enterText(find.byKey(const Key('segment.time')), '');
    await tapKey(tester, 'segment.save');
    expect(find.text('5 km'), findsOneWidget);
    expect(find.text('Sin tiempo'), findsOneWidget);

    // Al terminar se confirma el recorrido con el tiempo real.
    await tapKey(tester, 'workout.finish');
    expect(find.text('Confirma tu recorrido'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('route.time')), '30:00');
    await tapKey(tester, 'finish.confirm');

    expect(find.text('¡Entrenamiento terminado!'), findsOneWidget);
    expect(find.byKey(const Key('summary.sets')), findsNothing);
    expect(find.byKey(const Key('summary.volume')), findsNothing);
    expect(text(tester, 'summary.cardioTime'), '30:00');
    expect(text(tester, 'summary.distance'), '5 km');
    expect(text(tester, 'summary.speed'), '10 km/h');
    expect(text(tester, 'summary.pace'), 'Ritmo 6:00 /km');

    final seg = await inApp(tester, () => db.select(db.cardioSegments).getSingle());
    expect(seg.durationS, 1800);
    final s = await inApp(tester, () => db.select(db.sessions).getSingle());
    expect(s.endedAt!.difference(s.startedAt), const Duration(minutes: 30));
  });

  testWidgets('informe: un día, detalle serie por serie con descanso y personalizar', (tester) async {
    final db = await pumpApp(tester, phone);
    final bench = await inApp(tester, () => exId(db, 'gym_bench_press'));
    await inApp(tester, () async {
      final repo = SessionRepository(db, ProfileRepository(db));
      final id = await repo.startSession();
      await repo.addExercise(id, bench);
      final entry = (await db.select(db.sessionExercises).getSingle()).id;
      await (db.delete(db.workoutSets)..where((t) => t.sessionExerciseId.equals(entry))).go();
      final start = DateTime.now().toUtc().subtract(const Duration(minutes: 30));
      for (var i = 0; i < 2; i++) {
        await db.into(db.workoutSets).insert(WorkoutSetsCompanion.insert(
            sessionExerciseId: entry,
            position: i,
            weightKg: const Value(60),
            reps: Value(10 - i),
            completed: const Value(true),
            completedAt: Value(start.add(Duration(seconds: 90 * i)))));
      }
      await repo.finishSession(id, keepUnmarked: false);
    });

    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'progress.report');
    await tapKey(tester, 'report.period');
    await tester.tap(find.byKey(const Key('report.period.today')).last);
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(find.textContaining('Informe · Hoy'), findsOneWidget);
    expect(find.byKey(const Key('report.empty')), findsNothing);

    // Informe completo: ejercicios por grupo muscular.
    expect(find.text('EJERCICIOS POR GRUPO MUSCULAR'), findsOneWidget);
    await tapKey(tester, 'report.customize');
    await tapKey(tester, 'report.opt.byMuscle');
    Navigator.of(tester.element(find.byKey(const Key('report.opt.byMuscle')))).pop();
    await tester.pumpAndSettle();
    expect(find.text('EJERCICIOS POR GRUPO MUSCULAR'), findsNothing);

    // Detalle: cada serie con peso, reps y el descanso real.
    await tapKey(tester, 'report.view.detail');
    expect(find.byKey(const Key('report.detail.title')), findsOneWidget);
    expect(find.text('Descanso'), findsOneWidget);
    expect(find.text('1:30'), findsOneWidget);
    expect(find.text('60 kg'), findsNWidgets(2));
  });

  testWidgets('calculadora nutricional: guardar un plato y volver a cargarlo', (tester) async {
    final db = await pumpApp(tester, phone);
    await tester.scrollUntilVisible(find.byKey(const Key('home.tools')), 200,
        scrollable: find.byType(Scrollable).first);
    await tapKey(tester, 'home.tools');
    await tapKey(tester, 'tools.nutrition');
    await tester.enterText(find.byKey(const Key('nutri.search')), 'arroz con pollo');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nutri.food.100')));
    await tester.pumpAndSettle();
    await tapKey(tester, 'nutri.add');

    // Arroz con pollo suma a proteínas y a carbohidratos.
    expect(find.textContaining('Proteínas: 38 %'), findsOneWidget);

    await tapKey(tester, 'nutri.savePlate');
    await tester.enterText(find.byKey(const Key('nutri.save.name')), 'Almuerzo de semana');
    await tapKey(tester, 'nutri.save.meal');
    await tester.tap(find.text('Almuerzo').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'nutri.save.ok');
    final saved = await inApp(tester, () => db.select(db.savedPlates).getSingle());
    expect((saved.name, saved.meal), ('Almuerzo de semana', MealTime.lunch));

    await tapKey(tester, 'nutri.clear');
    expect(find.byKey(const Key('nutri.empty')), findsOneWidget);
    await tapKey(tester, 'nutri.myPlates');
    expect(find.text('Almuerzo'), findsWidgets);
    await tapKey(tester, 'nutri.saved.Almuerzo de semana');
    expect(find.byKey(const Key('nutri.item.0')), findsOneWidget);
    expect(find.text('Arroz con pollo'), findsWidgets);
  });
}
