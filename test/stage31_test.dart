import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/tools/data/bilbo_repository.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 860);
const bench = 'gym_bench_press';

void main() {
  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key)).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  /// Rutina de press de banca 3 × 8–10 hecha hace 3 días con 60 kg × 10.
  Future<String> seed(WidgetTester tester, AppDatabase db) => inApp(tester, () async {
        final id = (await (db.select(db.exercises)..where((t) => t.builtinKey.equals(bench))).getSingle()).id;
        final routines = RoutineRepository(db);
        final routine = await routines.saveRoutine(name: 'Torso A', items: [
          RoutineItemDraft(exerciseId: id, targetSets: 3, targetRepsMin: 8, targetRepsMax: 10, targetWeightKg: 60),
        ]);
        await routines.setScheduledRoutine(DateTime.now().weekday, routine);
        final repo = SessionRepository(db, ProfileRepository(db));
        await repo.startSession(
            routineId: routine, startedAt: DateTime.now().subtract(const Duration(days: 3)), finished: true);
        await db.update(db.workoutSets).write(const WorkoutSetsCompanion(reps: Value(10)));
        return id;
      });

  Future<List<WorkoutSet>> today(WidgetTester tester, AppDatabase db) => inApp(tester, () async {
        final session = await (db.select(db.sessions)..where((t) => t.endedAt.isNull())).getSingle();
        final entry =
            await (db.select(db.sessionExercises)..where((t) => t.sessionId.equals(session.id))).getSingle();
        return (db.select(db.workoutSets)
              ..where((t) => t.sessionExerciseId.equals(entry.id))
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
      });

  testWidgets('sugerencia: no cambia nada sola, se aplica a lo pendiente y se deshace', (tester) async {
    final db = await pumpApp(tester, phone);
    await seed(tester, db);
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');

    expect(find.text('Hoy: sube a 62,5 kg × 8'), findsOneWidget);
    expect(find.text('Llegaste a 10 repeticiones en todas las series.'), findsOneWidget);
    var sets = await today(tester, db);
    expect([for (final s in sets) (s.weightKg, s.reps)], List.filled(3, (60.0, 10)));

    // Una serie ya marcada no se toca.
    await tapKey(tester, 'set.done.${sets.first.id}');
    await tapKey(tester, 'hint.apply.$bench');
    sets = await today(tester, db);
    expect([for (final s in sets) (s.weightKg, s.reps)], [(60.0, 10), (62.5, 8), (62.5, 8)]);
    expect(find.byKey(const Key('hint.apply.$bench')), findsNothing);
    expect(tester.widget<TextField>(find.byKey(Key('set.weight.${sets.last.id}'))).controller!.text, '62,5');

    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    sets = await today(tester, db);
    expect([for (final s in sets) (s.weightKg, s.reps)], List.filled(3, (60.0, 10)));
  });

  testWidgets('el paso se cambia o se apaga por ejercicio, y todo desde Ajustes', (tester) async {
    final db = await pumpApp(tester, phone);
    await seed(tester, db);
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');

    Future<void> openStep() async {
      await tester.tap(find.byType(PopupMenuButton<String>).first);
      await tester.pumpAndSettle();
      await tapKey(tester, 'log.step.$bench');
    }

    await openStep();
    expect(find.text('Vacío: 2,5 kg, el paso normal.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('step.value')), '5');
    await tapKey(tester, 'step.save');
    expect(find.text('Hoy: sube a 65 kg × 8'), findsOneWidget);

    await openStep();
    await tapKey(tester, 'step.enabled');
    await tapKey(tester, 'step.save');
    expect(find.byKey(const Key('hint.$bench')), findsNothing);

    await openStep();
    await tapKey(tester, 'step.enabled');
    await tapKey(tester, 'step.save');
    expect(find.text('Hoy: sube a 62,5 kg × 8'), findsOneWidget);
    await inApp(tester, () => db.updateSettings(const AppSettingsCompanion(progressionHints: Value(false))));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hint.$bench')), findsNothing);
  });

  testWidgets('con un plan Bilbo activo no hay sugerencia', (tester) async {
    final db = await pumpApp(tester, phone);
    final id = await seed(tester, db);
    await inApp(tester,
        () => BilboRepository(db).createPlan(exerciseId: id, startWeightKg: 40, incrementKg: 2.5, minReps: 15));
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');
    expect(find.byKey(const Key('log.$bench')), findsOneWidget);
    expect(find.byKey(const Key('hint.$bench')), findsNothing);
  });

  testWidgets('RIR: se activa en Ajustes, se pregunta al marcar, 0 es al fallo y se corrige', (tester) async {
    final db = await pumpApp(tester, phone);
    await seed(tester, db);
    await tester.tap(find.text('Ajustes').last);
    await tester.pumpAndSettle();
    await tapKeyIn(tester, 'settings.group.training');
    await tester.scrollUntilVisible(find.byKey(const Key('settings.rir')), 200,
        scrollable: find.byType(Scrollable).last);
    await tapKey(tester, 'settings.rir');
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inicio').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');

    final ids = [for (final s in await today(tester, db)) s.id];
    expect(find.text('¿Cuántas más podías hacer?'), findsNothing);
    await tapKey(tester, 'set.done.${ids[0]}');
    expect(find.text('¿Cuántas más podías hacer?'), findsOneWidget);
    await tapKey(tester, 'set.rir.2.${ids[0]}');
    expect(find.text('¿Cuántas más podías hacer?'), findsNothing);
    expect(find.text('RIR 2'), findsOneWidget);

    // Sin responder: al marcar la siguiente, la pregunta pasa a esa.
    await tapKey(tester, 'set.done.${ids[1]}');
    await tapKey(tester, 'set.done.${ids[2]}');
    expect(find.text('¿Cuántas más podías hacer?'), findsOneWidget);
    await tapKey(tester, 'set.rir.0.${ids[2]}');
    expect(find.byKey(Key('set.row.failure.${ids[2]}')), findsOneWidget);

    var sets = await today(tester, db);
    expect([for (final s in sets) (s.rir, s.isFailure)], [(2, false), (null, false), (0, true)]);

    // Desde el menú de la serie se corrige.
    await tester.tap(find.byTooltip('Serie').first);
    await tester.pumpAndSettle();
    await tapKey(tester, 'set.rir.${ids[0]}');
    await tapKey(tester, 'set.rir.4.${ids[0]}');
    sets = await today(tester, db);
    expect(sets.first.rir, 4);
    expect(find.text('RIR 4+'), findsOneWidget);
  });

  testWidgets('sin activarlo, no se pregunta el esfuerzo', (tester) async {
    final db = await pumpApp(tester, const Size(320, 640));
    await seed(tester, db);
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');
    final sets = await today(tester, db);
    await tapKey(tester, 'set.done.${sets.first.id}');
    expect(find.text('¿Cuántas más podías hacer?'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
