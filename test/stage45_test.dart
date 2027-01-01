import 'package:avanzarfit/app/theme.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/workout/presentation/workout_format.dart';
import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 860);

/// Ventana para terminar o cancelar un entrenamiento y temas de color.
void main() {
  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key)).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<List<WorkoutSet>> sets(WidgetTester tester, AppDatabase db) => inApp(tester,
      () => (db.select(db.workoutSets)..orderBy([(t) => OrderingTerm.asc(t.position)])).get());

  Future<List<Session>> sessions(WidgetTester tester, AppDatabase db) =>
      inApp(tester, () => db.select(db.sessions).get());

  /// Rutina de hoy: press de banca 3 × 8 y, con [run], una carrera. La empieza.
  Future<AppDatabase> start(WidgetTester tester, {Size size = phone, bool run = false, FakeClock? clock}) async {
    final db = await pumpApp(tester, size, clock: clock);
    await inApp(tester, () async {
      Future<String> id(String key) async =>
          (await (db.select(db.exercises)..where((t) => t.builtinKey.equals(key))).getSingle()).id;
      final repo = RoutineRepository(db);
      final routine = await repo.saveRoutine(name: 'Torso A', items: [
        RoutineItemDraft(
            exerciseId: await id('gym_bench_press'),
            targetSets: 3, targetRepsMin: 8, targetWeightKg: 100, restS: 60),
        if (run) RoutineItemDraft(exerciseId: await id('run_outdoor')),
      ]);
      await repo.setScheduledRoutine(DateTime.now().weekday, routine);
    });
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');
    return db;
  }

  testWidgets('sin series marcadas: no ofrece guardar solo lo hecho ni resalta nada', (tester) async {
    final db = await start(tester);
    await tapKey(tester, 'workout.finish');
    expect(find.text('No marcaste ninguna serie'), findsOneWidget);
    expect(find.byKey(const Key('finish.drop')), findsNothing);
    expect(find.byKey(const Key('finish.confirm')), findsNothing);
    expect(find.descendant(of: find.byKey(const Key('finish.sheet')), matching: find.byType(FilledButton)),
        findsNothing);

    // Seguir entrenando no cambia nada.
    await tapKey(tester, 'finish.continue');
    expect((await sessions(tester, db)).single.endedAt, isNull);
    expect((await sets(tester, db)).any((s) => s.completed), isFalse);

    await tapKey(tester, 'workout.finish');
    await tapKey(tester, 'finish.keep');
    expect((await sessions(tester, db)).single.endedAt, isNotNull);
    expect((await sets(tester, db)).every((s) => s.completed), isTrue);
  });

  testWidgets('guardar solo lo hecho conserva las notas y borra lo pendiente', (tester) async {
    final db = await start(tester);
    final first = (await sets(tester, db)).first;
    await tapKey(tester, 'set.done.${first.id}');
    await tapKey(tester, 'workout.finish');
    expect(find.text('Hiciste 1 de 3 series'), findsOneWidget);
    expect(find.text('Pendientes: Press de banca con barra (2)'), findsOneWidget);
    expect(find.text('Se guarda 1 serie. Las 2 pendientes no cuentan.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('finish.notes')), 'Buen día');
    await tapKey(tester, 'finish.drop');
    expect((await sets(tester, db)).map((s) => s.id), [first.id]);
    expect((await sessions(tester, db)).single.notes, 'Buen día');
    expect(find.text('¡Entrenamiento terminado!'), findsOneWidget);
  });

  testWidgets('con todo marcado basta un botón', (tester) async {
    final db = await start(tester);
    for (final s in await sets(tester, db)) {
      await tapKey(tester, 'set.done.${s.id}');
    }
    await tapKey(tester, 'workout.finish');
    expect(find.text('¡Completaste todo!'), findsOneWidget);
    expect(find.byKey(const Key('finish.keep')), findsNothing);
    await tapKey(tester, 'finish.confirm');
    expect(await sets(tester, db), hasLength(3));
    expect((await sessions(tester, db)).single.endedAt, isNotNull);
  });

  testWidgets('cancelar el entrenamiento pide confirmación y no guarda nada', (tester) async {
    final clock = FakeClock()..now = DateTime.now();
    final db = await start(tester, clock: clock);
    await tapKey(tester, 'set.done.${(await sets(tester, db)).first.id}');
    clock.now = DateTime.now().add(const Duration(minutes: 42, seconds: 5));
    await tapKey(tester, 'workout.finish');
    await tapKey(tester, 'finish.cancelWorkout');
    expect(find.text('¿Cancelar este entrenamiento?'), findsOneWidget);
    expect(find.textContaining('Se borran la serie que marcaste y 42 min de entrenamiento.'), findsOneWidget);

    // Volver deja la ventana abierta y todo igual.
    await tapKey(tester, 'activeWorkout.discardBack');
    expect(find.byKey(const Key('finish.sheet')), findsOneWidget);
    expect(await sessions(tester, db), hasLength(1));

    await tapKey(tester, 'finish.cancelWorkout');
    await tapKey(tester, 'activeWorkout.discardConfirm');
    expect(await sessions(tester, db), isEmpty);
    expect(await sets(tester, db), isEmpty);
    expect(find.byKey(const Key('finish.sheet')), findsNothing);
    expect(find.byKey(const Key('workout.finish')), findsNothing);
    expect(find.text('Entrenamiento en curso'), findsNothing);
    // La rutina no se toca.
    expect(await inApp(tester, () => db.select(db.routineItems).get()), hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('con una carrera, se puede guardar el recorrido sin las series pendientes', (tester) async {
    final db = await start(tester, run: true);
    await tapKey(tester, 'workout.finish');
    expect(find.text('Se guarda el recorrido. Las 3 series pendientes no cuentan.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('route.distance')), '5');
    await tester.enterText(find.byKey(const Key('route.time')), 'x');
    await tapKey(tester, 'finish.drop');
    // Un tiempo inválido no deja guardar.
    expect(find.byKey(const Key('finish.sheet')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('route.time')), '27:30');
    await tapKey(tester, 'finish.drop');
    final seg = await inApp(tester, () => db.select(db.cardioSegments).getSingle());
    expect((seg.distanceM, seg.durationS), (5000, 1650));
    expect(await sets(tester, db), isEmpty);
  });

  testWidgets('la ventana cabe en pantallas angostas con letra grande y en inglés', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final db = await start(tester, size: const Size(320, 640), run: true);
    await inApp(tester, () => db.updateSettings(const AppSettingsCompanion(language: Value('en'))));
    await tester.pumpAndSettle();
    await tapKey(tester, 'workout.finish');
    expect(find.text("You didn't mark any sets"), findsOneWidget);
    await tapKey(tester, 'finish.cancelWorkout');
    expect(find.text('Cancel this workout?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('duración corta', () {
    expect([0, 59, 2520, 3900, -5].map(formatMinutes), ['0 min', '0 min', '42 min', '1 h 5 min', '0 min']);
  });

  testWidgets('elegir un tema cambia los colores de toda la app y se guarda', (tester) async {
    final db = await pumpApp(tester, const Size(320, 640));
    ColorScheme current() => Theme.of(tester.element(find.byType(Scaffold).last)).colorScheme;
    // Por defecto, el verde de siempre.
    expect(current(), ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)));
    await tester.tap(find.text('Ajustes').last);
    await tester.pumpAndSettle();
    expect(find.text('Verde Avanzar'), findsOneWidget);
    await tapKey(tester, 'settings.appColors');
    for (final c in AppColor.values) {
      await tapKey(tester, 'appColor.${c.name}');
      expect(current().primary, c.scheme(Brightness.light).primary);
      expect((await inApp(tester, () => db.select(db.appSettings).getSingle())).appColor, c.name);
      expect(tester.takeException(), isNull);
    }
    // Sigue el modo oscuro.
    await inApp(tester, () => db.updateSettings(const AppSettingsCompanion(themeMode: Value(AppThemeMode.dark))));
    await tester.pumpAndSettle();
    expect(current().primary, AppColor.graphite.scheme(Brightness.dark).primary);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Grafito'), findsOneWidget);
  });

  test('en los temas rojizos, una serie hecha no se confunde con una al fallo', () {
    for (final c in AppColor.values) {
      for (final b in Brightness.values) {
        final s = c.scheme(b);
        final reddish = const {AppColor.raspberry, AppColor.red, AppColor.sunset}.contains(c);
        expect(doneRowColor(s) == s.surfaceContainerHighest, reddish, reason: '$c $b');
      }
    }
  });

  test('los nueve temas se leen bien en claro y oscuro', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance() + 0.05, y = b.computeLuminance() + 0.05;
      return x > y ? x / y : y / x;
    }

    expect(AppColor.values, hasLength(9));
    expect(AppColor.byName('otro'), AppColor.green);
    expect(AppColor.byName(null), AppColor.green);
    for (final c in AppColor.values) {
      for (final b in Brightness.values) {
        final s = c.scheme(b);
        for (final (bg, fg) in [
          (s.primary, s.onPrimary),
          (s.primaryContainer, s.onPrimaryContainer),
          (s.secondaryContainer, s.onSecondaryContainer),
          (s.surface, s.onSurface),
          (s.surfaceContainerHigh, s.onSurfaceVariant),
          (s.surface, s.primary),
          (s.surfaceContainerLow, s.error),
        ]) {
          expect(contrast(bg, fg), greaterThanOrEqualTo(4.5), reason: '$c $b');
        }
      }
    }
  });
}
