import 'dart:io';

import 'package:avanzarfit/core/photos/photo_store.dart';
import 'package:avanzarfit/data/backup/backup_service.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/data/seed/catalog_seed.dart';
import 'package:avanzarfit/features/achievements/data/achievement_repository.dart';
import 'package:avanzarfit/features/achievements/domain/achievements.dart';
import 'package:avanzarfit/features/achievements/presentation/achievement_texts.dart';
import 'package:avanzarfit/features/achievements/presentation/confetti.dart';
import 'package:avanzarfit/features/goals/data/goal_repository.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Logros: reglas, datos guardados, celebración y lista.
void main() {
  DateTime d(int month, int day) => DateTime(2026, month, day);
  Set<String> earned(List<Achievement> a) => {for (final x in a) if (x.earned) x.key};
  Achievement find1(List<Achievement> a, String key) => a.firstWhere((x) => x.key == key);

  group('reglas', () {
    test('las claves son únicas y todos los ejercicios existen en el catálogo', () {
      final all = computeAchievements(sessions: const [], sex: Sex.male);
      expect({for (final a in all) a.key}, hasLength(all.length));
      expect(earned(all), isEmpty);
      expect(all.map((a) => a.key), containsAll(['bench.75', 'run.21.1', 'volume.500', 'deadlift.180']));
      for (final f in AchievementFamily.values) {
        final ranks = [for (final a in all) if (a.family == f) a.rank];
        expect((ranks.first, ranks.last), (f.tiersFor(Sex.male).length == 1 ? 4 : 0, 4), reason: '$f');
      }
      final keys = {
        for (final e in SeedCatalog.parse(File(SeedCatalog.assetPath).readAsStringSync()).exercises) e.key,
      };
      expect(keys, containsAll(achievementExercises.keys));
      expect(keys, containsAll(notRunning));
    });

    test('racha: dos días por semana, la semana en curso no la corta', () {
      final s = [
        for (final x in [d(12, 1), d(12, 3), d(12, 8), d(12, 8), d(12, 13), d(12, 15)]) SessionFacts(x),
      ];
      final weeks = trainedDaysByWeek(s);
      expect(currentStreak(weeks, d(12, 16)), 2); // la del 14 va en 1 día
      expect(currentStreak(weeks, d(12, 21)), 0); // la del 14 quedó sin cumplir
      final a = find1(computeAchievements(sessions: s), 'streak.2');
      expect(a.earnedOn, d(12, 13)); // el segundo día de la segunda semana
      // Dos entrenamientos el mismo día son un solo día.
      expect(find1(computeAchievements(sessions: s), 'days.10').current, 5);
      // Una semana en blanco reinicia la cuenta.
      final gap = [for (final x in [d(12, 1), d(12, 2), d(12, 15), d(12, 16)]) SessionFacts(x)];
      expect(find1(computeAchievements(sessions: gap), 'streak.2').current, 1);
    });

    test('la racha cruza el cambio de año', () {
      final s = [
        for (final x in [DateTime(2026, 12, 28), DateTime(2027, 1, 1), DateTime(2027, 1, 4), DateTime(2027, 1, 6)])
          SessionFacts(x),
      ];
      expect(earned(computeAchievements(sessions: s)), contains('streak.2'));
    });

    test('calendario: tantos días como programados, sin importar cuáles', () {
      final s = [for (final x in [d(12, 1), d(12, 2), d(12, 5), d(12, 8)]) SessionFacts(x)];
      List<Achievement> of(Map<DateTime, int> p) => computeAchievements(sessions: s, plannedDays: p);
      expect(find1(of({d(11, 30): 3}), 'calendar.1').earnedOn, d(12, 5));
      expect(earned(of({d(11, 30): 4})), isNot(contains('calendar.1')));
      expect(earned(of({d(11, 30): 0})), isNot(contains('calendar.1')));
      expect(earned(of({})), isNot(contains('calendar.1')));
    });

    test('kilos: 220 lb valen por 100 kg, pero 99,5 kg no', () {
      List<Achievement> lift(double kg) => computeAchievements(
          sessions: [SessionFacts(d(12, 1), best: {AchievementFamily.bench: kg})], sex: Sex.male);
      expect(earned(lift(100)), containsAll(['bench.25', 'bench.50', 'bench.75', 'bench.100']));
      for (final tier in AchievementFamily.values.where((f) => f.isLift).expand((f) => [...f.tiersFor(Sex.male), ...f.tiersFor(Sex.female)]).toSet()) {
        expect(tier * 2.2 * 0.45359237, greaterThanOrEqualTo(tier * 0.9975), reason: '$tier');
      }
      expect(earned(lift(99.5)), isNot(contains('bench.100')));
      expect(find1(lift(99.9999), 'bench.120').fraction, lessThan(1));
      expect(earned(lift(100)).where((k) => !k.startsWith('bench') && !k.startsWith('days')), isEmpty);
    });

    test('solo se muestran las disciplinas que se practican', () {
      final all = computeAchievements(sessions: [SessionFacts(d(12, 1), best: {AchievementFamily.swim: 100})]);
      Set<AchievementFamily> families(Set<Discipline> x) =>
          {for (final a in visibleAchievements(all, x)) a.family};
      expect(families({}), AchievementFamily.values.toSet());
      final gym = families({Discipline.gym});
      expect(gym, isNot(contains(AchievementFamily.run)));
      expect(gym, contains(AchievementFamily.swim)); // ya tiene avance
      expect(gym, contains(AchievementFamily.bench));
    });

    test('todos los logros tienen textos en los dos idiomas', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final kg = await db.select(db.appSettings).getSingle();
      final lb = kg.copyWith(weightUnit: WeightUnit.lb);
      await db.close();
      for (final code in ['es', 'en']) {
        final l = lookupAppLocalizations(Locale(code));
        final all = computeAchievements(sessions: const []);
        expect({for (final a in all) achievementName(l, a, kg)}, hasLength(all.length));
        for (final a in all) {
          for (final s in [kg, lb]) {
            for (final t in [
              achievementName(l, a, s), achievementHow(l, a, s), achievementDone(l, a), achievementProgress(l, a, s),
            ]) {
              expect(t.trim(), isNotEmpty);
              expect(t, isNot(contains('{')));
            }
          }
        }
      }
      final l = lookupAppLocalizations(const Locale('es'));
      final bench = find1(
          computeAchievements(sessions: [SessionFacts(d(12, 1), best: {AchievementFamily.bench: 97})], sex: Sex.male), 'bench.100');
      expect(achievementName(l, bench, lb), 'Press de banca: 220 lb');
      expect(achievementProgress(l, bench, kg), 'Llevas 97 de 100 kg');
    });
  });

  group('con la base de datos', () {
    late AppDatabase db;
    late DateTime now;
    late AchievementRepository repo;
    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      now = DateTime(2026, 12, 30, 18); // miércoles
      repo = AchievementRepository(db, GoalRepository(db, () => now), () => now);
      await db.select(db.appSettings).get();
      await db.into(db.profiles).insert(ProfilesCompanion.insert(sex: const Value(Sex.male)));
    });
    tearDown(() => db.close());

    Future<String> exercise(String key, {Discipline discipline = Discipline.gym,
        MeasureType measure = MeasureType.weightReps}) async {
      final old = await (db.select(db.exercises)..where((t) => t.builtinKey.equals(key))).getSingleOrNull();
      if (old != null) return old.id;
      return (await db.into(db.exercises).insertReturning(ExercisesCompanion.insert(
              builtinKey: Value(key), name: key, discipline: discipline, measureType: measure)))
          .id;
    }

    Future<String> session(DateTime at, {bool ended = true}) async =>
        (await db.into(db.sessions).insertReturning(SessionsCompanion.insert(
                startedAt: at.toUtc(),
                endedAt: Value(ended ? at.add(const Duration(hours: 1)).toUtc() : null))))
            .id;

    Future<void> set(String session, String key, double? kg, int? reps,
        {bool done = true, bool warmup = false}) async {
      final entry = await db.into(db.sessionExercises).insertReturning(SessionExercisesCompanion.insert(
          sessionId: session, exerciseId: await exercise(key), position: 0));
      await db.into(db.workoutSets).insert(WorkoutSetsCompanion.insert(
          sessionExerciseId: entry.id, position: 0,
          weightKg: Value(kg), reps: Value(reps), completed: Value(done), isWarmup: Value(warmup)));
    }

    test('solo cuentan las series hechas de los ejercicios principales', () async {
      final s = await session(now);
      await set(s, 'gym_bench_press', 100, 3, warmup: true);
      await set(s, 'gym_bench_press', 150, 3, done: false);
      await set(s, 'gym_bench_press', 125, 0);
      await set(s, 'gym_bench_press', 50, 8);
      await set(s, 'gym_hack_squat', 200, 8); // no es sentadilla libre
      await set(s, 'gym_sumo_deadlift', 100, 1);
      await set(await session(now, ended: false), 'gym_back_squat', 200, 5);
      final e = earned((await repo.load()).all);
      expect(e.where((k) => k.startsWith('bench')), {'bench.25', 'bench.50'});
      expect(e.where((k) => k.startsWith('squat')), isEmpty);
      expect(e.where((k) => k.startsWith('deadlift')), {'deadlift.50', 'deadlift.100'});
    });

    test('un entrenamiento vacío no cuenta como día', () async {
      await session(now);
      expect((await repo.load()).hasTrained, isFalse);
    });

    test('récords: cuentan en cualquier ejercicio, no la primera vez ni al empatar', () async {
      for (final (day, kg) in [(20, 8.0), (22, 10.0), (24, 10.0), (26, 9.0), (28, 12.0)]) {
        await set(await session(d(12, day)), 'gym_lateral_raise', kg, 10);
      }
      final a = (await repo.load()).all;
      expect(find1(a, 'records.10').current, 2);
      expect(find1(a, 'records.1').earnedOn, d(12, 22).add(const Duration(hours: 1))); // al terminar
    });

    test('correr suma los tramos del entrenamiento; caminar no', () async {
      Future<void> run(String key, List<double> meters) async {
        final entry = await db.into(db.sessionExercises).insertReturning(SessionExercisesCompanion.insert(
            sessionId: await session(now),
            exerciseId: await exercise(key, discipline: Discipline.running, measure: MeasureType.distanceTime),
            position: 0));
        for (final m in meters) {
          await db.into(db.cardioSegments).insert(
              CardioSegmentsCompanion.insert(sessionExerciseId: entry.id, position: 0, distanceM: m));
        }
      }

      await run('run_walk', [12000]);
      expect(find1((await repo.load()).all, 'run.5').current, 0);
      await run('run_outdoor', [2500, 2500]);
      expect(earned((await repo.load()).all), contains('run.5'));
    });

    test('se celebran una vez; al corregir el dato se retiran y pueden volver', () async {
      final s = await session(now);
      await set(s, 'gym_bench_press', 60, 5);
      final first = await repo.takeNew();
      expect({for (final a in first.items) a.key}, {'days.1', 'bench.25', 'bench.50'});
      expect(first.older, isFalse);
      expect((await repo.takeNew()).items, isEmpty);

      await db.update(db.workoutSets).write(const WorkoutSetsCompanion(weightKg: Value(26)));
      expect((await repo.takeNew()).items, isEmpty);
      expect(earned((await repo.load()).all), isNot(contains('bench.50')));
      await db.update(db.workoutSets).write(const WorkoutSetsCompanion(weightKg: Value(50)));
      expect({for (final a in (await repo.takeNew()).items) a.key}, {'bench.50'});
    });

    test('lo ganado con el historial viejo se avisa como tal', () async {
      await set(await session(d(11, 3)), 'gym_bench_press', 60, 5);
      expect((await repo.takeNew()).older, isTrue);
    });

    test('la semana cumplida no se pierde al cambiar la programación', () async {
      final routines = RoutineRepository(db);
      final id = await routines.saveRoutine(name: 'A', items: [
        RoutineItemDraft(exerciseId: await exercise('gym_bench_press')),
      ]);
      await routines.setScheduledRoutine(1, id);
      await routines.setScheduledRoutine(5, id);
      await set(await session(d(12, 29)), 'gym_bench_press', 20, 5);
      var s = await repo.load();
      expect(s.plannedWeekdays, {1, 5});
      expect(s.trainedWeekdays, {2});
      // Sin cumplir, sigue los cambios de la programación.
      await routines.setScheduledRoutine(6, id);
      expect((await repo.load()).plannedWeekdays, {1, 5, 6});
      await routines.setScheduledRoutine(6, null);
      await set(await session(d(12, 30)), 'gym_bench_press', 20, 5);
      expect(earned((await repo.load()).all), contains('calendar.1'));
      // Ya cumplida, preparar la semana siguiente no la quita.
      for (final day in [2, 3, 4]) {
        await routines.setScheduledRoutine(day, id);
      }
      s = await repo.load();
      expect(earned(s.all), contains('calendar.1'));
      expect(s.plannedWeekdays, {1, 5});
      // La semana siguiente usa la programación nueva.
      now = DateTime(2027, 1, 5, 18);
      s = await repo.load();
      expect(s.plannedWeekdays, {1, 2, 3, 4, 5});
      expect(find1(s.all, 'calendar.4').current, 1);
    });

    test('borrar una meta cumplida no quita su medalla', () async {
      final goals = GoalRepository(db, () => now);
      final id = await goals.create(kind: GoalKind.strength, target: 50, exerciseId: await exercise('gym_bench_press'));
      await set(await session(now), 'gym_bench_press', 60, 5);
      expect({for (final a in (await repo.takeNew()).items) a.key}, contains('goals.1'));
      await goals.delete(id);
      expect((await repo.takeNew()).items, isEmpty);
      expect(earned((await repo.load()).all), contains('goals.1'));
    });

    test('viajan en la copia de seguridad', () async {
      await set(await session(now), 'gym_bench_press', 60, 5);
      await repo.takeNew();
      await db.into(db.weekPlans).insert(WeekPlansCompanion.insert(id: const Value('2026-12-21'), weekdays: '1,3'));
      final json = await BackupService(db, MemoryPhotoStore()).exportJson();
      final other = AppDatabase(NativeDatabase.memory());
      addTearDown(other.close);
      final service = BackupService(other, MemoryPhotoStore());
      for (final mode in [ImportMode.merge, ImportMode.replace]) {
        await service.import(service.parse(json), mode);
        expect({for (final s in await other.select(other.seenAchievements).get()) s.id},
            {'days.1', 'bench.25', 'bench.50'});
        expect((await other.select(other.weekPlans).get()).map((p) => p.weekdays), contains('1,3'));
      }
      final copy = AchievementRepository(other, GoalRepository(other, () => now), () => now);
      expect((await copy.takeNew()).items, isEmpty);
    });
  });

  group('en la app', () {
    const phone = Size(400, 860);
    Future<void> tapKey(WidgetTester tester, String key) async {
      final f = find.byKey(Key(key)).last;
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    /// Termina un entrenamiento de press de banca con [kg].
    Future<AppDatabase> train(WidgetTester tester,
        {double kg = 100, Size size = phone, bool celebrations = true, String language = 'es'}) async {
      final db = await pumpApp(tester, size, celebrate: true);
      await inApp(tester, () async {
        await db.updateSettings(
            AppSettingsCompanion(celebrations: Value(celebrations), language: Value(language)));
        final bench =
            await (db.select(db.exercises)..where((t) => t.builtinKey.equals('gym_bench_press'))).getSingle();
        final routines = RoutineRepository(db);
        final id = await routines.saveRoutine(name: 'Torso A', items: [
          RoutineItemDraft(exerciseId: bench.id, targetSets: 1, targetRepsMin: 5, targetWeightKg: kg, restS: 60),
        ]);
        await routines.setScheduledRoutine(DateTime.now().weekday, id);
        await db.into(db.profiles).insert(ProfilesCompanion.insert(sex: const Value(Sex.male)));
      });
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home.achievements')), findsNothing);
      await tapKey(tester, 'home.start');
      await tapKey(tester, 'workout.finish');
      await tapKey(tester, 'finish.keep');
      return db;
    }

    testWidgets('al terminar se celebra en una sola ventana y no se repite', (tester) async {
      await train(tester);
      expect(find.byKey(const Key('celebration')), findsOneWidget);
      expect(find.byType(Confetti), findsOneWidget);
      // Primer día, 25, 50, 75, 100 kg y semana cumplida (un día programado).
      expect(find.text('¡6 logros nuevos!'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('celebration.name'))).data, 'Press de banca: 100 kg');
      expect(find.text('Semana cumplida'), findsOneWidget);
      await tapKey(tester, 'celebration.close');
      expect(find.text('¡Entrenamiento terminado!'), findsOneWidget);
      await tapKey(tester, 'summary.done');
      expect(find.byKey(const Key('celebration')), findsNothing);

      // Inicio muestra la semana y lleva a la lista.
      expect(find.text('Esta semana: 1 de 1 día'), findsOneWidget);
      await tapKey(tester, 'home.achievements');
      expect(find.textContaining('6 de '), findsOneWidget);
      await tapKey(tester, 'achievement.bench.120');
      expect(find.descendant(of: find.byKey(const Key('achievement.detail')), matching: find.text('Llevas 100 de 120 kg')),
          findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('desde la celebración se abre la lista y se filtra', (tester) async {
      await train(tester);
      await tapKey(tester, 'celebration.list');
      expect(find.byKey(const Key('achievements.count')), findsOneWidget);
      await tapKey(tester, 'achievements.group.strength');
      expect(find.byKey(const Key('achievement.bench.100')), findsOneWidget);
      expect(find.byKey(const Key('achievement.days.1')), findsNothing);
      await tapKey(tester, 'achievement.bench.100');
      expect(find.textContaining('Conseguida: '), findsOneWidget);
    });

    testWidgets('al guardar un Timer, la lista se abre encima de la sesión guardada', (tester) async {
      final clock = FakeClock();
      await pumpApp(tester, phone, clock: clock, celebrate: true);
      await tester.tap(find.text('Timer').last);
      await tester.pumpAndSettle();
      await tapKey(tester, 'timer.method.hiit');
      for (final (k, v) in [('prepare', '0'), ('work', '5'), ('rest', '3'), ('rounds', '1')]) {
        final unit = find.byKey(Key('timer.$k.unit'));
        if (unit.evaluate().isNotEmpty &&
            find.descendant(of: unit.last, matching: find.text('min')).evaluate().isNotEmpty) {
          await tapKey(tester, 'timer.$k.unit');
        }
        final f = find.descendant(of: find.byKey(Key('timer.$k')), matching: find.byType(TextField));
        await tester.ensureVisible(f);
        await tester.enterText(f, v);
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(find.byKey(const Key('timer.start')));
      await tester.tap(find.byKey(const Key('timer.start')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      clock.advance(const Duration(seconds: 5));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
      await tapKey(tester, 'timer.save');
      expect(tester.widget<Text>(find.byKey(const Key('celebration.name'))).data, 'Primer día');
      await tapKey(tester, 'celebration.list');
      expect(find.byKey(const Key('achievements.count')), findsOneWidget);
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
      expect(find.text('Tabata HIIT'), findsOneWidget);
    });

    testWidgets('con las celebraciones apagadas no sale la ventana, pero quedan en la lista', (tester) async {
      final db = await train(tester, celebrations: false);
      expect(find.byKey(const Key('celebration')), findsNothing);
      expect(await inApp(tester, () => db.select(db.seenAchievements).get()), hasLength(6));
    });

    testWidgets('cabe en pantallas angostas con letra grande, en inglés y sin animaciones', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await train(tester, size: const Size(320, 640), language: 'en');
      expect(find.text('6 new achievements!'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'celebration.close');
      await tapKey(tester, 'summary.done');
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'home.achievements');
      for (final g in AchievementGroup.values) {
        await tapKey(tester, 'achievements.group.${g.name}');
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('al actualizar, los logros viejos se avisan en Inicio en un solo resumen', (tester) async {
      final db = await pumpApp(tester, phone, celebrate: true);
      await inApp(tester, () async {
        final bench =
            await (db.select(db.exercises)..where((t) => t.builtinKey.equals('gym_bench_press'))).getSingle();
        final at = DateTime.now().subtract(const Duration(days: 40)).toUtc();
        final s = await db.into(db.sessions).insertReturning(SessionsCompanion.insert(startedAt: at, endedAt: Value(at)));
        final e = await db.into(db.sessionExercises).insertReturning(
            SessionExercisesCompanion.insert(sessionId: s.id, exerciseId: bench.id, position: 0));
        await db.into(db.workoutSets).insert(WorkoutSetsCompanion.insert(
            sessionExerciseId: e.id, position: 0, weightKg: const Value(60), reps: const Value(5),
            completed: const Value(true)));
      });
      await tester.pumpAndSettle();
      expect(find.text('¡Ya ganaste 4 logros!'), findsOneWidget);
      await tapKey(tester, 'celebration.close');
      expect(find.byKey(const Key('celebration')), findsNothing);
      expect(find.byKey(const Key('home.achievements')), findsOneWidget);
    });
  });
}
