import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/progress/domain/body_assessment.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:avanzarfit/features/workout/presentation/rest_timer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  Future<String> routine(WidgetTester tester, AppDatabase db, String name, List<RoutineItemDraft> Function() items,
          {bool today = true}) =>
      inApp(tester, () async {
        final repo = RoutineRepository(db);
        final id = await repo.saveRoutine(name: name, items: items());
        if (today) await repo.setScheduledRoutine(DateTime.now().weekday, id);
        return id;
      });

  testWidgets('eliminar una rutina avisa del historial y deja elegir si se borra', (tester) async {
    final db = await pumpApp(tester, phone);
    final bench = await inApp(tester, () => exId(db, 'gym_bench_press'));
    final id = await routine(tester, db, 'Prueba', () => [RoutineItemDraft(exerciseId: bench, targetSets: 2)],
        today: false);
    // Un entrenamiento hecho con la rutina.
    await inApp(tester, () => SessionRepository(db, ProfileRepository(db)).startSession(routineId: id));
    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();

    await tapKey(tester, 'routine.menu.$id');
    expect(find.text('Archivar'), findsOneWidget);
    await tapKey(tester, 'routine.delete');
    expect(find.byKey(const Key('routineDelete.dialog')), findsOneWidget);
    expect(find.textContaining('No se puede deshacer'), findsOneWidget);
    expect(find.textContaining('Tiene 1 entrenamiento en el historial'), findsOneWidget);
    await tapKey(tester, 'routineDelete.confirm');

    // La rutina desaparece; el entrenamiento queda como libre.
    expect(await inApp(tester, () => db.select(db.routines).get()), isEmpty);
    expect(await inApp(tester, () => db.select(db.routineItems).get()), isEmpty);
    final sessions = await inApp(tester, () => db.select(db.sessions).get());
    expect(sessions.single.routineId, isNull);
  });

  test('eliminar una rutina con su historial borra también sus entrenamientos', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final bench = (await db.into(db.exercises).insertReturning(ExercisesCompanion.insert(
            name: 'Press', discipline: Discipline.gym, measureType: MeasureType.weightReps)))
        .id;
    final repo = RoutineRepository(db);
    final id = await repo.saveRoutine(name: 'X', items: [RoutineItemDraft(exerciseId: bench, targetSets: 1)]);
    await SessionRepository(db, ProfileRepository(db)).startSession(routineId: id);
    expect(await repo.sessionCount(id), 1);
    await repo.deleteRoutine(id, deleteSessions: true);
    expect(await db.select(db.sessions).get(), isEmpty);
    expect(await db.select(db.routines).get(), isEmpty);
  });

  testWidgets('Descansar abre el selector con el tiempo configurado y empieza al confirmar', (tester) async {
    final db = await pumpApp(tester, phone);
    final squat = await inApp(tester, () => exId(db, 'gym_back_squat'));
    await routine(tester, db, 'Pierna', () => [RoutineItemDraft(exerciseId: squat, targetSets: 3, restS: 90)]);
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');
    expect(find.textContaining('1:30'), findsWidgets);

    // Sin lápiz: todo se hace desde Descansar.
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    final c = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

    // Viene elegido el descanso configurado (1:30); se confirma tal cual.
    await tapKey(tester, 'log.rest.gym_back_squat');
    expect(tester.widget<ChoiceChip>(find.byKey(const Key('rest.preset.90'))).selected, isTrue);
    expect(c.read(restTimerProvider), isNull);
    await tapKey(tester, 'rest.ok');
    expect(c.read(restTimerProvider)?.totalS, 90);
    c.read(restTimerProvider.notifier).stop();
    await tester.pumpAndSettle();

    // Uno más largo solo para esta vez: la rutina conserva 1:30.
    await tapKey(tester, 'log.rest.gym_back_squat');
    await tapKey(tester, 'rest.preset.180');
    expect(tester.widget<ChoiceChip>(find.byKey(const Key('rest.preset.90'))).selected, isFalse);
    await tapKey(tester, 'rest.ok');
    expect(c.read(restTimerProvider)?.totalS, 180);
    final item = await inApp(tester, () => db.select(db.routineItems).getSingle());
    expect(item.restS, 90);
    c.read(restTimerProvider.notifier).stop();
    await tester.pumpAndSettle();
  });

  testWidgets('menú de la serie: iconos alineados a la izquierda', (tester) async {
    final db = await pumpApp(tester, phone);
    final bench = await inApp(tester, () => exId(db, 'gym_bench_press'));
    await routine(tester, db, 'Torso', () => [RoutineItemDraft(exerciseId: bench, targetSets: 1)]);
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');
    final set = await inApp(tester, () => db.select(db.workoutSets).getSingle());
    await tester.tap(find.text('1').first);
    await tester.pumpAndSettle();
    final lefts = [
      for (final k in ['set.warmup', 'set.failure', 'set.delete'])
        tester.getTopLeft(find.descendant(of: find.byKey(Key('$k.${set.id}')), matching: find.byType(Icon)).first).dx,
    ];
    expect(lefts.toSet(), hasLength(1));
  });

  testWidgets('Cuerpo: botón arriba en Progreso; el pesaje con composición se registra ahí mismo',
      (tester) async {
    final db = await pumpApp(tester, phone);
    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Tab, 'Cuerpo'), findsNothing);
    await tapKey(tester, 'progress.body');
    await tapKey(tester, 'body.add');
    expect(find.byKey(const Key('bodyWeight.dialog')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('bodyWeight.weight')), '80');
    await tester.enterText(find.byKey(const Key('bodyWeight.muscle')), '90');
    await tapKey(tester, 'bodyWeight.save');
    expect(find.text('No puede ser mayor que el peso total'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('bodyWeight.muscle')), '35,5');
    await tester.enterText(find.byKey(const Key('bodyWeight.fat')), '18');
    await tapKey(tester, 'bodyWeight.save');
    // Sigue en Cuerpo (no se fue al perfil).
    expect(find.byKey(const Key('body.list')), findsOneWidget);
    final e = await inApp(tester, () => db.select(db.bodyWeightEntries).getSingle());
    expect((e.weightKg, e.muscleMassKg, e.bodyFatPct, e.skeletalMassKg), (80.0, 35.5, 18.0, null));
    expect(find.text('Actual: 80 kg'), findsOneWidget);
    expect(find.text('Masa muscular: 35,5 kg'), findsOneWidget);
    expect(find.text('Grasa corporal: 18,0 %'), findsOneWidget);
    expect(find.byKey(const Key('body.metric')), findsOneWidget);
  });

  test('la composición corporal es opcional', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await ProfileRepository(db).addBodyWeight(DateTime(2026, 12, 1), 70);
    final e = await db.select(db.bodyWeightEntries).getSingle();
    expect((e.muscleMassKg, e.bodyFatPct, e.skeletalMassKg), (null, null, null));
  });

  testWidgets('CSS: el nombre completo se lee sin cortarse', (tester) async {
    await pumpApp(tester, phone);
    await tester.scrollUntilVisible(find.byKey(const Key('home.tools')), 200,
        scrollable: find.byType(Scrollable).first);
    await tapKey(tester, 'home.tools');
    await tapKey(tester, 'tools.css');
    expect(find.text('Natación · CSS'), findsOneWidget);
    expect(find.byKey(const Key('css.title')), findsOneWidget);
    expect(find.textContaining('a tope'), findsNothing);
    expect(find.textContaining('al máximo'), findsOneWidget);
  });

  testWidgets('kg ▾: un ejercicio se anota en lb y se guarda en kg', (tester) async {
    final db = await pumpApp(tester, phone);
    final press = await inApp(tester, () => exId(db, 'gym_machine_chest_press'));
    await routine(tester, db, 'Torso', () => [RoutineItemDraft(exerciseId: press, targetSets: 1)]);
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');

    await tapKey(tester, 'log.unitMenu.gym_machine_chest_press');
    await tapKey(tester, 'log.unit.lb.gym_machine_chest_press');
    final ex = await inApp(tester, () => (db.select(db.exercises)..where((t) => t.id.equals(press))).getSingle());
    expect(ex.weightUnit, WeightUnit.lb);
    expect(find.descendant(of: find.byKey(const Key('log.gym_machine_chest_press')), matching: find.text('lb')),
        findsOneWidget);

    final set = await inApp(tester, () => db.select(db.workoutSets).getSingle());
    await tester.enterText(find.byKey(Key('set.weight.${set.id}')), '45');
    await tester.pumpAndSettle();
    final saved = await inApp(tester, () => db.select(db.workoutSets).getSingle());
    expect(saved.weightKg, closeTo(20.4117, 0.0001));
    expect(find.text('45'), findsWidgets);
  });

  testWidgets('kg ▾: "lo escrito estaba en lb" corrige las cifras y se puede deshacer', (tester) async {
    final db = await pumpApp(tester, phone);
    final press = await inApp(tester, () => exId(db, 'gym_machine_chest_press'));
    await routine(tester, db, 'Torso', () => [RoutineItemDraft(exerciseId: press, targetSets: 2, targetWeightKg: 45)]);
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');

    await tapKey(tester, 'log.unitMenu.gym_machine_chest_press');
    await tapKey(tester, 'log.unitFix.gym_machine_chest_press');
    var sets = await inApp(tester, () => db.select(db.workoutSets).get());
    expect(sets.map((s) => s.weightKg!), everyElement(closeTo(45 * 0.45359237, 0.0001)));
    var ex = await inApp(tester, () => (db.select(db.exercises)..where((t) => t.id.equals(press))).getSingle());
    expect(ex.weightUnit, WeightUnit.lb);
    // Las cifras se ven igual, ahora en lb.
    final field = tester.widget<EditableText>(
        find.descendant(of: find.byKey(Key('set.weight.${sets.first.id}')), matching: find.byType(EditableText)));
    expect(field.controller.text, '45');
    expect(find.text('Pesos corregidos: ahora en lb'), findsOneWidget);

    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    sets = await inApp(tester, () => db.select(db.workoutSets).get());
    expect(sets.map((s) => s.weightKg), [45.0, 45.0]);
    ex = await inApp(tester, () => (db.select(db.exercises)..where((t) => t.id.equals(press))).getSingle());
    // Vuelve a la unidad de Ajustes.
    expect(ex.weightUnit, isNull);
    await tester.pump(const Duration(seconds: 6));
  });

  test('evaluación corporal: IMC, grasa por sexo y edad, masa libre de grasa', () {
    expect(BodyAssessment.bmi(80, 180), closeTo(24.69, 0.01));
    expect(BodyAssessment.rateBmi(80, 180).level, BodyLevel.normal);
    expect(BodyAssessment.rateBmi(56, 175).level, BodyLevel.low);
    expect(BodyAssessment.rateBmi(85, 175).level, BodyLevel.high);
    expect(BodyAssessment.rateBmi(95, 175).level, BodyLevel.veryHigh);
    // Grasa (Gallagher 2000): hombre 30 años, 8–19.9 saludable.
    expect(BodyAssessment.rateFat(7.5, Sex.male, 30).level, BodyLevel.low);
    expect(BodyAssessment.rateFat(18, Sex.male, 30).level, BodyLevel.normal);
    expect(BodyAssessment.rateFat(22, Sex.male, 30).level, BodyLevel.high);
    expect(BodyAssessment.rateFat(26, Sex.male, 30).level, BodyLevel.veryHigh);
    // Mujer 65 años: 24–35.9 saludable.
    expect(BodyAssessment.rateFat(30, Sex.female, 65).level, BodyLevel.normal);
    expect(BodyAssessment.rateFat(37, Sex.female, 65).level, BodyLevel.high);
    // IMLG: 80 kg, 15 % grasa, 1.80 m → 68 / 3.24 = 20.99 (alto en hombre).
    expect(BodyAssessment.ffmi(80, 15, 180), closeTo(20.99, 0.01));
    expect(BodyAssessment.rateFfmi(80, 15, 180, Sex.male).level, BodyLevel.high);
    expect(BodyAssessment.rateFfmi(90, 10, 180, Sex.male).level, BodyLevel.excellent);
    expect(BodyAssessment.rateFfmi(60, 25, 180, Sex.male).level, BodyLevel.low);
    expect(BodyAssessment.rateFfmi(60, 25, 165, Sex.female).level, BodyLevel.normal);
    expect(BodyAssessment.ageOn(DateTime(1990, 6, 15), DateTime(2026, 6, 14)), 35);
    expect(BodyAssessment.ageOn(DateTime(1990, 6, 15), DateTime(2026, 6, 15)), 36);
  });

  testWidgets('Cuerpo muestra la evaluación y si cambió músculo o grasa', (tester) async {
    final db = await pumpApp(tester, phone);
    await inApp(tester, () async {
      final p = ProfileRepository(db);
      await p.saveProfile(
          firstName: 'Ana',
          lastName: '',
          birthDate: DateTime(1990, 1, 1),
          heightCm: 180,
          sex: Sex.male,
          disciplines: const {});
      await p.addBodyWeight(DateTime(2026, 11, 1), 78, bodyFatPct: 15);
      await p.addBodyWeight(DateTime(2026, 12, 1), 80, bodyFatPct: 15);
    });
    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'progress.body');
    expect(find.byKey(const Key('body.assessment')), findsOneWidget);
    String level(String k) => tester.widget<Text>(find.byKey(Key('body.level.$k'))).data!;
    expect(level('bmi'), 'Normal');
    expect(level('fat'), 'Normal');
    expect(level('ffmi'), 'Alto');
    // 78 → 80 kg con 15 %: +1.7 kg sin grasa, +0.3 kg de grasa.
    expect(tester.widget<Text>(find.byKey(const Key('body.change'))).data,
        'Desde el 1 nov: masa sin grasa +1,7 kg · grasa +0,3 kg');
  });

  testWidgets('sin datos del perfil, Cuerpo pide completarlos', (tester) async {
    final db = await pumpApp(tester, phone);
    await inApp(tester, () => ProfileRepository(db).addBodyWeight(DateTime(2026, 12, 1), 80));
    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'progress.body');
    expect(find.byKey(const Key('body.profile')), findsOneWidget);
    expect(find.textContaining('Registra la grasa corporal'), findsOneWidget);
  });
}
