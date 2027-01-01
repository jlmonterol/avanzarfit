import 'dart:convert';

import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/timer/data/timer_repository.dart';
import 'package:avanzarfit/features/timer/domain/timer_config.dart';
import 'package:avanzarfit/features/timer/domain/timer_engine.dart';
import 'package:avanzarfit/features/timer/presentation/timer_run_screen.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  Future<void> advance(WidgetTester tester, FakeClock clock, int seconds) async {
    clock.advance(Duration(seconds: seconds));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
  }

  Future<Map<String?, String>> ids(WidgetTester tester, AppDatabase db) => inApp(tester, () async =>
      {for (final e in await db.select(db.exercises).get()) e.builtinKey: e.id});

  /// Guarda [c] como configuración y la abre desde la pestaña Timer.
  Future<void> openPreset(WidgetTester tester, TimerConfig c) async {
    final container = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
    final id = await inApp(
        tester, () => container.read(timerRepositoryProvider).savePreset(name: 'Mi secuencia', config: c));
    await tester.tap(find.text('Timer').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'timer.preset.$id');
  }

  Future<void> start(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('timer.start')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }

  /// Series guardadas, por ejercicio, en orden.
  Future<List<String>> saved(WidgetTester tester, AppDatabase db) => inApp(tester, () async {
        final entries =
            await (db.select(db.sessionExercises)..orderBy([(t) => OrderingTerm.asc(t.position)])).get();
        final keys = {for (final e in await db.select(db.exercises).get()) e.id: e.builtinKey!};
        return [
          for (final e in entries)
            '${keys[e.exerciseId]!}: ${[
                for (final s in await (db.select(db.workoutSets)
                      ..where((t) => t.sessionExerciseId.equals(e.id))
                      ..orderBy([(t) => OrderingTerm.asc(t.position)]))
                    .get())
                  s.reps
              ].join(',')}',
        ];
      });

  test('las repeticiones se guardan en la configuración, solo en la primera parte', () {
    TimerConfig back(TimerConfig c) =>
        TimerConfig.fromJson((jsonDecode(jsonEncode(c.toJson())) as Map).cast<String, Object?>());
    final amrap = TimerConfig.defaults(TimerMethodology.amrap);
    final c = TimerConfig.defaults(TimerMethodology.emom).copyWith(repeat: 3, then: [amrap.copyWith(repeat: 5)]);
    expect(back(c).repeat, 3);
    expect([for (final b in back(c).blocks) b.repeat], [1, 1]);
    // Lo guardado antes no repite, y lo que no repite se guarda como antes.
    expect(TimerConfig.fromJson({'methodology': 'emom'}).repeat, 1);
    expect(amrap.toJson().containsKey('repeat'), isFalse);
  });

  test('el círculo avanza con la fase y, sin límite, da una vuelta por minuto', () {
    final t0 = DateTime(2026);
    double at(TimerConfig c, int s) =>
        (TimerRun(buildPhases(c))..start(t0)).snapshot(t0.add(Duration(seconds: s))).fraction;
    final emom = TimerConfig.defaults(TimerMethodology.emom).copyWith(prepareS: 0);
    expect(at(emom, 0), 0);
    expect(at(emom, 15), 0.25);
    expect(at(emom, 75), 0.25);
    expect(at(emom, 9999), 1);
    final afap = TimerConfig.defaults(TimerMethodology.afap).copyWith(prepareS: 0);
    expect(at(afap, 90), 0.5);
  });

  testWidgets('EMOM repetido 2 veces: preparación, rondas y descanso; un solo entrenamiento', (tester) async {
    final clock = FakeClock();
    final db = await pumpApp(tester, phone, clock: clock);
    final id = await ids(tester, db);
    await openPreset(
      tester,
      TimerConfig.defaults(TimerMethodology.emom).copyWith(
        prepareS: 10,
        intervalS: 30,
        rounds: 2,
        finalRestS: 20,
        exercises: [
          TimerExercise(exerciseId: id['gym_bench_press']!, reps: 8, weightKg: 60),
          TimerExercise(exerciseId: id['cal_pull_up']!, reps: 6),
        ],
      ),
    );
    // Ejercicios, Encadenar y Repetir están en la misma pantalla.
    expect(find.text('Ejercicios (opcional)'), findsOneWidget);
    expect(find.textContaining('Duración total: 1:30'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('timer.repeat')));
    expect(find.byKey(const Key('chain.add')), findsOneWidget);
    final plus = find.descendant(of: find.byKey(const Key('timer.repeat')), matching: find.byIcon(Icons.add));
    await tester.ensureVisible(plus);
    await tester.pumpAndSettle();
    await tester.tap(plus);
    await tester.pumpAndSettle();
    expect(find.textContaining('Duración total: 3:00'), findsOneWidget);

    await start(tester);
    expect(text(tester, 'timer.phase'), 'PREPARACIÓN');
    expect(find.textContaining('Repetición 1 / 2 · EMOM'), findsOneWidget);
    expect(text(tester, 'timer.left'), 'Quedan 3:00 en total');
    await advance(tester, clock, 10);
    expect(text(tester, 'timer.exerciseName'), 'Press de banca con barra');
    await advance(tester, clock, 60);
    expect(text(tester, 'timer.phase'), 'DESCANSO FINAL');
    expect(text(tester, 'timer.nextLine'), contains('Repetición 2 / 2 · EMOM'));
    expect(text(tester, 'timer.left'), 'Quedan 1:50 en total');
    await advance(tester, clock, 20);
    expect(text(tester, 'timer.phase'), 'PREPARACIÓN');
    expect(find.textContaining('Repetición 2 / 2 · EMOM'), findsOneWidget);
    await advance(tester, clock, 10);
    await advance(tester, clock, 60);
    await advance(tester, clock, 20);

    expect(find.text('¡Terminado!'), findsOneWidget);
    expect(text(tester, 'timer.repeatSummary'), '2 repeticiones · EMOM');
    // Se revisa una vez y vale para las dos.
    expect(find.byKey(const Key('review.reps.1.0')), findsNothing);
    await tester.enterText(find.byKey(const Key('review.reps.0.0')), '7');
    await tapKey(tester, 'timer.save');
    expect(await saved(tester, db), [
      'gym_bench_press: 7,7',
      'cal_pull_up: 6,6',
    ]);
    expect((await inApp(tester, () => db.select(db.sessions).get())).length, 1);
  });

  testWidgets('la cadena completa se repite: EMOM y AMRAP, dos veces', (tester) async {
    final clock = FakeClock();
    final db = await pumpApp(tester, phone, clock: clock);
    final id = await ids(tester, db);
    await openPreset(
      tester,
      TimerConfig.defaults(TimerMethodology.emom).copyWith(
        prepareS: 0,
        rounds: 1,
        repeat: 2,
        exercises: [TimerExercise(exerciseId: id['gym_bench_press']!, reps: 5)],
        then: [
          TimerConfig.defaults(TimerMethodology.amrap).copyWith(prepareS: 0, timeCapS: () => 60, exercises: [
            TimerExercise(exerciseId: id['cal_push_up']!, reps: 10),
            TimerExercise(exerciseId: id['cal_pull_up']!, reps: 4),
          ]),
        ],
      ),
    );
    expect(text(tester, 'timer.repeatHint'), startsWith('Sin descanso final'));
    await start(tester);
    expect(find.textContaining('Repetición 1 / 2 · Parte 1 / 2 · EMOM'), findsOneWidget);
    for (final rounds in [2, 1]) {
      await advance(tester, clock, 60);
      expect(find.textContaining('Parte 2 / 2 · AMRAP'), findsOneWidget);
      // Todos los ejercicios de la ronda a la vista.
      final list = find.byKey(const Key('timer.exerciseList'));
      expect(find.descendant(of: list, matching: find.text('Flexiones')), findsOneWidget);
      expect(find.descendant(of: list, matching: find.text('4 reps')), findsOneWidget);
      for (var i = 0; i < rounds; i++) {
        await tester.tap(find.byKey(const Key('timer.addRound')));
        await tester.pump();
      }
      await advance(tester, clock, 60);
    }
    expect(find.text('¡Terminado!'), findsOneWidget);
    expect(find.text('Repetición 1: 2 rondas'), findsOneWidget);
    expect(find.text('Repetición 2: 1 ronda'), findsOneWidget);
    await tapKey(tester, 'timer.save');
    expect(await saved(tester, db), [
      'gym_bench_press: 5,5',
      'cal_push_up: 10,10,10',
      'cal_pull_up: 4,4,4',
    ]);
  });

  testWidgets('AFAP repetido: Terminé acaba esa repetición; Detener acaba todo', (tester) async {
    final clock = FakeClock();
    final db = await pumpApp(tester, phone, clock: clock);
    final id = await ids(tester, db);
    await openPreset(
      tester,
      TimerConfig.defaults(TimerMethodology.afap).copyWith(prepareS: 5, finalRestS: 30, repeat: 3, exercises: [
        TimerExercise(exerciseId: id['cal_push_up']!, reps: 20),
        TimerExercise(exerciseId: id['cal_pull_up']!, reps: 10),
      ]),
    );
    await start(tester);
    await advance(tester, clock, 5);
    expect(find.byKey(const Key('timer.exerciseList')), findsOneWidget);
    expect(find.byKey(const Key('timer.left')), findsNothing);
    await advance(tester, clock, 95);
    await tester.tap(find.byKey(const Key('timer.done')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(text(tester, 'timer.phase'), 'DESCANSO FINAL');
    await advance(tester, clock, 30);
    await advance(tester, clock, 5);
    await advance(tester, clock, 80);
    await tester.tap(find.byKey(const Key('timer.done')));
    await tester.pump(const Duration(milliseconds: 200));
    // Detenido en la preparación de la tercera: esa no cuenta.
    await advance(tester, clock, 30);
    expect(text(tester, 'timer.phase'), 'PREPARACIÓN');
    await tapKey(tester, 'timer.stop');
    await tapKey(tester, 'timer.stopConfirm');
    expect(text(tester, 'timer.repeatSummary'), startsWith('2 repeticiones'));
    expect(find.text('Repetición 1: 1:35'), findsOneWidget);
    expect(find.text('Repetición 2: 1:20'), findsOneWidget);
    await tapKey(tester, 'timer.save');
    expect(await saved(tester, db), [
      'cal_push_up: 20,20',
      'cal_pull_up: 10,10',
    ]);
  });

  for (final size in [phone, const Size(860, 400), const Size(320, 560), const Size(1280, 800)]) {
    testWidgets('tocar dentro del círculo pausa y sigue (${size.width.toInt()}×${size.height.toInt()})',
        (tester) async {
      final clock = FakeClock();
      final db = await pumpApp(tester, size, clock: clock);
      final id = await ids(tester, db);
      await openPreset(
        tester,
        TimerConfig.defaults(TimerMethodology.amrap).copyWith(prepareS: 0, timeCapS: () => 600, exercises: [
          for (final k in ['cal_push_up', 'cal_pull_up', 'gym_bench_press', 'gym_machine_row'])
            TimerExercise(exerciseId: id[k]!, reps: 10, weightKg: 20),
        ]),
      );
      await start(tester);
      await advance(tester, clock, 60);
      expect(text(tester, 'timer.clock'), '9:00');
      expect(text(tester, 'timer.ringHint'), 'Toca para pausar');
      // Lejos del centro, pero dentro del círculo.
      final ring = tester.getRect(find.byType(TimerRing));
      expect(ring.width, greaterThan(130));
      await tester.tapAt(ring.center + Offset(0, ring.height * 0.36));
      await tester.pump(const Duration(milliseconds: 200));
      expect(text(tester, 'timer.phase'), 'EN PAUSA');
      expect(text(tester, 'timer.ringHint'), 'Toca para seguir');
      await advance(tester, clock, 100);
      expect(text(tester, 'timer.clock'), '9:00');
      await tester.tapAt(ring.center);
      await tester.pump(const Duration(milliseconds: 200));
      await advance(tester, clock, 60);
      expect(text(tester, 'timer.clock'), '8:00');
      // Fuera del círculo no pausa.
      await tester.tapAt(ring.topLeft + const Offset(4, 4));
      await tester.pump(const Duration(milliseconds: 200));
      expect(text(tester, 'timer.phase'), 'TRABAJO');
      // El botón sigue funcionando.
      await tester.tap(find.byKey(const Key('timer.pause')));
      await tester.pump(const Duration(milliseconds: 200));
      expect(text(tester, 'timer.phase'), 'EN PAUSA');
      expect(tester.takeException(), isNull);
    });
  }
}
