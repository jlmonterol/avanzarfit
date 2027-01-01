import 'dart:math' as math;

import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/timer/presentation/timer_colors.dart';
import 'package:avanzarfit/features/workout/presentation/rest_timer.dart';
import 'package:avanzarfit/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 860);

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key)).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Color background(WidgetTester tester) => tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor!;

  test('5 esquemas normales y 5 de máxima visibilidad, todos legibles', () {
    expect(timerSchemes.length, 10);
    expect(timerSchemes.where((s) => s.highVisibility).length, 5);
    expect({for (final s in timerSchemes) s.id}.length, 10);
    for (final s in timerSchemes) {
      for (final b in Brightness.values) {
        for (final t in TimerTone.values) {
          final c = s.of(t, b);
          final why = '${s.id.name} ${t.name} ${b.name}';
          // El de siempre conserva sus colores tal como estaban.
          expect(contrast(c.text, c.background), greaterThanOrEqualTo(s.highVisibility ? 7 : (s.isClassic ? 3.5 : 4.5)),
              reason: why);
          expect(contrast(c.accent, c.background), greaterThanOrEqualTo(s.isClassic ? 2.4 : 4.5), reason: why);
        }
        // Trabajo y descanso no se confunden: cambia el fondo o el texto.
        final w = s.of(TimerTone.work, b), r = s.of(TimerTone.rest, b);
        expect((w.background, w.text) == (r.background, r.text), isFalse, reason: s.id.name);
      }
    }
    expect(TimerScheme.byName('otro').id, TimerSchemeId.classic);
    expect(TimerScheme.byName(null).id, TimerSchemeId.classic);
  });

  testWidgets('se elige desde Timer, se guarda y se aplica a todo', (tester) async {
    final clock = FakeClock();
    final db = await pumpApp(tester, phone, clock: clock);
    await tester.tap(find.text('Timer').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'timer.colors');
    await tapKey(tester, 'timerColors.traffic');
    expect((await inApp(tester, () => db.select(db.appSettings).getSingle())).timerColors, 'traffic');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    final scheme = TimerScheme.byName('traffic');
    Color bg(TimerTone t) => scheme.of(t, Brightness.light).background;

    // Cronómetro.
    await tapKey(tester, 'timer.stopwatch');
    expect(background(tester), bg(TimerTone.stopwatch));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Descanso: cambia con el avance; en pausa, gris.
    Future<void> advance(int s) async {
      clock.advance(Duration(seconds: s));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
    }

    await tapKey(tester, 'timer.quickRest');
    await tester.tap(find.byKey(const Key('restq.preset.60')));
    await tester.pump();
    expect(background(tester), bg(TimerTone.restHigh));
    await tester.tap(find.byKey(const Key('restq.pause')));
    await tester.pump();
    expect(background(tester), const Color(0xFF424242));
    await tester.tap(find.byKey(const Key('restq.pause')));
    await tester.pump();
    await advance(31);
    expect(background(tester), bg(TimerTone.restMedium));
    await advance(22);
    expect(background(tester), bg(TimerTone.restReady));
    await advance(10);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Temporizador por fases.
    await tapKey(tester, 'timer.method.emom');
    await tester.tap(find.byKey(const Key('timer.start')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(background(tester), bg(TimerTone.prepare));
    await advance(10);
    expect(background(tester), bg(TimerTone.work));
    expect(tester.widget<Text>(find.byKey(const Key('timer.clock'))).style!.color, const Color(0xFF000000));
    expect(tester.takeException(), isNull);
  });

  testWidgets('se ve en Ajustes y cabe en pantallas angostas', (tester) async {
    await pumpApp(tester, const Size(320, 640));
    await tester.tap(find.text('Ajustes').last);
    await tester.pumpAndSettle();
    await tapKeyIn(tester, 'settings.group.timer');
    await tester.scrollUntilVisible(find.byKey(const Key('settings.timerColors')), 200,
        scrollable: find.byType(Scrollable).first);
    await tapKey(tester, 'settings.timerColors');
    for (final s in timerSchemes) {
      await tapKey(tester, 'timerColors.${s.id.name}');
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Azul y naranja (daltonismo)'), findsOneWidget);
  });

  testWidgets('el descanso del entrenamiento usa el esquema elegido', (tester) async {
    final db = await pumpApp(tester, phone);
    await inApp(tester, () => db.updateSettings(const AppSettingsCompanion(timerColors: Value('yellowBlack'))));
    final c = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
    c.read(restTimerProvider.notifier).start(600);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: const MaterialApp(
        locale: Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Column(children: [RestTopBar(), RestBanner()])),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<Material>(find.byKey(const Key('rest.banner.high'))).color, const Color(0xFF000000));
    expect(tester.widget<Text>(find.byKey(const Key('rest.label'))).style!.color, const Color(0xFFFFEB00));
    expect(tester.takeException(), isNull);
    c.read(restTimerProvider.notifier).stop();
    await tester.pump(const Duration(milliseconds: 300));
  });

  for (final m in ['emom', 'etot']) {
    testWidgets('$m: Repetir va antes de Ejercicios y dice Trabajo / Ventana', (tester) async {
      await pumpApp(tester, const Size(400, 2000));
      await tester.tap(find.text('Timer').last);
      await tester.pumpAndSettle();
      await tapKey(tester, 'timer.method.$m');
      expect(find.text('Trabajo / Ventana'), findsOneWidget);
      double y(Finder f) => tester.getTopLeft(f).dy;
      final repeat = y(find.byKey(const Key('timer.repeat')));
      expect(repeat, greaterThan(y(find.byKey(const Key('timer.finalRest')))));
      expect(repeat, lessThan(y(find.text('Ejercicios (opcional)'))));
      expect(y(find.text('Ejercicios (opcional)')), lessThan(y(find.byKey(const Key('chain.add')))));
      // Una parte encadenada no se repite por su cuenta.
      await tapKey(tester, 'chain.add');
      await tapKey(tester, 'chain.method.amrap');
      expect(find.byKey(const Key('timer.partDone')), findsOneWidget);
      expect(find.byKey(const Key('timer.repeat')).hitTestable(), findsNothing);
    });
  }
}
