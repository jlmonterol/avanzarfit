import 'dart:math' as math;

// Dosis de creatina monohidratada para adultos sanos.
//
// - Carga: 0,3 g/kg al día durante 5 a 7 días, en 4 tomas (ISSN 2017). Tope de
//   25 g al día, lo más alto del rango habitual de 20 a 25 g (Antonio 2021).
// - Diario: 0,1 g/kg (Antonio 2021) dentro de 3 a 5 g, o de 5 a 10 g en
//   deportistas grandes con entrenamiento intenso (ISSN 2017).
// - Sin carga los músculos se llenan igual en unas 4 semanas (Hultman 1996).

/// Tomas en que se reparte la carga.
const creatineLoadingDoses = 4;

/// Peso que acepta la calculadora, en kg.
bool validCreatineWeight(double kg) => kg >= 30 && kg <= 300;

typedef CreatinePlan = ({
  /// Gramos al día, de mantenimiento o desde el principio.
  double dailyG,

  /// Rango respaldado para esa persona.
  double minG,
  double maxG,

  /// Gramos por toma y al día durante la carga.
  double loadingDoseG,
  double loadingDayG,
});

/// Al medio gramo más cercano: más precisión no aporta nada.
double _half(double g) => (g * 2).round() / 2;

CreatinePlan creatinePlan(double weightKg, {bool largeAthlete = false}) {
  final (minG, maxG) = largeAthlete ? (5.0, 10.0) : (3.0, 5.0);
  // Hacia abajo, para que las 4 tomas no pasen de los 0,3 g/kg.
  final dose = (math.min(weightKg * 0.3, 25) / creatineLoadingDoses * 2 + 1e-9).floor() / 2;
  return (
    dailyG: _half((weightKg * 0.1).clamp(minG, maxG)),
    minG: minG,
    maxG: maxG,
    loadingDoseG: dose,
    loadingDayG: dose * creatineLoadingDoses,
  );
}
