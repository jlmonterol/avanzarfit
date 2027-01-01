import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:avanzarfit/data/backup/backup_service.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/tools/data/food_log_repository.dart';
import 'package:avanzarfit/features/tools/domain/ffmi.dart';
import 'package:avanzarfit/features/tools/domain/food_log.dart';
import 'package:avanzarfit/features/tools/domain/nutrition.dart';
import 'package:avanzarfit/features/tools/presentation/energy_screen.dart' show EnergyInputs;
import 'package:avanzarfit/features/tools/presentation/food_widgets.dart';
import 'package:avanzarfit/core/photos/photo_store.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Registro de comida (dos vistas, agregar, alimento propio, semana,
/// compartir) y calculadora FFMI.
void main() {
  const energy = EnergyInputs(male: true, age: 30, heightCm: 175, weightKg: 80, activity: 2);
  final energyJson = jsonEncode(energy.toJson());

  FoodPortion portion(String name, double kcal, double protein, {double grams = 100}) => (
        ref: FoodRef(customAsFood(
            name: name, portionName: 'porción', portionGrams: grams, perPortion: FoodMacros(kcal, protein, 10, 5))),
        name: name,
        qty: 1,
        measure: Measure('porción', 'porción', grams),
      );

  Future<void> openFood(WidgetTester tester) async {
    await tapKeyIn(tester, 'home.food');
    expect(find.byKey(const Key('food.list')), findsOneWidget);
  }

  group('cálculos', () {
    test('día, promedio y etiqueta', () {
      expect(dayKey(DateTime(2026, 3, 7)), '2026-03-07');
      expect(dayKey(addDays(DateTime(2026, 12, 31), 1)), '2027-01-01');
      expect(dailyMean(const []), isNull);
      final m = dailyMean(const [FoodMacros(2000, 100, 200, 50), FoodMacros(2400, 140, 240, 70)])!;
      expect((m.days, m.mean.kcal, m.mean.protein), (2, 2200.0, 120.0));
      expect(labelMatches(const FoodMacros(189, 6, 30, 5)), isTrue);
      expect(labelMatches(const FoodMacros(389, 6, 30, 5)), isFalse);
      // Un alimento propio da lo de su etiqueta al anotar una porción.
      final f = FoodRef(customAsFood(
          name: 'Arepa', portionName: '1 unidad', portionGrams: 80, perPortion: const FoodMacros(189, 6, 30, 5)));
      expect(f.of(80).kcal, closeTo(189, 1e-9));
      expect(f.of(160).protein, closeTo(12, 1e-9));
    });

    test('gasto real: lo que se comió menos el cambio de peso', () {
      final today = DateTime(2026, 12, 21);
      final from = addDays(today, -28);
      final kcal = {for (var i = 0; i < 28; i++) dayKey(addDays(from, i)): 2300.0};
      // Baja 1 kg en 28 días: gasta 2300 + 7700 / 28 = 2575.
      final weights = [
        for (var i = 0; i <= 28; i += 7) (date: addDays(from, i), kg: 80 - i / 28),
      ];
      final e = estimateExpenditure(kcal, weights, today);
      expect(e.kcal, closeTo(2575, 0.01));
      expect(e.kgChange, closeTo(-1, 1e-9));
      // Hoy no cuenta: va a medias.
      final withToday = estimateExpenditure({...kcal, dayKey(today): 100}, weights, today);
      expect(withToday.kcal, closeTo(2575, 0.01));
      // Sin datos suficientes no se inventa un resultado.
      final few = estimateExpenditure(Map.fromEntries(kcal.entries.take(19)), weights, today);
      expect((few.kcal, few.loggedDays, few.weighIns), (null, 19, 5));
      expect(estimateExpenditure(kcal, weights.take(3).toList(), today).kcal, isNull);
      final close = [for (var i = 20; i < 25; i++) (date: addDays(from, i), kg: 80.0)];
      expect(estimateExpenditure(kcal, close, today).kcal, isNull);
      // Un pesaje mal escrito daría un gasto imposible.
      final wrong = [...weights.take(4), (date: today, kg: 8.0)];
      expect(estimateExpenditure(kcal, wrong, today).kcal, isNull);
    });

    test('FFMI con margen y distancia a la referencia', () {
      final r = ffmiResult(weightKg: 80, heightCm: 175, fatPct: 15, sex: Sex.male)!;
      expect(r.value, closeTo(22.52, 0.01));
      expect(r.low, closeTo(20.85, 0.01));
      expect(r.high, closeTo(24.19, 0.01));
      expect(r.leanKg, closeTo(68, 1e-9));
      expect(r.toReferenceKg, closeTo(7.6, 0.01));
      // Al sumar esa masa magra se llega justo a 25.
      final there = ffmiResult(
          weightKg: (68 + r.toReferenceKg) / 0.85, heightCm: 175, fatPct: 15, sex: Sex.male)!;
      expect(there.value, closeTo(25, 1e-9));
      expect(there.toReferenceKg, closeTo(0, 1e-9));
      // En mujeres no se ajusta por estatura.
      final w = ffmiResult(weightKg: 60, heightCm: 160, fatPct: 25, sex: Sex.female)!;
      expect(w.value, closeTo(45 / 2.56, 1e-9));
      expect(ffmiResult(weightKg: 80, heightCm: 17, fatPct: 15, sex: Sex.male), isNull);
      expect(ffmiResult(weightKg: 80, heightCm: 175, fatPct: 0, sex: Sex.male), isNull);
    });

    test('meta del día', () {
      final g = dayGoal(energyJson)!;
      expect(g.kcal, closeTo(g.protein * 4 + g.carbs * 4 + g.fat * 9, 1));
      expect(dayGoal(null), isNull);
      expect(dayGoal('{malo'), isNull);
    });
  });

  test('recientes, frecuentes, deshacer y copia de seguridad', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = FoodLogRepository(db);
    await repo.add('2026-12-20', MealTime.dinner, [portion('Huevo', 155, 13), portion('Arroz', 234, 4)]);
    final ids = await repo.add('2026-12-21', MealTime.dinner, [portion('Huevo', 78, 6.5, grams: 50)]);
    final latest = await repo.watchLatest().first;
    expect(recentFoods(latest).map((e) => e.name), ['Huevo', 'Arroz']);
    expect(recentFoods(latest).first.kcal, 78);
    expect(frequentFoods(latest).map((e) => e.name), ['Huevo']);
    await repo.delete(ids);
    expect(await repo.watchRange('2026-12-21', '2026-12-21').first, isEmpty);

    // Corregir un alimento propio no cambia lo ya anotado.
    final own = await repo.saveCustom(
        name: ' Arepa ', portionName: '1 unidad', portionGrams: 80, perPortion: const FoodMacros(189, 6, 30, 5));
    expect(own.name, 'Arepa');
    await repo.add('2026-12-21', MealTime.breakfast,
        [(ref: own.asRef, name: own.name, qty: 2, measure: own.asRef.food.portions.single)]);
    await repo.saveCustom(
        id: own.id, name: 'Arepa', portionName: '1 unidad', portionGrams: 80, perPortion: const FoodMacros(250, 6, 30, 5));
    expect((await repo.watchRange('2026-12-21', '2026-12-21').first).single.kcal, closeTo(378, 1e-9));

    final json = await BackupService(db, MemoryPhotoStore()).exportJson();
    final other = AppDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    final backup = BackupService(other, MemoryPhotoStore());
    for (final mode in ImportMode.values) {
      await backup.import(backup.parse(json), mode);
      expect((await other.select(other.foodEntries).get()).length, 3);
      expect((await other.select(other.customFoods).get()).single.kcal, 250);
    }
  });

  testWidgets('agregar con el buscador, cambiar de vista, corregir y deshacer', (tester) async {
    final db = await pumpApp(tester, const Size(400, 900), clock: FakeClock());
    await inApp(tester, () => db.updateSettings(AppSettingsCompanion(energyJson: Value(energyJson))));
    await openFood(tester);
    expect(find.byKey(const Key('food.bars')), findsOneWidget);
    expect(find.text('Media tarde'), findsNothing);

    await tapKeyIn(tester, 'food.add.dinner');
    await tester.enterText(find.byKey(const Key('food.search')), 'huevo cocido');
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byKey(const Key('food.results')), matching: find.byType(ListTile)).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('food.qty')), '0');
    await tester.pump();
    expect(tester.widget<FilledButton>(find.byKey(const Key('food.save'))).onPressed, isNull);
    await tester.enterText(find.byKey(const Key('food.qty')), '2');
    await tester.pump();
    await tapKeyIn(tester, 'food.save');
    var e = (await inApp(tester, () => db.select(db.foodEntries).get())).single;
    expect((e.day, e.meal, e.qty), ('2026-12-21', MealTime.dinner, 2.0));
    expect(e.kcal, greaterThan(50));
    await tapKeyIn(tester, 'food.done');
    expect(find.byKey(Key('food.item.${e.name}')), findsOneWidget);

    // Que se vaya el aviso, que tapa el final de la lista.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // La vista elegida se recuerda.
    await tester.tap(find.text('Resumen'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('food.rings')), findsOneWidget);
    expect((await inApp(tester, () => db.select(db.appSettings).getSingle())).foodSummaryView, isTrue);
    expect(find.byKey(Key('food.item.${e.name}')), findsNothing);
    await tapKeyIn(tester, 'food.row.dinner');
    await tapKeyIn(tester, 'food.item.${e.name}');
    await tester.enterText(find.byKey(const Key('food.qty')), '3');
    await tester.pump();
    await tapKeyIn(tester, 'food.save');
    final edited = (await inApp(tester, () => db.select(db.foodEntries).get())).single;
    expect((edited.qty, edited.id), (3.0, e.id));
    expect(edited.kcal, closeTo(e.kcal * 1.5, 1e-6));

    await tapKeyIn(tester, 'food.item.${e.name}');
    await tapKeyIn(tester, 'food.delete');
    expect(await inApp(tester, () => db.select(db.foodEntries).get()), isEmpty);
    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    expect((await inApp(tester, () => db.select(db.foodEntries).get())).single.id, e.id);
  });

  testWidgets('repetir lo de ayer, recientes y un toque', (tester) async {
    final db = await pumpApp(tester, const Size(400, 900), clock: FakeClock());
    final repo = FoodLogRepository(db);
    await inApp(tester, () => repo.add('2026-12-20', MealTime.dinner, [portion('Sopa', 200, 9), portion('Pan', 90, 3)]));
    await openFood(tester);
    await tapKeyIn(tester, 'food.add.dinner');
    await tapKeyIn(tester, 'food.repeat');
    Future<List<String>> today() async =>
        [for (final e in await inApp(tester, () => db.select(db.foodEntries).get())) if (e.day == '2026-12-21') e.name];
    expect(await today(), ['Sopa', 'Pan']);
    await tapKeyIn(tester, 'food.recent.add.Pan');
    expect(await today(), ['Sopa', 'Pan', 'Pan']);
    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    expect(await today(), ['Sopa', 'Pan']);
    await tapKeyIn(tester, 'food.done');
    await tester.tap(find.text('Resumen'));
    await tester.pumpAndSettle();
    // A las 18:00 toca la cena.
    await tapKeyIn(tester, 'food.quick.Sopa');
    expect(await today(), ['Sopa', 'Pan', 'Sopa']);
  });

  testWidgets('alimento propio: avisa si no cuadra y queda listo para anotar', (tester) async {
    final db = await pumpApp(tester, const Size(400, 900), clock: FakeClock());
    await openFood(tester);
    await tapKeyIn(tester, 'food.add.breakfast');
    await tester.tap(find.text('Propios'));
    await tester.pumpAndSettle();
    await tapKeyIn(tester, 'food.create');
    Future<void> fill(String key, String text) => tester.enterText(find.byKey(Key('food.own.$key')), text);
    await tapKeyIn(tester, 'food.own.save');
    expect(await inApp(tester, () => db.select(db.customFoods).get()), isEmpty);
    await fill('name', 'Arepa de queso');
    await fill('portion', '1 unidad');
    await fill('grams', '80');
    await fill('kcal', '389');
    await fill('protein', '6');
    await fill('carbs', '30');
    await fill('fat', '5');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('food.own.warning')), findsOneWidget);
    await fill('kcal', '189');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('food.own.ok')), findsOneWidget);
    await tapKeyIn(tester, 'food.own.save');
    await tapKeyIn(tester, 'food.save');
    final e = (await inApp(tester, () => db.select(db.foodEntries).get())).single;
    expect((e.name, e.meal, e.kcal.round()), ('Arepa de queso', MealTime.breakfast, 189));
    expect(find.text('Arepa de queso'), findsWidgets);
  });

  testWidgets('la semana estima el gasto real y se comparte en imagen y Excel', (tester) async {
    final files = FakeFileIo();
    final db = await pumpApp(tester, const Size(400, 900), clock: FakeClock(), files: files);
    final repo = FoodLogRepository(db);
    final profile = ProfileRepository(db);
    final today = DateTime(2026, 12, 21);
    await inApp(tester, () async {
      await db.updateSettings(AppSettingsCompanion(energyJson: Value(energyJson)));
      for (var i = 28; i >= 0; i--) {
        await repo.add(dayKey(addDays(today, -i)), MealTime.lunch, [portion('Bandeja', 2300, 120)]);
        if (i % 7 == 0) await profile.addBodyWeight(addDays(today, -i), 79 + i / 28);
      }
    });
    await openFood(tester);
    await tapKeyIn(tester, 'food.week');
    expect(find.text('2.300 kcal al día'), findsOneWidget);
    expect(find.textContaining('Promedio de 6 días anotados'), findsOneWidget);
    // 2300 + 7700 / 28 = 2575, de 10 en 10.
    expect(find.text('Gastas unas 2.580 kcal al día'), findsOneWidget);
    await tapKeyIn(tester, 'food.week.4');
    expect(find.textContaining('19 dic'), findsOneWidget);

    await tapKeyIn(tester, 'food.share');
    await tester.tap(find.text('7 días'));
    await tester.pumpAndSettle();
    await tapKeyIn(tester, 'food.share.xlsx');
    final xlsx = files.saved['comida_2026-12-13_2026-12-19.xlsx']!;
    final detail = utf8.decode(ZipDecoder().decodeBytes(xlsx).findFile('xl/worksheets/sheet2.xml')!.content);
    expect('Bandeja'.allMatches(detail).length, 7);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('food.share.png')));
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('food.share.png')));
      for (var i = 0; i < 100 && files.saved.length < 2; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
    expect(files.saved['comida_2026-12-13_2026-12-19.png']!.sublist(1, 4), utf8.encode('PNG'));
    expect(hasReportLogo(files.saved['comida_2026-12-13_2026-12-19.png']!), isTrue);
  });

  testWidgets('Inicio muestra la comida y se puede quitar', (tester) async {
    final db = await pumpApp(tester, const Size(400, 900), clock: FakeClock());
    expect(find.text('Anota lo que comes hoy'), findsOneWidget);
    await openFood(tester);
    await tapKeyIn(tester, 'food.menu');
    await tapKeyIn(tester, 'food.onHome');
    expect((await inApp(tester, () => db.select(db.appSettings).getSingle())).homeParts, isNot(contains('food')));
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home.food')), findsNothing);
  });

  testWidgets('FFMI: toma los datos del perfil y dibuja la evolución', (tester) async {
    final db = await pumpApp(tester, const Size(400, 900), clock: FakeClock());
    final profile = ProfileRepository(db);
    await inApp(tester, () async {
      await profile.saveProfile(
          firstName: 'Camila', lastName: '', heightCm: 175, sex: Sex.male, disciplines: {Discipline.gym});
      await profile.addBodyWeight(DateTime(2026, 6, 1), 78, bodyFatPct: 17);
    });
    await tapKeyIn(tester, 'home.tools');
    await tapKeyIn(tester, 'tools.ffmi');
    expect(find.byKey(const Key('ffmi.noChart')), findsOneWidget);
    await inApp(tester, () => profile.addBodyWeight(DateTime(2026, 12, 1), 80, bodyFatPct: 15));
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await tapKeyIn(tester, 'tools.ffmi');
    expect(find.textContaining('22,5', findRichText: true), findsWidgets);
    expect(tester.widget<Text>(find.byKey(const Key('ffmi.lean'))).data, '68 kg');
    expect(tester.widget<Text>(find.byKey(const Key('ffmi.toReference'))).data, '7,6 kg');
    expect(find.textContaining('entre 20,8 y 24,2'), findsOneWidget);
    expect(find.byKey(const Key('ffmi.chart')), findsOneWidget);
    expect(find.textContaining('+1,1 desde'), findsOneWidget);
    await tapKeyIn(tester, 'ffmi.change');
    await tester.enterText(find.byKey(const Key('ffmi.fat')), '');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ffmi.missing')), findsOneWidget);
  });

  for (final width in [320.0, 1200.0]) {
    testWidgets('sin desbordes a $width con letra grande', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final db = await pumpApp(tester, Size(width, 800), clock: FakeClock());
      final repo = FoodLogRepository(db);
      await inApp(tester, () async {
        await db.updateSettings(AppSettingsCompanion(energyJson: Value(energyJson)));
        await repo.add('2026-12-20', MealTime.lunch, [portion('Pechuga de pollo asada sin piel', 248, 46)]);
        await repo.add('2026-12-21', MealTime.lunch, [portion('Pechuga de pollo asada sin piel', 248, 46)]);
        await repo.saveCustom(
            name: 'Arepa', portionName: '1 unidad', portionGrams: 80, perPortion: const FoodMacros(189, 6, 30, 5));
        await ProfileRepository(db).addBodyWeight(DateTime(2026, 12, 1), 80, bodyFatPct: 15);
      });
      await openFood(tester);
      await tester.tap(find.text('Resumen'));
      await tester.pumpAndSettle();
      await tapKeyIn(tester, 'food.row.lunch');
      await tapKeyIn(tester, 'food.item.Pechuga de pollo asada sin piel');
      await tapKeyIn(tester, 'food.save');
      await tapKeyIn(tester, 'food.add.lunch');
      await tester.tap(find.text('Propios'));
      await tester.pumpAndSettle();
      await tapKeyIn(tester, 'food.own.edit.Arepa');
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
      await tapKeyIn(tester, 'food.done');
      await tapKeyIn(tester, 'food.week');
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
      await tapKeyIn(tester, 'food.share');
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
      await tapKeyIn(tester, 'home.tools');
      await tapKeyIn(tester, 'tools.ffmi');
      await tester.enterText(find.byKey(const Key('ffmi.height')), '175');
      await tester.tap(find.text('Hombre'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('ffmi.scale')), findsOneWidget);
    });
  }
}
