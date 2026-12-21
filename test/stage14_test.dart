import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/progress/domain/muscle_sets.dart';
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

  group('series por grupo muscular', () {
    test('principal suma 1 y secundario 0,5', () {
      final m = muscleSets([
        (muscleGroupId: 'chest', isPrimary: true, sets: 4),
        (muscleGroupId: 'triceps', isPrimary: false, sets: 4),
        (muscleGroupId: 'triceps', isPrimary: true, sets: 3),
      ]);
      expect(m, {'chest': 4, 'triceps': 5});
      expect(setsStatus(0, 12, 20), SetsStatus.none);
      expect(setsStatus(11.5, 12, 20), SetsStatus.low);
      expect(setsStatus(12, 12, 20), SetsStatus.optimal);
      expect(setsStatus(20, 12, 20), SetsStatus.optimal);
      expect(setsStatus(20.5, 12, 20), SetsStatus.high);
      expect(weekStart(DateTime(2026, 12, 20, 18)), DateTime(2026, 12, 14)); // domingo
      expect(weekStart(DateTime(2026, 12, 14, 0, 30)), DateTime(2026, 12, 14)); // lunes
    });

    testWidgets('Progreso → Series cuenta las series hechas de la semana', (tester) async {
      final db = await pumpApp(tester, phone);
      await inApp(tester, () async {
        final bench = await (db.select(db.exercises)
              ..where((t) => t.builtinKey.equals('gym_decline_bench_press')))
            .getSingle();
        final session = await db
            .into(db.sessions)
            .insertReturning(SessionsCompanion.insert(startedAt: DateTime.now()));
        final entry = await db.into(db.sessionExercises).insertReturning(
            SessionExercisesCompanion.insert(sessionId: session.id, exerciseId: bench.id, position: 0));
        Future<void> addSet(int i, {bool done = true, bool warmup = false}) => db
            .into(db.workoutSets)
            .insert(WorkoutSetsCompanion.insert(
                sessionExerciseId: entry.id,
                position: i,
                reps: const Value(8),
                completed: Value(done),
                isWarmup: Value(warmup)));
        await addSet(0, warmup: true); // calentamiento: no cuenta
        for (var i = 1; i <= 4; i++) {
          await addSet(i);
        }
        await addSet(5, done: false); // sin hacer: no cuenta
      });

      await tester.tap(find.text('Progreso').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('progress.tab.muscles')));
      await tester.pumpAndSettle();

      String text(String key) => tester.widget<Text>(find.byKey(Key(key))).data!;
      expect(text('muscles.sets.chest'), '4');
      expect(text('muscles.sets.triceps'), '2');
      expect(text('muscles.status.chest'), 'Bajo');
      expect(text('muscles.summary'), '0 de 2 grupos en el rango');
      expect(find.textContaining('Cuádriceps'), findsOneWidget); // en "Sin series"

      // Cambiar el rango de referencia.
      await tapKey(tester, 'muscles.range');
      await tester.enterText(find.byKey(const Key('muscles.range.min')), '3');
      await tester.enterText(find.byKey(const Key('muscles.range.max')), '10');
      await tapKey(tester, 'muscles.range.save');
      expect(text('muscles.status.chest'), 'Óptimo');
      expect(text('muscles.status.triceps'), 'Bajo');
      final settings = await inApp(tester, () => db.select(db.appSettings).getSingle());
      expect((settings.weeklySetsMin, settings.weeklySetsMax), (3, 10));

      // La semana anterior está vacía y no se puede pasar de la actual.
      expect(tester.widget<IconButton>(find.byKey(const Key('muscles.next'))).onPressed, isNull);
      await tapKey(tester, 'muscles.prev');
      expect(find.byKey(const Key('muscles.empty')), findsOneWidget);
      await tapKey(tester, 'muscles.next');
      expect(text('muscles.sets.chest'), '4');
    });
  });

  testWidgets('variantes de la más simple a la más completa y Personalizada', (tester) async {
    final db = await pumpApp(tester, phone);
    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'routines.fab');
    await tapKey(tester, 'create.routine');
    await tapKey(tester, 'routine.split.new');
    await tapKey(tester, 'routine.split.type.fullBody');

    double y(String key) => tester.getTopLeft(find.byKey(Key(key))).dy;
    expect(y('split.variant.fb1') < y('split.variant.fb2'), isTrue);
    expect(y('split.variant.fb2') < y('split.variant.fb3'), isTrue);
    expect(y('split.variant.fb3') < y('split.variant.custom'), isTrue);
    expect(find.byKey(const Key('routine.slot.Full Body')), findsOneWidget);

    await tapKey(tester, 'split.variant.custom');
    await tester.enterText(
        find.byKey(const Key('split.variant.customNames')), 'Pecho-Espalda, Pierna, Hombro-Brazo');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('routine.slot.Pecho-Espalda')), findsOneWidget);
    expect(find.byKey(const Key('routine.slot.Hombro-Brazo')), findsOneWidget);
    await tapKey(tester, 'routine.slot.Pierna');
    await tester.tap(find.byKey(const Key('routine.save')));
    await tester.pumpAndSettle();

    final split = await inApp(tester, () => db.select(db.splits).getSingle());
    expect(split.type, SplitType.fullBody);
    expect(split.variant, 'custom:Pecho-Espalda|Pierna|Hombro-Brazo');
    final routine = await inApp(tester, () => db.select(db.routines).getSingle());
    expect(routine.name, 'Pierna');

    // En la siguiente rutina de esa división quedan los otros dos lugares.
    await tapKey(tester, 'routines.fab');
    await tapKey(tester, 'create.routine');
    await tapKey(tester, 'routine.split.${split.id}');
    expect(find.byKey(const Key('routine.slot.Pierna')), findsNothing);
    expect(find.byKey(const Key('routine.slot.Pecho-Espalda')), findsOneWidget);
  });
}
