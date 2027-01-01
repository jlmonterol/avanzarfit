import '../../../data/db/enums.dart';

/// Nivel de una medida corporal frente a su rango de referencia.
enum BodyLevel { low, normal, high, veryHigh, excellent }

/// Una medida evaluada: su valor y el nivel en que cae.
typedef BodyRating = ({double value, BodyLevel level});

/// Evaluación de la composición corporal con las referencias habituales.
///
/// - IMC (OMS): bajo < 18.5, normal 18.5–24.9, sobrepeso 25–29.9,
///   obesidad ≥ 30. No distingue músculo de grasa: por eso va junto a las
///   otras dos medidas.
/// - Grasa corporal: rangos por sexo y edad de Gallagher et al. (2000),
///   derivados de los límites del IMC (bajo, saludable, alto, muy alto).
/// - Índice de masa libre de grasa (IMLG = masa sin grasa / estatura²):
///   normal 16.7–19.8 kg/m² en hombres y 14.6–16.8 en mujeres (Kyle,
///   Schutz y col., 2003). Por encima, "alto" hasta +2 kg/m² y luego
///   "excelente" (mucho músculo); estos dos cortes son de la app, no un
///   estándar clínico.
abstract final class BodyAssessment {
  static double bmi(double weightKg, double heightCm) {
    final m = heightCm / 100;
    return weightKg / (m * m);
  }

  static BodyRating rateBmi(double weightKg, double heightCm) {
    final v = bmi(weightKg, heightCm);
    final level = v < 18.5
        ? BodyLevel.low
        : v < 25
            ? BodyLevel.normal
            : v < 30
                ? BodyLevel.high
                : BodyLevel.veryHigh;
    return (value: v, level: level);
  }

  /// Límites de grasa (% ) [bajo→saludable, saludable→alto, alto→muy alto]
  /// por sexo y edad (Gallagher 2000; menores de 20 usan 20–39 y mayores
  /// de 79 usan 60–79).
  static List<double> fatCutoffs(Sex sex, int age) {
    final band = age < 40 ? 0 : (age < 60 ? 1 : 2);
    const male = [
      [8.0, 20.0, 25.0],
      [11.0, 22.0, 28.0],
      [13.0, 25.0, 30.0],
    ];
    const female = [
      [21.0, 33.0, 39.0],
      [23.0, 34.0, 40.0],
      [24.0, 36.0, 42.0],
    ];
    return (sex == Sex.male ? male : female)[band];
  }

  static BodyRating rateFat(double fatPct, Sex sex, int age) {
    final c = fatCutoffs(sex, age);
    final level = fatPct < c[0]
        ? BodyLevel.low
        : fatPct < c[1]
            ? BodyLevel.normal
            : fatPct < c[2]
                ? BodyLevel.high
                : BodyLevel.veryHigh;
    return (value: fatPct, level: level);
  }

  /// Masa libre de grasa en kg (todo lo que no es grasa: músculo, huesos,
  /// agua, órganos).
  static double fatFreeMass(double weightKg, double fatPct) => weightKg * (1 - fatPct / 100);

  static double ffmi(double weightKg, double fatPct, double heightCm) {
    final m = heightCm / 100;
    return fatFreeMass(weightKg, fatPct) / (m * m);
  }

  static BodyRating rateFfmi(double weightKg, double fatPct, double heightCm, Sex sex) {
    final v = ffmi(weightKg, fatPct, heightCm);
    final (low, normal) = sex == Sex.male ? (16.7, 19.8) : (14.6, 16.8);
    final level = v < low
        ? BodyLevel.low
        : v <= normal
            ? BodyLevel.normal
            : v <= normal + 2
                ? BodyLevel.high
                : BodyLevel.excellent;
    return (value: v, level: level);
  }

  /// Edad cumplida en [on].
  static int ageOn(DateTime birth, DateTime on) {
    var age = on.year - birth.year;
    if (on.month < birth.month || (on.month == birth.month && on.day < birth.day)) age--;
    return age;
  }
}
