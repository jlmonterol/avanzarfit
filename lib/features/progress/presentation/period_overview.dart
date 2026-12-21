import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/feedback.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../report/data/report_repository.dart';
import '../../report/domain/report.dart';
import '../../report/presentation/report_views.dart' show formatHours;
import '../../workout/presentation/workout_format.dart';
import '../domain/progress_math.dart';
import 'progress_widgets.dart' show formatMetric, metricLabel;

/// Zonas del cuerpo del gráfico de radar, en el orden de sus vértices
/// (desde arriba a la izquierda, en el sentido del reloj).
enum BodyArea { back, chest, core, shoulders, arms, legs }

/// Zona de cada grupo muscular del catálogo base ("cuerpo completo" no
/// suma en ninguna).
BodyArea? bodyAreaOf(String? muscleKey) => switch (muscleKey) {
      'lats' || 'upper_back' || 'lower_back' => BodyArea.back,
      'chest' => BodyArea.chest,
      'abs' || 'obliques' => BodyArea.core,
      'shoulders' => BodyArea.shoulders,
      'biceps' || 'triceps' || 'forearms' => BodyArea.arms,
      'quads' || 'hamstrings' || 'glutes' || 'adductors' || 'abductors' || 'calves' => BodyArea.legs,
      _ => null,
    };

/// Series por zona a partir de las series por grupo muscular.
Map<BodyArea, double> setsByArea(Map<String, double> byGroup, Map<String, String?> groupKeys) {
  final out = {for (final a in BodyArea.values) a: 0.0};
  byGroup.forEach((id, sets) {
    final area = bodyAreaOf(groupKeys[id]);
    if (area != null) out[area] = out[area]! + sets;
  });
  return out;
}

String bodyAreaLabel(AppLocalizations l, BodyArea a) => switch (a) {
      BodyArea.back => l.areaBack,
      BodyArea.chest => l.areaChest,
      BodyArea.core => l.areaCore,
      BodyArea.shoulders => l.areaShoulders,
      BodyArea.arms => l.areaArms,
      BodyArea.legs => l.areaLegs,
    };

/// Período elegido en el menú de Progreso (los mismos del informe).
const periodRanges = [
  ChartRange.today,
  ChartRange.week,
  ChartRange.fortnight,
  ChartRange.month,
  ChartRange.quarter,
  ChartRange.half,
  ChartRange.year,
  ChartRange.custom,
];

String periodLabel(AppLocalizations l, ChartRange r) => switch (r) {
      ChartRange.today => l.rangeToday,
      ChartRange.week => l.periodLastWeek,
      ChartRange.fortnight => l.periodLast15,
      ChartRange.month => l.periodLastMonth,
      ChartRange.quarter => l.periodLast3m,
      ChartRange.half => l.periodLast6m,
      ChartRange.year => l.periodLastYear,
      _ => l.rangeCustom,
    };

/// Menú desplegable del período ("Último mes ▾").
class PeriodDropdown extends StatelessWidget {
  const PeriodDropdown({super.key, required this.value, required this.onChanged});
  final ChartPeriod value;
  final ValueChanged<ChartPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag());
    final custom = value.range == ChartRange.custom && value.from != null && value.to != null;
    return DropdownButtonFormField<ChartRange>(
      key: const Key('period.dropdown'),
      isExpanded: true,
      initialValue: value.range,
      decoration: const InputDecoration(
          isDense: true, border: OutlineInputBorder(), prefixIcon: Icon(Icons.date_range, size: 20)),
      items: [
        for (final r in periodRanges)
          DropdownMenuItem(
            value: r,
            child: Text(r == ChartRange.custom && custom
                ? '${fmt.format(value.from!)} – ${fmt.format(value.to!)}'
                : periodLabel(l, r)),
          ),
      ],
      onChanged: (r) async {
        if (r == null) return;
        if (r != ChartRange.custom) return onChanged(ChartPeriod(r));
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final picked = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2000),
          lastDate: today,
          initialDateRange: DateTimeRange(start: DateTime(today.year, today.month - 1, today.day), end: today),
        );
        onChanged(picked == null ? value : ChartPeriod(ChartRange.custom, from: picked.start, to: picked.end));
      },
    );
  }
}

/// Gráfico de radar: período actual frente al anterior.
class RadarChart extends StatelessWidget {
  const RadarChart({super.key, required this.labels, required this.current, required this.previous});
  final List<String> labels;
  final List<double> current, previous;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);
    final currentColor = cs.primary, previousColor = cs.outline;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        AspectRatio(
          aspectRatio: 1.25,
          child: CustomPaint(
            painter: _RadarPainter(
              labels: labels,
              current: current,
              previous: previous,
              grid: cs.outlineVariant,
              currentColor: currentColor,
              previousColor: previousColor,
              text: theme.textTheme.bodyMedium!.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
        ),
        Wrap(
          spacing: 16,
          children: [
            for (final (color, text) in [(currentColor, l.periodCurrent), (previousColor, l.periodPrevious)])
              Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Text(text, style: theme.textTheme.bodySmall),
              ]),
          ],
        ),
      ],
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({
    required this.labels,
    required this.current,
    required this.previous,
    required this.grid,
    required this.currentColor,
    required this.previousColor,
    required this.text,
  });

  final List<String> labels;
  final List<double> current, previous;
  final Color grid, currentColor, previousColor;
  final TextStyle text;

  static const _rings = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final n = labels.length;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width / 2 - 70, size.height / 2 - 24);
    // Vértices desde arriba a la izquierda (-120°), en el sentido del reloj.
    Offset at(int i, double r) {
      final a = (-120 + 360 / n * i) * math.pi / 180;
      return center + Offset(math.cos(a), math.sin(a)) * r;
    }

    final gridPaint = Paint()
      ..color = grid
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var k = 1; k <= _rings; k++) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final o = at(i, radius * k / _rings);
        i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(path..close(), gridPaint);
    }
    for (var i = 0; i < n; i++) {
      canvas.drawLine(center, at(i, radius), gridPaint);
    }

    final maxV = [...current, ...previous, 1.0].reduce(math.max);
    void polygon(List<double> values, Color color) {
      if (values.every((v) => v <= 0)) return;
      final path = Path();
      for (var i = 0; i < n; i++) {
        final o = at(i, radius * (values[i] / maxV).clamp(0.0, 1.0));
        i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      }
      path.close();
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.18));
      canvas.drawPath(
          path,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
    }

    polygon(previous, previousColor);
    polygon(current, currentColor);

    for (var i = 0; i < n; i++) {
      final tp = TextPainter(text: TextSpan(text: labels[i], style: text), textDirection: TextDirection.ltr)
        ..layout(maxWidth: 90);
      final o = at(i, radius + 14);
      final dx = o.dx < center.dx - 1
          ? o.dx - tp.width
          : o.dx > center.dx + 1
              ? o.dx
              : o.dx - tp.width / 2;
      final dy = o.dy < center.dy - 1
          ? o.dy - tp.height
          : o.dy > center.dy + 1
              ? o.dy
              : o.dy - tp.height / 2;
      tp.paint(canvas, Offset(dx, dy));
    }
  }

  @override
  bool shouldRepaint(_RadarPainter old) =>
      old.current != current || old.previous != previous || old.labels != labels;
}

/// Recuadro con el valor actual y el del período anterior.
class CompareTile extends StatelessWidget {
  const CompareTile({
    super.key,
    required this.title,
    required this.value,
    required this.previous,
    required this.current,
    required this.before,
    this.lowerIsBetter = false,
  });

  final String title, value, previous;
  final double current, before;
  final bool lowerIsBetter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final diff = current - before;
    final better = lowerIsBetter ? diff < 0 : diff > 0;
    final (icon, color) = diff.abs() < 1e-9
        ? (Icons.arrow_forward, cs.onSurfaceVariant)
        : better
            ? (diff > 0 ? Icons.arrow_upward : Icons.arrow_downward, const Color(0xFF2E9D5B))
            : (diff > 0 ? Icons.arrow_upward : Icons.arrow_downward, cs.error);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            ),
            Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(previous,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Cuadrícula de dos columnas para los recuadros.
class CompareGrid extends StatelessWidget {
  const CompareGrid({super.key, required this.tiles});
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (var i = 0; i < tiles.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: tiles[i]),
                    const SizedBox(width: 10),
                    Expanded(child: i + 1 < tiles.length ? tiles[i + 1] : const SizedBox()),
                  ],
                ),
              ),
            ),
        ],
      );
}

/// Período, radar por zona del cuerpo y totales frente al período
/// anterior. Va arriba de Sesiones y de Series.
class PeriodOverview extends ConsumerStatefulWidget {
  const PeriodOverview({super.key, this.showTotals = true});

  /// En Series solo interesa el radar; en Sesiones, también los totales.
  final bool showTotals;

  @override
  ConsumerState<PeriodOverview> createState() => _PeriodOverviewState();
}

class _PeriodOverviewState extends ConsumerState<PeriodOverview> {
  ChartPeriod _period = const ChartPeriod(ChartRange.month);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value;
    final groups = ref.watch(muscleGroupsProvider).value ?? const <MuscleGroup>[];
    final now = ref.read(clockProvider)();
    final p = reportPeriod(_period, DateTime(now.year, now.month, now.day));
    final data = ref.watch(periodComparisonProvider((from: p.from, to: p.to))).value;
    final keys = {for (final g in groups) g.id: g.builtinKey};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PeriodDropdown(value: _period, onChanged: (v) => setState(() => _period = v)),
        const SizedBox(height: 8),
        if (data == null || settings == null)
          const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
        else ...[
          Builder(builder: (context) {
            final (cur, prev) = data;
            final a = setsByArea(cur.muscleSets, keys), b = setsByArea(prev.muscleSets, keys);
            return RadarChart(
              key: const Key('period.radar'),
              labels: [for (final area in BodyArea.values) bodyAreaLabel(l, area)],
              current: [for (final area in BodyArea.values) a[area]!],
              previous: [for (final area in BodyArea.values) b[area]!],
            );
          }),
          if (widget.showTotals) ...[
            const SizedBox(height: 12),
            Builder(builder: (context) {
              final (cur, prev) = data;
              String w(double kg) => formatWeight(kg, settings, decimals: 0);
              return CompareGrid(tiles: [
                CompareTile(
                  key: const Key('period.sessions'),
                  title: l.periodWorkouts,
                  value: '${cur.sessions}',
                  previous: '${prev.sessions}',
                  current: cur.sessions.toDouble(),
                  before: prev.sessions.toDouble(),
                ),
                CompareTile(
                  key: const Key('period.duration'),
                  title: l.periodDuration,
                  value: formatHours(cur.duration),
                  previous: formatHours(prev.duration),
                  current: cur.duration.inMinutes.toDouble(),
                  before: prev.duration.inMinutes.toDouble(),
                ),
                CompareTile(
                  key: const Key('period.volume'),
                  title: l.metricVolume,
                  value: w(cur.volumeKg),
                  previous: w(prev.volumeKg),
                  current: cur.volumeKg,
                  before: prev.volumeKg,
                ),
                CompareTile(
                  key: const Key('period.sets'),
                  title: l.periodSets,
                  value: '${cur.sets}',
                  previous: '${prev.sets}',
                  current: cur.sets.toDouble(),
                  before: prev.sets.toDouble(),
                ),
              ]);
            }),
          ],
        ],
      ],
    );
  }
}

/// Un ejercicio en el período frente al anterior: sesiones, series,
/// volumen y mejor marca.
class ExercisePeriodStats extends ConsumerStatefulWidget {
  const ExercisePeriodStats({super.key, required this.exercise, required this.history, required this.settings});
  final Exercise exercise;
  final List<ExerciseSessionStat> history;
  final AppSetting settings;

  @override
  ConsumerState<ExercisePeriodStats> createState() => _ExercisePeriodStatsState();
}

class _ExercisePeriodStatsState extends ConsumerState<ExercisePeriodStats> {
  ChartPeriod _period = const ChartPeriod(ChartRange.month);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final now = ref.read(clockProvider)();
    final p = reportPeriod(_period, DateTime(now.year, now.month, now.day));
    final cur = [for (final s in widget.history) if (p.contains(s.date.toLocal())) s];
    final prev = [for (final s in widget.history) if (p.previous.contains(s.date.toLocal())) s];
    final metric = reportMetric(widget.exercise.measureType);
    final bestCur = bestOf(cur, metric) ?? 0, bestPrev = bestOf(prev, metric) ?? 0;
    String w(double kg) => formatWeight(kg, widget.settings, decimals: 0);
    String best(double v) => v <= 0 ? '—' : formatMetric(metric, v, widget.settings);
    double sum(List<ExerciseSessionStat> list, double Function(ExerciseSessionStat) f) =>
        list.fold(0.0, (a, s) => a + f(s));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PeriodDropdown(value: _period, onChanged: (v) => setState(() => _period = v)),
        const SizedBox(height: 10),
        CompareGrid(tiles: [
          CompareTile(
            key: const Key('exercisePeriod.sessions'),
            title: l.periodWorkouts,
            value: '${cur.length}',
            previous: '${prev.length}',
            current: cur.length.toDouble(),
            before: prev.length.toDouble(),
          ),
          CompareTile(
            key: const Key('exercisePeriod.sets'),
            title: l.periodSets,
            value: '${sum(cur, (s) => s.sets.toDouble()).round()}',
            previous: '${sum(prev, (s) => s.sets.toDouble()).round()}',
            current: sum(cur, (s) => s.sets.toDouble()),
            before: sum(prev, (s) => s.sets.toDouble()),
          ),
          CompareTile(
            key: const Key('exercisePeriod.volume'),
            title: l.metricVolume,
            value: w(sum(cur, (s) => s.volumeKg)),
            previous: w(sum(prev, (s) => s.volumeKg)),
            current: sum(cur, (s) => s.volumeKg),
            before: sum(prev, (s) => s.volumeKg),
          ),
          CompareTile(
            key: const Key('exercisePeriod.best'),
            title: l.periodBest(metricLabel(l, metric, widget.exercise.measureType)),
            value: best(bestCur),
            previous: best(bestPrev),
            current: bestCur,
            before: bestPrev,
            lowerIsBetter: lowerIsBetter(metric),
          ),
        ]),
      ],
    );
  }
}
