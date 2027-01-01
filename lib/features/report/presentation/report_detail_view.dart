import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/discipline_icon.dart';
import '../../../data/db/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/presentation/muscle_figure.dart';
import '../../workout/data/session_repository.dart';
import '../../workout/presentation/workout_format.dart';
import '../domain/report.dart';
import '../domain/report_detail.dart';
import 'report_palette.dart';
import 'report_views.dart';
import 'report_brand.dart';

TextStyle _head(bool dark) =>
    TextStyle(fontSize: 10, color: dark ? ReportColors.cardMuted : ReportColors.muted, fontWeight: FontWeight.w600);

Widget _section(String text, {bool dark = false}) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Builder(builder: (context) {
        final palette = ReportPalette.of(context);
        return Text(
          text.toUpperCase(),
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: dark ? palette.accent : palette.main,
          ),
        );
      }),
    );

/// Tabla sencilla: la primera columna a la izquierda y las demás a la derecha.
Widget _table(List<String> header, List<List<String>> rows, {bool dark = false}) => Table(
      columnWidths: {
        0: const FlexColumnWidth(),
        for (var i = 1; i < header.length; i++) i: const IntrinsicColumnWidth(),
      },
      children: [
        TableRow(children: [
          for (final (i, h) in header.indexed)
            Padding(
              padding: EdgeInsets.only(left: i == 0 ? 0 : 12, bottom: 2),
              child: Text(h, textAlign: i == 0 ? TextAlign.left : TextAlign.right, style: _head(dark)),
            ),
        ]),
        for (final r in rows)
          TableRow(children: [
            for (final (i, c) in r.indexed)
              Padding(
                padding: EdgeInsets.only(left: i == 0 ? 0 : 12, top: 3),
                child: Text(c, textAlign: i == 0 ? TextAlign.left : TextAlign.right),
              ),
          ]),
      ],
    );

String _speed(double m, int s, AppSetting settings) => s <= 0 || m <= 0 ? '–' : formatSpeed(m, s, settings.distanceUnit);
String _pace(double m, int s, AppSetting settings) => s <= 0 || m <= 0 ? '–' : formatPace(m, s, settings.distanceUnit);

/// Secciones que se agregan al informe según [options]: ejercicios
/// por grupo muscular y recorridos. [dark]: con los colores de la tarjeta.
List<Widget> reportExtraSections(
    AppLocalizations l, ReportData data, ReportLabels labels, AppSetting settings, ReportOptions options,
    {bool dark = false}) {
  final rows = exerciseRows(data.details);
  final strength = rows.where((r) => !r.isDistance).toList();
  final distance = rows.where((r) => r.isDistance).toList();
  final out = <Widget>[];

  if (options.exercisesByMuscle && strength.isNotEmpty) {
    final byMuscle = <String, List<ExerciseReportRow>>{};
    for (final r in strength) {
      final g = labels.exerciseMuscle(r.exercise.id);
      byMuscle.putIfAbsent(g == null ? '' : labels.muscleName(g), () => []).add(r);
    }
    final groups = byMuscle.keys.toList()..sort((a, b) => a.isEmpty ? 1 : (b.isEmpty ? -1 : a.compareTo(b)));
    out.add(_section(l.reportByMuscle, dark: dark));
    final header = [
      l.reportExercise,
      l.xlsSets,
      if (options.totalReps) l.reportTotalReps,
      if (options.maxWeight) l.reportMaxWeight,
      if (options.maxReps) l.reportMaxReps,
    ];
    for (final g in groups) {
      out.add(Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 2),
        child: Text(g.isEmpty ? l.reportOtherMuscles : g, style: const TextStyle(fontWeight: FontWeight.w700)),
      ));
      out.add(_table(header, [
        for (final r in byMuscle[g]!)
          [
            labels.exerciseName(r.exercise.id),
            '${r.sets}',
            if (options.totalReps) r.totalReps > 0 ? '${r.totalReps}' : '–',
            if (options.maxWeight) r.maxWeightKg > 0 ? formatWeight(r.maxWeightKg, settings) : '–',
            if (options.maxReps)
              r.maxReps > 0 ? '${r.maxReps}' : (r.maxHoldS > 0 ? formatClock(r.maxHoldS) : '–'),
          ],
      ], dark: dark));
    }
  }

  if (options.distances && distance.isNotEmpty && dark) {
    // Tarjeta (angosta): cada recorrido con sus datos debajo, sin tabla.
    out.add(_section(l.reportDistances, dark: dark));
    for (final r in distance) {
      final swim = r.swimM > 0;
      final items = <(String, String)>[
        (l.xlsSessions, '${r.sessions}'),
        (l.summaryDistance, swim ? formatSwimDistance(r.swimM, settings) : formatDistance(r.distanceM, settings)),
        (l.workoutTime, swim ? (r.swimS > 0 ? formatClock(r.swimS) : '–') : (r.durationS > 0 ? formatClock(r.durationS) : '–')),
        (l.summarySpeed, swim ? _speed(r.swimTimedM, r.swimS, settings) : _speed(r.timedDistanceM, r.durationS, settings)),
        (
          l.workoutPace,
          swim
              ? (r.swimS > 0 ? formatSwimPace(r.swimS / r.swimTimedM * 100, settings) : '–')
              : _pace(r.timedDistanceM, r.durationS, settings),
        ),
      ];
      out.add(Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 2),
        child: Text(labels.exerciseName(r.exercise.id), style: const TextStyle(fontWeight: FontWeight.w700)),
      ));
      out.add(Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final (label, value) in items)
            Container(
              key: Key('report.card.route.${r.exercise.id}.$label'),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Builder(
                    builder: (context) => Text(value,
                        style: TextStyle(fontWeight: FontWeight.w700, color: ReportPalette.of(context).accent)),
                  ),
                  Text(label, style: const TextStyle(fontSize: 9.5, color: ReportColors.cardMuted)),
                ],
              ),
            ),
        ],
      ));
    }
  } else if (options.distances && distance.isNotEmpty) {
    out.add(_section(l.reportDistances, dark: dark));
    out.add(_table(
      [l.reportExercise, l.xlsSessions, l.summaryDistance, l.workoutTime, l.summarySpeed, l.workoutPace],
      [
        for (final r in distance)
          r.swimM > 0
              ? [
                  labels.exerciseName(r.exercise.id),
                  '${r.sessions}',
                  formatSwimDistance(r.swimM, settings),
                  r.swimS > 0 ? formatClock(r.swimS) : '–',
                  _speed(r.swimTimedM, r.swimS, settings),
                  r.swimS > 0 ? formatSwimPace(r.swimS / r.swimTimedM * 100, settings) : '–',
                ]
              : [
                  labels.exerciseName(r.exercise.id),
                  '${r.sessions}',
                  formatDistance(r.distanceM, settings),
                  r.durationS > 0 ? formatClock(r.durationS) : '–',
                  _speed(r.timedDistanceM, r.durationS, settings),
                  _pace(r.timedDistanceM, r.durationS, settings),
                ],
      ],
      dark: dark,
    ));
  }
  return out;
}

/// Diseño C: detalle de cada entrenamiento del período, serie por serie
/// (para enviarlo, p. ej., a un entrenador). Mismo encabezado del
/// informe; cada ejercicio con la figura de su grupo muscular.
class ReportDetail extends StatelessWidget {
  const ReportDetail({
    super.key,
    required this.data,
    required this.labels,
    required this.settings,
    required this.options,
    this.photo,
  });

  final ReportData data;
  final ReportLabels labels;
  final AppSetting settings;
  final ReportOptions options;
  final ImageProvider? photo;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final palette = ReportPalette.of(context);
    const base = TextStyle(fontSize: 12, color: ReportColors.ink, height: 1.3);

    return Container(
      width: reportSheetWidth,
      color: Colors.white,
      child: ReportWatermark(
        top: reportHeaderHeight,
        child: DefaultTextStyle(
          style: base,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              ReportHeader(
                data: data,
                photo: photo,
                title: switch (data.routine) {
                  (id: _, :final name) => '${l.reportDetailedOf(labels.periodName)} · $name',
                  null => l.reportDetailedOf(labels.periodName),
                },
                titleKey: const Key('report.detail.title'),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (data.details.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(l.reportEmpty, style: const TextStyle(color: ReportColors.muted)),
                      ),
                    for (final d in data.details) ..._session(l, locale, d, palette),
                  ],
                ),
              ),
              Container(
                decoration: const BoxDecoration(border: Border(top: BorderSide(color: ReportColors.line))),
                padding: const EdgeInsets.all(10),
                child: Text(
                  '${l.reportGenerated(DateFormat.yMMMd(locale).add_Hm().format(data.generatedAt))} · AvanzarFIT',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 10, color: ReportColors.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _session(AppLocalizations l, String locale, SessionDetail d, ReportPalette palette) {
    final s = d.session;
    final start = s.startedAt.toLocal();
    final end = s.endedAt?.toLocal();
    final hm = DateFormat.Hm(locale);
    // Carrera, ciclismo, natación: distancia y velocidad de la sesión.
    final t = distanceTotals(exerciseRows([d]));
    final hasDistance = d.exercises.any((e) =>
        e.exercise.measureType == MeasureType.distanceTime || e.exercise.measureType == MeasureType.swim);
    return [
      Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 6),
        child: Row(
          children: [
            DisciplineIcon(d.discipline, size: 18, color: palette.main),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                sessionTitle(l, s, d.routineName).toUpperCase(),
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: palette.main,
                ),
              ),
            ),
          ],
        ),
      ),
      Text(
        [
          '${DateFormat.yMMMEd(locale).format(start)} · ${hm.format(start)}${end == null ? '' : ' – ${hm.format(end)}'}',
          if (end != null) '${l.summaryDuration}: ${formatClock(end.difference(start).inSeconds)}',
          if (hasDistance) ...[
            '${l.summaryDistance}: ${t.cardioM + t.swimM > 0 ? [
                if (t.cardioM > 0) formatDistance(t.cardioM, settings),
                if (t.swimM > 0) formatSwimDistance(t.swimM, settings),
              ].join(' + ') : '–'}',
            if (t.cardioS > 0 && t.cardioTimedM > 0)
              '${l.summarySpeed}: ${formatSpeed(t.cardioTimedM, t.cardioS, settings.distanceUnit)}'
            else if (t.swimS > 0 && t.swimTimedM > 0)
              '${l.summarySpeed}: ${formatSpeed(t.swimTimedM, t.swimS, settings.distanceUnit)}',
          ],
        ].join(' · '),
        key: Key('report.detail.session.${s.id}'),
        style: const TextStyle(color: ReportColors.muted),
      ),
      if (s.notes != null) Text('${l.notes}: ${s.notes}', style: const TextStyle(fontStyle: FontStyle.italic)),
      for (final e in d.exercises) ..._exercise(l, e, palette),
    ];
  }

  List<Widget> _exercise(AppLocalizations l, SessionExerciseDetail e, ReportPalette palette) {
    final name = Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text(labels.exerciseName(e.exercise.id), style: const TextStyle(fontWeight: FontWeight.w700)),
    );
    final out = <Widget>[];
    final sets = [for (final s in e.sets) if (s.completed) s];
    if (sets.isNotEmpty) {
      final gaps = restGaps(sets);
      final showRest = options.rest && gaps.any((g) => g != null);
      final hold = e.exercise.measureType == MeasureType.holdTime;
      final anyWeight = sets.any((s) => (s.weightKg ?? 0) > 0);
      out.add(_table(
        [
          l.reportSet,
          if (anyWeight) l.reportWeight,
          hold ? l.metricHold : l.metricReps,
          if (showRest) l.reportRest,
        ],
        [
          for (final (i, s) in sets.indexed)
            [
              '${i + 1}${s.isWarmup ? ' (${l.reportWarmup})' : ''}${s.isFailure ? ' · ${l.reportFailure}' : s.rir == null ? '' : ' · ${l.rirValue(rirLabel(s.rir!))}'}',
              if (anyWeight) (s.weightKg ?? 0) > 0 ? formatWeight(s.weightKg!, settings) : '–',
              hold ? (s.holdS == null ? '–' : formatClock(s.holdS!)) : (s.reps == null ? '–' : '${s.reps}'),
              if (showRest) gaps[i] == null ? '–' : formatClock(gaps[i]!),
            ],
        ],
      ));
    }
    if (e.segments.isNotEmpty) {
      out.add(_table(
        [l.reportSegment, l.summaryDistance, l.workoutTime, l.summarySpeed, l.workoutPace],
        [
          for (final (i, g) in e.segments.indexed)
            [
              '${i + 1}',
              formatDistance(g.distanceM, settings),
              g.durationS == null ? '–' : formatClock(g.durationS!),
              _speed(g.distanceM, g.durationS ?? 0, settings),
              _pace(g.distanceM, g.durationS ?? 0, settings),
            ],
        ],
      ));
    } else if (e.exercise.measureType == MeasureType.distanceTime) {
      out.add(Text(l.reportNoRoute, style: const TextStyle(color: ReportColors.muted)));
    }
    final swims = [for (final w in e.swims) if (w.completed) w];
    if (swims.isNotEmpty) {
      out.add(_table(
        [l.reportSet, l.summaryDistance, l.workoutTime, l.workoutPace],
        [
          for (final (i, w) in swims.indexed)
            [
              '${i + 1}',
              '${w.reps} × ${formatSwimDistance(w.distanceM, settings)}',
              w.timeS == null ? '–' : formatClock(w.timeS!),
              w.timeS == null || w.distanceM <= 0 ? '–' : formatSwimPace(w.timeS! / w.distanceM * 100, settings),
            ],
        ],
      ));
    }
    if (out.isEmpty) return const [];
    final group = labels.exerciseMuscle(e.exercise.id);
    // Running, ciclismo y natación: el ícono de la disciplina en lugar de la
    // figura muscular.
    final distanceExercise =
        e.exercise.measureType == MeasureType.distanceTime || e.exercise.measureType == MeasureType.swim;
    final caption = distanceExercise ? labels.disciplineName?.call(e.exercise.discipline) : (group == null ? null : labels.muscleName(group));
    return [
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Figura del grupo muscular y su nombre debajo.
            SizedBox(
              width: 76,
              child: Column(
                children: [
                  if (distanceExercise)
                    SizedBox(
                      key: Key('report.detail.figure.${e.entry.id}'),
                      height: 52,
                      child: Center(
                        child: DisciplineIcon(e.exercise.discipline, size: 36, color: palette.figure),
                      ),
                    )
                  else
                    MuscleFigure(
                      key: Key('report.detail.figure.${e.entry.id}'),
                      groupKey: group == null ? null : labels.muscleKey?.call(group),
                      also: [
                        for (final g in labels.exerciseOtherMuscles?.call(e.exercise.id) ?? const <String>[])
                          ?labels.muscleKey?.call(g),
                      ],
                      height: 64,
                      body: ReportColors.tile,
                      outline: const Color(0xFF7C8894),
                      active: muscleColors(Brightness.light).main,
                      activeAlso: muscleColors(Brightness.light).also,
                    ),
                  if (caption != null)
                    Text(
                      caption,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 9.5, color: ReportColors.muted, height: 1.15),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  name,
                  ...out,
                  if (e.entry.notes != null) Text(e.entry.notes!, style: const TextStyle(color: ReportColors.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    ];
  }
}
