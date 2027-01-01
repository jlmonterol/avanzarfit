import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/goals/data/goal_repository.dart';
import 'package:avanzarfit/features/home/domain/home_part.dart';
import 'package:avanzarfit/features/report/presentation/report_brand.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Inicio configurable y logo en los reportes.
void main() {
  test('apartados: se guardan en orden y se ignora lo desconocido', () {
    expect(HomePart.encode({HomePart.tip, HomePart.week}), 'week,tip');
    expect(HomePart.decode('tip,otro,,goals'), {HomePart.tip, HomePart.goals});
    expect(HomePart.decode(''), isEmpty);
  });

  test('de la v26 a la v27 cada quien conserva su Inicio', () async {
    for (final (food, parts) in [(1, 'week,next,goals,food,last,tip'), (0, 'week,next,goals,last,tip')]) {
      final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
        // Una base nueva, devuelta a como estaba en la v26.
        raw.execute('CREATE TABLE app_settings (id INTEGER PRIMARY KEY, food_on_home INTEGER NOT NULL)');
        raw.execute('INSERT INTO app_settings VALUES (1, $food)');
        raw.execute('PRAGMA user_version = 26');
      }));
      final row = await db.customSelect('SELECT home_parts FROM app_settings').getSingle();
      expect(row.data.values.single, parts);
      await db.close();
    }
  });

  Future<Set<HomePart>> saved(WidgetTester tester, AppDatabase db) async =>
      HomePart.decode((await inApp(tester, () => db.select(db.appSettings).getSingle())).homeParts);

  /// Un entrenamiento terminado, con una serie hecha.
  Future<void> trained(WidgetTester tester, AppDatabase db, DateTime at) => inApp(tester, () async {
        final bench =
            await (db.select(db.exercises)..where((e) => e.builtinKey.equals('gym_bench_press'))).getSingle();
        final s = await db.into(db.sessions).insertReturning(SessionsCompanion.insert(
            startedAt: at, endedAt: Value(at.add(const Duration(hours: 1)))));
        final e = await db.into(db.sessionExercises).insertReturning(
            SessionExercisesCompanion.insert(sessionId: s.id, exerciseId: bench.id, position: 0));
        await db.into(db.workoutSets).insert(WorkoutSetsCompanion.insert(
            sessionExerciseId: e.id,
            position: 0,
            weightKg: const Value(40),
            reps: const Value(8),
            completed: const Value(true),
            completedAt: Value(at)));
      });

  testWidgets('alguien nuevo ve la rutina, los cuatro botones y el consejo; elige el resto', (tester) async {
    final clock = FakeClock();
    final db = await pumpApp(tester, const Size(400, 1600), clock: clock, allHomeParts: false);
    await trained(tester, db, DateTime(2026, 12, 21, 7));
    await tester.pumpAndSettle();
    for (final k in ['home.free', 'home.timer', 'home.history', 'home.tools', 'home.tip.next']) {
      expect(find.byKey(Key(k)), findsOneWidget, reason: k);
    }
    const hidden = ['home.achievements', 'home.nextAchievement', 'home.food', 'home.lastWorkout'];
    for (final k in hidden) {
      expect(find.byKey(Key(k)), findsNothing, reason: k);
    }

    await tapKeyIn(tester, 'home.customize');
    for (final p in HomePart.values) {
      await tapKeyIn(tester, 'settings.home.${p.name}');
    }
    expect(await saved(tester, db), {...HomePart.values}..remove(HomePart.tip));
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    for (final k in hidden) {
      expect(find.byKey(Key(k)), findsOneWidget, reason: k);
    }
    expect(find.byKey(const Key('home.tip.next')), findsNothing);
  });

  testWidgets('con los logros ocultos en Inicio, se celebran igual', (tester) async {
    final db = await pumpApp(tester, const Size(400, 900),
        clock: FakeClock(), celebrate: true, allHomeParts: false);
    await trained(tester, db, DateTime(2026, 12, 21, 7));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('home.achievements')), findsNothing);
    expect(find.byKey(const Key('celebration')), findsOneWidget);
  });

  testWidgets('«Mostrar en Inicio» en una meta enciende el apartado de metas', (tester) async {
    final db = await pumpApp(tester, const Size(400, 900), clock: FakeClock(), allHomeParts: false);
    final id = await inApp(tester, () => GoalRepository(db, () => DateTime(2026, 12, 21, 18))
        .create(kind: GoalKind.consistency, target: 3, weeks: 4));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home.goals')), findsNothing);
    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();
    await tapKeyIn(tester, 'progress.goals');
    await tapKeyIn(tester, 'goal.menu.$id');
    await tester.tap(find.text('Mostrar en Inicio'));
    await tester.pumpAndSettle();
    expect(await saved(tester, db), contains(HomePart.goals));
    await tapKeyIn(tester, 'goal.menu.$id');
    expect(find.text('Quitar de Inicio'), findsOneWidget);
  });

  for (final lang in ['es', 'en']) {
    testWidgets('elegir Inicio cabe en 320 px con letra grande ($lang)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final db = await pumpApp(tester, const Size(320, 640), allHomeParts: false);
      await inApp(tester, () => db.updateSettings(AppSettingsCompanion(language: Value(lang))));
      await tester.pumpAndSettle();
      await tapKeyIn(tester, 'home.customize');
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.byKey(const Key('settings.home.tip')));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('la marca de agua va detrás, se repite en hojas largas y cabe en las cortas', (tester) async {
    for (final (height, marks) in [(60.0, 1), (700.0, 1), (2600.0, 4)]) {
      await tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
          child: SizedBox(
              width: 420, height: height, child: ReportWatermark(child: SizedBox(height: height, width: 420))),
        ),
      ));
      expect(find.byType(Image), findsNWidgets(marks), reason: '$height');
      expect(tester.takeException(), isNull);
      for (final i in tester.widgetList<Image>(find.byType(Image))) {
        expect(i.opacity!.value, lessThan(0.1));
      }
    }
  });
}
