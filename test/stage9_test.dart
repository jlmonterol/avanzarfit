import 'dart:convert';

import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/timer/data/timer_repository.dart';
import 'package:avanzarfit/features/timer/domain/timer_config.dart';
import 'package:avanzarfit/features/timer/presentation/timer_run_screen.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 860);

void main() {
  Future<void> openTimer(WidgetTester tester) async {
    await tester.tap(find.text('Timer').last);
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key)).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> setField(WidgetTester tester, String key, String value) async {
    // Los tiempos empiezan en minutos: las pruebas los escriben en segundos.
    final unit = find.byKey(Key('timer.$key.unit'));
    if (key != 'cap' &&
        unit.evaluate().isNotEmpty &&
        find.descendant(of: unit.last, matching: find.text('min')).evaluate().isNotEmpty) {
      await tester.ensureVisible(unit.last);
      await tester.tap(unit.last);
      await tester.pump();
    }
    final f = find
        .descendant(of: find.byKey(Key('timer.$key')), matching: find.byType(TextField))
        .last;
    await tester.ensureVisible(f);
    await tester.enterText(f, value);
    await tester.pump();
  }

  Future<void> advance(WidgetTester tester, FakeClock clock, int seconds) async {
    clock.advance(Duration(seconds: seconds));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
  }

  String phase(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('timer.phase'))).data!;
  String text(WidgetTester tester, String key) =>
      tester.widget<Text>(find.byKey(Key(key))).data!;

  /// Crea la rutina "Torso A" con press de banca (8 reps, 60 kg) y dominadas.
  Future<String> torsoA(WidgetTester tester, AppDatabase db) async {
    final container = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
    return inApp(tester, () async {
      final ids = {for (final e in await db.select(db.exercises).get()) e.builtinKey: e.id};
      return container.read(routineRepositoryProvider).saveRoutine(
        name: 'Torso A',
        items: [
          RoutineItemDraft(
              exerciseId: ids['gym_bench_press']!, targetSets: 3, targetRepsMax: 8, targetWeightKg: 60),
          RoutineItemDraft(exerciseId: ids['cal_pull_up']!, targetRepsMin: 6),
        ],
      );
    });
  }

  test('la configuración guarda el descanso final, la rutina y las partes que siguen', () {
    final c = TimerConfig.defaults(TimerMethodology.emom).copyWith(
      finalRestS: 90,
      routineId: () => 'r1',
      then: [
        TimerConfig.defaults(TimerMethodology.amrap).copyWith(finalRestS: 30, routineId: () => 'r2'),
        TimerConfig.defaults(TimerMethodology.tabata),
      ],
    );
    final back = TimerConfig.fromJson(
        (jsonDecode(jsonEncode(c.toJson())) as Map).cast<String, Object?>());
    expect(back.finalRestS, 90);
    expect(back.routineId, 'r1');
    expect([for (final b in back.blocks) b.methodology],
        [TimerMethodology.emom, TimerMethodology.amrap, TimerMethodology.hiit]); // Tabata se abre como Tabata HIIT
    expect(back.then.first.finalRestS, 30);
    expect(back.then.first.routineId, 'r2');
    expect(back.blocks.first.then, isEmpty);

    // Las configuraciones guardadas antes de esta versión siguen leyéndose.
    final old = TimerConfig.fromJson({'methodology': 'emom', 'rounds': 12});
    expect(old.finalRestS, 0);
    expect(old.then, isEmpty);
    expect(old.routineId, isNull);
  });

  testWidgets(
      'cadena: EMOM con una rutina, descanso final y AMRAP; al final se confirman reps y peso',
      (tester) async {
    final clock = FakeClock();
    final db = await pumpApp(tester, phone, clock: clock);
    final routineId = await torsoA(tester, db);
    await openTimer(tester);
    await tapKey(tester, 'timer.method.emom');

    await setField(tester, 'prepare', '0');
    await setField(tester, 'interval', '30');
    await setField(tester, 'rounds', '2');
    await setField(tester, 'finalRest', '20');

    // Los ejercicios salen de la rutina, con sus objetivos.
    await tapKey(tester, 'timer.useRoutine');
    await tapKey(tester, 'timer.routine.$routineId');
    expect(find.text('Rutina: Torso A'), findsOneWidget);
    expect(find.text('Press de banca con barra'), findsOneWidget);
    expect(find.textContaining('8 reps'), findsOneWidget);

    // Segunda parte: AMRAP de 1 minuto.
    await tapKey(tester, 'chain.add');
    await tapKey(tester, 'chain.method.amrap');
    await setField(tester, 'cap', '1');
    await tapKey(tester, 'timer.partDone');
    expect(find.byKey(const Key('chain.part.0')), findsOneWidget);
    expect(find.textContaining('Parte 2 / 2 · AMRAP'), findsOneWidget);
    expect(find.textContaining('Duración total: 2:20'), findsOneWidget);

    await tester.tap(find.byKey(const Key('timer.start')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(phase(tester), 'TRABAJO');
    expect(find.textContaining('Parte 1 / 2 · EMOM'), findsOneWidget);
    expect(text(tester, 'timer.exerciseName'), 'Press de banca con barra');

    await advance(tester, clock, 30);
    expect(text(tester, 'timer.exerciseName'), 'Dominadas pronas');
    expect(text(tester, 'timer.nextLine'), 'Siguiente: Descanso final 20 s');

    await advance(tester, clock, 30);
    expect(phase(tester), 'DESCANSO FINAL');
    expect(text(tester, 'timer.nextLine'), 'Siguiente: Parte 2 / 2 · AMRAP');

    // Sin tocar nada, la siguiente parte arranca sola.
    await advance(tester, clock, 20);
    expect(phase(tester), 'TRABAJO');
    expect(find.textContaining('Parte 2 / 2 · AMRAP'), findsOneWidget);
    await tester.tap(find.byKey(const Key('timer.addRound')));
    await tester.tap(find.byKey(const Key('timer.addRound')));
    await tester.tap(find.byKey(const Key('timer.addRound')));
    await advance(tester, clock, 60);

    // Resumen: se confirman reps y peso de cada ejercicio antes de guardar.
    expect(find.text('¿Cuánto hiciste?'), findsOneWidget);
    expect(find.text('Parte 2 / 2 · AMRAP · 3 rondas'), findsOneWidget);
    expect(tester.widget<TextField>(find.byKey(const Key('review.reps.0.0'))).controller!.text, '8');
    expect(tester.widget<TextField>(find.byKey(const Key('review.weight.0.0'))).controller!.text, '60');
    await tester.enterText(find.byKey(const Key('review.reps.0.0')), '7');
    await tester.enterText(find.byKey(const Key('review.weight.0.0')), '62.5');
    await tester.enterText(find.byKey(const Key('review.reps.0.1')), '5');
    await tapKey(tester, 'timer.save');

    final session = await inApp(tester, () => db.select(db.sessions).getSingle());
    expect(session.source, SessionSource.timer);
    expect(session.routineId, routineId);
    final detail = await inApp(
        tester,
        () => ProviderScope.containerOf(tester.element(find.byType(Scaffold).first))
            .read(sessionRepositoryProvider)
            .getSession(session.id));
    final sets = [for (final e in detail!.exercises) e.sets.map((s) => (s.reps, s.weightKg)).toList()];
    // EMOM: una ventana de cada ejercicio, con lo corregido.
    expect(sets[0], [(7, 62.5)]);
    expect(sets[1], [(5, null)]);
    // El AMRAP no tenía ejercicios: no agrega nada.
    expect(sets, hasLength(2));
  });

  testWidgets('detener en la primera parte termina toda la cadena', (tester) async {
    final clock = FakeClock();
    await pumpApp(tester, phone, clock: clock);
    await openTimer(tester);
    await tapKey(tester, 'timer.method.hiit');
    await setField(tester, 'prepare', '0');
    await tapKey(tester, 'chain.add');
    await tapKey(tester, 'chain.method.emom');
    await tapKey(tester, 'timer.partDone');
    await tester.tap(find.byKey(const Key('timer.start')));
    await tester.pump();
    await advance(tester, clock, 5);
    await tester.tap(find.byKey(const Key('timer.stop')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('timer.stopConfirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('timer.save')), findsOneWidget);
    expect(find.text('Parte 1 / 2 · Tabata HIIT'), findsOneWidget);
    expect(find.textContaining('EMOM'), findsNothing);
    expect(find.byType(TimerRunScreen), findsOneWidget);
  });

  testWidgets('una cadena guardada aparece en la metodología de su primera parte', (tester) async {
    await pumpApp(tester, phone);
    final container = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
    await inApp(
        tester,
        () => container.read(timerRepositoryProvider).savePreset(
              name: 'Torso y pierna',
              config: TimerConfig.defaults(TimerMethodology.emom).copyWith(
                finalRestS: 60,
                then: [TimerConfig.defaults(TimerMethodology.amrap)],
              ),
            ));
    await openTimer(tester);
    final emomCard =
        find.ancestor(of: find.byKey(const Key('timer.method.emom')), matching: find.byType(Card));
    expect(find.descendant(of: emomCard, matching: find.text('Torso y pierna')), findsOneWidget);
    expect(find.descendant(of: emomCard, matching: find.textContaining('Cadena: EMOM → AMRAP')),
        findsOneWidget);
    final amrapCard =
        find.ancestor(of: find.byKey(const Key('timer.method.amrap')), matching: find.byType(Card));
    expect(find.descendant(of: amrapCard, matching: find.text('Torso y pierna')), findsNothing);
  });
}
