import 'dart:io';

import 'package:avanzarfit/features/tools/domain/nutrition.dart';
import 'package:flutter_test/flutter_test.dart';

/// Ejemplos de docs/LOGICA_CALCNUTRI.md, sección 9 (calculados con el
/// código C de AmazingCalc).
void main() {
  final db = FoodDb.fromJson(File('assets/nutrition/foods.json').readAsStringSync());
  Food es(String name) => db.foods.firstWhere((f) => f.nameEs == name);
  Measure meas(Food f, String label) => f.measures.firstWhere((m) => m.labelEs == label);

  test('la base tiene 592 alimentos, 801 medidas y 12 grupos', () {
    expect(db.foods, hasLength(592));
    expect(db.foods.fold<int>(0, (a, f) => a + f.portions.length), 801);
    expect(db.groups, hasLength(12));
    expect(db.foods.where((f) => f.portions.isEmpty), hasLength(33));
    final spinach = es('Espinaca');
    expect((spinach.fdcId, spinach.per100g['iron_mg']), (168462, 2.71));
  });

  test('búsqueda por palabras, sinónimos, singular o plural', () {
    List<String> find(String q) => [for (final f in db.foods) if (foodMatches(f, null, q)) f.nameEs];
    expect(find('arándanos deshidratados'),
        ['Arándanos rojos deshidratados (endulzados)', 'Arándanos azules deshidratados (endulzados)']);
    expect(find('Semillas de calabaza'), containsAll(['Semillas de ahuyama', 'Semillas de calabaza tostadas (sin sal)']));
    expect(find('semilla calabaza'), contains('Semillas de ahuyama'));
    expect(find('cacahuate'), contains('Maní crudo'));
    expect(find('mango deshidratados'), ['Mango deshidratado (endulzado)']);
    expect(find('dried cranberries'), hasLength(1));
    expect(find('zzz'), isEmpty);
    expect(find(''), hasLength(592));
  });

  test('los líquidos se miden en mililitros con su propia densidad', () {
    final milk = es('Leche entera');
    expect(milk.startMeasure, (0, '200'));
    final ml = meas(milk, 'ml (mililitros)');
    expect(236.588 * ml.grams, closeTo(244, 0.1)); // 1 taza pesa 244 g en el USDA
    expect(compute(milk, 200 * ml.grams)['kcal'], closeTo(125.8, 0.1));
    expect(1000 * meas(es('Aceite de oliva'), 'ml (mililitros)').grams, closeTo(913, 1));
    expect(1000 * meas(es('Miel'), 'ml (mililitros)').grams, closeTo(1420, 1));
    expect(meas(milk, 'L (litros)').grams, closeTo(1000 * ml.grams, 1e-9));
    expect(es('Almendras').measures.any((m) => m.labelEn.startsWith('ml')), isFalse);
    for (final f in db.foods.where((f) => f.groupKey == 'beverages')) {
      expect(f.isLiquid, isTrue, reason: f.nameEs);
    }
  });

  test('porción: 1 taza de arroz blanco cocido', () {
    final rice = es('Arroz blanco cocido');
    final m = meas(rice, '1 taza');
    expect(m.grams, 158);
    final v = compute(rice, 158);
    expect(v['kcal'], closeTo(205.40, 0.005));
    expect(v['protein_g'], closeTo(4.25, 0.005));
    expect(v['fat_g'], closeTo(0.44, 0.005));
    expect(v['carbs_g'], closeTo(44.51, 0.005));
    expect(v['fiber_g'], closeTo(0.63, 0.005));
    final s = energySplit(v)!;
    expect(s.map((x) => x.toStringAsFixed(2)), ['8.54', '2.00', '89.46']);
    expect(microAmount('folate_ug', v['folate_ug']), '153 µg');
    expect(microPercent('folate_ug', v['folate_ug']), '38 %');
    expect(microPercent('sodium_mg', v['sodium_mg']), '< 1 %');
    expect(microAmount('iron_mg', v['iron_mg']), '1.90 mg');
    expect(microPercent('iron_mg', v['iron_mg']), '11 %');
    expect(microAmount('vitamin_c_mg', v['vitamin_c_mg']), '0 mg');
  });

  List<PlateItem> lunch() {
    final rice = es('Arroz blanco cocido'), chicken = es('Pechuga de pollo asada (sin piel)'),
        broccoli = es('Brócoli'), orange = es('Naranja'), oil = es('Aceite de oliva');
    return [
      PlateItem(rice, 1, meas(rice, '1 taza')),
      PlateItem(chicken, 1, meas(chicken, '1/2 pechuga')),
      PlateItem(broccoli, 1, meas(broccoli, '1 taza picado')),
      PlateItem(orange, 1, meas(orange, '1 mediana')),
      PlateItem(oil, 1, meas(oil, '1 cucharada')),
    ];
  }

  test('plato: total, reparto de calorías y micronutrientes', () {
    final t = plateTotal(lunch());
    expect(t['kcal'], closeTo(559.15, 0.005));
    expect(t['protein_g'], closeTo(34.73, 0.005));
    expect(t['fat_g'], closeTo(17.51, 0.005));
    expect(t['carbs_g'], closeTo(65.94, 0.005));
    expect(t['fiber_g'], closeTo(6.14, 0.005));
    expect(energySplit(t)!.map((x) => x.toStringAsFixed(2)), ['24.79', '28.12', '47.08']);
    expect((microAmount('vitamin_c_mg', t['vitamin_c_mg']), microPercent('vitamin_c_mg', t['vitamin_c_mg'])),
        ('151 mg', '168 %'));
    expect((microAmount('selenium_ug', t['selenium_ug']), microPercent('selenium_ug', t['selenium_ug'])),
        ('38.5 µg', '70 %'));
    expect((microAmount('vitamin_k_ug', t['vitamin_k_ug']), microPercent('vitamin_k_ug', t['vitamin_k_ug'])),
        ('101 µg', '84 %'));
    expect((microAmount('iron_mg', t['iron_mg']), microPercent('iron_mg', t['iron_mg'])), ('3.66 mg', '20 %'));
  });

  test('método del plato: Minsa', () {
    final plate = lunch();
    final ck = plateCheck(plate, PlateModel.minsa)!;
    expect(ck.grams[PlatePart.vegetables], 91);
    expect(ck.grams[PlatePart.proteins], 86);
    expect(ck.grams[PlatePart.carbohydrates], 158);
    expect(ck.grams[PlatePart.side], 144.5);
    expect(ck.onPlate, 335);
    expect(ck.pct.map((x) => x.toStringAsFixed(2)), ['27.16', '25.67', '47.16']);
    expect(ck.status, [-1, 0, 1]);
    expect(ck.add.map((x) => x.toStringAsFixed(1)), ['81.0', '0.0', '-72.0']);
    expect(plateAdvice(plate, PlateModel.minsa, ck).split('\n').take(4), [
      'Verduras: 27 % (meta 50 %) · agrega unos 80 g',
      'Proteínas: 26 % (meta 25 %) · bien',
      'Carbohidratos: 47 % (meta 25 %) · porción grande: unos 70 g de más',
      'Fuera del plato: fruta 131 g · grasas 14 g',
    ]);
  });

  test('método del plato: Harvard y Canadá', () {
    final plate = lunch();
    final ck = plateCheck(plate, PlateModel.harvard)!;
    expect(ck.grams[PlatePart.vegetables], 222);
    expect(ck.grams[PlatePart.side], 13.5);
    expect(ck.pct.map((x) => x.toStringAsFixed(2)), ['47.64', '18.45', '33.91']);
    expect(ck.status, [0, -1, 1]);
    expect(ck.add.map((x) => x.toStringAsFixed(1)), ['11.0', '30.5', '-41.5']);
    expect(plateAdvice(plate, PlateModel.harvard, ck, english: true).split('\n').take(4), [
      'Vegetables: 48 % (goal 50 %) · good',
      'Proteins: 18 % (goal 25 %) · add about 30 g',
      'Carbohydrates: 34 % (goal 25 %) · large portion: about 40 g too much',
      'Off the plate: fats 14 g',
    ]);
  });

  test('plato equilibrado, dato que falta, búsqueda y cantidades', () {
    final g = weightMeasures.first;
    final balanced = [
      PlateItem(es('Brócoli'), 300, g),
      PlateItem(es('Pechuga de pollo asada (sin piel)'), 150, g),
      PlateItem(es('Arroz blanco cocido'), 150, g),
    ];
    expect(plateCheck(balanced, PlateModel.minsa)!.status, [0, 0, 0]);

    final missing = [PlateItem(es('Naranja'), 100, g), PlateItem(es('Camarones cocidos'), 100, g)];
    final t = plateTotal(missing);
    expect(plateMissing(missing, 'vitamin_c_mg'), 1);
    expect(microAmount('vitamin_c_mg', t['vitamin_c_mg'], partial: true), '≥ 53.2 mg');

    final orange = compute(es('Naranja'), 200);
    expect((microAmount('vitamin_c_mg', orange['vitamin_c_mg']), microPercent('vitamin_c_mg', orange['vitamin_c_mg'])),
        ('106 mg', '118 %'));

    expect(db.foods.where((f) => foodMatches(f, null, 'brocoli')).map((f) => f.nameEs), contains('Brócoli'));
    expect(db.foods.where((f) => foodMatches(f, 'vegetables', 'spinach')).map((f) => f.nameEs), contains('Espinaca'));
    expect(parseQty('1,5'), 1.5);
    expect(parseQty('-2'), isNull);
    expect(parseQty('abc'), isNull);
  });
}
