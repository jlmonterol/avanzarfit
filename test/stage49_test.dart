import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/home/presentation/today_hero.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/routines/data/split_repository.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// La pantalla de Inicio: lo de hoy en grande según el momento.
void main() {
  final today = DateTime.now().weekday;

  Future<String> routine(AppDatabase db, String name) async {
    final e = await (db.select(db.exercises)..where((x) => x.builtinKey.equals('gym_bench_press'))).getSingle();
    return RoutineRepository(db).saveRoutine(name: name, items: [
      RoutineItemDraft(exerciseId: e.id, targetSets: 3, targetRepsMin: 8, targetRepsMax: 10),
    ]);
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key)).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  testWidgets('sin rutinas invita a crear la primera', (tester) async {
    await pumpApp(tester, const Size(400, 800));
    expect(find.text('Crea tu primera rutina'), findsOneWidget);
    expect(find.byKey(const Key('home.create')), findsOneWidget);
    expect(find.byKey(const Key('home.lastWorkout')), findsNothing);
  });

  testWidgets('programada, descanso, sin programar y en curso', (tester) async {
    final db = await pumpApp(tester, const Size(400, 800));
    final torso = await inApp(tester, () => routine(db, 'Torso'));
    await inApp(tester, () async {
      final sessions = SessionRepository(db, ProfileRepository(db));
      final start = DateTime.now().subtract(const Duration(days: 7));
      final id = await sessions.startSession(routineId: torso, startedAt: start, finished: true);
      await (db.update(db.sessions)..where((s) => s.id.equals(id)))
          .write(SessionsCompanion(endedAt: Value(start.add(const Duration(minutes: 48)))));
      await RoutineRepository(db).setScheduledRoutine(today, torso);
    });
    await tester.pumpAndSettle();
    expect(find.text('Programada para hoy'), findsOneWidget);
    expect(find.text('1 ejercicio. La última vez: 48\u00A0min.'), findsOneWidget);

    await inApp(tester, () async {
      await RoutineRepository(db).setScheduledRoutine(today, null);
      await RoutineRepository(db).setScheduledRoutine(today % 7 + 1, torso);
      await setRestDay(db, today, true);
    });
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home.restDay')), findsOneWidget);
    expect(find.text('Vuelves mañana'), findsOneWidget);
    expect(find.textContaining('Te toca Torso.'), findsOneWidget);
    expect(find.byKey(const Key('home.start')), findsNothing);

    await inApp(tester, () => setRestDay(db, today, false));
    await tester.pumpAndSettle();
    expect(find.text('¿Qué vas a entrenar?'), findsOneWidget);

    await tapKey(tester, 'home.choose');
    await tester.tap(find.text('Torso').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Llevas 0 de 3 series.'), findsOneWidget);
    expect(find.byKey(const Key('home.start')), findsNothing);
    await tapKey(tester, 'home.continue');
    expect(find.byKey(const Key('workout.finish')), findsOneWidget);
  });

  test('la próxima rutina programada da la vuelta a la semana', () {
    expect(nextScheduled(const {1: 'x'}, const [], 7), isNull);
    expect(nextScheduled(const {}, const [], 3), isNull);
  });

  for (final size in const [Size(320, 568), Size(1280, 800)]) {
    testWidgets('Inicio cabe en ${size.width.round()} px con letra grande y en inglés', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final db = await pumpApp(tester, size);
      await inApp(tester, () async {
        await db.updateSettings(const AppSettingsCompanion(language: Value('en')));
        await RoutineRepository(db).setScheduledRoutine(today, await routine(db, 'Upper body strength'));
      });
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Upper body strength'), findsOneWidget);
      await tapKey(tester, 'home.tools');
      expect(find.byKey(const Key('tools.concepts')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
