import 'dart:convert';
import 'dart:io';

import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/routines/data/routine_presets.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/routines/data/split_repository.dart';
import 'package:avanzarfit/features/progress/presentation/period_overview.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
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

  testWidgets('entrenamiento: totales en vivo, serie al fallo y barra de entrenamiento en curso',
      (tester) async {
    final db = await pumpApp(tester, phone, clock: FakeClock());
    await inApp(tester, () async {
      final repo = RoutineRepository(db);
      final id = await repo.saveRoutine(name: 'Torso A', items: [
        RoutineItemDraft(
            exerciseId: await exId(db, 'gym_bench_press'), targetSets: 2, targetRepsMin: 8, targetWeightKg: 100),
      ]);
      await repo.setScheduledRoutine(DateTime.now().weekday, id);
    });
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');

    String text(String key) => tester.widget<Text>(find.byKey(Key(key))).data!;
    expect(text('workout.totals'), ' · 0 series · 0 kg');
    final sets = await inApp(tester, () => db.select(db.workoutSets).get());
    await tester.tap(find.byKey(Key('set.done.${sets.first.id}')));
    await tester.pump();
    expect(text('workout.totals'), ' · 1 series · 800 kg');
    if (find.text('Saltar').evaluate().isNotEmpty) {
      await tester.tap(find.text('Saltar'));
      await tester.pump();
    }

    // Serie al fallo: desde el menú del número de serie; la fila va en rojo.
    await tester.tap(find.byTooltip('Serie').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('set.failure.${sets.first.id}')));
    await tester.pumpAndSettle();
    expect(find.byKey(Key('set.row.failure.${sets.first.id}')), findsOneWidget);
    final failed = await inApp(tester,
        () => (db.select(db.workoutSets)..where((t) => t.id.equals(sets.first.id))).getSingle());
    expect(failed.isFailure, isTrue);

    // Al salir del entrenamiento aparece la barra para volver o descartar.
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('activeWorkout.bar')), findsOneWidget);
    expect(find.textContaining('Entrenamiento en curso · Torso A'), findsOneWidget);
    expect(text('activeWorkout.subtitle'), contains('1 series · 800 kg'));
    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('activeWorkout.bar')), findsOneWidget);
    await tapKey(tester, 'activeWorkout.open');
    expect(find.byKey(const Key('workout.finish')), findsOneWidget);
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();

    await tapKey(tester, 'activeWorkout.discard');
    await tapKey(tester, 'activeWorkout.discardConfirm');
    expect(find.byKey(const Key('activeWorkout.bar')), findsNothing);
    expect(await inApp(tester, () => db.select(db.sessions).get()), isEmpty);
  });

  testWidgets('Progreso: radar por zona y totales frente al período anterior', (tester) async {
    final db = await pumpApp(tester, phone, clock: FakeClock());
    await inApp(tester, () async {
      final bench = await exId(db, 'gym_bench_press'), squat = await exId(db, 'gym_back_squat');
      for (final (day, ex, kg) in [
        (DateTime(2026, 11, 5, 18), bench, 80.0),
        (DateTime(2026, 12, 10, 18), bench, 90.0),
        (DateTime(2026, 12, 12, 18), squat, 100.0),
      ]) {
        final s = await db.into(db.sessions).insertReturning(SessionsCompanion.insert(
            startedAt: day.toUtc(), endedAt: Value(day.add(const Duration(hours: 1)).toUtc())));
        final se = await db.into(db.sessionExercises).insertReturning(
            SessionExercisesCompanion.insert(sessionId: s.id, exerciseId: ex, position: 0));
        await db.into(db.workoutSets).insert(WorkoutSetsCompanion.insert(
            sessionExerciseId: se.id, position: 0, reps: const Value(8), weightKg: Value(kg),
            completed: const Value(true)));
      }
    });
    await tester.pumpAndSettle();
    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sesiones'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('period.radar')), findsOneWidget);
    final radar = tester.widget<RadarChart>(find.byKey(const Key('period.radar')));
    expect(radar.labels, ['Espalda', 'Pecho', 'Core', 'Hombros', 'Brazos', 'Piernas']);
    expect(radar.current[BodyArea.chest.index], greaterThan(0));
    expect(radar.current[BodyArea.legs.index], greaterThan(0));
    expect(radar.previous[BodyArea.chest.index], greaterThan(0));
    expect(radar.previous[BodyArea.legs.index], 0);
    Finder inTile(String key, String text) =>
        find.descendant(of: find.byKey(Key(key)), matching: find.text(text));
    expect(inTile('period.sessions', '2'), findsOneWidget);
    expect(inTile('period.sessions', '1'), findsOneWidget);
    expect(inTile('period.duration', '2 h 00 min'), findsOneWidget);
    expect(inTile('period.volume', '1520 kg'), findsOneWidget);
    expect(inTile('period.volume', '640 kg'), findsOneWidget);
  });

  test('zonas del cuerpo de cada grupo muscular', () {
    expect(bodyAreaOf('lats'), BodyArea.back);
    expect(bodyAreaOf('obliques'), BodyArea.core);
    expect(bodyAreaOf('forearms'), BodyArea.arms);
    expect(bodyAreaOf('calves'), BodyArea.legs);
    expect(bodyAreaOf('full_body'), isNull);
    expect(setsByArea({'a': 3, 'b': 1.5, 'c': 2}, {'a': 'quads', 'b': 'glutes', 'c': 'full_body'})[BodyArea.legs], 4.5);
  });

  testWidgets('rutinas preestablecidas: Empuje-Jalón-Pierna crea sus rutinas y la división', (tester) async {
    final db = await pumpApp(tester, phone);
    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'routines.presets');
    expect(find.text('Torso-Pierna (Tipo A)'), findsOneWidget);
    expect(find.text('Torso-Pierna (Tipo B)'), findsOneWidget);
    expect(find.text('Empuje-Jalón-Pierna (Tipo A)'), findsOneWidget);
    expect(find.text('Empuje-Jalón-Pierna (Tipo B)'), findsOneWidget);
    expect(find.text('Full Body'), findsWidgets);
    expect(find.text('Full Body (Tipo A)'), findsNothing);
    // El tipo de división sale en español.
    expect(find.textContaining('Empuje-Jalón-Pierna (PPL)'), findsWidgets);
    await tapKey(tester, 'preset.ppl');
    expect(find.textContaining('Curl bayesiano en polea', findRichText: true), findsOneWidget);
    await tapKey(tester, 'preset.add.ppl');

    final routines = await inApp(tester, () => db.select(db.routines).get());
    expect(routines.map((r) => r.name).toSet(), {'Empuje (Tipo A)', 'Jalón (Tipo A)', 'Pierna (Tipo A)'});
    final split = await inApp(tester, () => db.select(db.splits).getSingle());
    expect((split.name, split.type, split.variant), ('Empuje-Jalón-Pierna (Tipo A)', SplitType.ppl, 'ppl3'));
    final items = await inApp(tester, () => db.select(db.routineItems).get());
    expect(items, hasLength(21));
    // Solo ejercicios y series: sin repeticiones, peso ni descanso.
    expect(
        items.every((i) =>
            i.targetSets! >= 2 &&
            i.targetRepsMin == null &&
            i.targetRepsMax == null &&
            i.targetWeightKg == null &&
            i.restS == null),
        isTrue);
    expect(items.where((i) => i.notes == 'O curl inclinado con mancuernas'), hasLength(1));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  test('todos los ejercicios preestablecidos existen en el catálogo', () async {
    final keys = {for (final p in routinePresets) for (final r in p.routines) for (final i in r.items) i.exerciseKey};
    final json = jsonDecode(File('assets/seed/catalog.json').readAsStringSync()) as Map;
    final catalog = {for (final e in json['exercises'] as List) (e as Map)['key'] as String};
    expect(keys.difference(catalog), isEmpty);
    expect(variantsOf(SplitType.ppl).first.key, 'ppl3');
  });
}
