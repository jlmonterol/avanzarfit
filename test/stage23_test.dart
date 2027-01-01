import 'dart:convert';

import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/tools/presentation/energy_screen.dart';
import 'package:drift/drift.dart' show Value;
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

  Future<void> openNutrition(WidgetTester tester) async {
    await tester.scrollUntilVisible(find.byKey(const Key('home.tools')), 200,
        scrollable: find.byType(Scrollable).first);
    await tapKey(tester, 'home.tools');
    await tapKey(tester, 'tools.nutrition');
    await tester.pumpAndSettle();
  }

  Future<void> pick(WidgetTester tester, String search, int id) async {
    await tester.enterText(find.byKey(const Key('nutri.search')), search);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('nutri.food.$id')));
    await tester.pumpAndSettle();
  }

  String text(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(Key(key))).data!;

  testWidgets('porción, plato, plato saludable y el plato se conserva', (tester) async {
    final db = await pumpApp(tester, phone);
    await openNutrition(tester);
    expect(find.byKey(const Key('nutri.choose')), findsOneWidget);
    expect(find.byKey(const Key('nutri.empty')), findsOneWidget);
    expect(find.byKey(const Key('nutri.checkEmpty')), findsOneWidget);

    // Sin tildes: «brocoli» encuentra Brócoli.
    await tester.enterText(find.byKey(const Key('nutri.search')), 'brocoli');
    await tester.pumpAndSettle();
    expect(find.text('Brócoli'), findsOneWidget);

    // 1 taza de arroz blanco cocido = 158 g.
    await pick(tester, 'arroz blanco cocido', 25);
    expect(text(tester, 'nutri.grams'), '= 158 g');
    expect(text(tester, 'nutri.portionLine'),
        '205 kcal · Proteína 4,3 g · Grasa 0,4 g · Carbohidratos 44,5 g · Fibra 0,6 g');
    await tester.enterText(find.byKey(const Key('nutri.qty')), 'abc');
    await tester.pumpAndSettle();
    expect(find.text('Escribe un número.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('nutri.qty')), '1');
    await tapKey(tester, 'nutri.add');

    await pick(tester, 'pechuga de pollo asada', 17);
    await tapKey(tester, 'nutri.add');
    await pick(tester, 'brocoli', 62);
    await tapKey(tester, 'nutri.add');

    expect(find.byKey(const Key('nutri.item.2')), findsOneWidget);
    // Minsa: verduras 91 g, proteínas 86 g, carbohidratos 158 g.
    expect(text(tester, 'nutri.advice.0'), 'Verduras: 27 % (meta 50 %) · agrega unos 80 g');
    expect(text(tester, 'nutri.advice.1'), 'Proteínas: 26 % (meta 25 %) · bien');
    expect(text(tester, 'nutri.advice.2'), 'Carbohidratos: 47 % (meta 25 %) · porción grande: unos 70 g de más');
    expect(find.byKey(const Key('nutri.chart')), findsOneWidget);
    // Sin datos en Calorías y proteína: invita a llenarlos.
    expect(find.byKey(const Key('nutri.openEnergy')), findsOneWidget);

    // Harvard: se guarda el modelo.
    await tester.ensureVisible(find.text('Harvard y Canadá'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Harvard y Canadá'));
    await tester.pumpAndSettle();

    final saved = await inApp(tester, () => db.select(db.appSettings).getSingle());
    final json = jsonDecode(saved.nutritionJson!) as Map;
    expect(json['model'], 'harvard');
    expect((json['items'] as List).map((i) => (i as Map)['food']), [25, 17, 62]);

    // Al volver a abrir, el plato sigue ahí.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tapKey(tester, 'tools.nutrition');
    expect(find.byKey(const Key('nutri.item.2')), findsOneWidget);
    final total = tester.widget<Text>(find.byKey(const Key('nutri.total'))).data!;
    // Arroz 205.4 + pollo 141.9 + brócoli 30.9 kcal.
    expect(total, 'Total: 378 kcal · Proteína 33,5 g · Grasa 3,8 g · Carbohidratos 50,6 g · Fibra 3,0 g');

    // Quitar y vaciar.
    await tapKey(tester, 'nutri.remove.2');
    expect(find.byKey(const Key('nutri.item.2')), findsNothing);
    await tapKey(tester, 'nutri.clear');
    expect(find.byKey(const Key('nutri.empty')), findsOneWidget);
  });

  testWidgets('el plato se compara con la meta de Calorías y proteína', (tester) async {
    final db = await pumpApp(tester, phone);
    const inputs = EnergyInputs(male: true, age: 30, heightCm: 180, weightKg: 80);
    await inApp(tester, () => db.updateSettings(AppSettingsCompanion(
          energyJson: Value(jsonEncode(inputs.toJson())),
          nutritionJson: Value(jsonEncode({
            'model': 'minsa',
            'items': [
              {'food': 25, 'qty': 1, 'measure': '1 cup', 'grams': 158},
            ],
          })),
        )));
    await openNutrition(tester);
    final goal = text(tester, 'nutri.goal');
    expect(goal, startsWith('Este plato cubre el '));
    expect(goal, contains('kcal y el '));
    expect(find.byKey(const Key('nutri.openEnergy')), findsNothing);

    // Vitaminas y minerales del plato.
    await tapKey(tester, 'nutri.plateMicros');
    expect(find.text('Vitamina B9 (folato)'), findsOneWidget);
    expect(find.text('153 µg'), findsOneWidget);
    expect(find.text('38 %'), findsOneWidget);
  });
}
