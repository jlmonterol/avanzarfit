import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/catalog/presentation/exercise_picker_screen.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 860);

void main() {
  Future<Exercise> exercise(WidgetTester tester, AppDatabase db, String key) => inApp(tester,
      () => (db.select(db.exercises)..where((t) => t.builtinKey.equals(key))).getSingle());

  /// Crea la rutina "Torso A" (press banca 3 × 8 con 100 kg) y la programa hoy.
  Future<void> createRoutine(WidgetTester tester, AppDatabase db) async {
    final bench = await exercise(tester, db, 'gym_bench_press');
    await inApp(tester, () async {
      final repo = RoutineRepository(db);
      final id = await repo.saveRoutine(name: 'Torso A', items: [
        RoutineItemDraft(
            exerciseId: bench.id, targetSets: 3, targetRepsMin: 8, targetWeightKg: 100, restS: 60),
      ]);
      await repo.setScheduledRoutine(DateTime.now().weekday, id);
    });
    await tester.pumpAndSettle();
  }

  Future<List<WorkoutSet>> sets(WidgetTester tester, AppDatabase db) => inApp(tester,
      () => (db.select(db.workoutSets)..orderBy([(t) => OrderingTerm.asc(t.position)])).get());

  testWidgets('entrenar la rutina de hoy: marcar series, bajar el peso y terminar', (tester) async {
    final db = await pumpApp(tester, phone);
    await createRoutine(tester, db);

    await tester.tap(find.byKey(const Key('home.start')));
    await tester.pumpAndSettle();
    expect(find.text('Torso A'), findsOneWidget);
    expect(find.text('Press de banca con barra'), findsOneWidget);
    var rows = await sets(tester, db);
    expect(rows.map((s) => (s.weightKg, s.reps)), List.filled(3, (100.0, 8)));

    // Serie 1 hecha → empieza el descanso de 60 s.
    await tester.tap(find.byKey(Key('set.done.${rows[0].id}')));
    await tester.pump();
    expect(find.textContaining('Descanso'), findsOneWidget);
    await tester.tap(find.text('Saltar'));
    await tester.pump();
    expect(find.textContaining('Descanso'), findsNothing);

    // Serie 2: bajar a 80 kg; la 3 (sin marcar) también cambia.
    await tester.enterText(find.byKey(Key('set.weight.${rows[1].id}')), '80');
    await tester.pumpAndSettle();
    rows = await sets(tester, db);
    expect(rows.map((s) => s.weightKg), [100, 80, 80]);
    expect(find.widgetWithText(TextField, '80'), findsNWidgets(2));

    // Agregar una serie extra (copia la última).
    await tester.tap(find.byKey(const Key('log.addSet.gym_bench_press')));
    await tester.pumpAndSettle();
    expect(await sets(tester, db), hasLength(4));

    // Volver a Inicio: queda en curso.
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    expect(find.text('Entrenamiento en curso'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();

    // Terminar descartando las 3 series sin marcar.
    await tester.tap(find.byKey(const Key('workout.finish')));
    await tester.pumpAndSettle();
    expect(find.text('Hiciste 1 de 4 series'), findsOneWidget);
    await tester.tap(find.byKey(const Key('finish.drop')));
    await tester.pumpAndSettle();
    // Resumen del entrenamiento y de vuelta a Inicio.
    expect(find.text('¡Entrenamiento terminado!'), findsOneWidget);
    expect(find.byKey(const Key('summary.sets')), findsOneWidget);
    await tester.tap(find.byKey(const Key('summary.done')));
    await tester.pumpAndSettle();
    expect(find.text('Entrenamiento en curso'), findsNothing);
    expect(find.byKey(const Key('home.lastWorkout')), findsOneWidget);
    expect(find.textContaining('Volumen 800 kg'), findsOneWidget);
  });

  testWidgets('entrenamiento libre con un tramo de running', (tester) async {
    final db = await pumpApp(tester, phone);
    await tester.tap(find.byKey(const Key('home.free')));
    await tester.pumpAndSettle();
    expect(find.text('Entrenamiento libre'), findsOneWidget);

    await tester.tap(find.byKey(const Key('workout.addExercise')));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.descendant(of: find.byType(ExercisePickerScreen), matching: find.byType(TextField)),
        'aire libre');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Carrera al aire libre'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('log.addSegment.run_outdoor')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('segment.distance')), '5');
    await tester.enterText(find.byKey(const Key('segment.time')), '27:30');
    await tester.tap(find.byKey(const Key('segment.save')));
    await tester.pumpAndSettle();
    expect(find.text('5 km · 27:30'), findsOneWidget);
    expect(find.text('Ritmo 5:30 /km'), findsOneWidget);

    await tester.tap(find.byKey(const Key('workout.finish')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('finish.confirm')));
    await tester.pumpAndSettle();
    final seg = await inApp(tester, () => db.select(db.cardioSegments).getSingle());
    expect((seg.distanceM, seg.durationS), (5000, 1650));
    expect(find.textContaining('5 km'), findsOneWidget);
  });

  testWidgets('editar una sesión pasada desde el historial', (tester) async {
    final db = await pumpApp(tester, phone);
    await createRoutine(tester, db);
    await tester.tap(find.byKey(const Key('home.start')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('workout.finish')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('finish.keep')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('summary.done')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('home.history')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home.history')));
    await tester.pumpAndSettle();
    expect(find.text('Historial'), findsOneWidget);
    await tester.tap(find.text('Torso A'));
    await tester.pumpAndSettle();
    expect(find.text('Terminar'), findsNothing); // sesión terminada: sin marcas

    final rows = await sets(tester, db);
    await tester.enterText(find.byKey(Key('set.count.${rows[2].id}')), '6');
    await tester.pumpAndSettle();
    expect((await sets(tester, db))[2].reps, 6);
  });
}
