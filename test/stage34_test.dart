import 'package:avanzarfit/core/photos/photo_store.dart';
import 'package:avanzarfit/data/backup/backup_service.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/goals/data/goal_repository.dart';
import 'package:avanzarfit/features/goals/domain/goal_progress.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 860);

/// Lunes 21 dic 2026, como el reloj simulado de las pruebas.
final now = DateTime(2026, 12, 21, 18);

UserGoal goal(GoalKind kind, double target,
        {double? start, DateTime? from, int? weeks, int? reps, double? distanceM}) =>
    UserGoal(
      id: 'g',
      createdAt: now,
      updatedAt: now,
      kind: kind,
      target: target,
      startValue: start,
      startDate: from ?? DateTime.utc(2026, 12, 1),
      weeks: weeks,
      minReps: reps,
      distanceM: distanceM,
      onHome: false,
    );

GoalPoint pt(int month, int day, double v, [String? session]) =>
    GoalPoint(DateTime(2026, month, day), v, sessionId: session);

Future<String> exerciseId(AppDatabase db, String key) async =>
    (await (db.select(db.exercises)..where((t) => t.builtinKey.equals(key))).getSingle()).id;

SessionRepository sessionsOf(AppDatabase db) => SessionRepository(db, ProfileRepository(db));

/// Sesión terminada con una serie.
Future<String> lift(AppDatabase db, DateTime at, String key, double kg, int reps) async {
  final repo = sessionsOf(db);
  final s = await repo.startSession(startedAt: at, finished: true);
  await repo.addExercise(s, await exerciseId(db, key));
  final set = (await repo.getSession(s))!.exercises.single.sets.first;
  await repo.setWeight(set.id, kg, propagate: false);
  await repo.setReps(set.id, reps);
  return s;
}

/// Sesión terminada con un tramo de carrera.
Future<void> run(AppDatabase db, DateTime at, String exercise, double m, int? seconds) async {
  final s = await db.into(db.sessions).insertReturning(SessionsCompanion.insert(
      startedAt: at.toUtc(), endedAt: Value(at.toUtc().add(const Duration(hours: 1)))));
  final e = await db.into(db.sessionExercises).insertReturning(
      SessionExercisesCompanion.insert(sessionId: s.id, exerciseId: exercise, position: 0));
  await db.into(db.cardioSegments).insert(CardioSegmentsCompanion.insert(
      sessionExerciseId: e.id, position: 0, distanceM: m, durationS: Value(seconds)));
}

void main() {
  group('avance', () {
    test('fuerza: desde el valor de partida; se logra en la primera sesión que llega', () {
      final g = goal(GoalKind.strength, 100, start: 60);
      final mid = goalProgress(g, [pt(11, 1, 200), pt(12, 5, 80), pt(12, 8, 70)], now);
      expect((mid.fraction, mid.current, mid.achieved), (0.5, 80, false), reason: 'lo anterior no cuenta');
      final done = goalProgress(g, [pt(12, 5, 80), pt(12, 9, 100, 'a'), pt(12, 12, 105, 'b')], now);
      expect((done.fraction, done.achievedOn, done.achievedSessionId), (1, DateTime(2026, 12, 9), 'a'));
    });

    test('sin registros parte de cero; casi llegar no se ve como completa', () {
      expect(goalProgress(goal(GoalKind.reps, 10), const [], now).current, isNull);
      expect(goalProgress(goal(GoalKind.reps, 1000), [pt(12, 5, 999)], now).fraction, 0.99);
    });

    test('peso: baja o sube según el punto de partida, y sigue lograda si rebota', () {
      final down = goal(GoalKind.bodyWeight, 70, start: 80);
      final p = goalProgress(down, [pt(12, 5, 76), pt(12, 12, 77)], now);
      expect(p.current, 77);
      expect(p.fraction, closeTo(0.3, 1e-9));
      expect(goalProgress(down, [pt(12, 5, 82)], now).fraction, 0);
      final rebound = goalProgress(down, [pt(12, 5, 70), pt(12, 12, 72)], now);
      expect((rebound.achievedOn, rebound.current), (DateTime(2026, 12, 5), 72));
      expect(goalProgress(goal(GoalKind.measure, 40, start: 36), [pt(12, 5, 38)], now).fraction, 0.5);
      // Sin pesajes al crearla: parte del primero.
      final none = goal(GoalKind.bodyFat, 15);
      expect(goalProgress(none, const [], now).current, isNull);
      expect(goalProgress(none, [pt(12, 5, 20), pt(12, 12, 18)], now).fraction, closeTo(0.4, 1e-9));
    });

    test('tiempo en una distancia: menos es mejor', () {
      final g = goal(GoalKind.distanceTime, 1500, start: 1800, distanceM: 5000);
      final p = goalProgress(g, [pt(12, 5, 1650), pt(12, 9, 1700)], now);
      expect((p.current, p.fraction), (1650, 0.5));
      expect(goalProgress(g, [pt(12, 5, 1500)], now).achieved, isTrue);
    });

    test('constancia: semanas seguidas de lunes a domingo; la actual no corta la racha', () {
      final from = DateTime.utc(2026, 12, 2);
      final g = goal(GoalKind.consistency, 2, from: from, weeks: 3);
      List<GoalPoint> days(List<int> d) => [for (final x in d) pt(12, x, 1, 's$x')];
      // Semanas del 30 nov, 7, 14 y 21 de dic. Dos sesiones un día son una.
      final p = goalProgress(g, days([1, 3, 8, 8, 14, 20, 21]), now);
      expect((p.weeksDone, p.daysThisWeek, p.achieved), (1, 1, false), reason: 'la del 7 cortó la racha');
      expect(p.fraction, closeTo(0.5, 1e-9));
      final done = goalProgress(g, days([1, 3, 8, 9, 14, 20]), now);
      expect((done.achievedOn, done.achievedSessionId), (DateTime(2026, 12, 20), 's20'));
    });

    test('punto de partida: el mejor de 90 días, o el último en el cuerpo', () {
      final p = [pt(3, 1, 120), pt(11, 1, 90), pt(12, 10, 80)];
      expect(goalBaseline(GoalKind.strength, p, now), 90);
      expect(goalBaseline(GoalKind.distanceTime, p, now), 80);
      expect(goalBaseline(GoalKind.bodyWeight, p, now), 80);
      expect(goalBaseline(GoalKind.reps, [p.first], now), isNull);
      expect(goalTargetIsAhead(GoalKind.strength, 90, 90), isFalse);
      expect(goalTargetIsAhead(GoalKind.distanceTime, 70, 80), isTrue);
      expect(goalTargetIsAhead(GoalKind.bodyWeight, 75, 80), isTrue);
      expect(goalTargetIsAhead(GoalKind.bodyWeight, 80, 80), isFalse);
    });
  });

  testWidgets('registros que cuentan, dos en Inicio y copia de seguridad', (tester) async {
    final db = await pumpApp(tester, phone);
    await inApp(tester, () async {
      final repo = GoalRepository(db, () => now);
      await lift(db, DateTime(2026, 12, 10, 9), 'gym_bench_press', 90, 3);
      await lift(db, DateTime(2026, 12, 12, 9), 'gym_bench_press', 80, 5);
      final bench = await exerciseId(db, 'gym_bench_press');
      expectSync([for (final p in await repo.points(GoalKind.strength, exerciseId: bench, minReps: 5)) p.value], [80]);
      final a = await repo.create(kind: GoalKind.strength, target: 100, exerciseId: bench, minReps: 5);
      expectSync((await repo.byId(a))!.startValue, 80);

      final runId = (await (db.select(db.exercises)
                ..where((t) => t.measureType.equalsValue(MeasureType.distanceTime)))
              .get())
          .first
          .id;
      await run(db, DateTime(2026, 12, 13, 9), runId, 10000, 3600);
      await run(db, DateTime(2026, 12, 14, 9), runId, 3000, 600);
      expectSync([for (final p in await repo.points(GoalKind.distance, exerciseId: runId)) p.value], [10000, 3000]);
      final timed = await repo.points(GoalKind.distanceTime, exerciseId: runId, distanceM: 5000);
      expectSync([for (final p in timed) p.value], [1800], reason: 'la de 3 km no completó la distancia');

      await repo.create(kind: GoalKind.consistency, target: 3, weeks: 4);
      final c = await repo.create(kind: GoalKind.bodyWeight, target: 70);
      expectSync((await repo.byId(c))!.onHome, isFalse, reason: 'en Inicio caben dos');
      expectSync(await repo.setOnHome(c, true), isFalse);
      await repo.setOnHome(a, false);
      expectSync(await repo.setOnHome(c, true), isTrue);
    });
    // Viajan en la copia, también a un equipo con otro catálogo de ids.
    final text = await inApp(tester, () => BackupService(db, MemoryPhotoStore()).exportJson());
    await tester.runAsync(() async {
      final other = AppDatabase(NativeDatabase.memory());
      final service = BackupService(other, MemoryPhotoStore());
      await service.import(service.parse(text), ImportMode.merge);
      expect(await other.select(other.userGoals).get(), hasLength(3));
      await other.close();
    });
  });

  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key)).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> openGoals(WidgetTester tester) async {
    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'progress.goals');
  }

  Future<List<UserGoal>> all(WidgetTester tester, AppDatabase db) =>
      inApp(tester, () => db.select(db.userGoals).get());

  testWidgets('crear, editar, borrar y deshacer; el peso avisa al cumplirse', (tester) async {
    final db = await pumpApp(tester, phone, clock: FakeClock());
    await inApp(tester, () async {
      final repo = ProfileRepository(db);
      await repo.saveProfile(firstName: 'Ana', lastName: '', heightCm: 170, disciplines: {});
      await repo.addBodyWeight(DateTime(2026, 12, 1), 80);
    });
    await openGoals(tester);
    expect(find.byKey(const Key('goals.empty')), findsOneWidget);
    await tapKey(tester, 'goals.new');
    // Sin ejercicio no se guarda.
    await tapKey(tester, 'goal.save');
    expect(find.byKey(const Key('goal.error')), findsOneWidget);

    await tapKey(tester, 'goal.type.body');
    expect(find.text('Tu último registro: 80 kg'), findsOneWidget);
    final target = find.byKey(const Key('goal.target'));
    await tester.enterText(target, '50');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('goal.lowBmi')), findsOneWidget);
    await tester.enterText(target, '80');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('goal.lowBmi')), findsNothing);
    await tapKey(tester, 'goal.save');
    expect(find.text('Ya lo tienes. Escribe un valor mejor.'), findsOneWidget);
    await tester.enterText(target, '75');
    await tapKey(tester, 'goal.save');
    var g = (await all(tester, db)).single;
    expect((g.kind, g.target, g.startValue, g.onHome), (GoalKind.bodyWeight, 75.0, 80.0, true));
    expect(find.text('Ahora: 80 kg'), findsWidgets);

    await tapKey(tester, 'goal.menu.${g.id}');
    await tester.tap(find.text('Editar').last);
    await tester.pumpAndSettle();
    await tester.enterText(target, '76');
    await tapKey(tester, 'goal.save');
    g = (await all(tester, db)).single;
    expect((g.target, g.startValue), (76.0, 80.0));

    await tapKey(tester, 'goal.menu.${g.id}');
    await tester.tap(find.text('Eliminar').last);
    await tester.pumpAndSettle();
    expect(await all(tester, db), isEmpty);
    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    expect(await all(tester, db), hasLength(1));

    // Registrar el pesaje que la cumple.
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'progress.body');
    await tapKey(tester, 'body.add');
    await tester.enterText(find.byKey(const Key('bodyWeight.weight')), '75,5');
    await tapKey(tester, 'bodyWeight.save');
    // Las consultas del aviso siguen después del último fotograma.
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.text('¡Meta cumplida! Peso corporal'), findsOneWidget);
    await tester.tap(find.text('Ver metas'));
    await tester.pumpAndSettle();
    expect(find.text('Logradas'), findsOneWidget);
  });

  testWidgets('elegir ejercicio, y la meta lograda sale en el resumen', (tester) async {
    final db = await pumpApp(tester, const Size(400, 1600), clock: FakeClock());
    await openGoals(tester);
    await tapKey(tester, 'goals.new');
    Future<void> pick(String name) async {
      await tapKey(tester, 'goal.exercise');
      await tester.enterText(find.byType(TextField).last, name);
      await tester.pumpAndSettle();
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
    }

    await tapKey(tester, 'goal.type.distance');
    await pick('Press de banca con barra');
    expect(find.text('Elige un ejercicio de running, ciclismo o natación.'), findsOneWidget);
    await tapKey(tester, 'goal.type.strength');
    await pick('Press de banca con barra');
    await tester.enterText(find.byKey(const Key('goal.target')), '100');
    await tester.enterText(find.byKey(const Key('goal.minReps')), '3');
    await tapKey(tester, 'goal.save');
    expect(find.text('100 kg × 3'), findsWidgets);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inicio').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home.goals')), findsOneWidget);

    // Un entrenamiento en curso no cuenta hasta terminarlo.
    final repo = sessionsOf(db);
    final id = await inApp(tester, () async {
      final s = await repo.startSession(startedAt: DateTime(2026, 12, 21, 17));
      await repo.addExercise(s, await exerciseId(db, 'gym_bench_press'));
      final set = (await repo.getSession(s))!.exercises.single.sets.first;
      await repo.setWeight(set.id, 100, propagate: false);
      await repo.setReps(set.id, 3);
      return s;
    });
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home.goals')), findsOneWidget);
    await inApp(tester, () => repo.finishSession(id, keepUnmarked: true));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home.goals')), findsNothing, reason: 'lograda: deja libre Inicio');
    final status = (await inApp(tester, () => GoalRepository(db, () => now).statuses())).single;
    expect(status.progress.achievedSessionId, id);
  });

  for (final size in const [Size(320, 568), Size(1280, 800)]) {
    testWidgets('cabe con letra grande en ${size.width.round()} px', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final db = await pumpApp(tester, size, clock: FakeClock());
      await inApp(tester, () async {
        final repo = GoalRepository(db, () => now);
        await repo.create(
            kind: GoalKind.strength,
            target: 100,
            exerciseId: await exerciseId(db, 'gym_bench_press'),
            deadline: DateTime(2026, 12, 1));
        await repo.create(kind: GoalKind.consistency, target: 4, weeks: 8, deadline: DateTime(2027, 2, 1));
      });
      await tester.pumpAndSettle();
      await openGoals(tester);
      expect(find.textContaining('Venció'), findsWidgets);
      expect(find.text('Quedan 42 días'), findsWidgets);
      await tapKey(tester, 'goals.new');
      for (final t in ['reps', 'distance', 'body', 'consistency']) {
        await tapKey(tester, 'goal.type.$t');
      }
      await tapKey(tester, 'goal.days.4');
      await tapKey(tester, 'goal.save');
      expect(tester.takeException(), isNull);
      expect(await all(tester, db), hasLength(3));
    });
  }
}
