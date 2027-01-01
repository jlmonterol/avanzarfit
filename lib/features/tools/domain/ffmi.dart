import '../../../data/db/enums.dart';
import '../../progress/domain/body_assessment.dart';

// Índice de masa libre de grasa (IMLG o FFMI) frente a grupos estudiados.
//
// - Población general: Kyle, Schutz y col. (2003), los mismos rangos de
//   Progreso → Peso.
// - Referencia alta, hombres: 25, con el valor llevado a 1,80 m de estatura
//   (Kouri y col., 1995: 157 atletas, 74 sin esteroides). Otros estudios
//   (Trexler y col., 2017) encontraron valores mayores en jugadores de fútbol
//   americano: no es un límite.
// - Referencia alta, mujeres: 23,9, el percentil 97,5 de 372 deportistas
//   universitarias (Harty y col., 2019), sin ajuste por estatura.

/// Error habitual del % de grasa medido con bioimpedancia, en puntos.
const fatPctMargin = 6.4;

/// Lo que se separa del 1,80 m se corrige con 6,3 por metro (Kouri, 1995).
const _heightFactor = 6.3;

({double low, double high}) ffmiPopulation(Sex sex) =>
    sex == Sex.male ? (low: 16.7, high: 19.8) : (low: 14.6, high: 16.8);
double ffmiReference(Sex sex) => sex == Sex.male ? 25.0 : 23.9;

double _adjust(double heightCm, Sex sex) => sex == Sex.male ? _heightFactor * (1.80 - heightCm / 100) : 0;

class FfmiResult {
  const FfmiResult({
    required this.value,
    required this.low,
    required this.high,
    required this.leanKg,
    required this.toReferenceKg,
  });

  /// El índice y su margen según lo inexacto del % de grasa.
  final double value, low, high;

  /// Masa magra y cuánta más se necesitaría para la referencia alta (negativo
  /// si ya se pasó).
  final double leanKg, toReferenceKg;
}

/// null si algún dato está fuera de lo razonable.
FfmiResult? ffmiResult({required double weightKg, required double heightCm, required double fatPct, required Sex sex}) {
  if (weightKg < 30 || weightKg > 300 || heightCm < 120 || heightCm > 230 || fatPct < 3 || fatPct > 60) return null;
  final adjust = _adjust(heightCm, sex);
  double at(double fat) => BodyAssessment.ffmi(weightKg, fat.clamp(0, 100).toDouble(), heightCm) + adjust;
  final lean = BodyAssessment.fatFreeMass(weightKg, fatPct);
  final m = heightCm / 100;
  return FfmiResult(
    value: at(fatPct),
    low: at(fatPct + fatPctMargin),
    high: at(fatPct - fatPctMargin),
    leanKg: lean,
    toReferenceKg: (ffmiReference(sex) - adjust) * m * m - lean,
  );
}
