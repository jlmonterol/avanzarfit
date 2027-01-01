import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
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

  String text(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(Key(key))).data!;

  testWidgets('carrera sin distancia: el resumen no muestra series ni volumen', (tester) async {
    final db = await pumpApp(tester, phone);
    final run = await inApp(tester, () => exId(db, 'run_outdoor'));
    await inApp(tester, () async {
      final repo = RoutineRepository(db);
      final id = await repo.saveRoutine(name: 'Running', items: [RoutineItemDraft(exerciseId: run)]);
      await repo.setScheduledRoutine(DateTime.now().weekday, id);
    });
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');

    // Sin tramos: la distancia se deja vacía al confirmar.
    await tapKey(tester, 'workout.finish');
    await tester.enterText(find.byKey(const Key('route.distance')), '');
    await tester.enterText(find.byKey(const Key('route.time')), '0:09');
    await tapKey(tester, 'finish.confirm');

    expect(find.text('¡Entrenamiento terminado!'), findsOneWidget);
    expect(find.byKey(const Key('summary.sets')), findsNothing);
    expect(find.byKey(const Key('summary.volume')), findsNothing);
    expect(text(tester, 'summary.cardioTime'), '0:09');
    expect(text(tester, 'summary.distance'), '–');
    expect(text(tester, 'summary.speed'), '–');
  });

  testWidgets('informe: combo de período, tarjeta completa y detalle con encabezado', (tester) async {
    final db = await pumpApp(tester, phone);
    final bench = await inApp(tester, () => exId(db, 'gym_bench_press'));
    final run = await inApp(tester, () => exId(db, 'run_outdoor'));
    late String runSession;
    await inApp(tester, () async {
      final repo = SessionRepository(db, ProfileRepository(db));
      final id = await repo.startSession();
      await repo.addExercise(id, bench);
      final entry = (await db.select(db.sessionExercises).getSingle()).id;
      await (db.delete(db.workoutSets)..where((t) => t.sessionExerciseId.equals(entry))).go();
      for (var i = 0; i < 2; i++) {
        await db.into(db.workoutSets).insert(WorkoutSetsCompanion.insert(
            sessionExerciseId: entry,
            position: i,
            weightKg: const Value(60),
            reps: const Value(10),
            completed: const Value(true)));
      }
      await repo.finishSession(id, keepUnmarked: false);

      runSession = await repo.startSession();
      await repo.addExercise(runSession, run);
      final runEntry = (await (db.select(db.sessionExercises)..where((t) => t.sessionId.equals(runSession)))
              .getSingle())
          .id;
      await repo.confirmRoute(runEntry, distanceM: 5000, durationS: 1800);
      await repo.finishSession(runSession, keepUnmarked: false);
    });

    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'progress.report');
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();

    // Combo con los períodos, empezando por "Hoy".
    await tapKey(tester, 'report.period');
    expect(find.byKey(const Key('report.period.half')), findsWidgets);
    expect(find.byKey(const Key('report.period.today')), findsWidgets);
    expect(find.byKey(const Key('report.period.day')), findsNothing);
    await tester.tap(find.byKey(const Key('report.period.week')).last);
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(find.textContaining('Informe · 1 semana'), findsOneWidget);
    expect(find.text('Personalizar informe'), findsOneWidget);

    // Informe completo: distancia y velocidad junto al volumen.
    expect(find.text('Velocidad promedio'), findsWidgets);

    // Tarjeta: también los ejercicios por grupo muscular y los recorridos.
    await tapKey(tester, 'report.view.card');
    expect(find.text('EJERCICIOS POR GRUPO MUSCULAR'), findsOneWidget);
    expect(find.text('RECORRIDOS'), findsOneWidget);

    // Detalle: el encabezado del informe y la figura de cada grupo muscular.
    await tapKey(tester, 'report.view.detail');
    expect(text(tester, 'report.detail.title'), startsWith('Informe detallado · 1 semana'));
    expect(find.byKey(const Key('report.name')), findsOneWidget);
    expect(find.text('Pecho'), findsWidgets);
    final line = text(tester, 'report.detail.session.$runSession');
    expect(line, contains('Distancia: 5 km'));
    expect(line, contains('Velocidad promedio: 10 km/h'));
    expect(line, contains(' – '));
  });
}
