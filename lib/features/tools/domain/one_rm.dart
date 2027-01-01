/// Calculadora de 1RM: estima el peso máximo para una repetición a partir
/// de una serie (peso × repeticiones) con tres fórmulas y su promedio.
library;

enum OneRmFormula { epley, brzycki, lander }

/// Repeticiones admitidas. Más de [preciseReps] da una estimación menos
/// precisa.
const minReps = 1, maxReps = 12, preciseReps = 10;

/// 1RM con una fórmula. Con 1 repetición el 1RM es el mismo peso.
double oneRm(OneRmFormula f, double weight, int reps) {
  if (reps <= 1) return weight;
  return switch (f) {
    OneRmFormula.epley => weight * (1 + reps / 30),
    OneRmFormula.brzycki => weight * 36 / (37 - reps),
    OneRmFormula.lander => 100 * weight / (101.3 - 2.67123 * reps),
  };
}

typedef OneRmResult = ({double epley, double brzycki, double lander, double average});

OneRmResult oneRmAll(double weight, int reps) {
  final e = oneRm(OneRmFormula.epley, weight, reps);
  final b = oneRm(OneRmFormula.brzycki, weight, reps);
  final l = oneRm(OneRmFormula.lander, weight, reps);
  return (epley: e, brzycki: b, lander: l, average: (e + b + l) / 3);
}

/// Porcentajes del 1RM que se muestran en la tabla.
const oneRmPercents = [95, 90, 85, 80, 75, 70, 65, 60, 55, 50];

/// Repeticiones aproximadas que se hacen con un porcentaje del 1RM
/// (Epley despejada: r = 30 × (100 / % − 1)).
int repsAtPercent(int percent) => percent >= 100 ? 1 : (30 * (100 / percent - 1)).round().clamp(1, 99);

/// Redondea al múltiplo de [step] más cercano (2,5 kg o 5 lb: los discos).
double roundToStep(double value, double step) => (value / step).round() * step;
