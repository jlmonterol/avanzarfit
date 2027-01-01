import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/routines/data/split_repository.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:drift/drift.dart' show Value;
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

  test('la disciplina de un entrenamiento es la de la mayoría de sus ejercicios', () {
    expect(dominantDiscipline([]), Discipline.gym);
    expect(dominantDiscipline([Discipline.running]), Discipline.running);
    expect(dominantDiscipline([Discipline.gym, Discipline.running, Discipline.running]), Discipline.running);
    // Empate: la del primer ejercicio.
    expect(dominantDiscipline([Discipline.calisthenics, Discipline.gym]), Discipline.calisthenics);
  });

  testWidgets('informe con división híbrida, recorridos de la tarjeta e íconos por disciplina', (tester) async {
    final db = await pumpApp(tester, phone);
    final bench = await inApp(tester, () => exId(db, 'gym_bench_press'));
    final run = await inApp(tester, () => exId(db, 'run_outdoor'));
    await inApp(tester, () async {
      final routines = RoutineRepository(db);
      final upper = await routines.saveRoutine(name: 'Torso A', items: [RoutineItemDraft(exerciseId: bench)]);
      final full = await routines.saveRoutine(name: 'Running', items: [RoutineItemDraft(exerciseId: run)]);
      final splits = SplitRepository(db);
      await splits.saveSplit(name: 'Mi torso-pierna', type: SplitType.upperLower, routineIds: [upper]);
      await splits.saveSplit(name: 'Mi full body', type: SplitType.fullBody, routineIds: [full]);
      final repo = SessionRepository(db, ProfileRepository(db));
      for (final id in [upper, full]) {
        final s = await repo.startSession(routineId: id);
        final entry = (await (db.select(db.sessionExercises)..where((t) => t.sessionId.equals(s))).getSingle()).id;
        if (id == full) {
          await repo.confirmRoute(entry, distanceM: 5000, durationS: 1800);
        } else {
          await (db.update(db.workoutSets)..where((t) => t.sessionExerciseId.equals(entry)))
              .write(const WorkoutSetsCompanion(weightKg: Value(60), reps: Value(10), completed: Value(true)));
        }
        await repo.finishSession(s, keepUnmarked: false);
      }
    });

    // Historial: cada entrenamiento con el ícono de su disciplina.
    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'progress.report');
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();

    // Ciclo de división y Personalizar informe en la misma línea.
    expect(tester.getCenter(find.byKey(const Key('report.cycle'))).dy,
        tester.getCenter(find.byKey(const Key('report.customize'))).dy);

    // Dos divisiones: híbrida, con las dos entre paréntesis.
    expect(find.text('División: Híbrida (Torso-Pierna, Cuerpo completo (Full Body))'), findsOneWidget);

    // Tarjeta: cada recorrido con sus datos en recuadros, sin tabla.
    await tapKey(tester, 'report.view.card');
    expect(find.byKey(Key('report.card.route.$run.Distancia')), findsOneWidget);
    expect(find.text('10 km/h'), findsWidgets);

    // Detalle: el ícono de cada entrenamiento.
    await tapKey(tester, 'report.view.detail');
    // El de la sesión y el del ejercicio de running (no la mancuerna).
    expect(find.byKey(const Key('discipline.running')), findsNWidgets(2));
    expect(find.byKey(const Key('discipline.gym')), findsOneWidget);
    expect(find.text('Running'), findsWidgets);
  });

  testWidgets('catálogo: cada disciplina con su ícono, calistenia con la dominada', (tester) async {
    await pumpApp(tester, phone);
    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ejercicios').last);
    await tester.pumpAndSettle();
    // Las primeras de la fila (la lista horizontal arma solo las visibles).
    for (final d in [Discipline.gym, Discipline.calisthenics]) {
      expect(
        find.descendant(
            of: find.byKey(Key('catalog.discipline.${d.name}')), matching: find.byKey(Key('discipline.${d.name}'))),
        findsOneWidget,
      );
    }
  });
}
