import 'package:avanzarfit/core/workout_notification.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';
import 'stage56_test.dart' show ReminderNotifier;

/// Ajustes: tema, idioma y colores en el panel, unidades con nombre completo y etiqueta
/// de Perfil.
class _Phone extends ReminderNotifier {
  @override
  bool get supportsRestAlerts => true;
}

void main() {
  Future<void> settings(WidgetTester tester) async {
    await tester.tap(find.text('Ajustes').last);
    await tester.pumpAndSettle();
  }

  testWidgets('tema, idioma y colores van juntos en el panel, en ese orden', (tester) async {
    final db = await pumpApp(tester, const Size(400, 900));
    await settings(tester);
    final y = [
      for (final k in ['settings.theme', 'settings.language', 'settings.appColors', 'settings.group.home'])
        tester.getTopLeft(find.byKey(Key(k))).dy,
    ];
    expect(y, [...y]..sort());
    // Los colores tienen su propia pantalla.
    await tapKeyIn(tester, 'settings.appColors');
    await tapKeyIn(tester, 'appColor.ocean');
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const Key('settings.appColors')), matching: find.text('Océano')), findsOneWidget);
    expect((await inApp(tester, () => db.select(db.appSettings).getSingle())).appColor, 'ocean');
  });

  testWidgets('Unidades: nombres completos', (tester) async {
    final db = await pumpApp(tester, const Size(400, 900));
    await settings(tester);
    await tapKeyIn(tester, 'settings.group.units');
    for (final t in ['Kilogramos', 'Libras', 'Kilómetros', 'Millas', '25 metros', '50 metros', 'Yardas']) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    expect(find.text('Metros'), findsNWidgets(2)); // distancia y piscina
    await inApp(tester, () => db.updateSettings(const AppSettingsCompanion(poolUnit: Value(PoolUnit.yd))));
    await tester.pumpAndSettle();
    expect(find.text('25 yardas'), findsOneWidget);
  });

  testWidgets('el aviso activo queda centrado con los interruptores', (tester) async {
    await pumpApp(tester, const Size(400, 900), overrides: [workoutNotifierProvider.overrideWithValue(_Phone())]);
    await settings(tester);
    await tapKeyIn(tester, 'settings.group.training');
    final check = tester.getCenter(find.byKey(const Key('settings.restAlert.ready')));
    final toggle = tester.getCenter(
        find.descendant(of: find.byKey(const Key('settings.rir')), matching: find.byType(Switch)));
    expect(check.dx, moreOrLessEquals(toggle.dx, epsilon: 1));
    expect(check.dy, moreOrLessEquals(tester.getCenter(find.byKey(const Key('settings.restAlert'))).dy, epsilon: 1));
    expect(tester.getSize(find.byKey(const Key('settings.restAlert.ready'))).height, 36);
  });

  for (final lang in ['es', 'en']) {
    testWidgets('Ajustes y Unidades caben en 320 px con letra grande ($lang)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final db = await pumpApp(tester, const Size(320, 640));
      await inApp(tester, () => db.updateSettings(AppSettingsCompanion(language: Value(lang))));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.settings_outlined).last);
      await tester.pumpAndSettle();
      await tapKeyIn(tester, 'settings.group.units');
      expect(tester.takeException(), isNull);
    });
  }
}
