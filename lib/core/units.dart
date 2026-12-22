import '../data/db/database.dart';

/// Conversión entre las unidades internas (kg, metros, cm) y las que la
/// persona eligió en Ajustes. La base siempre guarda unidades internas.
abstract final class Units {
  static const kgPerLb = 0.45359237;
  static const metersPerMile = 1609.344;
  static const cmPerInch = 2.54;
  static const metersPerYard = 0.9144;

  /// Distancia de natación en la unidad de la piscina (metros o yardas).
  static double poolToDisplay(double m, PoolUnit unit) => unit == PoolUnit.m ? m : m / metersPerYard;
  static double displayToPool(double value, PoolUnit unit) => unit == PoolUnit.m ? value : value * metersPerYard;
  static String poolLabel(PoolUnit unit) => unit == PoolUnit.m ? 'm' : 'yd';

  static double kgToDisplay(double kg, WeightUnit unit) =>
      unit == WeightUnit.kg ? kg : kg / kgPerLb;

  static double displayToKg(double value, WeightUnit unit) =>
      unit == WeightUnit.kg ? value : value * kgPerLb;

  /// Estatura: cm si se usa kg, pulgadas si se usa lb.
  static double cmToDisplay(double cm, WeightUnit unit) =>
      unit == WeightUnit.kg ? cm : cm / cmPerInch;

  static double displayToCm(double value, WeightUnit unit) =>
      unit == WeightUnit.kg ? value : value * cmPerInch;

  static double metersToDisplay(double m, DistanceUnit unit) => switch (unit) {
        DistanceUnit.km => m / 1000,
        DistanceUnit.mi => m / metersPerMile,
        DistanceUnit.m => m,
      };

  static double displayToMeters(double value, DistanceUnit unit) => switch (unit) {
        DistanceUnit.km => value * 1000,
        DistanceUnit.mi => value * metersPerMile,
        DistanceUnit.m => value,
      };

  /// Unidad del ritmo: por milla con millas; si no, por km (un ritmo por
  /// metro no se usa).
  static DistanceUnit paceUnit(DistanceUnit unit) => unit == DistanceUnit.mi ? DistanceUnit.mi : DistanceUnit.km;

  static String weightLabel(WeightUnit unit) => unit.name;

  /// Ajustes con la unidad de peso propia del ejercicio, si tiene una.
  static AppSetting forExercise(AppSetting settings, WeightUnit? exerciseUnit) =>
      exerciseUnit == null || exerciseUnit == settings.weightUnit
          ? settings
          : settings.copyWith(weightUnit: exerciseUnit);
  static String heightLabel(WeightUnit unit) =>
      unit == WeightUnit.kg ? 'cm' : 'in';
  static String distanceLabel(DistanceUnit unit) => unit.name;

  /// Separador decimal del idioma de la app; lo fija [AvanzarFitApp].
  static String decimalSeparator = '.';

  /// Número con exactamente [decimals] decimales: 25 → "25,0".
  static String fixed(double value, int decimals) =>
      value.toStringAsFixed(decimals).replaceFirst('.', decimalSeparator);

  /// Número con hasta [decimals] decimales, sin ceros sobrantes:
  /// 60 → "60", 62.5 → "62,5" en español y "62.5" en inglés.
  static String format(double value, {int decimals = 2}) {
    var s = value.toStringAsFixed(decimals);
    if (s.contains('.')) {
      s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
    }
    return s.replaceFirst('.', decimalSeparator);
  }

  /// Lee un número escrito por la persona; acepta coma o punto decimal.
  static double? parse(String text) {
    final t = text.trim().replaceAll(',', '.');
    if (t.isEmpty) return null;
    return double.tryParse(t);
  }
}

/// Edad cumplida a la fecha [today].
int ageAt(DateTime birthDate, DateTime today) {
  var age = today.year - birthDate.year;
  final hadBirthday = today.month > birthDate.month ||
      (today.month == birthDate.month && today.day >= birthDate.day);
  if (!hadBirthday) age--;
  return age;
}
