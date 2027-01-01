import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../../core/dates.dart';
import '../../../core/labels.dart';
import '../../../core/units.dart';
import '../../../data/db/database.dart';
import '../../../l10n/app_localizations.dart';
import '../data/session_repository.dart';

/// 75 → "1:15"; 3725 → "1:02:05".
String formatClock(int totalSeconds) {
  final s = totalSeconds.abs();
  final h = s ~/ 3600, m = (s % 3600) ~/ 60, sec = s % 60;
  final ss = sec.toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$ss' : '$m:$ss';
}

/// Repeticiones en reserva: "2", "4+".
String rirLabel(int rir) => rir >= 4 ? '4+' : '$rir';

/// Lee "5:30", "1:02:05" o "45" (minutos) y devuelve segundos.
int? parseClock(String text) {
  final parts = text.trim().split(':');
  if (parts.isEmpty || parts.first.isEmpty) return null;
  final nums = parts.map(int.tryParse).toList();
  if (nums.any((n) => n == null || n < 0)) return null;
  return switch (nums) {
    [final m] => m! * 60,
    [final m, final s] when s! < 60 => m! * 60 + s,
    [final h, final m, final s] when m! < 60 && s! < 60 => h! * 3600 + m * 60 + s,
    _ => null,
  };
}

/// Ritmo por kilómetro o milla, ej. "5:30 /km" (con metros, por km).
String formatPace(double distanceM, int durationS, DistanceUnit distanceUnit) {
  final unit = Units.paceUnit(distanceUnit);
  final d = Units.metersToDisplay(distanceM, unit);
  if (d <= 0) return '–';
  return '${formatClock((durationS / d).round())} /${Units.distanceLabel(unit)}';
}

String formatWeight(double kg, AppSetting settings, {int decimals = 2}) =>
    '${Units.format(Units.kgToDisplay(kg, settings.weightUnit), decimals: decimals)} '
    '${Units.weightLabel(settings.weightUnit)}';

/// Natación: "400 m" o "400 yd", según la piscina.
String formatSwimDistance(double m, AppSetting settings) =>
    '${Units.format(Units.poolToDisplay(m, settings.poolUnit).roundToDouble())} '
    '${Units.poolLabel(settings.poolUnit)}';

/// Ritmo de natación: segundos por 100 m (o 100 yd) → "1:32 /100 m".
String formatSwimPace(double secondsPer100m, AppSetting settings) {
  if (secondsPer100m <= 0) return '–';
  final s = settings.poolUnit == PoolUnit.m ? secondsPer100m : secondsPer100m * Units.metersPerYard;
  return '${formatClock(s.round())} /100 ${Units.poolLabel(settings.poolUnit)}';
}

/// Largos de piscina que suma una distancia (en metros).
double swimLengths(double m, AppSetting settings) =>
    Units.poolToDisplay(m, settings.poolUnit) / settings.poolLength;

/// Velocidad promedio: km/h (o mi/h con millas), ej. "10.5 km/h".
String formatSpeed(double distanceM, int durationS, DistanceUnit distanceUnit) {
  final unit = Units.paceUnit(distanceUnit);
  if (durationS <= 0) return '–';
  final perHour = Units.metersToDisplay(distanceM, unit) / (durationS / 3600);
  return '${Units.format(perHour, decimals: 1)} ${unit == DistanceUnit.mi ? 'mph' : 'km/h'}';
}

String formatDistance(double m, AppSetting settings) =>
    '${Units.format(Units.metersToDisplay(m, settings.distanceUnit),
        decimals: settings.distanceUnit == DistanceUnit.m ? 0 : 2)} '
    '${Units.distanceLabel(settings.distanceUnit)}';

/// Fecha y hora local de una sesión, ej. "19 dic 2026 · 18:05".
String formatSessionDate(BuildContext context, DateTime utc) {
  final local = utc.toLocal();
  final ml = MaterialLocalizations.of(context);
  return '${formatDay(context, local)} · '
      '${ml.formatTimeOfDay(TimeOfDay.fromDateTime(local), alwaysUse24HourFormat: true)}';
}

/// Línea de resumen: "45 min · 5 ejercicios · 18 series · Volumen 4200 kg".
String sessionSummaryLine(AppLocalizations l, SessionSummary s, AppSetting settings) => [
      if (s.duration != null) l.workoutDuration(formatClock(s.duration!.inSeconds)),
      l.summaryExercises(s.exerciseCount),
      if (s.setCount > 0) l.summarySets(s.setCount),
      if (s.volumeKg > 0) l.summaryVolume(formatWeight(s.volumeKg, settings, decimals: 0)),
      if (s.distanceM > 0) formatDistance(s.distanceM, settings),
      if (s.swimDistanceM > 0) formatSwimDistance(s.swimDistanceM, settings),
    ].join(' · ');

/// Título de una sesión: su rutina, la metodología si vino del
/// temporizador, o "Entrenamiento libre".
String sessionTitle(AppLocalizations l, Session s, String? routineName) {
  if (routineName != null) return routineName;
  final json = s.timerConfigJson;
  if (json != null) {
    final name = (jsonDecode(json) as Map)['methodology'] as String?;
    final m = TimerMethodology.values.where((v) => v.name == name);
    if (m.isNotEmpty) return l.methodology(m.first);
  }
  return l.workoutFree;
}

/// Duración corta: «42 min», «1 h» o «1 h 5 min».
String formatMinutes(int seconds) {
  final m = seconds < 0 ? 0 : seconds ~/ 60;
  if (m < 60) return '$m min';
  return m % 60 == 0 ? '${m ~/ 60} h' : '${m ~/ 60} h ${m % 60} min';
}
