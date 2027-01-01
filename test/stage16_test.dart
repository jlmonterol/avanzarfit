import 'package:avanzarfit/app/intro.dart';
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

  Future<void> openOneRm(WidgetTester tester) async {
    await tapKey(tester, 'home.tools');
    await tapKey(tester, 'tools.oneRm');
  }

  testWidgets('1RM: promedio, las tres fórmulas, tabla y avisos', (tester) async {
    await pumpApp(tester, phone);
    await openOneRm(tester);
    expect(find.byKey(const Key('oneRm.error')), findsOneWidget); // sin peso

    await tester.enterText(find.byKey(const Key('oneRm.weight')), '100');
    await tester.pump();
    expect(text(tester, 'oneRm.average'), '114,3 kg');
    expect(text(tester, 'oneRm.epley'), '116,7 kg');
    expect(text(tester, 'oneRm.brzycki'), '112,5 kg');
    expect(text(tester, 'oneRm.lander'), '113,7 kg');
    expect(text(tester, 'oneRm.pct.85'), '97,5 kg');
    expect(find.byKey(const Key('oneRm.warning')), findsNothing);

    await tester.enterText(find.byKey(const Key('oneRm.reps')), '11');
    await tester.pump();
    expect(find.byKey(const Key('oneRm.warning')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('oneRm.reps')), '13');
    await tester.pump();
    expect(text(tester, 'oneRm.error'), startsWith('Las repeticiones deben estar entre 1 y 12'));
    await tester.enterText(find.byKey(const Key('oneRm.reps')), '1');
    await tester.pump();
    expect(text(tester, 'oneRm.average'), '100,0 kg');
  });

  testWidgets('1RM: "Usar mi mejor serie" toma la serie con mayor 1RM', (tester) async {
    final db = await pumpApp(tester, phone);
    await inApp(tester, () async {
      final ex = await (db.select(db.exercises)
            ..where((t) => t.builtinKey.equals('gym_decline_bench_press')))
          .getSingle();
      final session = await db.into(db.sessions).insertReturning(
          SessionsCompanion.insert(startedAt: DateTime(2026, 12, 10, 18), endedAt: Value(DateTime(2026, 12, 10, 19))));
      final entry = await db.into(db.sessionExercises).insertReturning(
          SessionExercisesCompanion.insert(sessionId: session.id, exerciseId: ex.id, position: 0));
      var i = 0;
      for (final (w, r, done, warm) in [
        (60.0, 10, true, true), // calentamiento
        (80.0, 6, true, false), // la mejor: 1RM ≈ 94
        (85.0, 3, true, false), // ≈ 92
        (120.0, 2, false, false), // sin hacer
      ]) {
        await db.into(db.workoutSets).insert(WorkoutSetsCompanion.insert(
            sessionExerciseId: entry.id,
            position: i++,
            reps: Value(r),
            weightKg: Value(w),
            completed: Value(done),
            isWarmup: Value(warm)));
      }
    });
    await openOneRm(tester);
    await tapKey(tester, 'oneRm.best');
    await tester.enterText(
        find.descendant(of: find.byType(ExercisePickerScreen), matching: find.byType(TextField)),
        'press declinado con barra');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Press declinado con barra').last);
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(find.byKey(const Key('oneRm.weight'))).controller!.text, '80');
    expect(tester.widget<TextField>(find.byKey(const Key('oneRm.reps'))).controller!.text, '6');
    expect(text(tester, 'oneRm.source'), startsWith('Mejor serie de Press declinado con barra'));
  });

  testWidgets('el intro muestra el logo y el copyright, y se va solo o con un toque', (tester) async {
    await pumpApp(tester, phone, intro: true);
    expect(find.byKey(const Key('intro')), findsOneWidget);
    expect(find.text('© 2027 Jose Luis Montero · Todos los derechos reservados.'), findsOneWidget);
    expect(find.text('Entrena · Registra · Avanza'), findsOneWidget);

    // Se va solo después de unos segundos.
    await tester.pump(introDuration);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('intro')), findsNothing);
    expect(find.byKey(const Key('home.tools')), findsOneWidget);
  });

  testWidgets('un toque salta el intro', (tester) async {
    await pumpApp(tester, phone, intro: true);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('intro')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('intro')), findsNothing);
  });
}
