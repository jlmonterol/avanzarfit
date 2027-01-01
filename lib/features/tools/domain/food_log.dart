import 'dart:math' as math;

import '../../../data/db/enums.dart';
import 'energy.dart' show kcalPerKg;
import 'nutrition.dart';

// Registro de comida: sumas del día, promedios y gasto real estimado.

/// Día local como texto: `2026-12-31`.
String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// El día [n] días después (o antes, si es negativo), a prueba de cambios de
/// hora.
DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// Tiempo de comida probable según la hora.
MealTime suggestMeal(DateTime now) => switch (now.hour) {
      < 9 => MealTime.breakfast,
      < 11 => MealTime.midMorning,
      < 15 => MealTime.lunch,
      < 18 => MealTime.afternoon,
      _ => MealTime.dinner,
    };

/// Calorías y macronutrientes en gramos.
class FoodMacros {
  const FoodMacros(this.kcal, this.protein, this.carbs, this.fat);
  static const zero = FoodMacros(0, 0, 0, 0);
  final double kcal, protein, carbs, fat;

  FoodMacros operator +(FoodMacros o) =>
      FoodMacros(kcal + o.kcal, protein + o.protein, carbs + o.carbs, fat + o.fat);
  FoodMacros operator /(num n) => FoodMacros(kcal / n, protein / n, carbs / n, fat / n);
}

/// Alimento que se puede anotar: de la base de fábrica o propio.
class FoodRef {
  const FoodRef(this.food, {this.customId});
  final Food food;
  final String? customId;

  FoodMacros of(double grams) {
    final v = compute(food, grams);
    return FoodMacros(v['kcal'] ?? 0, v['protein_g'] ?? 0, v['carbs_g'] ?? 0, v['fat_g'] ?? 0);
  }
}

/// Alimento propio como los de fábrica: valores por 100 g y su porción.
Food customAsFood({
  required String name,
  required String portionName,
  required double portionGrams,
  required FoodMacros perPortion,
}) {
  final k = 100 / portionGrams;
  return Food(0, name, name, '', '', null, {
    'kcal': perPortion.kcal * k,
    'protein_g': perPortion.protein * k,
    'carbs_g': perPortion.carbs * k,
    'fat_g': perPortion.fat * k,
  }, [
    Measure(portionName, portionName, portionGrams),
  ]);
}

/// Calorías que dan los macronutrientes (4, 4 y 9 kcal por gramo).
double macroKcal({required double protein, required double carbs, required double fat}) =>
    protein * 4 + carbs * 4 + fat * 9;

/// Si las calorías de una etiqueta cuadran con sus macronutrientes. Las
/// etiquetas redondean y la fibra o el alcohol cambian la cuenta: se acepta un
/// 20 % o 20 kcal de diferencia.
bool labelMatches(FoodMacros m) {
  final sum = macroKcal(protein: m.protein, carbs: m.carbs, fat: m.fat);
  return (sum - m.kcal).abs() <= math.max(20, m.kcal * 0.2);
}

/// Promedio de los días anotados.
({int days, FoodMacros mean})? dailyMean(Iterable<FoodMacros> days) {
  final list = days.toList();
  if (list.isEmpty) return null;
  return (days: list.length, mean: list.fold(FoodMacros.zero, (a, b) => a + b) / list.length);
}

/// Días que se miran para estimar el gasto real, y el mínimo para hacerlo.
const expenditureWindow = 28;
const expenditureMinDays = 20;
const expenditureMinWeights = 4;
const expenditureMinSpan = 21;

/// Gasto real estimado: lo que se comió menos lo que cambió el peso.
class Expenditure {
  const Expenditure({required this.loggedDays, required this.weighIns, this.meanKcal, this.kgChange, this.kcal});

  /// Lo que hay hasta ahora (para decir cuánto falta).
  final int loggedDays, weighIns;

  /// Promedio diario, cambio de peso en las 4 semanas y gasto. null si faltan
  /// datos.
  final double? meanKcal, kgChange, kcal;
}

/// [kcalByDay]: calorías de cada día anotado. [weights]: pesajes. Solo cuentan
/// las 4 semanas anteriores a [today]: hoy aún no termina.
Expenditure estimateExpenditure(
    Map<String, double> kcalByDay, List<({DateTime date, double kg})> weights, DateTime today) {
  final from = addDays(today, -expenditureWindow);
  final logged = [
    for (var i = 0; i < expenditureWindow; i++) ?kcalByDay[dayKey(addDays(from, i))],
  ];
  // Un punto por día, en días desde el comienzo.
  final byDay = <int, double>{};
  for (final w in weights) {
    final d = DateTime.utc(w.date.year, w.date.month, w.date.day)
        .difference(DateTime.utc(from.year, from.month, from.day))
        .inDays;
    if (d >= 0 && d <= expenditureWindow) byDay[d] = w.kg;
  }
  final none = Expenditure(loggedDays: logged.length, weighIns: byDay.length);
  if (logged.length < expenditureMinDays || byDay.length < expenditureMinWeights) return none;
  if (byDay.keys.reduce(math.max) - byDay.keys.reduce(math.min) < expenditureMinSpan) return none;
  // La pendiente de todos los pesajes: uno solo sube o baja por el agua.
  final n = byDay.length;
  final mx = byDay.keys.reduce((a, b) => a + b) / n;
  final my = byDay.values.reduce((a, b) => a + b) / n;
  var sxy = 0.0, sxx = 0.0;
  byDay.forEach((x, y) {
    sxy += (x - mx) * (y - my);
    sxx += (x - mx) * (x - mx);
  });
  final slope = sxy / sxx;
  final mean = logged.reduce((a, b) => a + b) / logged.length;
  final kcal = mean - slope * kcalPerKg;
  // Fuera de lo posible: faltan comidas por anotar o un peso está mal.
  if (kcal < 800 || kcal > 7000) return none;
  return Expenditure(
      loggedDays: logged.length,
      weighIns: n,
      meanKcal: mean,
      kgChange: slope * expenditureWindow,
      kcal: kcal);
}
