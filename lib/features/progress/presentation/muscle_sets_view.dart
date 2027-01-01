import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../core/feedback.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/presentation/muscle_figure.dart';
import '../data/progress_repository.dart';
import '../domain/muscle_sets.dart';

/// Orden en que se listan los grupos del catálogo base (de arriba abajo).
const _order = [
  'chest', 'lats', 'upper_back', 'lower_back', 'shoulders', 'biceps', 'triceps', 'forearms', //
  'abs', 'obliques', 'quads', 'hamstrings', 'glutes', 'adductors', 'abductors', 'calves',
];

/// Progreso → Series: series hechas por grupo muscular en una semana
/// (lunes a domingo), comparadas con el rango de referencia.
class MuscleSetsView extends ConsumerStatefulWidget {
  const MuscleSetsView({super.key});

  @override
  ConsumerState<MuscleSetsView> createState() => _MuscleSetsViewState();
}

class _MuscleSetsViewState extends ConsumerState<MuscleSetsView> {
  late DateTime _monday = weekStart(ref.read(clockProvider)());

  DateTime get _thisMonday => weekStart(ref.read(clockProvider)());

  /// Músculo del gráfico; null mientras la persona no elija uno.
  String? _trendGroup;

  void _move(int weeks) => setState(
      () => _monday = DateTime(_monday.year, _monday.month, _monday.day + 7 * weeks));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final settings = ref.watch(settingsProvider).value;
    final groups = ref.watch(muscleGroupsProvider).value;
    final names = ref.watch(catalogNamesProvider);
    final sets = ref.watch(weeklyMuscleSetsProvider(_monday)).value;
    final previous = ref
        .watch(weeklyMuscleSetsProvider(DateTime(_monday.year, _monday.month, _monday.day - 7)))
        .value;
    if (settings == null || groups == null || sets == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final min = settings.weeklySetsMin, max = settings.weeklySetsMax;

    final listed = listedMuscles(groups);
    final done = [for (final g in listed) if ((sets[g.id] ?? 0) > 0) g];
    final missing = [for (final g in listed) if ((sets[g.id] ?? 0) <= 0) g];

    final end = DateTime(_monday.year, _monday.month, _monday.day + 6);
    final fmt = DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag());
    final isCurrent = !_monday.isBefore(_thisMonday);
    final optimal = done.where((g) => setsStatus(sets[g.id]!, min, max) == SetsStatus.optimal).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      key: const Key('muscles.prev'),
                      tooltip: l.musclesPrevWeek,
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () => _move(-1),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(isCurrent ? l.musclesThisWeek : l.musclesWeek,
                              style: theme.textTheme.titleMedium),
                          Text('${fmt.format(_monday)} – ${fmt.format(end)}',
                              key: const Key('muscles.week'), style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    IconButton(
                      key: const Key('muscles.next'),
                      tooltip: l.musclesNextWeek,
                      icon: const Icon(Icons.chevron_right),
                      onPressed: isCurrent ? null : () => _move(1),
                    ),
                  ],
                ),
                Card(
                  child: ListTile(
                    key: const Key('muscles.range'),
                    leading: const Icon(Icons.track_changes_outlined),
                    title: Text(l.musclesRange(min, max)),
                    subtitle: Text(l.musclesHowCounted),
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: () => editSetsRange(context, ref, settings),
                  ),
                ),
                if (done.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(l.musclesEmpty,
                        key: const Key('muscles.empty'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
                    child: Text(l.musclesSummary(optimal, done.length),
                        key: const Key('muscles.summary'), style: theme.textTheme.titleSmall),
                  ),
                  for (final g in done)
                    _MuscleRow(
                      key: Key('muscles.row.${g.builtinKey ?? g.id}'),
                      group: g,
                      name: names.muscleGroup(g, lang),
                      sets: sets[g.id]!,
                      previous: previous?[g.id] ?? 0,
                      min: min,
                      max: max,
                    ),
                ],
                if (missing.isNotEmpty && done.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(l.musclesMissing, style: theme.textTheme.titleSmall),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(4),
                    child: Text(
                      [for (final g in missing) names.muscleGroup(g, lang)].join(' · '),
                      key: const Key('muscles.missing'),
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        // Un músculo, semana a semana, hasta la semana elegida arriba.
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: _WeeklyTrend(
                groups: listed,
                group: listed.where((g) => g.id == _trendGroup).firstOrNull ??
                    // Al abrir, el más trabajado de la semana.
                    done.fold<MuscleGroup?>(null, (a, g) => a == null || sets[g.id]! > sets[a.id]! ? g : a) ??
                    listed.first,
                onGroup: (id) => setState(() => _trendGroup = id),
                monday: _monday,
                min: min,
                max: max,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

const _inRange = Color(0xFF2E9D5B);

/// Color de las barras: naranja por debajo del rango, verde dentro y rojo por
/// encima. Igual en el equilibrio semanal y en el informe.
Color setsBarColor(SetsStatus s, ColorScheme cs) => switch (s) {
      SetsStatus.optimal => _inRange,
      SetsStatus.high => cs.error,
      _ => const Color(0xFFF57C00),
    };

/// Los mismos colores, con contraste suficiente para un texto.
Color setsTextColor(SetsStatus s, ColorScheme cs) {
  final dark = cs.brightness == Brightness.dark;
  return switch (s) {
    SetsStatus.optimal => dark ? const Color(0xFF6CD394) : const Color(0xFF1E7A43),
    SetsStatus.high => cs.error,
    _ => dark ? const Color(0xFFFFB074) : const Color(0xFFB84A00),
  };
}

String formatSets(double v, String locale) => NumberFormat('0.#', locale).format(v);

/// Los músculos en el orden en que se listan. "Cuerpo completo" no es un
/// músculo: no se cuenta.
List<MuscleGroup> listedMuscles(List<MuscleGroup> groups) {
  int rank(MuscleGroup g) {
    final i = _order.indexOf(g.builtinKey ?? '');
    return i < 0 ? _order.length : i;
  }

  return groups.where((g) => g.builtinKey != 'full_body').toList()
    ..sort((a, b) => rank(a).compareTo(rank(b)));
}

/// Cambiar el rango de referencia (series por músculo a la semana).
Future<void> editSetsRange(BuildContext context, WidgetRef ref, AppSetting settings) async {
  final l = AppLocalizations.of(context);
  final min = TextEditingController(text: '${settings.weeklySetsMin}');
  final max = TextEditingController(text: '${settings.weeklySetsMax}');
  final result = await showDialog<(int, int)>(
    context: context,
    builder: (context) {
      String? error;
      return StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l.musclesRangeTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.musclesRangeHint, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final (key, c, label) in [
                    ('muscles.range.min', min, l.musclesRangeMin),
                    ('muscles.range.max', max, l.musclesRangeMax),
                  ]) ...[
                    Expanded(
                      child: TextField(
                        key: Key(key),
                        controller: c,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: InputDecoration(labelText: label),
                      ),
                    ),
                    if (key.endsWith('min')) const SizedBox(width: 12),
                  ],
                ],
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                min.text = '12';
                max.text = '20';
              },
              child: Text(l.musclesRangeReset),
            ),
            TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
            FilledButton(
              key: const Key('muscles.range.save'),
              onPressed: () {
                final a = int.tryParse(min.text), b = int.tryParse(max.text);
                if (a == null || b == null || a < 1 || b < a || b > 60) {
                  setState(() => error = l.musclesRangeError);
                  return;
                }
                Navigator.pop(context, (a, b));
              },
              child: Text(l.save),
            ),
          ],
        ),
      );
    },
  );
  if (result == null) return;
  await ref.read(databaseProvider).updateSettings(AppSettingsCompanion(
      weeklySetsMin: Value(result.$1), weeklySetsMax: Value(result.$2)));
}

/// Barra de series con la franja del rango de referencia.
class SetsBar extends StatelessWidget {
  const SetsBar({super.key, required this.sets, required this.min, required this.max, required this.color});
  final double sets;
  final int min, max;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // La escala llega un poco más allá del máximo para ver lo que lo pasa.
    final scale = (max * 1.25).clamp(sets, double.infinity);
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth;
      return SizedBox(
        height: 10,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
            Positioned(
              left: w * min / scale,
              width: w * (max - min) / scale,
              top: 0,
              bottom: 0,
              child: ColoredBox(color: const Color(0xFF2E9D5B).withValues(alpha: 0.25)),
            ),
            Positioned(
              left: 0,
              top: 2,
              bottom: 2,
              width: w * sets / scale,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _MuscleRow extends StatelessWidget {
  const _MuscleRow({
    super.key,
    required this.group,
    required this.name,
    required this.sets,
    required this.previous,
    required this.min,
    required this.max,
  });

  final MuscleGroup group;
  final String name;
  final double sets, previous;
  final int min, max;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final status = setsStatus(sets, min, max);
    final color = setsBarColor(status, cs);
    final label = switch (status) {
      SetsStatus.optimal => l.musclesOptimal,
      SetsStatus.high => l.musclesHigh,
      _ => l.musclesLow,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 16, 12),
        child: Row(
          children: [
            MuscleFigure(groupKey: group.builtinKey, height: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(name, style: theme.textTheme.titleSmall)),
                      Text(formatSets(sets, locale),
                          key: Key('muscles.sets.${group.builtinKey ?? group.id}'),
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(label,
                            key: Key('muscles.status.${group.builtinKey ?? group.id}'),
                            style: theme.textTheme.labelSmall?.copyWith(color: setsTextColor(status, cs))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  SetsBar(sets: sets, min: min, max: max, color: color),
                  const SizedBox(height: 4),
                  Text(l.musclesPrevious(formatSets(previous, locale)),
                      style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Series de un músculo en las últimas semanas, con la franja del rango.
class _WeeklyTrend extends ConsumerWidget {
  const _WeeklyTrend({
    required this.groups,
    required this.group,
    required this.onGroup,
    required this.monday,
    required this.min,
    required this.max,
  });

  final List<MuscleGroup> groups;
  final MuscleGroup group;
  final ValueChanged<String> onGroup;

  /// Última semana que se muestra.
  final DateTime monday;
  final int min, max;

  static const _weeks = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final names = ref.watch(catalogNamesProvider);
    final fmt = DateFormat.MMMd(locale.toLanguageTag());
    final weeks = [
      for (var i = _weeks - 1; i >= 0; i--) DateTime(monday.year, monday.month, monday.day - 7 * i),
    ];
    final values = [
      for (final w in weeks) ref.watch(weeklyMuscleSetsProvider(w)).value?[group.id] ?? 0.0,
    ];
    final inRange = values.where((v) => setsStatus(v, min, max) == SetsStatus.optimal).length;
    final summary = l.musclesWeeklySummary(inRange, _weeks, min, max);
    return Column(
      key: const Key('muscles.weekly'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.musclesWeekly, style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        InputDecorator(
          decoration: InputDecoration(
            labelText: l.musclesWeeklyMuscle,
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              key: const Key('muscles.weekly.group'),
              isExpanded: true,
              value: group.id,
              items: [
                for (final g in groups)
                  DropdownMenuItem(value: g.id, child: Text(names.muscleGroup(g, locale.languageCode))),
              ],
              onChanged: (id) => onGroup(id!),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Semantics(
          image: true,
          label: [
            for (final (i, w) in weeks.indexed)
              '${fmt.format(w)}: ${formatSets(values[i], locale.toLanguageTag())}',
          ].join(', '),
          child: CustomPaint(
            key: const Key('muscles.weekly.chart'),
            size: const Size(double.infinity, 190),
            painter: WeeklySetsPainter(
              values: values,
              texts: [for (final v in values) formatSets(v, locale.toLanguageTag())],
              dates: [for (final w in weeks) fmt.format(w)],
              min: min,
              max: max,
              scheme: theme.colorScheme,
              text: theme.textTheme.bodySmall!,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(summary, key: const Key('muscles.weekly.summary'), style: theme.textTheme.bodyMedium),
      ],
    );
  }
}

class WeeklySetsPainter extends CustomPainter {
  WeeklySetsPainter({
    required this.values,
    required this.texts,
    required this.dates,
    required this.min,
    required this.max,
    required this.scheme,
    required this.text,
  });

  final List<double> values;
  final List<String> texts, dates;
  final int min, max;
  final ColorScheme scheme;
  final TextStyle text;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 28.0, top = 20.0, bottom = 22.0;
    final base = size.height - bottom;
    final top0 = values.fold(max.toDouble(), (a, v) => v > a ? v : a) * 1.05;
    double y(num v) => base - (base - top) * v / top0;

    void write(String s, Offset at, {bool bold = false, double align = 0.5}) {
      final tp = TextPainter(
        text: TextSpan(
            text: s,
            style: text.copyWith(
                color: bold ? scheme.onSurface : scheme.onSurfaceVariant,
                fontWeight: bold ? FontWeight.w700 : null)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset((at.dx - tp.width * align).clamp(0.0, size.width - tp.width), at.dy - tp.height));
      tp.dispose();
    }

    canvas.drawRRect(
        RRect.fromLTRBR(left, y(max), size.width, y(min), const Radius.circular(4)),
        Paint()..color = _inRange.withValues(alpha: 0.2));
    for (final v in [min, max]) {
      write('$v', Offset(left - 6, y(v) + 8), align: 1);
    }
    canvas.drawLine(Offset(left, base), Offset(size.width, base), Paint()..color = scheme.outlineVariant);

    final step = (size.width - left) / values.length;
    final w = (step * 0.68).clamp(8.0, 44.0);
    for (final (i, v) in values.indexed) {
      final x = left + step * (i + 0.5);
      if (v > 0) {
        canvas.drawRRect(
            RRect.fromRectAndCorners(Rect.fromLTRB(x - w / 2, y(v), x + w / 2, base),
                topLeft: const Radius.circular(5), topRight: const Radius.circular(5)),
            Paint()..color = setsBarColor(setsStatus(v, min, max), scheme));
      }
      write(texts[i], Offset(x, y(v) - 2), bold: true);
      // Una fecha de cada dos, para que quepan; la última siempre.
      if ((values.length - 1 - i).isEven) write(dates[i], Offset(x, size.height));
    }
  }

  @override
  bool shouldRepaint(WeeklySetsPainter old) =>
      old.values.join() != values.join() ||
      old.dates.last != dates.last ||
      old.min != min ||
      old.max != max ||
      old.scheme != scheme;
}
