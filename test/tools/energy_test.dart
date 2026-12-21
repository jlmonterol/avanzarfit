import 'package:avanzarfit/features/tools/domain/energy.dart';
import 'package:flutter_test/flutter_test.dart';

// Los siete ejemplos de docs/LOGICA_CALCKCAL.md (sección 9), calculados con
// el energia.c original.
void main() {
  Matcher near(double v) => closeTo(v, 0.01);

  test('A: mujer sedentaria, objetivo bajo el mínimo', () {
    const p = EnergyPerson(male: false, age: 30, heightCm: 165, weightKg: 65);
    expect(bmr(p), near(1370.25));
    expect(tdee(p), near(1644.30));
    expect(bmi(p), near(23.88));
    expect(minKcal(p), 1200);
    expect(goalKcal(p, EnergyGoal.maintain), near(1644.30));
    expect(goalKcal(p, EnergyGoal.lose025), near(1369.30));
    expect(goalKcal(p, EnergyGoal.lose05), near(1094.30));
    expect(goalNote(p, EnergyGoal.lose05), GoalNote.belowMin);
    expect(goalKcal(p, EnergyGoal.lose1), near(544.30));
    expect(goalKcal(p, EnergyGoal.gain5), near(1726.52));
    expect(goalRate(p, EnergyGoal.gain5), closeTo(0.075, 0.001));
    expect(goalKcal(p, EnergyGoal.gain10), near(1808.73));
    expect(goalRate(p, EnergyGoal.gain10), closeTo(0.149, 0.001));
    final r = energyPlan(p, EnergyGoal.lose05, 0, false, 4);
    expect(r.protein.low, near(52));
    expect(r.protein.high, near(65));
    expect(r.protein.mid, near(58.5));
    expect(r.protein.perMeal, near(14.625));
    expect(r.raisedToMin, isTrue);
    expect(r.kcal, 1200);
    expect(r.macros.fatG, near(40));
    expect(r.macros.carbG, near(151.5));
    expect(r.macros.pctProtein, near(19.5));
    expect(r.macros.pctFat, near(30));
    expect(r.macros.pctCarb, near(50.5));
  });

  test('B: hombre moderado, ganar músculo 5 %', () {
    const p = EnergyPerson(male: true, age: 40, heightCm: 180, weightKg: 80, activity: 2);
    expect(bmr(p), near(1730));
    expect(tdee(p), near(2681.50));
    expect(bmi(p), near(24.69));
    expect(goalKcal(p, EnergyGoal.lose025), near(2406.50));
    expect(goalKcal(p, EnergyGoal.lose05), near(2131.50));
    expect(goalKcal(p, EnergyGoal.lose1), near(1581.50));
    expect(goalRate(p, EnergyGoal.gain5), closeTo(0.122, 0.001));
    expect(goalKcal(p, EnergyGoal.gain10), near(2949.65));
    final r = energyPlan(p, EnergyGoal.gain5, 2, false, 4);
    expect(r.kcal, near(2815.58));
    expect(r.protein.low, near(128));
    expect(r.protein.high, near(176));
    expect(r.protein.mid, near(152));
    expect(r.protein.perMeal, near(38));
    expect(r.macros.fatG, near(93.85));
    expect(r.macros.carbG, near(340.73));
    expect(r.macros.pctProtein, near(21.59));
    expect(r.macros.pctCarb, near(48.41));
  });

  test('C: Harris-Benedict revisada, mantener', () {
    const p = EnergyPerson(
        male: true, age: 40, heightCm: 180, weightKg: 80, activity: 2, formula: BmrFormula.hbRevised);
    expect(bmr(p), near(1796.86));
    expect(tdee(p), near(2785.14));
    final r = energyPlan(p, EnergyGoal.maintain, 1, false, 4);
    expect(r.protein.mid, near(104));
    expect(r.protein.perMeal, near(26));
    expect(r.kcal, near(2785.14));
    expect(r.macros.fatG, near(92.84));
    expect(r.macros.carbG, near(383.40));
    expect(r.macros.pctProtein, near(14.94));
    expect(r.macros.pctCarb, near(55.06));
  });

  test('D: Harris-Benedict original, vegetariana, 3 comidas', () {
    const p = EnergyPerson(
        male: false, age: 50, heightCm: 160, weightKg: 70, activity: 1, formula: BmrFormula.hbOriginal);
    expect(bmr(p), near(1386.69));
    expect(tdee(p), near(1906.70));
    expect(bmi(p), near(27.34));
    final r = energyPlan(p, EnergyGoal.lose025, 0, true, 3);
    expect(r.protein.gPerKgLow, near(0.88));
    expect(r.protein.gPerKgHigh, near(1.10));
    expect(r.protein.low, near(61.6));
    expect(r.protein.high, near(77));
    expect(r.protein.perMeal, near(23.1));
    expect(r.kcal, near(1631.70));
    expect(r.macros.fatG, near(54.39));
    expect(r.macros.carbG, near(216.25));
    expect(r.macros.pctProtein, near(16.99));
  });

  test('E: Katch-McArdle con % de grasa, bajar 1 kg', () {
    const p = EnergyPerson(
        male: true, age: 25, heightCm: 175, weightKg: 75, fatPct: 15, activity: 3, formula: BmrFormula.katch);
    expect(leanMass(p), near(63.75));
    expect(bmr(p), near(1747));
    expect(tdee(p), near(3013.58));
    expect(bmi(p), near(24.49));
    expect(goalKcal(p, EnergyGoal.lose1), near(1913.58));
    expect(goalRate(p, EnergyGoal.lose1), closeTo(-1, 0.001));
    expect(goalNote(p, EnergyGoal.lose1), GoalNote.over1Pct);
    final r = energyPlan(p, EnergyGoal.lose1, 3, false, 5);
    expect(r.protein.low, near(135));
    expect(r.protein.high, near(202.5));
    expect(r.protein.mid, near(168.75));
    expect(r.protein.perMeal, near(33.75));
    expect(r.macros.fatG, near(63.79));
    expect(r.macros.carbG, near(166.13));
    expect(r.macros.pctProtein, near(35.27));
    expect(r.macros.pctCarb, near(34.73));
  });

  test('F: IMC de 30 o más usa el peso de referencia', () {
    const p = EnergyPerson(male: false, age: 45, heightCm: 160, weightKg: 95);
    expect(bmr(p), near(1564));
    expect(tdee(p), near(1876.80));
    expect(bmi(p), near(37.11));
    expect(referenceWeight(p), near(64));
    final r = energyPlan(p, EnergyGoal.lose1, 0, false, 4);
    expect(r.protein.adjusted, isTrue);
    expect(r.protein.low, near(51.2));
    expect(r.protein.high, near(64));
    expect(r.protein.perMeal, near(14.4));
    expect(goalKcal(p, EnergyGoal.lose1), near(776.80));
    expect(r.kcal, 1200);
    expect(r.macros.carbG, near(152.4));
    expect(r.macros.pctProtein, near(19.2));
  });

  test('G: adulta mayor con gasto menor que el mínimo', () {
    const p = EnergyPerson(male: false, age: 70, heightCm: 155, weightKg: 50);
    expect(bmr(p), near(957.75));
    expect(tdee(p), near(1149.30));
    expect(bmi(p), near(20.81));
    expect(goalNote(p, EnergyGoal.maintain), GoalNote.belowMin);
    expect(goalKcal(p, EnergyGoal.lose1), near(49.30));
    final r = energyPlan(p, EnergyGoal.lose1, 4, false, 3);
    expect(r.protein.low, near(50));
    expect(r.protein.high, near(60));
    expect(r.protein.perMeal, near(18.33));
    expect(r.kcal, 1200);
    expect(r.macros.carbG, near(155));
    expect(r.macros.pctProtein, near(18.33));
    expect(r.macros.pctCarb, near(51.67));
  });

  test('validación en orden y comidas fuera de rango', () {
    const ok = EnergyPerson(male: true, age: 30, heightCm: 175, weightKg: 75);
    expect(validateEnergy(ok), isNull);
    expect(validateEnergy(const EnergyPerson(male: true, age: 14, heightCm: 100, weightKg: 20)), EnergyError.age);
    expect(validateEnergy(const EnergyPerson(male: true, age: 30, heightCm: 100, weightKg: 20)), EnergyError.height);
    expect(validateEnergy(const EnergyPerson(male: true, age: 30, heightCm: 175, weightKg: 301)), EnergyError.weight);
    expect(validateEnergy(const EnergyPerson(male: true, age: 30, heightCm: 175, weightKg: 75, formula: BmrFormula.katch)),
        EnergyError.fat);
    expect(energyPlan(ok, EnergyGoal.maintain, 0, false, 12).meals, 4);
  });
}
