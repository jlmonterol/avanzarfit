import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  /// Dos sesiones de press de banca: hace 10 días (80 × 8) y ayer (85 × 6).
  Future<void> seedBench(WidgetTester tester, AppDatabase db) async {
    await inApp(tester, () async {
      final sessions = SessionRepository(db, ProfileRepository(db));
      final bench = await (db.select(db.exercises)
            ..where((t) => t.builtinKey.equals('gym_bench_press')))
          .getSingle();
      final now = DateTime.now();
      for (final (daysAgo, kg, reps) in [(10, 80.0, 8), (1, 85.0, 6)]) {
        final id = await sessions.startSession(
            startedAt: now.subtract(Duration(days: daysAgo)), finished: true);
        await sessions.addExercise(id, bench.id);
        final set = (await sessions.getSession(id))!.exercises.single.sets.first;
        await sessions.setWeight(set.id, kg, propagate: false);
        await sessions.setReps(set.id, reps);
      }
    });
    await tester.pumpAndSettle();
  }

  testWidgets('celular: lista de ejercicios → detalle con récords y comparación', (tester) async {
    final db = await pumpApp(tester, const Size(400, 860));
    await seedBench(tester, db);
    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();

    expect(find.text('Press de banca con barra'), findsOneWidget);
    expect(find.textContaining('2 sesiones'), findsOneWidget);
    await tester.tap(find.text('Press de banca con barra'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('progress.chart')), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('record.weight')), 200);
    expect(tester.widget<Text>(find.byKey(const Key('record.weight'))).data, '85 kg');
    expect(tester.widget<Text>(find.byKey(const Key('record.reps'))).data, '8');
    // 1RM: 80 × (1 + 8/30) = 101,3 > 85 × (1 + 6/30) = 102 → 102.
    expect(tester.widget<Text>(find.byKey(const Key('record.oneRm'))).data, '102 kg');

    await tester.scrollUntilVisible(find.text('vs 1 semana'), 200);
    // Referencia de 1 semana: la sesión de hace 10 días. 80 → 85 = +6,3 %.
    expect(find.text('+6.3 %'), findsOneWidget);

    await tester.scrollUntilVisible(find.byKey(const Key('metric.volume')), -200);
    await tester.ensureVisible(find.byKey(const Key('metric.volume')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('metric.volume')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('progress.chart')), findsOneWidget);
  });

  testWidgets('pantalla ancha: lista y detalle lado a lado', (tester) async {
    final db = await pumpApp(tester, const Size(1300, 860));
    await seedBench(tester, db);
    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();
    expect(find.text('Elige un ejercicio para ver su progreso.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('progress.ex.gym_bench_press')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('progress.chart')), findsOneWidget);
    expect(find.text('Press de banca con barra'), findsNWidgets(2));
  });

  testWidgets('sesiones y cuerpo', (tester) async {
    final db = await pumpApp(tester, const Size(400, 860));
    await seedBench(tester, db);
    await inApp(tester, () async {
      final p = ProfileRepository(db);
      final now = DateTime.now();
      await p.addBodyWeight(now.subtract(const Duration(days: 40)), 74);
      await p.addBodyWeight(now, 72.5);
    });
    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(Tab, 'Sesiones'));
    await tester.pumpAndSettle();
    expect(find.text('Volumen'), findsWidgets);
    expect(find.text('Comparación con tu última sesión'), findsOneWidget);

    await tester.tap(find.byKey(const Key('progress.body')));
    await tester.pumpAndSettle();
    expect(find.text('Actual: 72.5 kg'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('vs 1 mes'), 200,
        scrollable: find.descendant(
            of: find.byKey(const Key('body.list')), matching: find.byType(Scrollable)).first);
    // 1 semana, 15 días y 1 mes usan el registro de hace 40 días: 74 → 72,5.
    expect(find.text('-2.0 %'), findsNWidgets(3));
  });
}
