import 'package:material_ui/material_ui.dart' show BuildContext;

import '../../../core/dates.dart';
import '../../../core/units.dart';
import '../../../data/db/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../workout/presentation/workout_format.dart';
import '../domain/achievements.dart';

/// Forma de una palabra según el sexo del perfil, para los textos.
String _sexKey(Sex? sex) => sex?.name ?? 'other';

String achievementLevelName(AppLocalizations l, int level, Sex? sex) => switch (level) {
      1 => l.achLevel1(_sexKey(sex)),
      2 => l.achLevel2(_sexKey(sex)),
      3 => l.achLevel3,
      4 => l.achLevel4(_sexKey(sex)),
      5 => l.achLevel5,
      _ => l.achLevel6(_sexKey(sex)),
    };

String achievementLevelHint(AppLocalizations l, int level) => switch (level) {
      1 => l.achLevelHint1,
      2 => l.achLevelHint2,
      3 => l.achLevelHint3,
      4 => l.achLevelHint4,
      5 => l.achLevelHint5,
      _ => l.achLevelHint6,
    };

/// Cuándo se ganó: día y hora, o solo el día si no se sabe la hora.
String achievementDate(BuildContext context, DateTime at) => at.hour == 0 && at.minute == 0 && at.second == 0
    ? formatDay(context, at)
    : formatSessionDate(context, at);

String achievementGroupName(AppLocalizations l, AchievementGroup g) => switch (g) {
      AchievementGroup.constancy => l.achGroupConstancy,
      AchievementGroup.strength => l.achGroupStrength,
      AchievementGroup.improvement => l.achGroupImprovement,
      AchievementGroup.calisthenics => l.achGroupCalisthenics,
      AchievementGroup.distance => l.achGroupDistance,
    };

String achievementFamilyName(AppLocalizations l, AchievementFamily f) => switch (f) {
      AchievementFamily.streak => l.achFamilyStreak,
      AchievementFamily.calendar => l.achFamilyCalendar,
      AchievementFamily.days => l.achFamilyDays,
      AchievementFamily.bench => l.achFamilyBench,
      AchievementFamily.squat => l.achFamilySquat,
      AchievementFamily.deadlift => l.achFamilyDeadlift,
      AchievementFamily.hipThrust => l.achFamilyHipThrust,
      AchievementFamily.volume => l.achFamilyVolume,
      AchievementFamily.records => l.achFamilyRecords,
      AchievementFamily.goals => l.achFamilyGoals,
      AchievementFamily.pullUps => l.achFamilyPullUps,
      AchievementFamily.pushUps => l.achFamilyPushUps,
      AchievementFamily.muscleUps => l.achFamilyMuscleUps,
      AchievementFamily.oneArmPullUps => l.achFamilyOneArmPullUps,
      AchievementFamily.plank => l.achFamilyPlank,
      AchievementFamily.handstand => l.achFamilyHandstand,
      AchievementFamily.frontLever => l.achFamilyFrontLever,
      AchievementFamily.planche => l.achFamilyPlanche,
      AchievementFamily.run => l.achFamilyRun,
      AchievementFamily.ride => l.achFamilyRide,
      AchievementFamily.swim => l.achFamilySwim,
    };

/// Kilos del nivel en la unidad elegida: 100 kg son 220 lb (redondeado).
String _liftTier(double tier, WeightUnit unit) =>
    Units.format(unit == WeightUnit.kg ? tier : tier * 2.2, decimals: 0);

/// Número y unidad que van en la medalla.
(String, String) medalLabel(AppLocalizations l, Achievement a, AppSetting settings) {
  final n = Units.format(a.tier);
  return switch (a.family) {
    _ when a.family.isLift => (
        _liftTier(a.tier, settings.weightUnit),
        Units.weightLabel(settings.weightUnit).toUpperCase()
      ),
    AchievementFamily.volume => (n, 'T'),
    AchievementFamily.plank => (n, 'MIN'),
    AchievementFamily.run || AchievementFamily.ride => (n, 'KM'),
    AchievementFamily.swim => (n, 'M'),
    AchievementFamily.pullUps ||
    AchievementFamily.pushUps ||
    AchievementFamily.muscleUps ||
    AchievementFamily.oneArmPullUps =>
      (n, 'REPS'),
    _ when a.family.isSkill => ('', ''),
    _ => (n, ''),
  };
}

String achievementName(AppLocalizations l, Achievement a, AppSetting settings) {
  final n = a.tier.round(), s = Units.format(a.tier);
  if (a.isCrown) {
    final sex = _sexKey(a.sex);
    return switch (a.family) {
      AchievementFamily.bench => l.achCrownBench(sex),
      AchievementFamily.squat => l.achCrownSquat(sex),
      AchievementFamily.deadlift => l.achCrownDeadlift(sex),
      _ => l.achCrownHipThrust(sex),
    };
  }
  return switch (a.family) {
    AchievementFamily.streak => l.achNameStreak(n),
    AchievementFamily.calendar => l.achNameCalendar(n),
    AchievementFamily.days => l.achNameDays(n),
    AchievementFamily.volume => l.achNameVolume(n),
    AchievementFamily.records => l.achNameRecords(n),
    AchievementFamily.goals => l.achNameGoals(n),
    AchievementFamily.pullUps => l.achNamePullUps(n),
    AchievementFamily.pushUps => l.achNamePushUps(n),
    AchievementFamily.muscleUps => l.achNameMuscleUps(n),
    AchievementFamily.oneArmPullUps => l.achNameOneArmPullUps(n),
    AchievementFamily.plank => l.achNamePlank(n),
    _ when a.family.isSkill => achievementFamilyName(l, a.family),
    AchievementFamily.run => l.achNameRun(s),
    AchievementFamily.ride => l.achNameRide(s),
    AchievementFamily.swim => l.achNameSwim(s),
    _ => '${achievementFamilyName(l, a.family)}: '
        '${_liftTier(a.tier, settings.weightUnit)} ${Units.weightLabel(settings.weightUnit)}',
  };
}

/// Cómo se consigue.
String achievementHow(AppLocalizations l, Achievement a, AppSetting settings) {
  final n = a.tier.round(), s = Units.format(a.tier);
  final w = '${_liftTier(a.tier, settings.weightUnit)} ${Units.weightLabel(settings.weightUnit)}';
  return switch (a.family) {
    AchievementFamily.streak => l.achHowStreak(n, streakDaysPerWeek),
    AchievementFamily.calendar => l.achHowCalendar(n),
    AchievementFamily.days => l.achHowDays(n),
    AchievementFamily.bench => l.achHowBench(w),
    AchievementFamily.squat => l.achHowSquat(w),
    AchievementFamily.deadlift => l.achHowDeadlift(w),
    AchievementFamily.hipThrust => l.achHowHipThrust(w),
    AchievementFamily.volume => l.achHowVolume(n),
    AchievementFamily.records => l.achHowRecords(n),
    AchievementFamily.goals => l.achHowGoals(n),
    AchievementFamily.pullUps => l.achHowPullUps(n),
    AchievementFamily.pushUps => l.achHowPushUps(n),
    AchievementFamily.muscleUps => l.achHowMuscleUps(n),
    AchievementFamily.oneArmPullUps => l.achHowOneArmPullUps(n),
    AchievementFamily.plank => l.achHowPlank(n),
    AchievementFamily.handstand => l.achHowHandstand,
    AchievementFamily.frontLever => l.achHowFrontLever,
    AchievementFamily.planche => l.achHowPlanche,
    // Media maratón, maratón y 100 km en bici suelen hacerse en competencia.
    AchievementFamily.run => a.tier > 21 ? l.achHowRunRace(s) : l.achHowRun(s),
    AchievementFamily.ride => a.tier >= 100 ? l.achHowRideRace(s) : l.achHowRide(s),
    AchievementFamily.swim => l.achHowSwim(s),
  };
}

/// Felicitación al ganarlo.
String achievementDone(AppLocalizations l, Achievement a) => switch (a.family) {
      AchievementFamily.streak => l.achDoneStreak,
      AchievementFamily.calendar => l.achDoneCalendar,
      AchievementFamily.days => a.tier == 1 ? l.achDoneFirstDay : l.achDoneDays,
      AchievementFamily.volume => l.achDoneVolume,
      AchievementFamily.records => l.achDoneRecords,
      AchievementFamily.goals => l.achDoneGoals,
      AchievementFamily.run || AchievementFamily.ride || AchievementFamily.swim => l.achDoneDistance,
      _ when a.family.group == AchievementGroup.calisthenics => l.achDoneCalisthenics,
      _ => l.achDoneLift,
    };

/// «Llevas 100 de 125 kg».
String achievementProgress(AppLocalizations l, Achievement a, AppSetting settings) {
  // Hacia abajo: no debe parecer completo si aún falta.
  String cut(double v) => Units.format((v * 10 + 1e-6).floorToDouble() / 10, decimals: 1);
  final (tier, _) = medalLabel(l, a, settings);
  return switch (a.family) {
    _ when a.family.isLift => l.achProgress(cut(Units.kgToDisplay(a.current, settings.weightUnit)),
        '$tier ${Units.weightLabel(settings.weightUnit)}'),
    _ when a.family.isSkill => l.achPending,
    AchievementFamily.volume => l.achProgress(cut(a.current), '$tier t'),
    AchievementFamily.plank => l.achProgress(formatClock((a.current * 60).round()), formatClock(a.tier.round() * 60)),
    AchievementFamily.run || AchievementFamily.ride => l.achProgress(cut(a.current), '$tier km'),
    AchievementFamily.swim => l.achProgress('${a.current.floor()}', '$tier m'),
    _ => l.achProgress('${a.current.floor()}', tier),
  };
}
