import 'dart:convert';

import '../../../core/units.dart';

// Calculadora nutricional: porción, plato, vitaminas y minerales, y método
// del plato. Lógica tomada de AmazingCalc 1.3 (docs/LOGICA_CALCNUTRI.md,
// licencia MIT); datos de USDA FoodData Central (dominio público).

/// Las 27 claves de nutrientes, en el orden de la tabla `nutrient` (sort_order).
const nutrientKeys = [
  'kcal',
  'protein_g',
  'fat_g',
  'carbs_g',
  'fiber_g',
  'calcium_mg',
  'iron_mg',
  'magnesium_mg',
  'phosphorus_mg',
  'potassium_mg',
  'sodium_mg',
  'zinc_mg',
  'copper_mg',
  'manganese_mg',
  'selenium_ug',
  'vitamin_a_ug',
  'vitamin_c_mg',
  'vitamin_d_ug',
  'vitamin_e_mg',
  'vitamin_k_ug',
  'vitamin_b1_mg',
  'vitamin_b2_mg',
  'vitamin_b3_mg',
  'vitamin_b5_mg',
  'vitamin_b6_mg',
  'folate_ug',
  'vitamin_b12_ug',
];
const firstMicro = 5; // calcium_mg: de aquí en adelante, null = sin dato

/// Unidad y valor diario (FDA, 21 CFR 101.9) de los minerales y vitaminas.
const microUnit = {
  'calcium_mg': 'mg',
  'iron_mg': 'mg',
  'magnesium_mg': 'mg',
  'phosphorus_mg': 'mg',
  'potassium_mg': 'mg',
  'sodium_mg': 'mg',
  'zinc_mg': 'mg',
  'copper_mg': 'mg',
  'manganese_mg': 'mg',
  'selenium_ug': 'µg',
  'vitamin_a_ug': 'µg',
  'vitamin_c_mg': 'mg',
  'vitamin_d_ug': 'µg',
  'vitamin_e_mg': 'mg',
  'vitamin_k_ug': 'µg',
  'vitamin_b1_mg': 'mg',
  'vitamin_b2_mg': 'mg',
  'vitamin_b3_mg': 'mg',
  'vitamin_b5_mg': 'mg',
  'vitamin_b6_mg': 'mg',
  'folate_ug': 'µg',
  'vitamin_b12_ug': 'µg',
};
const dailyValue = {
  'calcium_mg': 1300.0,
  'iron_mg': 18.0,
  'magnesium_mg': 420.0,
  'phosphorus_mg': 1250.0,
  'potassium_mg': 4700.0,
  'sodium_mg': 2300.0,
  'zinc_mg': 11.0,
  'copper_mg': 0.9,
  'manganese_mg': 2.3,
  'selenium_ug': 55.0,
  'vitamin_a_ug': 900.0,
  'vitamin_c_mg': 90.0,
  'vitamin_d_ug': 20.0,
  'vitamin_e_mg': 15.0,
  'vitamin_k_ug': 120.0,
  'vitamin_b1_mg': 1.2,
  'vitamin_b2_mg': 1.3,
  'vitamin_b3_mg': 16.0,
  'vitamin_b5_mg': 5.0,
  'vitamin_b6_mg': 1.7,
  'folate_ug': 400.0,
  'vitamin_b12_ug': 2.4,
};

/// Nombre de cada mineral y vitamina [es, en] (tabla `nutrient`).
const microNames = {
  'calcium_mg': ['Calcio', 'Calcium'],
  'iron_mg': ['Hierro', 'Iron'],
  'magnesium_mg': ['Magnesio', 'Magnesium'],
  'phosphorus_mg': ['Fósforo', 'Phosphorus'],
  'potassium_mg': ['Potasio', 'Potassium'],
  'sodium_mg': ['Sodio (límite)', 'Sodium (limit)'],
  'zinc_mg': ['Zinc', 'Zinc'],
  'copper_mg': ['Cobre', 'Copper'],
  'manganese_mg': ['Manganeso', 'Manganese'],
  'selenium_ug': ['Selenio', 'Selenium'],
  'vitamin_a_ug': ['Vitamina A', 'Vitamin A'],
  'vitamin_c_mg': ['Vitamina C', 'Vitamin C'],
  'vitamin_d_ug': ['Vitamina D', 'Vitamin D'],
  'vitamin_e_mg': ['Vitamina E', 'Vitamin E'],
  'vitamin_k_ug': ['Vitamina K', 'Vitamin K'],
  'vitamin_b1_mg': ['Vitamina B1 (tiamina)', 'Vitamin B1 (thiamin)'],
  'vitamin_b2_mg': ['Vitamina B2 (riboflavina)', 'Vitamin B2 (riboflavin)'],
  'vitamin_b3_mg': ['Vitamina B3 (niacina)', 'Vitamin B3 (niacin)'],
  'vitamin_b5_mg': ['Vitamina B5 (ácido pantoténico)', 'Vitamin B5 (pantothenic acid)'],
  'vitamin_b6_mg': ['Vitamina B6', 'Vitamin B6'],
  'folate_ug': ['Vitamina B9 (folato)', 'Vitamin B9 (folate)'],
  'vitamin_b12_ug': ['Vitamina B12', 'Vitamin B12'],
};

/// Los minerales (el resto de micronutrientes son vitaminas).
const minerals = {
  'calcium_mg',
  'iron_mg',
  'magnesium_mg',
  'phosphorus_mg',
  'potassium_mg',
  'sodium_mg',
  'zinc_mg',
  'copper_mg',
  'manganese_mg',
  'selenium_ug',
};

String microName(String key, bool english) => microNames[key]![english ? 1 : 0];

class Food {
  final int id;
  final String nameEn, nameEs, groupKey, plateClass;
  final int? fdcId;

  /// valores por 100 g; null = sin dato (en los macronutrientes se usa 0)
  final Map<String, double?> per100g;

  /// Medidas caseras de este alimento (sin las de peso).
  final List<Measure> portions;

  /// Gramos que pesa 1 ml, solo en los líquidos (según el peso de una taza en
  /// el USDA); null en los demás.
  final double? gramsPerMl;

  /// Otros nombres para la búsqueda («cacahuate», «zapallo»).
  final String aliases;
  Food(
    this.id,
    this.nameEn,
    this.nameEs,
    this.groupKey,
    this.plateClass,
    this.fdcId,
    this.per100g, [
    this.portions = const [],
    this.gramsPerMl,
    this.aliases = '',
  ]);
  String name(bool english) => english ? nameEn : nameEs;
}

class FoodGroup {
  final String key, nameEn, nameEs;
  const FoodGroup(this.key, this.nameEn, this.nameEs);
  String name(bool english) => english ? nameEn : nameEs;
}

/// Base de alimentos de fábrica (assets/nutrition/foods.json).
class FoodDb {
  final List<FoodGroup> groups;
  final List<Food> foods;
  final Map<int, Food> byId;
  FoodDb(this.groups, this.foods) : byId = {for (final f in foods) f.id: f};

  factory FoodDb.fromJson(String text) {
    final m = jsonDecode(text) as Map<String, dynamic>;
    final keys = (m['keys'] as List).cast<String>();
    final portions = (m['portions'] as Map<String, dynamic>).map(
      (k, v) => MapEntry(int.parse(k), [
        for (final p in v as List)
          Measure(p[0] as String, p[1] as String, (p[2] as num).toDouble()),
      ]),
    );
    final ml = (m['ml'] as Map<String, dynamic>? ?? const {});
    return FoodDb(
      [
        for (final g in m['groups'] as List)
          FoodGroup(g[0] as String, g[1] as String, g[2] as String),
      ],
      [
        for (final f in m['foods'] as List)
          Food(
            f[0] as int,
            f[1] as String,
            f[2] as String,
            f[3] as String,
            f[4] as String,
            f[5] as int?,
            {
              for (var i = 0; i < keys.length; i++)
                keys[i]: (f[6][i] as num?)?.toDouble(),
            },
            portions[f[0] as int] ?? const [],
            (ml['${f[0]}'] as num?)?.toDouble(),
            (f as List).length > 7 ? f[7] as String : '',
          ),
      ],
    );
  }
}

class Measure {
  final String labelEn, labelEs;
  final double grams;
  const Measure(this.labelEn, this.labelEs, this.grams);
  String label(bool english) => english ? labelEn : labelEs;
}

/// Medidas de peso que valen para todos los alimentos; van antes que las caseras.
const weightMeasures = [
  Measure('g (grams)', 'g (gramos)', 1.0),
  Measure('kg (kilograms)', 'kg (kilogramos)', 1000.0),
  Measure('oz (ounces)', 'oz (onzas)', 28.349523125),
  Measure('lb (pounds)', 'lb (libras)', 453.59237),
];

/// Medidas de volumen de un líquido que pesa [gramsPerMl] por mililitro.
List<Measure> volumeMeasures(double gramsPerMl) => [
  Measure('ml (milliliters)', 'ml (mililitros)', gramsPerMl),
  Measure('L (liters)', 'L (litros)', 1000 * gramsPerMl),
  Measure('fl oz (US fluid ounces)', 'fl oz (onzas líquidas)', 29.5735 * gramsPerMl),
];

extension FoodMeasures on Food {
  bool get isLiquid => gramsPerMl != null;

  /// En los líquidos, primero las de volumen; luego las de peso y las caseras.
  List<Measure> get measures => [
    if (gramsPerMl case final g?) ...volumeMeasures(g),
    ...weightMeasures,
    ...portions,
  ];

  /// Medida y cantidad al elegirlo: 200 ml, una medida casera o 100 g.
  (int, String) get startMeasure => isLiquid
      ? (0, '200')
      : portions.isEmpty
      ? (0, '100')
      : (weightMeasures.length, '1');
}

// ---------- búsqueda ----------

const _fold = {
  'á': 'a',
  'é': 'e',
  'í': 'i',
  'ó': 'o',
  'ú': 'u',
  'ü': 'u',
  'ñ': 'n',
  'Á': 'a',
  'É': 'e',
  'Í': 'i',
  'Ó': 'o',
  'Ú': 'u',
  'Ü': 'u',
  'Ñ': 'n',
};
String fold(String s) =>
    s.split('').map((c) => _fold[c] ?? c.toLowerCase()).join();

/// Contiene el texto, sin mayúsculas ni tildes; filtro vacío = siempre.
bool textSearch(String text, String filter) {
  final k = fold(filter).trim();
  return k.isEmpty || fold(text).contains(k);
}

const _fillers = {'de', 'del', 'la', 'el', 'las', 'los', 'con', 'en', 'y', 'of', 'and', 'the', 'with'};

/// Raíz de una palabra, para que dé igual singular o plural y masculino o
/// femenino: «deshidratados» encuentra «deshidratada».
String _stem(String word) {
  var w = word;
  if (w.length > 4 && w.endsWith('ces')) return w.substring(0, w.length - 3);
  if (w.length > 3 && w.endsWith('s')) w = w.substring(0, w.length - 1);
  if (w.length > 5 && (w.endsWith('o') || w.endsWith('a'))) w = w.substring(0, w.length - 1);
  return w;
}

/// Si [text] tiene todas las palabras de [filter], en cualquier orden. Cada
/// una vale desde el comienzo de una palabra.
bool _wordSearch(String text, String filter) {
  final split = RegExp(r'[^a-z0-9%]+');
  final words = [for (final w in fold(filter).split(split)) if (w.isNotEmpty && !_fillers.contains(w)) _stem(w)];
  if (words.isEmpty) return false;
  final inText = fold(text).split(split);
  return words.every((w) => inText.any((t) => t.startsWith(w)));
}

/// Grupo (null o '' = todos) y búsqueda en los dos idiomas a la vez, también
/// por los otros nombres del alimento.
bool foodMatches(Food f, String? groupKey, String filter) {
  if (groupKey != null && groupKey.isNotEmpty && f.groupKey != groupKey) {
    return false;
  }
  return textSearch(f.nameEs, filter) ||
      textSearch(f.nameEn, filter) ||
      _wordSearch('${f.nameEs} ${f.aliases}', filter) ||
      _wordSearch('${f.nameEn} ${f.aliases}', filter);
}

/// Cantidad escrita por el usuario: acepta coma decimal; null si no es un número >= 0.
double? parseQty(String s) {
  final t = s.trim().replaceAll(',', '.');
  if (t.isEmpty) return null;
  final v = double.tryParse(t);
  return (v == null || v < 0 || v.isNaN) ? null : v;
}

// ---------- cálculo ----------

/// Valores de [grams] gramos. Macronutrientes sin dato = 0; micronutrientes sin dato = null.
Map<String, double?> compute(Food f, double grams) {
  final out = <String, double?>{};
  for (var i = 0; i < nutrientKeys.length; i++) {
    final k = nutrientKeys[i];
    final v = f.per100g[k];
    out[k] = v == null ? (i < firstMicro ? 0 : null) : v * grams / 100;
  }
  return out;
}

/// % de las calorías de proteína, grasa y carbohidratos (4, 9 y 4 kcal/g), sobre su suma.
List<double>? energySplit(Map<String, double?> v) {
  final p = (v['protein_g'] ?? 0) * 4,
      f = (v['fat_g'] ?? 0) * 9,
      c = (v['carbs_g'] ?? 0) * 4;
  final sum = p + f + c;
  if (sum <= 0) return null;
  return [100 * p / sum, 100 * f / sum, 100 * c / sum];
}

class PlateItem {
  final Food food;
  final double qty;
  final Measure measure;
  final double grams;
  final Map<String, double?> values;
  PlateItem(this.food, this.qty, this.measure)
    : grams = qty * measure.grams,
      values = compute(food, qty * measure.grams);
}

/// Total del plato: suma lo conocido; un micronutriente es null si ningún alimento lo tiene.
Map<String, double?> plateTotal(List<PlateItem> plate) {
  final out = <String, double?>{};
  for (var i = 0; i < nutrientKeys.length; i++) {
    final k = nutrientKeys[i];
    var sum = 0.0, known = 0;
    for (final it in plate) {
      final v = it.values[k];
      if (v != null) {
        sum += v;
        known++;
      }
    }
    out[k] = (i >= firstMicro && known == 0) ? null : sum;
  }
  return out;
}

/// Cuántos alimentos del plato no tienen dato de ese nutriente (si > 0, el total es un mínimo).
int plateMissing(List<PlateItem> plate, String key) =>
    plate.where((it) => it.values[key] == null).length;

/// "2.71 mg", "≥ 53.2 mg" o "—": 0 decimales si es 0 o >= 100, 1 si >= 10, 2 si >= 1, 3 si < 1.
String microAmount(String key, double? v, {bool partial = false}) {
  if (v == null) return '—';
  final d = (v == 0 || v >= 100)
      ? 0
      : v >= 10
      ? 1
      : v >= 1
      ? 2
      : 3;
  return '${partial ? '≥ ' : ''}${Units.fixed(v, d)} ${microUnit[key]}';
}

/// "118 %", "< 1 %", "≥ 53 %" o "—" (% del valor diario).
String microPercent(String key, double? v, {bool partial = false}) {
  if (v == null) return '—';
  final p = 100 * v / dailyValue[key]!;
  if (p > 0 && p < 1 && !partial) return '< 1 %';
  return '${partial ? '≥ ' : ''}${p.toStringAsFixed(0)} %';
}

String? sourceUrl(Food f) => (f.fdcId ?? 0) > 0
    ? 'https://fdc.nal.usda.gov/food-details/${f.fdcId}/nutrients'
    : null;

// ---------- método del plato ----------

enum PlateModel { minsa, harvard }

enum PlatePart { vegetables, proteins, carbohydrates, side }

const _partTarget = {
  PlatePart.vegetables: 50,
  PlatePart.proteins: 25,
  PlatePart.carbohydrates: 25,
};

/// Parte del plato de una clase (tabla plate_class: minsa_part / harvard_part).
PlatePart partOf(String cls, PlateModel m) {
  switch (cls) {
    case 'vegetable':
      return PlatePart.vegetables;
    case 'protein':
      return PlatePart.proteins;
    case 'carbohydrate':
      return PlatePart.carbohydrates;
  }
  if (m == PlateModel.harvard) {
    if (cls == 'fruit') return PlatePart.vegetables;
    if (cls == 'legume' || cls == 'nut') return PlatePart.proteins;
  } else if (cls == 'legume') {
    return PlatePart.carbohydrates;
  }
  return PlatePart.side;
}

/// Platos preparados con proteína y carbohidrato (arroz con pollo,
/// burrito…): fracción de su peso que va a la parte de proteínas, según la
/// proporción de gramos de proteína frente a carbohidratos; el resto va a
/// carbohidratos. Null si el alimento no se reparte.
double? mixedDishSplit(Food f) {
  if (f.groupKey != 'prepared_dishes') return null;
  if (f.plateClass != 'protein' && f.plateClass != 'carbohydrate') return null;
  final p = f.per100g['protein_g'] ?? 0, c = f.per100g['carbs_g'] ?? 0;
  if (p <= 0 || c <= 0) return null;
  return p / (p + c);
}

class PlateCheck {
  final Map<PlatePart, double> grams;
  final double onPlate;
  final List<double>
  pct; // % de verduras, proteínas y carbohidratos dentro del plato
  final List<int> status; // -1 falta, 0 bien (±5 puntos), 1 sobra
  final List<double> add; // g que faltan (> 0) o sobran (< 0)
  PlateCheck(this.grams, this.onPlate, this.pct, this.status, this.add);
}

const _three = [
  PlatePart.vegetables,
  PlatePart.proteins,
  PlatePart.carbohydrates,
];

PlateCheck? plateCheck(List<PlateItem> plate, PlateModel model) {
  final g = {for (final p in PlatePart.values) p: 0.0};
  for (final it in plate) {
    final split = mixedDishSplit(it.food);
    if (split != null) {
      g[PlatePart.proteins] = g[PlatePart.proteins]! + it.grams * split;
      g[PlatePart.carbohydrates] = g[PlatePart.carbohydrates]! + it.grams * (1 - split);
      continue;
    }
    final p = partOf(it.food.plateClass, model);
    g[p] = g[p]! + it.grams;
  }
  final on =
      g[PlatePart.vegetables]! +
      g[PlatePart.proteins]! +
      g[PlatePart.carbohydrates]!;
  if (on <= 0) return null;
  final pct = <double>[], status = <int>[];
  for (final p in _three) {
    final x = 100 * g[p]! / on;
    pct.add(x);
    final diff = x - _partTarget[p]!;
    status.add(
      diff < -5
          ? -1
          : diff > 5
          ? 1
          : 0,
    );
  }
  // tamaño del plato: el de la parte más llena entre las que no sobran, y al menos lo servido
  var size = on;
  for (var k = 0; k < 3; k++) {
    final s = g[_three[k]]! * 100 / _partTarget[_three[k]]!;
    if (status[k] <= 0 && s > size) size = s;
  }
  final add = [
    for (var k = 0; k < 3; k++)
      size * _partTarget[_three[k]]! / 100 - g[_three[k]]!,
  ];
  return PlateCheck(g, on, pct, status, add);
}

/// redondeo a 10 g, al menos 10 (como en C: trunca (n + 5) / 10)
double round10(double n) {
  final r = ((n + 5) / 10).truncate() * 10.0;
  return r < 10 ? 10 : r;
}

const _partName = {
  PlatePart.vegetables: ['Verduras', 'Vegetables'],
  PlatePart.proteins: ['Proteínas', 'Proteins'],
  PlatePart.carbohydrates: ['Carbohidratos', 'Carbohydrates'],
};
const _sideOrder = ['fruit', 'dairy', 'nut', 'legume', 'fat', 'sugar'];
const _sideLabel = {
  'fruit': ['fruta', 'fruit'],
  'dairy': ['lácteos', 'dairy'],
  'nut': ['frutos secos', 'nuts'],
  'legume': ['legumbres', 'legumes'],
  'fat': ['grasas', 'fats'],
  'sugar': ['azúcares', 'sugars'],
};

/// Consejo de varias líneas, igual al de AmazingCalc.
String plateAdvice(
  List<PlateItem> plate,
  PlateModel model,
  PlateCheck ck, {
  bool english = false,
}) {
  final L = english ? 1 : 0;
  final b = StringBuffer();
  for (var k = 0; k < 3; k++) {
    final name = _partName[_three[k]]![L], pct = ck.pct[k].toStringAsFixed(0);
    final goal = _partTarget[_three[k]];
    final meta = english ? 'goal' : 'meta';
    if (ck.status[k] == 0) {
      b.writeln('$name: $pct % ($meta $goal %) · ${english ? 'good' : 'bien'}');
    } else if (ck.status[k] < 0) {
      final g = round10(ck.add[k]).toStringAsFixed(0);
      b.writeln(
        '$name: $pct % ($meta $goal %) · ${english ? 'add about $g g' : 'agrega unos $g g'}',
      );
    } else {
      final g = round10(-ck.add[k]).toStringAsFixed(0);
      b.writeln(
        '$name: $pct % ($meta $goal %) · '
        '${english ? 'large portion: about $g g too much' : 'porción grande: unos $g g de más'}',
      );
    }
  }
  final side = ck.grams[PlatePart.side]!;
  if (side > 0) {
    final parts = <String>[];
    var other = side;
    for (final cls in _sideOrder) {
      var s = 0.0;
      for (final it in plate) {
        if (it.food.plateClass == cls && partOf(cls, model) == PlatePart.side) {
          s += it.grams;
        }
      }
      other -= s;
      if (s > 0) parts.add('${_sideLabel[cls]![L]} ${s.toStringAsFixed(0)} g');
    }
    if (other > 0.5) {
      parts.add('${english ? 'other' : 'otros'} ${other.toStringAsFixed(0)} g');
    }
    b.writeln(
      '${english ? 'Off the plate' : 'Fuera del plato'}: ${parts.join(' · ')}',
    );
  }
  b.write(
    english
        ? 'Compared by weight: the method measures plate area, and leafy greens weigh little. '
              'Educational guide: it does not replace the advice of your doctor or dietitian.'
        : 'Se compara por peso: el método mide la superficie del plato y las hojas pesan poco. '
              'Guía educativa: no reemplaza la indicación de tu médico o nutricionista.',
  );
  return b.toString();
}

// ---------- platos guardados ----------

/// Plato guardado en JSON (ver [SavedPlates] y la calculadora nutricional).
(List<PlateItem>, PlateModel) decodePlate(FoodDb foods, String? json) {
  final plate = <PlateItem>[];
  var model = PlateModel.minsa;
  if (json == null) return (plate, model);
  try {
    final m = jsonDecode(json) as Map<String, dynamic>;
    model = PlateModel.values.firstWhere((v) => v.name == m['model'], orElse: () => PlateModel.minsa);
    for (final it in m['items'] as List) {
      final food = foods.byId[it['food'] as int];
      if (food == null) continue;
      final grams = (it['grams'] as num).toDouble();
      final measure = food.measures.firstWhere(
        (x) => x.labelEn == it['measure'] && x.grams == grams,
        orElse: () => Measure(it['measure'] as String, it['measure'] as String, grams),
      );
      plate.add(PlateItem(food, (it['qty'] as num).toDouble(), measure));
    }
  } on Object {
    // Un plato guardado que no se puede leer se descarta.
  }
  return (plate, model);
}
