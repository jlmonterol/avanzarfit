import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/dates.dart';
import '../../../core/units.dart';
import '../../../data/db/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../workout/presentation/workout_format.dart';
import '../domain/progress_math.dart';

String metricLabel(AppLocalizations l, ProgressMetric m, MeasureType measure) => switch (m) {
      ProgressMetric.weight =>
        measure == MeasureType.weightReps ? l.metricWeight : l.metricExtraWeight,
      ProgressMetric.reps => l.metricReps,
      ProgressMetric.volume => l.metricVolume,
      ProgressMetric.oneRm => l.metricOneRm,
      ProgressMetric.hold => l.metricHold,
      ProgressMetric.distance => l.metricDistance,
      ProgressMetric.pace => l.metricPace,
      ProgressMetric.swimDistance => l.metricSwimDistance,
      ProgressMetric.swimPace => l.metricSwimPace,
    };

/// Valor de una métrica en las unidades elegidas en Ajustes.
String formatMetric(ProgressMetric m, double v, AppSetting settings) => switch (m) {
      ProgressMetric.weight || ProgressMetric.oneRm => formatWeight(v, settings, decimals: 1),
      ProgressMetric.volume => formatWeight(v, settings, decimals: 0),
      ProgressMetric.reps => v.round().toString(),
      ProgressMetric.hold => '${v.round()} s',
      ProgressMetric.distance => formatDistance(v, settings),
      ProgressMetric.pace => '${formatClock((settings.distanceUnit != DistanceUnit.mi ? v : v * Units.metersPerMile / 1000).round())}'
          ' /${Units.distanceLabel(Units.paceUnit(settings.distanceUnit))}',
      ProgressMetric.swimDistance => formatSwimDistance(v, settings),
      ProgressMetric.swimPace => formatSwimPace(v, settings),
    };

String rangeLabel(AppLocalizations l, ChartRange r) => switch (r) {
      ChartRange.today => l.rangeToday,
      ChartRange.week => l.range1w,
      ChartRange.fortnight => l.range15d,
      ChartRange.custom => l.rangeCustom,
      ChartRange.month => l.range1m,
      ChartRange.quarter => l.range3m,
      ChartRange.half => l.range6m,
      ChartRange.year => l.range1y,
      ChartRange.all => l.rangeAll,
    };

String compareLabel(AppLocalizations l, ComparePeriod p) => switch (p) {
      ComparePeriod.week => l.compareWeek,
      ComparePeriod.fortnight => l.compareFortnight,
      ComparePeriod.month => l.compareMonth,
      ComparePeriod.quarter => l.compareQuarter,
      ComparePeriod.half => l.compareHalf,
      ComparePeriod.year => l.compareYear,
    };

/// Chips para elegir el período de la gráfica. "Personalizado" pide las
/// fechas de inicio y fin.
class RangeChips extends StatelessWidget {
  const RangeChips({super.key, required this.value, required this.onChanged, this.ranges = ChartRange.values});
  final ChartPeriod value;
  final ValueChanged<ChartPeriod> onChanged;

  /// Períodos que se ofrecen (el informe no usa "Todo").
  final List<ChartRange> ranges;

  Future<void> _pickCustom(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: today,
      initialDateRange: value.range == ChartRange.custom && value.from != null && value.to != null
          ? DateTimeRange(start: value.from!, end: value.to!)
          : DateTimeRange(start: DateTime(today.year, today.month - 1, today.day), end: today),
    );
    if (picked == null) return;
    onChanged(ChartPeriod(ChartRange.custom, from: picked.start, to: picked.end));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag());
    final custom = value.range == ChartRange.custom && value.from != null && value.to != null;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final r in ranges)
          ChoiceChip(
            key: Key('range.${r.name}'),
            label: Text(r == ChartRange.custom && custom
                ? (DateUtils.isSameDay(value.from, value.to)
                    ? fmt.format(value.from!)
                    : '${fmt.format(value.from!)} – ${fmt.format(value.to!)}')
                : rangeLabel(l, r)),
            avatar: r == ChartRange.custom ? const Icon(Icons.date_range, size: 16) : null,
            selected: value.range == r,
            onSelected: (_) =>
                r == ChartRange.custom ? _pickCustom(context) : onChanged(ChartPeriod(r)),
          ),
      ],
    );
  }
}

/// Columna de comparación: valor de referencia y cambio frente a la última.
class CompareColumn {
  const CompareColumn(this.label, this.value, this.format, {this.lowerIsBetter = false});
  final String label;
  final double Function(Object item) value;
  final String Function(double) format;
  final bool lowerIsBetter;
}

/// Tabla "vs 1 semana / 15 días / …" con el valor de referencia y el cambio
/// porcentual frente al último registro.
class ComparisonTable<T extends Object> extends StatelessWidget {
  const ComparisonTable({
    super.key,
    required this.title,
    required this.items,
    required this.dateOf,
    required this.columns,
    required this.today,
  });

  final String title;

  /// En orden cronológico; el último es el que se compara.
  final List<T> items;
  final DateTime Function(T) dateOf;
  final List<CompareColumn> columns;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ml = MaterialLocalizations.of(context);
    if (items.length < 2) {
      return Card(
        child: Padding(padding: const EdgeInsets.all(16), child: Text(l.compareNeedTwo)),
      );
    }
    final latest = items.last;
    final rows = comparisons(items, dateOf, today);
    final head = theme.textTheme.labelMedium;

    Widget cell(Widget child, {int flex = 2}) => Expanded(flex: flex, child: child);

    // Se puede contraer para ahorrar espacio (abierta al entrar).
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: PageStorageKey('compare.$title'),
        initiallyExpanded: true,
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Text(title, style: theme.textTheme.titleMedium),
        subtitle: Text(l.compareLatest(formatDay(context, dateOf(latest).toLocal())),
            style: theme.textTheme.bodySmall),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              cell(const SizedBox(), flex: 3),
              for (final c in columns)
                cell(Text(c.label, style: head, textAlign: TextAlign.end)),
            ]),
            Row(children: [
              cell(Text('', style: head), flex: 3),
              for (final c in columns)
                cell(Text(c.format(c.value(latest)),
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold))),
            ]),
            const Divider(),
            for (final row in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    cell(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(compareLabel(l, row.period)),
                          Text(
                            row.reference == null
                                ? l.compareNone
                                : ml.formatShortDate(dateOf(row.reference as T).toLocal()),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                      flex: 3,
                    ),
                    for (final c in columns)
                      cell(row.reference == null
                          ? const Text('–', textAlign: TextAlign.end)
                          : _DeltaCell(
                              reference: c.value(row.reference as T),
                              latest: c.value(latest),
                              format: c.format,
                              lowerIsBetter: c.lowerIsBetter,
                            )),
                  ],
                ),
              ),
          ],
        )],
      ),
    );
  }
}

class _DeltaCell extends StatelessWidget {
  const _DeltaCell({
    required this.reference,
    required this.latest,
    required this.format,
    required this.lowerIsBetter,
  });

  final double reference;
  final double latest;
  final String Function(double) format;
  final bool lowerIsBetter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = percentChange(reference, latest);
    final better = pct != null && (lowerIsBetter ? pct < 0 : pct > 0);
    final worse = pct != null && (lowerIsBetter ? pct > 0 : pct < 0);
    final color = better
        ? Colors.green.shade700
        : worse
            ? theme.colorScheme.error
            : theme.colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(format(reference), textAlign: TextAlign.end),
        if (pct != null)
          Text(
            '${pct >= 0 ? '+' : ''}${Units.fixed(pct, pct.abs() < 10 ? 1 : 0)} %',
            style: theme.textTheme.bodySmall?.copyWith(color: color, fontWeight: FontWeight.bold),
          ),
      ],
    );
  }
}
