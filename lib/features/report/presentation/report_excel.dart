import 'dart:typed_data';
import 'dart:ui' show Color;

import '../../../core/export/xlsx.dart';
import '../../../core/labels.dart';
import '../../../core/units.dart';
import '../../../data/db/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../progress/domain/muscle_sets.dart';
import '../../progress/domain/progress_math.dart';
import '../../workout/presentation/workout_format.dart' show sessionTitle;
import '../domain/report.dart';
import '../domain/report_detail.dart';
import 'report_views.dart';

/// El informe en Excel: una hoja por tema, con números listos para ordenar.
Uint8List buildReportXlsx(AppLocalizations l, ReportData d, ReportLabels labels, AppSetting settings,
    {ReportOptions options = const ReportOptions(), Color? headerColor}) {
  final unit = Units.weightLabel(settings.weightUnit);
  final km = settings.distanceUnit != DistanceUnit.mi;
  double w(double kg) => double.parse(Units.kgToDisplay(kg, settings.weightUnit).toStringAsFixed(1));
  double r1(double v) => double.parse(v.toStringAsFixed(1));

  String metricName(ProgressMetric m) => switch (m) {
    ProgressMetric.oneRm => '${l.metricOneRm} ($unit)',
    ProgressMetric.reps => l.metricReps,
    ProgressMetric.hold => '${l.metricHold} (s)',
    ProgressMetric.pace => '${l.metricPace} (s/${Units.distanceLabel(Units.paceUnit(settings.distanceUnit))})',
    ProgressMetric.swimPace => '${l.metricSwimPace} (s/100 ${Units.poolLabel(settings.poolUnit)})',
    ProgressMetric.swimDistance => '${l.metricSwimDistance} (${Units.poolLabel(settings.poolUnit)})',
    _ => m.name,
  };
  double metricNumber(ProgressMetric m, double v) => switch (m) {
    ProgressMetric.oneRm || ProgressMetric.weight || ProgressMetric.volume => w(v),
    ProgressMetric.pace => (km ? v : v * Units.metersPerMile / 1000).roundToDouble(),
    ProgressMetric.swimPace =>
      (settings.poolUnit == PoolUnit.m ? v : v * Units.metersPerYard).roundToDouble(),
    ProgressMetric.swimDistance => Units.poolToDisplay(v, settings.poolUnit).roundToDouble(),
    _ => r1(v),
  };
  String status(SetsStatus s) => switch (s) {
    SetsStatus.optimal => l.musclesOptimal,
    SetsStatus.high => l.musclesHigh,
    _ => l.musclesLow,
  };
  String result(Trend t) => switch (t) {
    Trend.up => l.reportImproved,
    Trend.down => l.reportWorsened,
    Trend.same => l.reportStable,
  };

  final muscles = d.weeklyMuscleSets.entries.where((e) => e.value > 0).toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final changes = [...d.improved, ...d.worsened, ...d.stable];

  final rgb = ((headerColor ?? ReportColors.greenLight).toARGB32() & 0xFFFFFF)
      .toRadixString(16)
      .padLeft(6, '0')
      .toUpperCase();
  return buildXlsx([
    XlsxSheet(l.xlsSummary, [
      [l.xlsField, l.xlsValue],
      [l.xlsName, d.fullName],
      [l.xlsAge, d.age],
      [l.xlsHeight, d.heightCm],
      [l.xlsGoal, d.goal == null ? null : l.goal(d.goal!)],
      [l.xlsPeriod, labels.periodName],
      if (d.routine case final r?) [l.xlsRoutine, r.name],
      [l.xlsFrom, d.period.from],
      [l.xlsTo, d.period.lastDay],
      [l.xlsGenerated, d.generatedAt],
      [l.xlsSessions, d.sessions.length],
      [l.xlsDurationMin, d.totalDuration.inMinutes],
      [l.xlsVolume(unit), w(d.volumeKg)],
      [l.xlsSets, d.setCount],
      [l.xlsPrevSessions, d.previousSessions],
      [l.xlsPrevVolume(unit), w(d.previousVolumeKg)],
    ]),
    XlsxSheet(l.xlsMuscles, [
      [l.xlsMuscle, l.xlsWeeklySets, l.xlsStatus],
      for (final e in muscles)
        [
          labels.muscleName(e.key),
          r1(e.value),
          status(setsStatus(e.value, settings.weeklySetsMin, settings.weeklySetsMax)),
        ],
    ]),
    XlsxSheet(l.xlsExercises, [
      [l.reportExercise, l.xlsMuscle, l.xlsMetric, l.reportBefore, l.reportNow, l.xlsChangePct, l.xlsResult],
      for (final c in changes)
        [
          labels.exerciseName(c.exerciseId),
          switch (labels.exerciseMuscle(c.exerciseId)) {
            final String id => labels.muscleName(id),
            _ => null,
          },
          metricName(c.metric),
          metricNumber(c.metric, c.before),
          metricNumber(c.metric, c.after),
          r1(c.changePct),
          result(c.trend),
        ],
    ]),
    XlsxSheet(l.xlsSessions, [
      [l.xlsDate, l.xlsRoutine, l.xlsMinutes, l.xlsExerciseCount, l.xlsSets, l.xlsVolume(unit)],
      for (final s in d.sessions)
        [s.date, s.routineName ?? l.workoutFree, s.duration.inMinutes, s.exercises, s.sets, w(s.volumeKg)],
    ]),
    // Detalle serie por serie y recorridos.
    XlsxSheet(l.reportDetail, [
      [
        l.xlsDate,
        l.xlsRoutine,
        l.reportExercise,
        l.reportSet,
        l.reportWeight,
        l.metricReps,
        '${l.metricHold} (s)',
        if (options.rest) '${l.reportRest} (s)',
        '${l.summaryDistance} (m)',
        '${l.workoutTime} (s)',
      ],
      for (final s in d.details)
        for (final e in s.exercises) ...[
          for (final (i, set) in [for (final x in e.sets) if (x.completed) x].indexed)
            [
              s.session.startedAt.toLocal(),
              sessionTitle(l, s.session, s.routineName),
              labels.exerciseName(e.exercise.id),
              i + 1,
              set.weightKg == null ? null : w(set.weightKg!),
              set.reps,
              set.holdS,
              if (options.rest) restGaps([for (final x in e.sets) if (x.completed) x])[i],
              null,
              null,
            ],
          for (final (i, g) in e.segments.indexed)
            [
              s.session.startedAt.toLocal(),
              sessionTitle(l, s.session, s.routineName),
              labels.exerciseName(e.exercise.id),
              i + 1,
              null,
              null,
              null,
              if (options.rest) null,
              r1(g.distanceM),
              g.durationS,
            ],
          for (final (i, x) in [for (final x in e.swims) if (x.completed) x].indexed)
            [
              s.session.startedAt.toLocal(),
              sessionTitle(l, s.session, s.routineName),
              labels.exerciseName(e.exercise.id),
              i + 1,
              null,
              x.reps,
              null,
              if (options.rest) null,
              r1(x.distanceM * x.reps),
              x.timeS == null ? null : x.timeS! * x.reps,
            ],
        ],
    ]),
    XlsxSheet(l.xlsBodyWeight, [
      [l.xlsDate, l.xlsWeight(unit), l.bodyMuscleField(unit), l.bodyFatField, l.bodySkeletalField(unit)],
      for (final b in d.bodyWeights)
        [
          b.date,
          w(b.weightKg),
          b.muscleMassKg == null ? null : w(b.muscleMassKg!),
          b.bodyFatPct,
          b.skeletalMassKg == null ? null : w(b.skeletalMassKg!),
        ],
    ]),
  ], headerRgb: rgb);
}
