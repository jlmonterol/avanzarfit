import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/progress/presentation/exercise_progress.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:avanzarfit/features/workout/presentation/rest_timer.dart';
import 'package:avanzarfit/features/workout/presentation/workout_screen.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 860);

void main() {
  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

  /// Rutina "Torso A": press de banca 3 × 10 con 60 kg y 2 min de descanso,
  /// y dominadas 2 × 6 sin descanso. Con [trainedBefore], una sesión pasada.
  Future<String> torsoA(WidgetTester tester, AppDatabase db, {bool trainedBefore = false}) async {
    final c = container(tester);
    return inApp(tester, () async {
      final ids = {for (final e in await db.select(db.exercises).get()) e.builtinKey: e.id};
      final id = await c.read(routineRepositoryProvider).saveRoutine(name: 'Torso A', items: [
        RoutineItemDraft(
            exerciseId: ids['gym_bench_press']!,
            targetSets: 3,
            targetRepsMax: 10,
            targetWeightKg: 60,
            restS: 120),
        RoutineItemDraft(exerciseId: ids['cal_pull_up']!, targetSets: 2, targetRepsMin: 6),
      ]);
      if (trainedBefore) {
        await c.read(sessionRepositoryProvider).startSession(
            routineId: id, startedAt: DateTime(2026, 12, 14, 18), finished: true);
      }
      return id;
    });
  }

  Future<void> openRoutines(WidgetTester tester) async {
    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key)).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Finder doneButtons(String card) => find.descendant(
        of: find.byKey(Key('log.$card')),
        matching: find.byWidgetPredicate(
            (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('set.done.')),
      );

  testWidgets('tocar una rutina pregunta si empezar el entrenamiento o editarla', (tester) async {
    final db = await pumpApp(tester, phone);
    await torsoA(tester, db);
    await openRoutines(tester);

    await tester.tap(find.text('Torso A'));
    await tester.pumpAndSettle();
    expect(find.text('¿Quieres comenzar el entrenamiento?'), findsOneWidget);

    // Editar sigue disponible.
    await tester.tap(find.byKey(const Key('routineStart.edit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('routine.name')), findsOneWidget);
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Torso A'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('routineStart.start')));
    await tester.pumpAndSettle();
    expect(find.byType(WorkoutScreen), findsOneWidget);
    expect(find.byKey(const Key('log.gym_bench_press')), findsOneWidget);
    final session = await inApp(tester, () => db.select(db.sessions).getSingle());
    expect(session.endedAt, isNull);
  });

  testWidgets('cada ejercicio de la rutina tiene su descanso, en segundos o minutos', (tester) async {
    final db = await pumpApp(tester, phone);
    final id = await torsoA(tester, db);
    await openRoutines(tester);
    await tester.tap(find.text('Torso A'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('routineStart.edit')));
    await tester.pumpAndSettle();

    expect(find.text('Descanso: 2 min'), findsOneWidget);
    expect(find.text('Configurar descanso'), findsOneWidget);

    // Dominadas: 1,5 minutos escritos a mano.
    await tapKey(tester, 'routine.item.rest.1');
    await tester.enterText(find.byKey(const Key('rest.custom')), '1,5');
    await tester.tap(find.text('min').last);
    await tester.pump();
    await tapKey(tester, 'rest.ok');
    expect(find.text('Descanso: 1:30 min'), findsOneWidget);

    // Press de banca: sin descanso.
    await tapKey(tester, 'routine.item.rest.0');
    await tapKey(tester, 'rest.none');
    expect(find.text('Configurar descanso'), findsOneWidget);
    await tapKey(tester, 'routine.save');

    final items = await inApp(
        tester,
        () => (db.select(db.routineItems)
              ..where((t) => t.routineId.equals(id))
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get());
    expect([for (final i in items) i.restS], [null, 90]);
  });

  testWidgets('sin descanso configurado no hay cuenta atrás, pero se puede descansar a mano',
      (tester) async {
    final db = await pumpApp(tester, phone);
    await torsoA(tester, db);
    final c3 = container(tester);
    await openRoutines(tester);
    await tester.tap(find.text('Torso A'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('routineStart.start')));
    await tester.pumpAndSettle();

    // Press de banca (2 min configurados): al marcar la serie arranca solo.
    await tester.ensureVisible(doneButtons('gym_bench_press').first);
    await tester.tap(doneButtons('gym_bench_press').first);
    await tester.pumpAndSettle();
    expect(c3.read(restTimerProvider)?.totalS, 120);
    c3.read(restTimerProvider.notifier).stop();
    await tester.pumpAndSettle();

    // Dominadas (sin descanso): al marcar la serie no arranca nada.
    await tester.ensureVisible(doneButtons('cal_pull_up').first);
    await tester.tap(doneButtons('cal_pull_up').first);
    await tester.pumpAndSettle();
    expect(c3.read(restTimerProvider), isNull);

    // A mano: el botón "Descansar" deja elegir el tiempo.
    expect(find.text('Descansar'), findsOneWidget);
    expect(find.text('Descansar 2 min'), findsOneWidget);
    // Con un campo de repeticiones en edición: al elegir el tiempo no debe
    // volver el foco al campo (en Android abría el teclado numérico).
    final reps = find.byWidgetPredicate((w) => w.key is ValueKey<String> &&
        ((w.key! as ValueKey<String>).value).startsWith('set.count.'));
    await tester.ensureVisible(reps.last);
    await tester.tap(reps.last);
    await tester.pumpAndSettle();
    bool editing() =>
        tester.widget<EditableText>(find.descendant(of: reps.last, matching: find.byType(EditableText))).focusNode.hasFocus;
    expect(editing(), isTrue);
    await tapKey(tester, 'log.rest.cal_pull_up');
    expect(find.byKey(const Key('rest.none')), findsNothing);
    await tapKey(tester, 'rest.preset.60');
    expect(c3.read(restTimerProvider), isNull, reason: 'elegir solo selecciona; falta confirmar');
    await tapKey(tester, 'rest.ok');
    expect(c3.read(restTimerProvider)?.totalS, 60);
    expect(editing(), isFalse);
    c3.read(restTimerProvider.notifier).stop();
    await tester.pumpAndSettle();
  });

  testWidgets('cada ejercicio recuerda la última vez y abre su historial', (tester) async {
    final db = await pumpApp(tester, phone);
    await torsoA(tester, db, trainedBefore: true);
    await openRoutines(tester);
    await tester.tap(find.text('Torso A'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('routineStart.start')));
    await tester.pumpAndSettle();

    expect(find.text('Última vez (14 dic): 3 × 10 · 60 kg'), findsOneWidget);
    expect(find.text('Última vez (14 dic): 2 × 6'), findsOneWidget);

    await tapKey(tester, 'log.history.gym_bench_press');
    expect(find.byType(ExerciseProgressScreen), findsOneWidget);
  });
}
