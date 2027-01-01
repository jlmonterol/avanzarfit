import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/labels.dart';
import '../../../core/units.dart';
import '../../../data/db/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../progress/domain/muscle_sets.dart';
import '../../progress/presentation/progress_widgets.dart';
import '../domain/report.dart';
import '../domain/report_detail.dart';
import '../../workout/presentation/workout_format.dart';
import 'report_detail_view.dart';
import 'report_palette.dart';
import 'report_brand.dart';

/// Nombres ya traducidos que necesitan las vistas y el Excel.
class ReportLabels {
  const ReportLabels({
    required this.exerciseName,
    required this.muscleName,
    required this.exerciseMuscle,
    required this.periodName,
    this.muscleKey,
    this.exerciseOtherMuscles,
    this.disciplineName,
  });

  final String Function(String exerciseId) exerciseName;
  final String Function(String muscleGroupId) muscleName;

  /// Grupo muscular principal de un ejercicio (id), si tiene.
  final String? Function(String exerciseId) exerciseMuscle;

  /// "1 mes", "3 meses", "Personalizado"…
  final String periodName;

  /// Clave del catálogo base de un grupo muscular (chest, quads…), para su
  /// figura.
  final String? Function(String muscleGroupId)? muscleKey;

  /// Los otros grupos que trabaja un ejercicio (ids).
  final List<String> Function(String exerciseId)? exerciseOtherMuscles;

  /// Nombre de una disciplina (Running, Natación…).
  final String Function(Discipline discipline)? disciplineName;
}

/// Colores fijos del informe (los del tema de la app, en [ReportPalette]): la imagen se ve igual en tema claro u oscuro.
abstract final class ReportColors {
  static const green = Color(0xFF2E7D32);
  static const greenLight = Color(0xFFE8F5E9);
  static const greenBar = Color(0xFF43A047);
  static const ink = Color(0xFF1C2939);
  static const muted = Color(0xFF5F6B78);
  static const red = Color(0xFFE53935);
  static const orange = Color(0xFFFB8C00);
  static const tile = Color(0xFFF5F7F8);
  static const track = Color(0xFFEDF0F2);
  static const line = Color(0xFFE3E7EA);
  static const accent = Color(0xFF7BD88F);
  static const cardMuted = Color(0xFFB9C4CF);
}

/// Ancho lógico de cada vista; al exportar se escala a 1080 px.
const reportSheetWidth = 540.0;
const reportCardWidth = 360.0;
const reportCardHeight = 640.0;

String formatPct(double v) => '${v >= 0 ? '+' : '−'}${Units.fixed(v.abs(), 1)} %';

/// "14 h 05 min" o "45 min".
String formatHours(Duration d) {
  final h = d.inHours, m = d.inMinutes % 60;
  return h > 0 ? '$h h ${m.toString().padLeft(2, '0')} min' : '$m min';
}

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  return (parts.first[0] + (parts.length > 1 ? parts[1][0] : '')).toUpperCase();
}

String reportDates(BuildContext context, ReportPeriod p) {
  final fmt = DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag());
  if (DateUtils.isSameDay(p.from, p.lastDay)) return fmt.format(p.from);
  return '${fmt.format(p.from)} – ${fmt.format(p.lastDay)}';
}

/// Datos personales en una línea: "38 años · 1,75 m · Objetivo: …", y la
/// división entrenada si la hay.
List<String> _personal(AppLocalizations l, ReportData d, {bool goalPrefix = true}) => [
  if (d.age != null) l.reportAge(d.age!),
  if (d.heightCm != null) '${Units.format(d.heightCm! / 100, decimals: 2)} m',
  if (d.goal != null) goalPrefix ? l.reportGoal(l.goal(d.goal!)) : l.goal(d.goal!),
  if (reportSplitName(l, d.splitTypes) case final split?) l.reportSplit(split),
];

/// "Torso-Pierna"; con varias divisiones, "Híbrida (Torso-Pierna, Full
/// Body)". Null si ninguna rutina pertenece a una división.
String? reportSplitName(AppLocalizations l, List<SplitType> types) => switch (types) {
  [] => null,
  [final t] => l.splitTypeName(t),
  _ => '${l.splitTypeName(SplitType.hybrid)} (${types.map(l.splitTypeName).join(', ')})',
};

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, required this.photo, required this.size, this.border});
  final String name;
  final ImageProvider? photo;
  final double size;
  final Color? border;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: border == null ? null : Border.all(color: border!, width: 3),
      gradient: LinearGradient(
        colors: [
          Color.lerp(ReportPalette.of(context).main, Colors.white, 0.35)!,
          ReportPalette.of(context).main,
        ],
      ),
      image: photo == null ? null : DecorationImage(image: photo!, fit: BoxFit.cover),
    ),
    alignment: Alignment.center,
    child: photo == null
        ? Text(
            _initials(name),
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: size * 0.34),
          )
        : null,
  );
}

/// Encabezado de los informes en hoja: foto, nombre, tipo de informe con su
/// período y fechas, y edad, estatura y objetivo.
class ReportHeader extends StatelessWidget {
  const ReportHeader({super.key, required this.data, required this.photo, required this.title, this.titleKey});
  final ReportData data;
  final ImageProvider? photo;

  /// "Informe · 1 mes", "Informe detallado · Día"…
  final String title;
  final Key? titleKey;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      key: const Key('report.header'),
      color: ReportPalette.of(context).header,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          _Avatar(name: data.fullName, photo: photo, size: 68),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.fullName.isEmpty ? 'AvanzarFIT' : data.fullName,
                  key: const Key('report.name'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                Text(
                  '$title · ${reportDates(context, data.period)}',
                  key: titleKey,
                  style: const TextStyle(color: ReportColors.muted),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final t in _personal(l, data))
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(t, style: const TextStyle(fontSize: 11)),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const ReportLogo(),
        ],
      ),
    );
  }
}

/// Indicadores de distancia del período: recorridos y natación.
List<(String, String)> distanceKpis(AppLocalizations l, ReportData data, AppSetting settings) {
  final t = distanceTotals(exerciseRows(data.details));
  return [
    if (t.cardioM > 0) ...[
      (formatDistance(t.cardioM, settings), l.summaryDistance),
      if (t.cardioS > 0) (formatClock(t.cardioS), l.summaryCardioTime),
      if (t.cardioS > 0 && t.cardioTimedM > 0)
        (formatSpeed(t.cardioTimedM, t.cardioS, settings.distanceUnit), l.summarySpeed),
    ],
    if (t.swimM > 0) ...[
      (formatSwimDistance(t.swimM, settings), l.reportSwimDistance),
      if (t.swimS > 0 && t.swimTimedM > 0)
        (formatSpeed(t.swimTimedM, t.swimS, settings.distanceUnit), l.summarySpeed),
    ],
  ];
}

Color _statusColor(SetsStatus s) => switch (s) {
  SetsStatus.optimal => ReportColors.greenBar,
  SetsStatus.high => ReportColors.red,
  _ => ReportColors.orange,
};

/// Diseño A: ficha completa, vertical.
class ReportSheet extends StatelessWidget {
  const ReportSheet({
    super.key,
    required this.data,
    required this.labels,
    required this.settings,
    required this.photo,
    this.options = const ReportOptions(),
  });

  final ReportData data;
  final ReportLabels labels;
  final AppSetting settings;
  final ImageProvider? photo;

  /// Secciones adicionales elegidas en "Personalizar".
  final ReportOptions options;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final palette = ReportPalette.of(context);
    const base = TextStyle(fontSize: 12, color: ReportColors.ink, height: 1.3);
    final unit = Units.weightLabel(settings.weightUnit);
    final change = data.volumeChangePct;
    final extra = reportExtraSections(l, data, labels, settings, options);
    final distance = distanceKpis(l, data, settings);
    final muscles = data.weeklyMuscleSets.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final min = settings.weeklySetsMin, max = settings.weeklySetsMax;
    final scale = [max * 1.5, ...muscles.map((e) => e.value)].reduce((a, b) => a > b ? a : b);

    Widget section(String text) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: palette.main,
        ),
      ),
    );

    Widget kpi(String value, String label, {String? extra, Color? extraColor}) => Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: ReportColors.tile, borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            Text(label, style: const TextStyle(fontSize: 10, color: ReportColors.muted)),
            if (extra != null)
              Text(
                extra,
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: extraColor),
              ),
          ],
        ),
      ),
    );

    Widget changesTable(List<ExerciseChange> list, bool up) => Table(
      columnWidths: const {
        0: FlexColumnWidth(),
        1: IntrinsicColumnWidth(),
        2: IntrinsicColumnWidth(),
        3: IntrinsicColumnWidth(),
      },
      children: [
        TableRow(
          children: [
            for (final (i, h) in [l.reportExercise, l.reportBefore, l.reportNow, l.reportChange].indexed)
              Padding(
                padding: EdgeInsets.only(left: i == 0 ? 0 : 12, bottom: 2),
                child: Text(
                  h,
                  textAlign: i == 0 ? TextAlign.left : TextAlign.right,
                  style: const TextStyle(
                    fontSize: 10,
                    color: ReportColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        for (final c in list)
          TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(labels.exerciseName(c.exerciseId)),
              ),
              for (final v in [c.before, c.after])
                Padding(
                  padding: const EdgeInsets.only(left: 12, top: 3),
                  child: Text(formatMetric(c.metric, v, settings), textAlign: TextAlign.right),
                ),
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 3),
                child: Text(
                  '${up ? '▲' : '▼'} ${formatPct(c.changePct).substring(1)}',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: up ? ReportColors.greenBar : ReportColors.red,
                  ),
                ),
              ),
            ],
          ),
      ],
    );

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
              ReportHeader(data: data, photo: photo, title: l.reportOf(labels.periodName)),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (options.generalSummary || (options.distanceSummary && distance.isNotEmpty))
                      section(l.reportSummary),
                    if (options.generalSummary)
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          kpi('${data.sessions.length}', l.reportSessions),
                          kpi(formatHours(data.totalDuration), l.reportDuration),
                          // Solo distancia (carrera, ciclismo, natación): no
                          // aplican el volumen en kg ni las series.
                          if (data.volumeKg > 0 || distance.isEmpty)
                            kpi(
                              Units.format(Units.kgToDisplay(data.volumeKg, settings.weightUnit), decimals: 0),
                              l.reportVolume(unit),
                              extra: change == null ? null : l.reportVsPrevious(formatPct(change)),
                              extraColor: change == null || change >= 0
                                  ? ReportColors.greenBar
                                  : ReportColors.red,
                            ),
                          if (data.volumeKg > 0 || distance.isEmpty) kpi('${data.setCount}', l.reportSets),
                        ],
                      ),
                    ),
                    if (options.distanceSummary && distance.isNotEmpty) ...[
                      if (options.generalSummary) const SizedBox(height: 6),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [for (final (v, label) in distance) kpi(v, label)],
                        ),
                      ),
                    ],
                    section(l.reportMuscles(min, max)),
                    if (muscles.isEmpty)
                      Text(l.reportNoMuscles, style: const TextStyle(color: ReportColors.muted))
                    else
                      for (final e in muscles)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 130,
                                child: Text(labels.muscleName(e.key), overflow: TextOverflow.ellipsis),
                              ),
                              Expanded(
                                child: LayoutBuilder(
                                  builder: (context, box) {
                                    final w = box.maxWidth;
                                    return SizedBox(
                                      height: 12,
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Positioned(
                                            left: 0,
                                            right: 0,
                                            top: 2,
                                            height: 8,
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                color: ReportColors.track,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            left: w * min / scale,
                                            width: w * (max - min) / scale,
                                            top: 0,
                                            bottom: 0,
                                            child: const DecoratedBox(
                                              decoration: BoxDecoration(
                                                border: Border.symmetric(
                                                  vertical: BorderSide(color: Color(0xFF9AA5B1)),
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            left: 0,
                                            top: 2,
                                            height: 8,
                                            width: w * (e.value / scale).clamp(0.0, 1.0),
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                color: _statusColor(setsStatus(e.value, min, max)),
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 40,
                                child: Text(
                                  Units.format(e.value, decimals: 1),
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                        ),
                    section(l.reportImproved),
                    if (data.changes.isEmpty)
                      Text(l.reportNoChanges, style: const TextStyle(color: ReportColors.muted))
                    else ...[
                      if (data.improved.isEmpty)
                        const Text('—', style: TextStyle(color: ReportColors.muted))
                      else
                        changesTable(data.improved, true),
                      section(l.reportWorsened),
                      if (data.worsened.isEmpty)
                        const Text('—', style: TextStyle(color: ReportColors.muted))
                      else
                        changesTable(data.worsened, false),
                      if (data.stable.isNotEmpty) ...[
                        section(l.reportStable),
                        Text(
                          data.stable.map((c) => labels.exerciseName(c.exerciseId)).join(', '),
                          style: const TextStyle(color: ReportColors.muted),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        l.reportCompareHint,
                        style: const TextStyle(fontSize: 9.5, color: ReportColors.muted),
                      ),
                    ],
                    ...extra,
                  ],
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: ReportColors.line)),
                ),
                padding: const EdgeInsets.all(10),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text:
                            '${l.reportGenerated(DateFormat.yMMMd(locale).add_Hm().format(data.generatedAt))} · ',
                      ),
                      TextSpan(
                        text: 'AvanzarFIT',
                        style: TextStyle(color: palette.main, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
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
}

/// Diseño B: tarjeta vertical (9:16 o más alta si hay más datos) para
/// compartir. Lleva los mismos datos de la hoja.
class ReportCard extends StatelessWidget {
  const ReportCard({
    super.key,
    required this.data,
    required this.labels,
    required this.settings,
    required this.photo,
    this.options = const ReportOptions(),
  });

  final ReportData data;
  final ReportLabels labels;
  final AppSetting settings;
  final ImageProvider? photo;
  final ReportOptions options;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final palette = ReportPalette.of(context);
    final change = data.volumeChangePct;
    final min = settings.weeklySetsMin, max = settings.weeklySetsMax;
    final muscles = data.weeklyMuscleSets.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final statuses = [for (final e in muscles) setsStatus(e.value, min, max)];
    int countOf(SetsStatus s) => statuses.where((x) => x == s).length;
    final scale = [max * 1.5, ...muscles.map((e) => e.value)].reduce((a, b) => a > b ? a : b);
    final distance = distanceKpis(l, data, settings);
    final strength = data.volumeKg > 0 || distance.isEmpty;
    final extra = reportExtraSections(l, data, labels, settings, options, dark: true);

    Widget tile(String value, String label) => Expanded(
      child: Container(
        margin: const EdgeInsets.all(5),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: palette.accent),
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: ReportColors.cardMuted),
            ),
          ],
        ),
      ),
    );

    Widget tiles(List<(String, String)> items) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final (v, label) in items) tile(v, label)],
      ),
    );

    Widget section(String t) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Text(
        t.toUpperCase(),
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: palette.accent,
        ),
      ),
    );

    Widget changeRow(ExerciseChange c, bool up) => Container(
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(labels.exerciseName(c.exerciseId), maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 10),
          Text(
            '${formatMetric(c.metric, c.before, settings)} → ${formatMetric(c.metric, c.after, settings)}  ',
            style: const TextStyle(fontSize: 10.5, color: ReportColors.cardMuted),
          ),
          Text(
            formatPct(c.changePct),
            style: TextStyle(color: up ? ReportColors.accent : ReportColors.red, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );

    final volume =
        '${Units.format(Units.kgToDisplay(data.volumeKg, settings.weightUnit), decimals: 0)} '
        '${Units.weightLabel(settings.weightUnit)}';
    final stats = <(String, String)>[
      if (options.generalSummary) ...[
        ('${data.sessions.length}', l.reportSessions),
        (formatHours(data.totalDuration), l.reportTraining),
        if (strength) (volume, change == null ? l.metricVolume : '${l.metricVolume} · ${formatPct(change)}'),
        if (strength) ('${data.setCount}', l.reportSets),
      ],
      if (options.distanceSummary) ...distance,
    ];
    return Container(
      width: reportCardWidth,
      constraints: const BoxConstraints(minHeight: reportCardHeight),
      decoration: const BoxDecoration(color: ReportColors.ink),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: ReportWatermark(
        dark: true,
        child: DefaultTextStyle(
          style: const TextStyle(fontSize: 12, color: Colors.white, height: 1.3),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      const SizedBox(width: double.infinity),
                      _Avatar(name: data.fullName, photo: photo, size: 76, border: palette.accent),
                      const Positioned(top: 0, right: 0, child: ReportLogo(dark: true)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    data.fullName.isEmpty ? 'AvanzarFIT' : data.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    // Cada dato sin partirse en dos líneas ("División: Torso-Pierna").
                    _personal(l, data, goalPrefix: false).map((t) => t.replaceAll(' ', '\u00A0')).join(' · '),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 11, color: ReportColors.cardMuted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${l.reportOf(labels.periodName)} · ${reportDates(context, data.period)}',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: palette.accent),
                  ),
                  const SizedBox(height: 14),
                  for (var i = 0; i < stats.length; i += 2) tiles(stats.sublist(i, i + 2 > stats.length ? stats.length : i + 2)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  section(l.reportImproved),
                  if (data.improved.isEmpty)
                    Text(
                      data.changes.isEmpty ? l.reportNoChanges : '—',
                      style: const TextStyle(fontSize: 11, color: ReportColors.cardMuted),
                    )
                  else
                    for (final c in data.improved) changeRow(c, true),
                  if (data.worsened.isNotEmpty) ...[
                    section(l.reportWorsened),
                    for (final c in data.worsened) changeRow(c, false),
                  ],
                  if (data.stable.isNotEmpty) ...[
                    section(l.reportStable),
                    Text(
                      data.stable.map((c) => labels.exerciseName(c.exerciseId)).join(', '),
                      style: const TextStyle(fontSize: 11, color: ReportColors.cardMuted),
                    ),
                  ],
                  section(l.reportMuscles(min, max)),
                  if (muscles.isEmpty)
                    Text(l.reportNoMuscles, style: const TextStyle(fontSize: 11, color: ReportColors.cardMuted))
                  else ...[
                    for (final e in muscles)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 110,
                              child: Text(labels.muscleName(e.key), overflow: TextOverflow.ellipsis),
                            ),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: (e.value / scale).clamp(0.02, 1.0),
                                  child: Container(
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: _statusColor(setsStatus(e.value, min, max)),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 34,
                              child: Text(
                                Units.format(e.value, decimals: 1),
                                textAlign: TextAlign.right,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      l.reportMuscleCount(
                        countOf(SetsStatus.optimal),
                        countOf(SetsStatus.low),
                        countOf(SetsStatus.high),
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 10.5, color: ReportColors.cardMuted),
                    ),
                  ],
                  ...extra,
                  const SizedBox(height: 12),
                ],
              ),
              Container(
                padding: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
                ),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${DateFormat.yMMMd(locale).format(data.generatedAt)} · '),
                      TextSpan(
                        text: 'AvanzarFIT',
                        style: TextStyle(color: palette.accent, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 10, color: Color(0xFF8E9BAB)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
