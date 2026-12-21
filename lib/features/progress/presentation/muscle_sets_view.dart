import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/feedback.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/presentation/muscle_figure.dart';
import '../data/progress_repository.dart';
import '../domain/muscle_sets.dart';
import 'period_overview.dart';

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

  void _move(int weeks) => setState(
      () => _monday = DateTime(_monday.year, _monday.month, _monday.day + 7 * weeks));

  Future<void> _editRange(AppSetting settings) async {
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

    int rank(MuscleGroup g) {
      final i = _order.indexOf(g.builtinKey ?? '');
      return i < 0 ? _order.length : i;
    }

    // "Cuerpo completo" no es un músculo: no se cuenta.
    final listed = groups.where((g) => g.builtinKey != 'full_body').toList()
      ..sort((a, b) => rank(a).compareTo(rank(b)));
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
                    onTap: () => _editRange(settings),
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
        // Zonas del cuerpo en el período, frente al anterior.
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.periodTitle, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  const PeriodOverview(key: Key('muscles.overview'), showTotals: false),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

String formatSets(double v, String locale) => NumberFormat('0.#', locale).format(v);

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
    final (label, color) = switch (status) {
      SetsStatus.optimal => (l.musclesOptimal, const Color(0xFF2E9D5B)),
      SetsStatus.high => (l.musclesHigh, cs.tertiary),
      _ => (l.musclesLow, cs.error),
    };
    // La escala llega un poco más allá del máximo para ver el exceso.
    final scale = (max * 1.25).clamp(sets, double.infinity);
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
                          color: color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(label,
                            key: Key('muscles.status.${group.builtinKey ?? group.id}'),
                            style: theme.textTheme.labelSmall?.copyWith(color: color)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Barra con la franja del rango de referencia.
                  LayoutBuilder(builder: (context, box) {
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
                  }),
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
