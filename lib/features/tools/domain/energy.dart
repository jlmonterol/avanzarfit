// Calorías y proteína: misma lógica que la calculadora de AmazingCalc
// (docs/LOGICA_CALCKCAL.md). Son fórmulas y constantes, sin tablas.

/// Fórmulas del metabolismo basal, en el orden de la lista.
enum BmrFormula { mifflin, hbRevised, hbOriginal, katch }

/// Objetivos de calorías, en el orden de la lista.
enum EnergyGoal { maintain, lose025, lose05, lose1, gain5, gain10 }

/// 1 kg de peso corporal ≈ 7700 kcal.
const kcalPerKg = 7700.0;

/// Factor de actividad: sedentario, ligera, moderada, intensa, muy intensa.
const activityFactors = [1.2, 1.375, 1.55, 1.725, 1.9];

/// Proteína en g/kg (mínimo y máximo) por nivel: poca actividad, aeróbico,
/// fuerza para ganar músculo, bajar grasa con fuerza, adulto mayor.
const proteinLow = [0.8, 1.2, 1.6, 1.8, 1.0];
const proteinHigh = [1.0, 1.4, 2.2, 2.7, 1.2];

class EnergyPerson {
  const EnergyPerson({
    required this.male,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    this.fatPct,
    this.activity = 0,
    this.formula = BmrFormula.mifflin,
  });

  final bool male;
  final double age, heightCm, weightKg;

  /// % de grasa corporal; null si no se conoce.
  final double? fatPct;

  /// 0..4, ver [activityFactors].
  final int activity;
  final BmrFormula formula;
}

/// Por qué los datos no sirven, en el orden en que se revisan.
enum EnergyError { age, height, weight, fat }

/// null si los datos son válidos; si no, el primer error.
EnergyError? validateEnergy(EnergyPerson p) {
  if (p.age < 15 || p.age > 100) return EnergyError.age;
  if (p.heightCm < 120 || p.heightCm > 230) return EnergyError.height;
  if (p.weightKg < 30 || p.weightKg > 300) return EnergyError.weight;
  final fat = p.fatPct;
  if (p.formula == BmrFormula.katch && (fat == null || fat < 3 || fat > 70)) return EnergyError.fat;
  return null;
}

/// Metabolismo basal en kcal/día (−1 si Katch-McArdle no tiene % de grasa).
double bmr(EnergyPerson p) {
  final w = p.weightKg, h = p.heightCm, a = p.age;
  switch (p.formula) {
    case BmrFormula.hbRevised:
      return p.male
          ? 88.362 + 13.397 * w + 4.799 * h - 5.677 * a
          : 447.593 + 9.247 * w + 3.098 * h - 4.330 * a;
    case BmrFormula.hbOriginal:
      return p.male
          ? 66.473 + 13.7516 * w + 5.0033 * h - 6.755 * a
          : 655.0955 + 9.5634 * w + 1.8496 * h - 4.6756 * a;
    case BmrFormula.katch:
      final fat = p.fatPct;
      if (fat == null || fat < 0) return -1;
      return 370 + 21.6 * leanMass(p)!;
    case BmrFormula.mifflin:
      return 10 * w + 6.25 * h - 5 * a + (p.male ? 5 : -161);
  }
}

/// Masa magra en kg, si se conoce el % de grasa.
double? leanMass(EnergyPerson p) => p.fatPct == null ? null : p.weightKg * (1 - p.fatPct! / 100);

double activityFactor(int a) => a >= 0 && a < activityFactors.length ? activityFactors[a] : 1.2;

/// Gasto diario total en kcal/día.
double tdee(EnergyPerson p) {
  final b = bmr(p);
  return b < 0 ? -1 : b * activityFactor(p.activity);
}

double goalKcal(EnergyPerson p, EnergyGoal goal) {
  final t = tdee(p);
  if (t < 0) return -1;
  return switch (goal) {
    EnergyGoal.lose025 => t - 0.25 * kcalPerKg / 7,
    EnergyGoal.lose05 => t - 0.5 * kcalPerKg / 7,
    EnergyGoal.lose1 => t - 1.0 * kcalPerKg / 7,
    EnergyGoal.gain5 => t * 1.05,
    EnergyGoal.gain10 => t * 1.10,
    EnergyGoal.maintain => t,
  };
}

/// Cambio de peso por semana en kg (negativo al bajar).
double goalRate(EnergyPerson p, EnergyGoal goal) {
  final t = tdee(p);
  return t < 0 ? 0 : (goalKcal(p, goal) - t) * 7 / kcalPerKg;
}

/// Mínimo de kcal sin supervisión profesional.
double minKcal(EnergyPerson p) => p.male ? 1500 : 1200;

double bmi(EnergyPerson p) {
  final h = p.heightCm / 100;
  return h > 0 ? p.weightKg / (h * h) : 0;
}

/// Peso que daría un IMC de 25 con esa estatura.
double referenceWeight(EnergyPerson p) {
  final h = p.heightCm / 100;
  return 25 * h * h;
}

/// Nota de la fila de un objetivo.
enum GoalNote { none, belowMin, over1Pct }

GoalNote goalNote(EnergyPerson p, EnergyGoal goal) {
  final kc = goalKcal(p, goal), rate = goalRate(p, goal);
  if (kc < minKcal(p)) return GoalNote.belowMin;
  if (rate < 0 && -rate > p.weightKg * 0.01) return GoalNote.over1Pct;
  return GoalNote.none;
}

class ProteinPlan {
  const ProteinPlan({
    required this.weightUsed,
    required this.adjusted,
    required this.gPerKgLow,
    required this.gPerKgHigh,
    required this.low,
    required this.high,
    required this.mid,
    required this.perMeal,
  });

  /// Peso con el que se calculó y si fue el de referencia (IMC ≥ 30).
  final double weightUsed;
  final bool adjusted;
  final double gPerKgLow, gPerKgHigh;

  /// Gramos al día: mínimo, máximo y el centro (la meta).
  final double low, high, mid;
  final double perMeal;
}

ProteinPlan protein(EnergyPerson p, int level, bool vegetarian, int meals) {
  if (level < 0 || level >= proteinLow.length) level = 0;
  final adjusted = bmi(p) >= 30;
  final w = adjusted ? referenceWeight(p) : p.weightKg;
  final k = vegetarian ? 1.10 : 1.0;
  final gLo = proteinLow[level] * k, gHi = proteinHigh[level] * k;
  final lo = gLo * w, hi = gHi * w, mid = (lo + hi) / 2;
  return ProteinPlan(
    weightUsed: w,
    adjusted: adjusted,
    gPerKgLow: gLo,
    gPerKgHigh: gHi,
    low: lo,
    high: hi,
    mid: mid,
    perMeal: mid / (meals > 0 ? meals : 1),
  );
}

class Macros {
  const Macros(this.fatG, this.carbG, this.pctProtein, this.pctFat, this.pctCarb);
  final double fatG, carbG, pctProtein, pctFat, pctCarb;
}

/// Reparto: proteína × 4 kcal, grasa 30 % de las kcal, el resto carbohidratos.
Macros macros(double kcal, double proteinG) {
  final pk = proteinG * 4, fk = kcal * 0.30;
  var ck = kcal - pk - fk;
  if (ck < 0) ck = 0;
  final sum = pk + fk + ck;
  double pct(double x) => sum > 0 ? 100 * x / sum : 0;
  return Macros(fk / 9, ck / 4, pct(pk), pct(fk), pct(ck));
}

/// Lo que se muestra para el objetivo elegido. Nunca propone menos del
/// mínimo de kcal: si hace falta, lo sube y lo indica.
({double kcal, bool raisedToMin, ProteinPlan protein, Macros macros, int meals}) energyPlan(
    EnergyPerson p, EnergyGoal goal, int proteinLevel, bool vegetarian, int meals) {
  if (meals < 1 || meals > 10) meals = 4;
  final pr = protein(p, proteinLevel, vegetarian, meals);
  var kc = goalKcal(p, goal);
  final raised = kc < minKcal(p);
  if (raised) kc = minKcal(p);
  return (kcal: kc, raisedToMin: raised, protein: pr, macros: macros(kc, pr.mid), meals: meals);
}
