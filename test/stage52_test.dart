import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/progress/presentation/measurements_screen.dart';
import 'package:avanzarfit/features/progress/presentation/muscle_sets_view.dart';
import 'package:avanzarfit/features/settings/presentation/settings_screen.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:avanzarfit/app/router.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  Future<void> tab(WidgetTester tester, String name) async {
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();
  }

  Finder inTile(String key, String text) =>
      find.descendant(of: find.byKey(Key(key)), matching: find.text(text));

  testWidgets('el panel de Ajustes muestra lo elegido y abre cada grupo', (tester) async {
    final db = await pumpApp(tester, const Size(320, 640));
    await inApp(tester, () async {
      await ProfileRepository(db).saveProfile(
          firstName: 'Camila', lastName: 'Rojas', heightCm: 168, birthDate: null, sex: Sex.female, disciplines: {});
      await db.updateSettings(const AppSettingsCompanion(
          language: Value('es'), weightUnit: Value(WeightUnit.lb), poolLength: Value(50), timerVoice: Value(false)));
    });
    await tester.pumpAndSettle();
    await tab(tester, 'Ajustes');
    expect(inTile('settings.profile', 'Camila Rojas'), findsOneWidget);
    expect(inTile('settings.profile', 'Perfil'), findsOneWidget);
    expect(inTile('settings.appColors', 'Verde Avanzar'), findsOneWidget);
    expect(inTile('settings.group.units', 'Libras · Kilómetros · 50 metros'), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('settings.group.timer')), matching: find.textContaining('Sin voz')),
        findsOneWidget);
    // El tema se cambia sin salir del panel.
    await tester.tap(find.text('Oscuro'));
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.byType(SettingsScreen))).brightness, Brightness.dark);

    for (final (g, key) in [
      (SettingsGroup.home, 'settings.home.food'),
      (SettingsGroup.units, 'settings.pool'),
      (SettingsGroup.training, 'settings.celebrations'),
      (SettingsGroup.timer, 'settings.timerColors'),
      (SettingsGroup.backup, 'settings.backup.import'),
      (SettingsGroup.help, 'settings.manual'),
    ]) {
      await tapKeyIn(tester, 'settings.group.${g.name}');
      expect(find.byKey(Key(key)), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('el panel cabe con letra grande y en pantalla ancha', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final size in const [Size(320, 640), Size(1280, 800)]) {
      await pumpApp(tester, size);
      await tab(tester, 'Ajustes');
      expect(find.byKey(const Key('settings.group.help')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Series: un músculo semana a semana frente al rango', (tester) async {
    final db = await pumpApp(tester, const Size(400, 860), clock: FakeClock());
    late String chest, calves;
    await inApp(tester, () async {
      final groups = await db.select(db.muscleGroups).get();
      chest = groups.firstWhere((g) => g.builtinKey == 'chest').id;
      calves = groups.firstWhere((g) => g.builtinKey == 'calves').id;
      final ex = (await db.select(db.exercises).get()).firstWhere((e) => e.builtinKey == 'gym_bench_press').id;
      // Lunes 21 de diciembre: 13 series; la semana anterior, 5; hace dos, 25.
      for (final (day, n) in [(21, 13), (15, 5), (8, 25)]) {
        final s = await db.into(db.sessions).insertReturning(
            SessionsCompanion.insert(startedAt: DateTime(2026, 12, day, 10).toUtc()));
        final se = await db.into(db.sessionExercises).insertReturning(
            SessionExercisesCompanion.insert(sessionId: s.id, exerciseId: ex, position: 0));
        for (var i = 0; i < n; i++) {
          await db.into(db.workoutSets).insert(WorkoutSetsCompanion.insert(
              sessionExerciseId: se.id, position: i, reps: const Value(8), completed: const Value(true)));
        }
      }
    });
    await tester.pumpAndSettle();
    await tab(tester, 'Progreso');
    await tab(tester, 'Series');
    final chart = find.byKey(const Key('muscles.weekly.chart'));
    await tester.scrollUntilVisible(chart, 200, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    // El radar solo está en Sesiones.
    expect(find.byKey(const Key('period.radar')), findsNothing);
    // Empieza con el músculo más trabajado de la semana.
    expect(tester.widget<DropdownButton<String>>(find.byKey(const Key('muscles.weekly.group'))).value, chest);
    List<double> values() => (tester.widget<CustomPaint>(chart).painter! as WeeklySetsPainter).values;
    expect(values(), [0, 0, 0, 0, 0, 25, 5, 13]);
    expect(find.text('1 de 8 semanas en tu rango de 12 a 20 series.'), findsOneWidget);

    tester.widget<DropdownButton<String>>(find.byKey(const Key('muscles.weekly.group'))).onChanged!(calves);
    await tester.pumpAndSettle();
    expect(values(), everyElement(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('la silueta de Medidas sigue el género del perfil', (tester) async {
    final db = await pumpApp(tester, const Size(320, 640));
    final repo = ProfileRepository(db);
    for (final sex in [Sex.male, Sex.female]) {
      await inApp(tester, () => repo.saveProfile(
          firstName: 'Ana', lastName: '', heightCm: 168, birthDate: null, sex: sex, disciplines: {}));
      await tester.pumpAndSettle();
      if (find.byType(BodyMap).evaluate().isEmpty) {
        GoRouter.of(tester.element(find.byType(Scaffold).last)).push(Routes.measurements);
        await tester.pumpAndSettle();
      }
      expect(tester.widget<BodyMap>(find.byType(BodyMap)).sex, sex);
      for (final s in BodySite.values) {
        await tapKeyIn(tester, 'measures.site.${s.name}');
        expect(tester.widget<BodyMap>(find.byType(BodyMap)).selected, s);
      }
      expect(tester.takeException(), isNull);
    }
  });
}
