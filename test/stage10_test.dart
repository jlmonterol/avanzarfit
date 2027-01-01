import 'dart:io';

import 'package:avanzarfit/core/app_info.dart';
import 'package:avanzarfit/features/timer/domain/timer_config.dart';
import 'package:avanzarfit/data/db/enums.dart';
import 'package:avanzarfit/features/timer/presentation/timer_run_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  Future<void> advance(WidgetTester tester, FakeClock clock, int seconds) async {
    clock.advance(Duration(seconds: seconds));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
  }

  // Tamaños de teléfono acostado y parado, incluso uno pequeño.
  for (final size in const [Size(860, 400), Size(640, 360), Size(360, 640), Size(1280, 720)]) {
    testWidgets('el Timer en marcha cabe en ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
      final clock = FakeClock();
      final db = await pumpApp(tester, size, clock: clock);
      final ids = await inApp(tester,
          () async => {for (final e in await db.select(db.exercises).get()) e.builtinKey: e.id});
      final config = TimerConfig.defaults(TimerMethodology.deathBy).copyWith(
        prepareS: 5,
        rounds: 1,
        finalRestS: 30,
        exercises: [
          TimerExercise(exerciseId: ids['cal_dip']!, reps: 12, weightKg: 10),
        ],
        then: [TimerConfig.defaults(TimerMethodology.emom)],
      );
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      nav.push(MaterialPageRoute<void>(builder: (_) => TimerRunScreen(config: config)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Preparación, trabajo (con el botón principal) y descanso final.
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('timer.clock')), findsOneWidget);
      await advance(tester, clock, 5);
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('timer.exerciseName')), findsOneWidget);
      expect(find.byKey(const Key('timer.failed')), findsOneWidget);
      await advance(tester, clock, 60);
      expect(tester.takeException(), isNull);
      expect(find.text('DESCANSO FINAL'), findsOneWidget);
    });
  }

  testWidgets('Acerca de muestra los datos del desarrollador y la versión', (tester) async {
    await pumpApp(tester, const Size(400, 860));
    await tester.tap(find.text('Ajustes').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('settings.about')), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.byKey(const Key('settings.about')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings.about')));
    await tester.pumpAndSettle();

    expect(find.text('Jose Luis Montero'), findsOneWidget);
    expect(find.text('jlmonterol@outlook.com'), findsOneWidget);
    expect(find.text('Montelíbano (Córdoba) - Colombia'), findsOneWidget);
    expect(find.textContaining('github'), findsNothing);
    expect(find.text('Versión 1.2.0 · 31 de diciembre de 2026'), findsOneWidget);
    expect(find.text('31 de diciembre de 2026'), findsOneWidget);
    // La versión que se muestra es la del paquete.
    expect(File('pubspec.yaml').readAsStringSync(), contains('\nversion: ${AppInfo.version}+'));
    expect(find.textContaining('AvanzarFIT nace para quienes amamos el deporte'), findsOneWidget);
    final message = tester.widget<Text>(find.textContaining('AvanzarFIT nace')).textSpan! as TextSpan;
    expect(message.toPlainText(), isNot(contains('*')));
    expect(message.toPlainText(), contains('esos benditos formularios'));
    expect(
      [for (final s in message.children!.cast<TextSpan>()) if (s.style?.fontWeight == FontWeight.bold) s.text],
      ['AvanzarFIT', 'Lo único que te va a costar aquí es terminar la última serie.'],
    );

    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    await tester.ensureVisible(find.byKey(const Key('about.email.copy')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('about.email.copy')));
    await tester.pump();
    expect(copied, 'jlmonterol@outlook.com');
    expect(find.text('Copiado: jlmonterol@outlook.com'), findsOneWidget);
  });

  testWidgets('Historial es una pestaña de Progreso', (tester) async {
    await pumpApp(tester, const Size(400, 860));
    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('progress.history')), findsNothing);
    await tester.tap(find.byKey(const Key('progress.tab.history')));
    await tester.pumpAndSettle();
    expect(find.text('Aún no registras entrenamientos.'), findsOneWidget);
    expect(find.byKey(const Key('history.logPast')), findsOneWidget);
  });
}
