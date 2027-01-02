// Capturas para la App Store: las mismas 8 pantallas en español y en inglés,
// con datos de ejemplo y la base en memoria (no toca los datos de la app).
// La usa .github/workflows/capturas_tienda.yml en simuladores de los tamaños
// que pide Apple.
import 'dart:convert';
import 'dart:io' show HttpClient;

import 'package:avanzarfit/app/app.dart';
import 'package:avanzarfit/app/intro.dart';
import 'package:avanzarfit/app/router.dart';
import 'package:avanzarfit/core/photos/photo_store.dart';
import 'package:avanzarfit/core/workout_notification.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/data/db/database_provider.dart';
import 'package:avanzarfit/features/achievements/presentation/celebration.dart';
import 'package:avanzarfit/features/backup/domain/backup_plan.dart';
import 'package:avanzarfit/features/catalog/data/catalog_repository.dart';
import 'package:avanzarfit/features/home/domain/home_part.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/routines/data/split_repository.dart';
import 'package:avanzarfit/features/tools/data/food_log_repository.dart';
import 'package:avanzarfit/features/tools/domain/food_log.dart';
import 'package:avanzarfit/features/tools/domain/nutrition.dart';
import 'package:avanzarfit/features/tools/presentation/energy_screen.dart' show EnergyInputs;
import 'package:avanzarfit/features/welcome/welcome_screen.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:drift/drift.dart' show Value, BooleanExpressionOperators;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Dirección de tool/ios_recorrido.py, que toma cada captura en el momento con
/// el simulador completo. Sin ella las hace Flutter, sin la barra de estado.
const _capturer = String.fromEnvironment('CAPTURADOR');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  for (final en in [false, true]) {
    final lang = en ? 'en' : 'es';
    testWidgets('capturas en $lang', (tester) async {
      Future<void> wait([int ms = 1500]) => tester.pump(Duration(milliseconds: ms));
      Future<void> capture(String name) async {
        if (_capturer.isEmpty) {
          await binding.takeScreenshot('$lang/$name');
          return;
        }
        final client = HttpClient();
        final response = await (await client.getUrl(Uri.parse('$_capturer/$lang/$name'))).close();
        client.close(force: true);
        expect(response.statusCode, 200, reason: 'No se pudo tomar $lang/$name');
      }

      Future<void> shot(String name) async {
        await wait(2000);
        await capture(name);
      }

      final db = AppDatabase(NativeDatabase.memory());
      final container = ProviderContainer(overrides: [
        databaseProvider.overrideWithValue(db),
        introEnabledProvider.overrideWithValue(false),
        welcomeEnabledProvider.overrideWithValue(false),
        celebrationsEnabledProvider.overrideWithValue(false),
        photoStoreProvider.overrideWithValue(MemoryPhotoStore()),
        // Sin avisos del sistema: la pregunta del permiso taparía la pantalla.
        workoutNotifierProvider.overrideWithValue(WorkoutNotifier()),
      ]);
      await container.read(seedCatalogProvider.future);
      final demo = _Demo(db, en);
      await demo.fill();

      await tester.pumpWidget(UncontrolledProviderScope(
        key: UniqueKey(),
        container: container,
        child: const AvanzarFitApp(),
      ));
      await wait(3000);
      if (defaultTargetPlatform == TargetPlatform.android && _capturer.isEmpty) {
        await binding.convertFlutterSurfaceToImage();
      }

      BuildContext context() => tester.element(find.byType(Scaffold).last);
      Future<void> go(String route) async {
        GoRouter.of(context()).go(route);
        await wait();
      }

      // Con push queda la flecha para volver, como la ve la persona.
      Future<void> push(String from, String route) async {
        await go(from);
        context().push(route);
        await wait();
      }

      Future<void> tapKey(String key) async {
        final f = find.byKey(Key(key)).last;
        await tester.ensureVisible(f);
        await wait(500);
        await tester.tap(f);
        await wait();
      }

      await go(Routes.home);
      await shot('1_inicio');

      await push(Routes.timer, Routes.technique('gym_bench_press'));
      await shot('4_tecnica');

      await push(Routes.progress, Routes.progressExercise(demo.ids['gym_bench_press']!));
      await shot('5_progreso');

      await go(Routes.progress);
      await tapKey('progress.tab.muscles');
      // La semana pasada, que ya está completa.
      await tester.tap(find.byIcon(Icons.chevron_left).first);
      await shot('6_musculos');

      await push(Routes.routines, Routes.trainingCalendar);
      // A principios de mes se ve mejor el mes anterior.
      if (DateTime.now().day < 20) await tester.tap(find.byIcon(Icons.chevron_left).first);
      await shot('7_calendario');

      await push(Routes.home, Routes.tools);
      await shot('8_herramientas');

      await go(Routes.timer);
      await tapKey('timer.method.hiit');
      await tapKey('timer.start');
      // 10 s de preparación y unos segundos de trabajo.
      for (var i = 0; i < 28; i++) {
        await wait(500);
      }
      await capture('3_temporizador');

      // Al final: el entrenamiento en curso saldría en las demás pantallas.
      final session = await demo.startWorkout();
      await push(Routes.home, Routes.session(session));
      await shot('2_entrenamiento');

      await tester.pumpWidget(const SizedBox());
      await wait(1000);
      container.dispose();
    }, timeout: const Timeout(Duration(minutes: 10)));
  }
}

/// Seis semanas de una persona inventada.
class _Demo {
  _Demo(this.db, this.en);
  final AppDatabase db;
  final bool en;
  late final ids = <String, String>{};
  late final profile = ProfileRepository(db);
  late final sessions = SessionRepository(db, profile);
  late final String torso;

  Future<void> fill() async {
    final now = DateTime.now();
    DateTime day(int ago, [int h = 7]) => DateTime(now.year, now.month, now.day - ago, h);
    ids.addAll({
      for (final e in await db.select(db.exercises).get())
        if (e.builtinKey != null) e.builtinKey!: e.id,
    });
    await db.updateSettings(AppSettingsCompanion(
      language: Value(en ? 'en' : 'es'),
      themeMode: const Value(AppThemeMode.light),
      homeParts: Value(HomePart.encode(HomePart.values.toSet())),
      // Con una copia reciente, Inicio no muestra «Protege tu progreso».
      backupJson: Value(BackupPlan(lastManual: now).encode()),
      energyJson: Value(jsonEncode(
          const EnergyInputs(age: 31, heightCm: 168, weightKg: 62.3, activity: 2, proteinLevel: 2).toJson())),
    ));
    await profile.saveProfile(
        firstName: 'Camila',
        lastName: 'Rojas',
        birthDate: DateTime(1995, 4, 12),
        heightCm: 168,
        goal: Goal.muscleGain,
        sex: Sex.female,
        disciplines: {Discipline.gym, Discipline.running});
    for (final (ago, kg) in [(42, 61.2), (28, 61.6), (14, 62.0), (1, 62.3)]) {
      await profile.addBodyWeight(day(ago), kg);
    }

    final routines = RoutineRepository(db);
    RoutineItemDraft item(String key, int sets, int min, int max, double kg, int rest) => RoutineItemDraft(
        exerciseId: ids[key]!,
        targetSets: sets,
        targetRepsMin: min,
        targetRepsMax: max,
        targetWeightKg: kg,
        restS: rest);
    torso = await routines.saveRoutine(name: en ? 'Upper body' : 'Torso', items: [
      item('gym_bench_press', 4, 8, 10, 35, 120),
      item('gym_machine_row', 4, 10, 12, 35, 90),
      item('gym_overhead_press', 3, 8, 10, 20, 90),
      item('gym_lat_pulldown', 4, 10, 12, 35, 90),
      item('gym_lateral_raise', 3, 12, 15, 6, 60),
    ]);
    final legs = await routines.saveRoutine(name: en ? 'Legs' : 'Pierna', items: [
      item('gym_hack_squat', 4, 8, 10, 50, 150),
      item('gym_db_romanian_deadlift', 4, 10, 12, 30, 90),
      item('gym_leg_extension', 3, 12, 15, 30, 60),
      item('gym_standing_calf_raise', 4, 12, 15, 40, 60),
    ]);
    final run = await routines.saveRoutine(name: en ? 'Easy run' : 'Running suave', items: [
      RoutineItemDraft(exerciseId: ids['run_outdoor']!, targetDistanceM: 5000, targetDurationS: 1800),
    ]);
    for (final (d, r) in [(0, torso), (1, legs), (3, run), (4, torso), (5, legs)]) {
      await routines.setScheduledRoutine(now.add(Duration(days: d)).weekday, r);
    }
    await setRestDay(db, now.add(const Duration(days: 6)).weekday, true);

    for (var week = 0; week < 6; week++) {
      final base = (5 - week) * 7;
      await _session(torso, day(base + 7, 18), week, 58 + week);
      await _session(legs, day(base + 6, 18), week, 52 + week);
      await _session(run, day(base + 4, 18), week, 26 + week, isRun: true);
      await _session(torso, day(base + 3, 18), week, 60 + week);
      await _session(legs, day(base + 2, 18), week, 54 + week);
    }

    final foods = FoodDb.fromJson(await rootBundle.loadString('assets/nutrition/foods.json')).foods;
    FoodPortion food(String query, double grams) {
      final f = foods.firstWhere((f) => foodMatches(f, null, query));
      return (ref: FoodRef(f), name: f.name(en), qty: grams, measure: f.measures.first);
    }

    final log = FoodLogRepository(db);
    await log.add(dayKey(now), MealTime.breakfast,
        [food('huevo cocido', 100), food('arepa', 90), food('banano', 118)]);
    await log.add(dayKey(now), MealTime.lunch,
        [food('pechuga pollo', 130), food('arroz blanco cocido', 160), food('frijol', 110), food('aguacate', 60)]);
  }

  Future<void> _session(String routine, DateTime start, int week, int minutes, {bool isRun = false}) async {
    final id = await sessions.startSession(routineId: routine, startedAt: start);
    for (final e in await (db.select(db.sessionExercises)..where((x) => x.sessionId.equals(id))).get()) {
      if (isRun) {
        await sessions.confirmRoute(e.id, distanceM: 4000.0 + week * 300, durationS: minutes * 60);
        continue;
      }
      final item = await (db.select(db.routineItems)
            ..where((x) => x.exerciseId.equals(e.exerciseId) & x.routineId.equals(routine)))
          .getSingle();
      final step = item.targetWeightKg! >= 30 ? 2.5 : 1.0;
      for (final s in await (db.select(db.workoutSets)..where((x) => x.sessionExerciseId.equals(e.id))).get()) {
        await (db.update(db.workoutSets)..where((x) => x.id.equals(s.id))).write(WorkoutSetsCompanion(
            weightKg: Value(item.targetWeightKg! + step * (week ~/ 2)),
            reps: Value(item.targetRepsMin! + (week.isOdd ? 2 : 0) - (s.position > 1 ? 1 : 0)),
            completedAt: Value(start.toUtc().add(Duration(minutes: 5 + e.position * 10 + s.position * 3))),
            completed: const Value(true)));
      }
    }
    await sessions.finishSession(id, keepUnmarked: true, endedAt: start.add(Duration(minutes: minutes)));
  }

  /// Un entrenamiento en curso, con dos series hechas.
  Future<String> startWorkout() async {
    final id = await sessions.startSession(
        routineId: torso, startedAt: DateTime.now().subtract(const Duration(minutes: 12, seconds: 40)));
    for (final s in (await sessions.getSession(id))!.exercises.first.sets.take(2)) {
      await sessions.setReps(s.id, 10);
      await sessions.setCompleted(s.id, true);
    }
    return id;
  }
}
