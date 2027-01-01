import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/catalog/presentation/exercise_picker_screen.dart';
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

  String text(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(Key(key))).data!;

  Future<void> openBilbo(WidgetTester tester) async {
    await tapKey(tester, 'home.tools');
    await tapKey(tester, 'tools.bilbo');
  }

  Future<void> logSet(WidgetTester tester, int reps) async {
    await tapKey(tester, 'bilbo.register');
    await tester.enterText(find.byKey(const Key('bilbo.log.reps')), '$reps');
    await tapKey(tester, 'bilbo.log.save');
  }

  testWidgets('la explicación del método se abre desde Herramientas', (tester) async {
    await pumpApp(tester, phone);
    await tapKey(tester, 'home.tools');
    expect(find.textContaining('Jesús María Varela'), findsOneWidget);
    await tapKey(tester, 'tools.bilbo');
    expect(find.byKey(const Key('bilbo.empty')), findsOneWidget);
    expect(find.textContaining('Jesús María Varela'), findsOneWidget);
    await tapKey(tester, 'bilbo.info');
    expect(find.text('En qué consiste'), findsOneWidget);
    expect(find.textContaining('Jesús María Varela'), findsWidgets);
    await tester.scrollUntilVisible(find.byKey(const Key('bilbo.sources')), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('bilbo.sources')), findsOneWidget);
  });

  testWidgets('plan Bilbo: peso sugerido, progresión, fin de ciclo y ciclo nuevo', (tester) async {
    final clock = FakeClock();
    final db = await pumpApp(tester, phone, clock: clock);
    // Una serie de 100 kg × 5 → 1RM ≈ 114,3 → 50 % ≈ 57.5 kg.
    await inApp(tester, () async {
      final ex = await (db.select(db.exercises)..where((t) => t.builtinKey.equals('gym_decline_bench_press')))
          .getSingle();
      final s = await db.into(db.sessions).insertReturning(SessionsCompanion.insert(
          startedAt: DateTime.utc(2026, 12, 1, 18), endedAt: Value(DateTime.utc(2026, 12, 1, 19))));
      final se = await db.into(db.sessionExercises).insertReturning(
          SessionExercisesCompanion.insert(sessionId: s.id, exerciseId: ex.id, position: 0));
      await db.into(db.workoutSets).insert(WorkoutSetsCompanion.insert(
          sessionExerciseId: se.id, position: 0, reps: const Value(5), weightKg: const Value(100),
          completed: const Value(true)));
    });

    await openBilbo(tester);
    await tapKey(tester, 'bilbo.new');
    await tapKey(tester, 'bilbo.create');
    expect(text(tester, 'bilbo.error'), 'Elige un ejercicio.');
    await tapKey(tester, 'bilbo.pickExercise');
    await tester.enterText(
        find.descendant(of: find.byType(ExercisePickerScreen), matching: find.byType(TextField)),
        'press declinado');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Press declinado con barra').last);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byKey(const Key('bilbo.start'))).controller!.text, '57,5');
    expect(text(tester, 'bilbo.suggestion'), startsWith('Sugerido: 57,5 kg'));
    await tapKey(tester, 'bilbo.create');

    // Seguimiento: empieza con el peso inicial y sube 2,5 kg.
    expect(text(tester, 'bilbo.nextWeight'), '57,5 kg');
    await logSet(tester, 30);
    expect(text(tester, 'bilbo.nextWeight'), '60 kg');
    // Recién entrenado: avisa del descanso de 48 h.
    expect(find.byKey(const Key('bilbo.tooSoon')), findsOneWidget);
    clock.advance(const Duration(days: 3));
    await logSet(tester, 22);
    expect(text(tester, 'bilbo.nextWeight'), '62,5 kg');
    clock.advance(const Duration(days: 3));
    await logSet(tester, 13);

    // Menos de 15: termina el ciclo.
    expect(find.byKey(const Key('bilbo.ended')), findsOneWidget);
    expect(find.textContaining('Lograste 13 repeticiones'), findsOneWidget);
    expect(find.textContaining('llegaste a 60 kg'), findsOneWidget);
    expect(find.byKey(const Key('bilbo.chart')), findsOneWidget);
    await tapKey(tester, 'bilbo.startNext');
    expect(tester.widget<TextField>(find.byKey(const Key('bilbo.next.weight'))).controller!.text, '57,5');
    await tapKey(tester, 'bilbo.next.save');
    expect(text(tester, 'bilbo.nextWeight'), '57,5 kg');
    expect(find.byKey(const Key('bilbo.cycle.1')), findsOneWidget);

    final plan = await inApp(tester, () => db.select(db.bilboPlans).getSingle());
    expect(plan.cycle, 2);
    expect(await inApp(tester, () => db.select(db.bilboEntries).get()), hasLength(3));

    // Rutina sugerida: la serie Bilbo y el trabajo de 8 a 12.
    await tapKey(tester, 'bilbo.routine');
    final routine = await inApp(tester, () => db.select(db.routines).getSingle());
    expect(routine.name, 'Bilbo · Press declinado con barra');
    final items = await inApp(tester, () => db.select(db.routineItems).get());
    expect([for (final i in items) (i.targetSets, i.targetRepsMin, i.targetRepsMax)]..sort((a, b) => a.$1!.compareTo(b.$1!)),
        [(1, 15, 50), (4, 8, 12)]);

    // La lista de planes muestra el ciclo y la próxima serie.
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ciclo 2 · Próxima serie: 57,5 kg'), findsOneWidget);
  });
}
