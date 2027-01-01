import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/routines/data/routine_presets.dart';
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

  test('hay 20 programas preestablecidos repartidos en las 6 disciplinas', () {
    expect(routinePresets, hasLength(20));
    final disciplines = {for (final p in routinePresets) p.discipline};
    expect(disciplines, Discipline.values.toSet());
    final keys = [for (final p in routinePresets) p.key];
    expect(keys.toSet().length, keys.length);
  });

  testWidgets('filtro por disciplina en Rutinas preestablecidas y alta de Running y Calistenia', (tester) async {
    final db = await pumpApp(tester, phone);
    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'routines.presets');

    // Filtra por Running y muestra los 4 programas (Novato, Intermedio, Avanzado y Fuerza).
    await tapKey(tester, 'presets.discipline.running');
    expect(find.byKey(const Key('preset.run_novice')), findsOneWidget);
    expect(find.byKey(const Key('preset.run_intermediate')), findsOneWidget);
    expect(find.byKey(const Key('preset.run_advanced')), findsOneWidget);
    expect(find.byKey(const Key('preset.run_strength')), findsOneWidget);
    expect(find.byKey(const Key('preset.ppl')), findsNothing);

    // Agregar Running Novato guarda tiempos y distancia en routine_items y crea su división.
    await tapKey(tester, 'preset.run_novice');
    expect(find.text('24 min'), findsOneWidget);
    await tapKey(tester, 'preset.add.run_novice');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    var routines = await inApp(tester, () => db.select(db.routines).get());
    expect(routines.map((r) => r.name).toSet(),
        {'Running 0-5K · Día 1', 'Running 0-5K · Día 2', 'Running 0-5K · Día 3'});
    final items = await inApp(tester, () => db.select(db.routineItems).get());
    expect(items.any((i) => i.targetDurationS == 24 * 60), isTrue);
    expect(items.any((i) => i.targetDistanceM == 4000 && i.targetDurationS == 30 * 60), isTrue);

    // Filtra por Calistenia y agrega Calistenia Novato.
    await tapKey(tester, 'routines.fab');
    await tapKey(tester, 'create.presets');
    await tapKey(tester, 'presets.discipline.calisthenics');
    expect(find.byKey(const Key('preset.cal_novice')), findsOneWidget);
    expect(find.byKey(const Key('preset.cal_intermediate')), findsOneWidget);
    expect(find.byKey(const Key('preset.cal_advanced')), findsOneWidget);
    await tapKey(tester, 'preset.cal_novice');
    await tapKey(tester, 'preset.add.cal_novice');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    routines = await inApp(tester, () => db.select(db.routines).get());
    expect(routines.map((r) => r.name), containsAll(['Calistenia Novato A', 'Calistenia Novato B']));
  });

  for (final size in const [Size(320, 568), Size(1280, 800)]) {
    testWidgets('Rutinas preestablecidas cabe con letra grande en ${size.width.round()} px en inglés',
        (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final db = await pumpApp(tester, size);
      await inApp(tester,
          () => db.customUpdate("UPDATE app_settings SET language = 'en'", updates: {db.appSettings}));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Routines').last);
      await tester.pumpAndSettle();
      await tapKey(tester, 'routines.presets');
      await tapKey(tester, 'presets.discipline.bands');
      await tapKey(tester, 'preset.bands_full_body');
      expect(find.text('Bands: Home & Travel Full Body'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
