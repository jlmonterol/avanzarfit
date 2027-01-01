import 'package:avanzarfit/core/feedback.dart';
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

  Future<void> advance(WidgetTester tester, FakeClock clock, int ms) async {
    clock.advance(Duration(milliseconds: ms));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
  }

  String text(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(Key(key))).data!;

  testWidgets('tiempos enteros: preparación en segundos, el resto en minutos si son minutos', (tester) async {
    final clock = FakeClock();
    await pumpApp(tester, phone, clock: clock);
    await openTimer(tester);

    String fieldText(String key) => tester
        .widget<TextField>(find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField)))
        .controller!
        .text;
    String unit(String key) => tester
        .widget<Text>(find.descendant(of: find.byKey(Key('$key.unit')), matching: find.byType(Text)))
        .data!;

    // EMOM: preparación 10 seg, ventana 1 min, descanso final 0 min.
    await tapKey(tester, 'timer.method.emom');
    expect((fieldText('timer.prepare'), unit('timer.prepare')), ('10', 'seg'));
    expect((fieldText('timer.interval'), unit('timer.interval')), ('1', 'min'));
    expect((fieldText('timer.finalRest'), unit('timer.finalRest')), ('0', 'min'));
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();

    // Tabata HIIT: preparación 10 seg, trabajo 20 seg, descanso 10 seg.
    await tapKey(tester, 'timer.method.hiit');
    expect((fieldText('timer.prepare'), unit('timer.prepare')), ('10', 'seg'));
    expect((fieldText('timer.work'), unit('timer.work')), ('20', 'seg'));
    expect((fieldText('timer.rest'), unit('timer.rest')), ('10', 'seg'));

    final prepare = find.descendant(of: find.byKey(const Key('timer.prepare')), matching: find.byType(TextField));
    await tester.enterText(prepare, '0');
    // Cambiar la unidad no convierte: 10 seg de descanso pasan a 10 min.
    final restUnit = find.byKey(const Key('timer.rest.unit'));
    await tester.ensureVisible(restUnit);
    await tester.pumpAndSettle();
    await tester.tap(restUnit);
    await tester.pump();
    expect((fieldText('timer.rest'), unit('timer.rest')), ('10', 'min'));
    // Solo enteros: la coma no se puede escribir.
    final rest = find.descendant(of: find.byKey(const Key('timer.rest')), matching: find.byType(TextField));
    await tester.enterText(rest, '1,5');
    await tester.pump();
    expect(fieldText('timer.rest'), '15');
    await tester.enterText(rest, '1');
    await tester.pump();
    // 8 × 20 s de trabajo + 7 × 60 s de descanso = 9:40.
    expect(find.textContaining('9:40'), findsOneWidget);

    await tester.tap(find.byKey(const Key('timer.start')));
    await tester.pump();
    await advance(tester, clock, 20000);
    expect(text(tester, 'timer.phase'), 'DESCANSO');
    expect(text(tester, 'timer.clock'), '1:00');
  });

  testWidgets('el AMRAP muestra su duración en minutos', (tester) async {
    await pumpApp(tester, phone);
    await openTimer(tester);
    await tapKey(tester, 'timer.method.amrap');
    final cap = tester.widget<TextField>(
        find.descendant(of: find.byKey(const Key('timer.cap')), matching: find.byType(TextField)));
    expect(cap.controller!.text, '12');
    expect(find.descendant(of: find.byKey(const Key('timer.cap.unit')), matching: find.text('min')),
        findsOneWidget);
  });

  testWidgets('cronómetro: cuenta, marca vueltas, pausa y reinicia', (tester) async {
    final clock = FakeClock();
    await pumpApp(tester, phone, clock: clock);
    await openTimer(tester);
    await tapKey(tester, 'timer.stopwatch');
    expect(text(tester, 'sw.clock'), '0:00.0');

    await tester.tap(find.byKey(const Key('sw.toggle')));
    await advance(tester, clock, 65300);
    expect(text(tester, 'sw.clock'), '1:05.3');
    await tester.tap(find.byKey(const Key('sw.lap')));
    await advance(tester, clock, 10000);
    await tester.tap(find.byKey(const Key('sw.lap')));
    await tester.pump();
    expect(find.text('Vuelta 1'), findsOneWidget);
    expect(find.text('Vuelta 2'), findsOneWidget);
    expect(find.text('0:10.0'), findsOneWidget); // la segunda vuelta

    await tester.tap(find.byKey(const Key('sw.toggle')));
    await advance(tester, clock, 30000);
    expect(text(tester, 'sw.clock'), '1:15.3');
    await tester.tap(find.byKey(const Key('sw.reset')));
    await tester.pump();
    expect(text(tester, 'sw.clock'), '0:00.0');
    expect(find.text('Vuelta 1'), findsNothing);
  });

  testWidgets('descanso: un toque empieza, suena al final y se repite', (tester) async {
    final clock = FakeClock();
    final feedback = SilentFeedback();
    await pumpApp(tester, phone, clock: clock, feedback: feedback);
    await openTimer(tester);
    await tapKey(tester, 'timer.quickRest');
    expect(find.text('¿Cuánto vas a descansar?'), findsOneWidget);

    await tester.tap(find.byKey(const Key('restq.preset.120')));
    await tester.pump();
    expect(text(tester, 'restq.clock'), '2:00');
    await advance(tester, clock, 117500);
    expect(text(tester, 'restq.clock'), '0:03');
    expect(feedback.played, contains(Cue.tick));
    expect(feedback.wakeRequests, 1, reason: 'pantalla encendida mientras corre');

    await advance(tester, clock, 3000);
    expect(text(tester, 'restq.phase'), '¡A ENTRENAR!');
    expect(feedback.played.last, Cue.finish);

    // Repetir el mismo descanso, sumarle 30 s y cancelarlo.
    await tester.tap(find.byKey(const Key('restq.repeat')));
    await tester.pump();
    expect(text(tester, 'restq.clock'), '2:00');
    await tester.tap(find.byKey(const Key('restq.add30')));
    await tester.pump();
    expect(text(tester, 'restq.clock'), '2:30');
    await tester.tap(find.byKey(const Key('restq.pause')));
    await advance(tester, clock, 60000);
    expect(text(tester, 'restq.clock'), '2:30');
    await tester.tap(find.byKey(const Key('restq.stop')));
    await tester.pumpAndSettle();

    // Otro tiempo, escrito en minutos.
    await tapKey(tester, 'restq.custom');
    await tester.enterText(find.byKey(const Key('rest.custom')), '4');
    await tester.tap(find.text('min').last);
    await tester.pump();
    await tapKey(tester, 'rest.ok');
    expect(text(tester, 'restq.clock'), '4:00');
    await tester.tap(find.byKey(const Key('restq.stop')));
    await tester.pumpAndSettle();
  });

  for (final size in const [Size(860, 400), Size(640, 360)]) {
    testWidgets('cronómetro y descanso caben acostados en ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
      final clock = FakeClock();
      await pumpApp(tester, size, clock: clock);
      await openTimer(tester);
      await tapKey(tester, 'timer.stopwatch');
      await tester.tap(find.byKey(const Key('sw.toggle')));
      for (var i = 0; i < 6; i++) {
        await advance(tester, clock, 5000);
        await tester.tap(find.byKey(const Key('sw.lap')));
      }
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const Key('sw.toggle')));
      await tester.tap(find.byTooltip('Atrás'));
      await tester.pumpAndSettle();

      await tapKey(tester, 'timer.quickRest');
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const Key('restq.preset.60')));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await advance(tester, clock, 60000);
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('restq.repeat')), findsOneWidget);
    });
  }
}
