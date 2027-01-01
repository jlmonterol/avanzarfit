import 'package:avanzarfit/core/units.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/progress/domain/progress_math.dart';
import 'package:avanzarfit/features/progress/presentation/progress_widgets.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/routines/data/split_repository.dart';
import 'package:avanzarfit/features/workout/domain/improvement.dart';
import 'package:avanzarfit/features/workout/presentation/rest_timer.dart';
import 'package:avanzarfit/features/workout/presentation/workout_format.dart';
import 'package:avanzarfit/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  Future<String> routine(WidgetTester tester, AppDatabase db, String name, List<RoutineItemDraft> Function() items) =>
      inApp(tester, () async {
        final repo = RoutineRepository(db);
        final id = await repo.saveRoutine(name: name, items: items());
        await repo.setScheduledRoutine(DateTime.now().weekday, id);
        return id;
      });

  test('distancia en metros; el ritmo sigue por km', () {
    expect(Units.metersToDisplay(1500, DistanceUnit.m), 1500);
    expect(Units.displayToMeters(800, DistanceUnit.m), 800);
    expect(Units.paceUnit(DistanceUnit.m), DistanceUnit.km);
    expect(Units.paceUnit(DistanceUnit.mi), DistanceUnit.mi);
    expect(formatPace(5000, 1500, DistanceUnit.m), formatPace(5000, 1500, DistanceUnit.km));
    expect(formatPace(5000, 1500, DistanceUnit.m), endsWith('/km'));
  });

  test('mejora frente a la vez anterior y récord', () {
    ExerciseSessionStat s(String id, int day, double oneRm) =>
        ExerciseSessionStat(sessionId: id, date: DateTime(2026, 12, day), sets: 3, best1rmKg: oneRm);
    final history = [s('a', 1, 100), s('b', 5, 90), s('c', 9, 95)];
    // c mejora a b (90 → 95), pero no supera a a (100): sin récord.
    final imp = improvementIn(history, 'c', MeasureType.weightReps)!;
    expect((imp.before, imp.after, imp.record), (90.0, 95.0, false));
    // Primera vez o sin mejora: nada.
    expect(improvementIn(history, 'a', MeasureType.weightReps), isNull);
    expect(improvementIn(history, 'b', MeasureType.weightReps), isNull);
    // Supera a todas: récord.
    expect(improvementIn([...history, s('d', 12, 110)], 'd', MeasureType.weightReps)!.record, isTrue);
  });

  testWidgets('Descansar con la casilla: el descanso empieza solo al marcar cada serie', (tester) async {
    final db = await pumpApp(tester, phone);
    final squat = await inApp(tester, () => exId(db, 'gym_back_squat'));
    // Sin descanso configurado en la rutina.
    await routine(tester, db, 'Pierna', () => [RoutineItemDraft(exerciseId: squat, targetSets: 2)]);
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');
    final c = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

    await tapKey(tester, 'log.rest.gym_back_squat');
    expect(tester.widget<CheckboxListTile>(find.byKey(const Key('rest.afterSet'))).value, isFalse);
    await tapKey(tester, 'rest.preset.60');
    await tapKey(tester, 'rest.afterSet');
    expect(find.text('Aplicar'), findsOneWidget);
    await tapKey(tester, 'rest.ok');
    // No empieza ahora; queda para cada serie de este entrenamiento.
    expect(c.read(restTimerProvider), isNull);
    final entry = await inApp(tester, () => db.select(db.sessionExercises).getSingle());
    expect(entry.restS, 60);
    expect(find.textContaining('al marcar cada serie'), findsOneWidget);

    final sets = await inApp(tester, () => db.select(db.workoutSets).get());
    await tapKey(tester, 'set.done.${sets.first.id}');
    expect(c.read(restTimerProvider)?.totalS, 60);
    c.read(restTimerProvider.notifier).stop();
    await tester.pumpAndSettle();

    // Sin marcar la casilla, Descansar empieza ya.
    await tapKey(tester, 'log.rest.gym_back_squat');
    expect(tester.widget<ChoiceChip>(find.byKey(const Key('rest.preset.60'))).selected, isTrue);
    await tapKey(tester, 'rest.ok');
    expect(c.read(restTimerProvider)?.totalS, 60);
    c.read(restTimerProvider.notifier).stop();
    await tester.pumpAndSettle();
  });

  testWidgets('al terminar se ve el resumen con series, volumen, tiempo y mejoras', (tester) async {
    final db = await pumpApp(tester, phone);
    final squat = await inApp(tester, () => exId(db, 'gym_back_squat'));
    await routine(tester, db, 'Pierna',
        () => [RoutineItemDraft(exerciseId: squat, targetSets: 1, targetRepsMin: 5, targetWeightKg: 100)]);
    await tester.pumpAndSettle();

    Future<void> train(double kg) async {
      await tapKey(tester, 'home.start');
      await inApp(tester, () async {
        final set = await db.select(db.workoutSets).get().then((l) => l.firstWhere((s) => !s.completed));
        await (db.update(db.workoutSets)..where((t) => t.id.equals(set.id)))
            .write(WorkoutSetsCompanion(weightKg: Value(kg), reps: const Value(5), completed: const Value(true)));
      });
      await tester.pumpAndSettle();
      await tapKey(tester, 'workout.finish');
      await tapKey(tester, 'finish.confirm');
      expect(find.text('¡Entrenamiento terminado!'), findsOneWidget);
    }

    await train(100);
    expect(tester.widget<Text>(find.byKey(const Key('summary.sets'))).data, '1');
    expect(tester.widget<Text>(find.byKey(const Key('summary.volume'))).data, '500 kg');
    expect(find.byKey(const Key('summary.duration')), findsOneWidget);
    expect(find.byKey(const Key('summary.none')), findsOneWidget); // primera vez
    await tapKey(tester, 'summary.done');

    await train(110);
    expect(find.byKey(const Key('summary.improvement.gym_back_squat')), findsOneWidget);
    expect(find.text('Récord'), findsOneWidget);
    await tapKey(tester, 'summary.done');
    expect(find.byKey(const Key('home.lastWorkout')), findsOneWidget);
  });

  testWidgets('Programación: día de descanso en Inicio y calendario de entrenamientos', (tester) async {
    final db = await pumpApp(tester, phone);
    final today = DateTime.now().weekday;
    final bench = await inApp(tester, () => exId(db, 'gym_bench_press'));
    final id = await inApp(tester,
        () => RoutineRepository(db).saveRoutine(name: 'Torso', items: [RoutineItemDraft(exerciseId: bench)]));
    await inApp(tester, () => setRestDay(db, today, true));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home.restDay')), findsOneWidget);

    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Programación'));
    await tester.pumpAndSettle();
    // La lista del día muestra Descanso; elegir "Sin programar" lo quita.
    await tester.scrollUntilVisible(find.byKey(Key('schedule.day.$today')), 200,
        scrollable: find.byType(Scrollable).first);
    expect(
        find.descendant(of: find.byKey(Key('schedule.day.$today')), matching: find.text('Descanso')), findsOneWidget);
    await tapKey(tester, 'schedule.day.$today');
    await tester.tap(find.text('Sin programar').last);
    await tester.pumpAndSettle();
    final settings = await inApp(tester, () => db.select(db.appSettings).getSingle());
    expect(restDaysOf(settings), isEmpty);
    // Y elegirlo de nuevo lo guarda.
    await tapKey(tester, 'schedule.day.$today');
    await tester.tap(find.text('Descanso').last);
    await tester.pumpAndSettle();
    expect(restDaysOf(await inApp(tester, () => db.select(db.appSettings).getSingle())), {today});

    // Calendario: el entrenamiento de hoy, con su rutina.
    await inApp(tester, () async {
      final now = DateTime.now().toUtc();
      await db.into(db.sessions).insert(SessionsCompanion.insert(
          routineId: Value(id), startedAt: now.subtract(const Duration(hours: 1)), endedAt: Value(now)));
    });
    await tester.scrollUntilVisible(find.byKey(const Key('schedule.calendar')), -200,
        scrollable: find.byType(Scrollable).first);
    await tapKey(tester, 'schedule.calendar');
    expect(find.text('Calendario de entrenamientos'), findsOneWidget);
    expect(find.text('1 entrenamiento este mes'), findsOneWidget);
    expect(find.text('Torso'), findsWidgets);
    await tapKey(tester, 'calendar.prev');
    expect(find.text('Sin entrenamientos este mes'), findsOneWidget);
  });

  test('sin rutina programada, un día de descanso no sugiere nada', () {
    final now = DateTime(2026, 12, 21); // lunes
    expect(suggestFor(now: now, routines: const [], schedule: const {}, restDays: {1}), isNull);
  });

  testWidgets('la comparación con el último registro se contrae y se expande', (tester) async {
    final today = DateTime(2026, 12, 21);
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ComparisonTable<DateTime>(
          title: 'Comparación con tu último registro',
          items: [today.subtract(const Duration(days: 7)), today],
          dateOf: (d) => d,
          today: today,
          columns: [CompareColumn('Peso', (d) => (d as DateTime).day.toDouble(), (v) => '$v')],
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Peso'), findsOneWidget); // abierta al entrar
    await tester.tap(find.text('Comparación con tu último registro'));
    await tester.pumpAndSettle();
    expect(find.text('Peso'), findsNothing);
    await tester.tap(find.text('Comparación con tu último registro'));
    await tester.pumpAndSettle();
    expect(find.text('Peso'), findsOneWidget);
  });
}
