import 'package:avanzarfit/features/timer/presentation/timer_run_screen.dart';
import 'package:avanzarfit/core/feedback.dart';
import 'package:avanzarfit/features/catalog/presentation/exercise_picker_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 860);

void main() {
  Future<void> openMethod(WidgetTester tester, String name) async {
    await tester.tap(find.text('Timer').last);
    await tester.pumpAndSettle();
    final item = find.byKey(Key('timer.method.$name'));
    await tester.ensureVisible(item);
    await tester.tap(item);
    await tester.pumpAndSettle();
  }

  Future<void> setField(WidgetTester tester, String key, String value) async {
    // Los tiempos empiezan en minutos: las pruebas los escriben en segundos.
    final unit = find.byKey(Key('timer.$key.unit'));
    if (unit.evaluate().isNotEmpty &&
        find.descendant(of: unit.last, matching: find.text('min')).evaluate().isNotEmpty) {
      await tester.ensureVisible(unit.last);
      await tester.tap(unit.last);
      await tester.pump();
    }
    final f = find.descendant(of: find.byKey(Key('timer.$key')), matching: find.byType(TextField));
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
  String clockText(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('timer.clock'))).data!;

  testWidgets('Tabata corto con un ejercicio: fases, sonidos y guardado como sesión', (tester) async {
    final clock = FakeClock();
    final feedback = SilentFeedback();
    await pumpApp(tester, phone, clock: clock, feedback: feedback);
    await openMethod(tester, 'hiit');

    await setField(tester, 'prepare', '0');
    await setField(tester, 'work', '5');
    await setField(tester, 'rest', '3');
    await setField(tester, 'rounds', '2');
    expect(find.textContaining('Duración total: 0:13'), findsOneWidget);

    // Ejercicio: burpees, 10 repeticiones.
    await tester.ensureVisible(find.byKey(const Key('timer.addExercise')));
    await tester.tap(find.byKey(const Key('timer.addExercise')));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.descendant(of: find.byType(ExercisePickerScreen), matching: find.byType(TextField)),
        'burpees');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Burpees'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Burpees'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('timerEx.reps')), '10');
    await tester.tap(find.byKey(const Key('timerEx.save')));
    await tester.pumpAndSettle();
    expect(find.text('10 reps'), findsOneWidget);

    await tester.tap(find.byKey(const Key('timer.start')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(phase(tester), 'TRABAJO');
    expect(clockText(tester), '0:05');
    // El nombre va grande y aparte de las repeticiones.
    expect(tester.widget<Text>(find.byKey(const Key('timer.exerciseName'))).data, 'Burpees');
    expect(find.descendant(of: find.byType(TimerRunScreen), matching: find.text('10 reps')),
        findsOneWidget);
    expect(feedback.wakeRequests, 1, reason: 'pantalla encendida mientras corre');

    await advance(tester, clock, 3);
    expect(clockText(tester), '0:02');
    expect(feedback.played, contains(Cue.tick));

    await advance(tester, clock, 2);
    expect(phase(tester), 'DESCANSO');
    expect(feedback.played.last, Cue.phase);

    await advance(tester, clock, 3);
    expect(phase(tester), 'TRABAJO');
    await advance(tester, clock, 5);
    expect(find.text('¡Terminado!'), findsWidgets);
    expect(find.text('Tiempo: 0:13'), findsOneWidget);
    expect(feedback.played.last, Cue.finish);

    await tester.tap(find.byKey(const Key('timer.save')));
    await tester.pumpAndSettle();
    // Se abre la sesión guardada para corregirla: 2 series de 10.
    expect(find.text('Tabata HIIT'), findsOneWidget);
    expect(find.text('Burpees'), findsOneWidget);
    expect(find.widgetWithText(TextField, '10'), findsNWidgets(2));
    expect(feedback.wakeRequests, 0, reason: 'al salir se libera la pantalla');
  });

  testWidgets('guardar una configuración y verla dentro de su metodología', (tester) async {
    await pumpApp(tester, phone);
    await openMethod(tester, 'emom');
    await setField(tester, 'rounds', '12');
    await tester.tap(find.byKey(const Key('timer.savePreset')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('preset.name')), 'EMOM 12');
    await tester.tap(find.byKey(const Key('preset.save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    expect(find.text('Guardados'), findsNothing);
    final emomCard = find.ancestor(
        of: find.byKey(const Key('timer.method.emom')), matching: find.byType(Card));
    expect(find.descendant(of: emomCard, matching: find.text('EMOM 12')), findsOneWidget);
    expect(find.descendant(of: emomCard, matching: find.text('Duración total: 12:10')),
        findsOneWidget);
  });

  testWidgets('AMRAP: sumar rondas, detener y descartar', (tester) async {
    final clock = FakeClock();
    await pumpApp(tester, phone, clock: clock);
    await openMethod(tester, 'amrap');
    await setField(tester, 'prepare', '0');
    await tester.tap(find.byKey(const Key('timer.start')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(clockText(tester), '12:00');

    await advance(tester, clock, 90);
    expect(clockText(tester), '10:30');
    await tester.tap(find.byKey(const Key('timer.addRound')));
    await tester.tap(find.byKey(const Key('timer.addRound')));
    await tester.pump();
    expect(find.textContaining('2 rondas'), findsOneWidget);

    // Pausar congela el reloj.
    await tester.tap(find.byKey(const Key('timer.pause')));
    await advance(tester, clock, 30);
    expect(clockText(tester), '10:30');
    expect(phase(tester), 'EN PAUSA');

    await tester.tap(find.byKey(const Key('timer.stop')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('timer.stopConfirm')));
    await tester.pumpAndSettle();
    expect(find.text('AMRAP · 2 rondas'), findsOneWidget);
    await tester.tap(find.byKey(const Key('timer.discard')));
    await tester.pumpAndSettle();
    expect(find.text('AMRAP'), findsOneWidget); // de vuelta en la configuración
  });

  testWidgets('EMOM: al terminar el tiempo queda congelado, descuenta pausas y guarda la duración exacta',
      (tester) async {
    final clock = FakeClock();
    final feedback = SilentFeedback();
    final db = await pumpApp(tester, phone, clock: clock, feedback: feedback);
    await openMethod(tester, 'emom');

    await setField(tester, 'prepare', '10');
    await setField(tester, 'interval', '60');
    await setField(tester, 'rounds', '2');

    await tester.tap(find.byKey(const Key('timer.start')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(feedback.wakeRequests, 1);

    // Avanza preparación (10 s) + 30 s del minuto 1, pausa 45 s y reanuda.
    await advance(tester, clock, 40);
    await tester.tap(find.byKey(const Key('timer.pause')));
    await advance(tester, clock, 45);
    await tester.tap(find.byKey(const Key('timer.pause')));

    // Completa los 90 s restantes del EMOM (total activo = 2:10 = 130 s).
    await advance(tester, clock, 90);
    expect(find.text('¡Terminado!'), findsWidgets);
    expect(find.text('Tiempo: 2:10'), findsOneWidget);
    expect(feedback.wakeRequests, 0, reason: 'libera pantalla apenas termina el Timer');

    // Aunque pasen 5 minutos en la pantalla de resumen, el tiempo NO sigue corriendo.
    await advance(tester, clock, 300);
    expect(find.text('Tiempo: 2:10'), findsOneWidget);

    await tester.tap(find.byKey(const Key('timer.save')));
    await tester.pumpAndSettle();
    final session = await inApp(tester, () => db.select(db.sessions).getSingle());
    expect(session.endedAt!.difference(session.startedAt).inSeconds, 130);
  });
}
