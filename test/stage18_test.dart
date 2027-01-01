import 'package:avanzarfit/app/router.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:avanzarfit/features/workout/presentation/rest_timer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 860);

void main() {
  Future<String> exId(AppDatabase db, String key) async =>
      (await (db.select(db.exercises)..where((t) => t.builtinKey.equals(key))).getSingle()).id;

  testWidgets('Progreso → Ejercicios: por grupo muscular y por rutina', (tester) async {
    final db = await pumpApp(tester, phone);
    await inApp(tester, () async {
      final sessions = SessionRepository(db, ProfileRepository(db));
      final bench = await exId(db, 'gym_bench_press');
      final squat = await exId(db, 'gym_back_squat');
      await RoutineRepository(db).saveRoutine(name: 'Torso', items: [RoutineItemDraft(exerciseId: bench)]);
      for (final ex in [bench, squat]) {
        final id = await sessions.startSession(startedAt: DateTime(2026, 12, 20), finished: true);
        await sessions.addExercise(id, ex);
        final set = (await sessions.getSession(id))!.exercises.single.sets.first;
        await sessions.setWeight(set.id, 60, propagate: false);
        await sessions.setReps(set.id, 8);
      }
    });
    await tester.pumpAndSettle();
    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();

    // Por grupo muscular, con la rutina de cada ejercicio.
    expect(find.text('Pecho · 1'), findsOneWidget);
    expect(find.byKey(const Key('progress.ex.gym_bench_press')), findsOneWidget);
    expect(find.textContaining('Rutinas: Torso'), findsOneWidget);
    expect(find.byKey(const Key('progress.ex.gym_back_squat')), findsOneWidget);

    // Por rutina: la sentadilla no está en ninguna, va en "Sin rutina".
    await tester.tap(find.byKey(const Key('progress.grouping.routine')));
    await tester.pumpAndSettle();
    expect(find.text('Torso · 1'), findsOneWidget);
    expect(find.text('Sin rutina · 1'), findsOneWidget);
    expect(find.byKey(const Key('progress.section.none')), findsOneWidget);
    expect(find.textContaining('Rutinas:'), findsNothing);
  });

  testWidgets('entrenamiento: el tiempo avanza, descanso con barra de colores y duración guardada',
      (tester) async {
    final clock = FakeClock();
    final db = await pumpApp(tester, phone, clock: clock);
    final id = await inApp(tester, () async {
      final sessions = SessionRepository(db, ProfileRepository(db));
      final s = await sessions.startSession(startedAt: clock.now.toUtc());
      await sessions.addExercise(s, await exId(db, 'gym_bench_press'));
      return s;
    });
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push(Routes.session(id));
    await tester.pumpAndSettle();

    String text(String key) => tester.widget<Text>(find.byKey(Key(key))).data!;
    expect(text('workout.elapsed'), '0:00');
    clock.advance(const Duration(minutes: 3, seconds: 29));
    await tester.pump(const Duration(seconds: 1));
    expect(text('workout.elapsed'), '3:29');

    // Descanso: barra arriba y abajo; empieza en rojo.
    final container = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
    container.read(restTimerProvider.notifier).start(120);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('rest.bar.top')), findsOneWidget);
    expect(find.byKey(const Key('rest.bar')), findsOneWidget);
    expect(find.byKey(const Key('rest.banner.high')), findsOneWidget);
    container.read(restTimerProvider.notifier).stop();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('rest.bar.top')), findsNothing);

    // Al terminar queda la duración.
    clock.advance(const Duration(minutes: 40));
    await inApp(tester, () => SessionRepository(db, ProfileRepository(db))
        .finishSession(id, keepUnmarked: true));
    final s = await inApp(tester, () => (db.select(db.sessions)..where((t) => t.id.equals(id))).getSingle());
    expect(s.endedAt, isNotNull);
  });

  test('progreso del descanso y nivel de color', () {
    final now = DateTime.now();
    expect(RestState(now.add(const Duration(seconds: 100)), 100).progress, closeTo(0, 0.02));
    expect(RestState(now.add(const Duration(seconds: 40)), 100).progress, closeTo(0.6, 0.02));
    expect(RestState(now.subtract(const Duration(seconds: 5)), 100).progress, 1);
  });
}
