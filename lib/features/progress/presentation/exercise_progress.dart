import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/widgets/line_chart.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../routines/data/routine_repository.dart';
import '../../workout/presentation/workout_format.dart';
import '../data/progress_repository.dart';
import '../domain/progress_math.dart';
import 'period_overview.dart';
import 'progress_widgets.dart';

/// Pantalla completa del progreso de un ejercicio (celular).
class ExerciseProgressScreen extends ConsumerWidget {
  const ExerciseProgressScreen({super.key, required this.exerciseId});
  final String exerciseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ex = ref.watch(exerciseByIdProvider).value?[exerciseId];
    final names = ref.watch(catalogNamesProvider);
    final lang = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(ex == null ? '' : names.exercise(ex.exercise, lang))),
      body: ExerciseProgressView(exerciseId: exerciseId),
    );
  }
}

/// Gráfica, comparación, récords y sesiones de un ejercicio.
class ExerciseProgressView extends ConsumerStatefulWidget {
  const ExerciseProgressView({super.key, required this.exerciseId, this.showTitle = false});
  final String exerciseId;
  final bool showTitle;

  @override
  ConsumerState<ExerciseProgressView> createState() => _ExerciseProgressViewState();
}

class _ExerciseProgressViewState extends ConsumerState<ExerciseProgressView> {
  ProgressMetric? _metric;
  ChartPeriod _range = const ChartPeriod(ChartRange.all);

  @override
  void didUpdateWidget(ExerciseProgressView old) {
    super.didUpdateWidget(old);
    if (old.exerciseId != widget.exerciseId) _metric = null;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ml = MaterialLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value;
    final catalog = ref.watch(exerciseByIdProvider).value?[widget.exerciseId];
    final history = ref.watch(exerciseHistoryProvider(widget.exerciseId)).value;
    final names = ref.watch(catalogNamesProvider);
    final lang = Localizations.localeOf(context).languageCode;
    if (settings == null || catalog == null || history == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final Exercise exercise = catalog.exercise;
    final measure = exercise.measureType;
    final metrics = metricsFor(measure);
    final defaultMetric = metrics.firstWhere(
      (m) => history.any((s) => metricValue(s, m) > 0),
      orElse: () => metrics.first,
    );
    final metric = metrics.contains(_metric) ? _metric! : defaultMetric;
    final now = DateTime.now();
    final points = [
      for (final s in history)
        if ((_range.contains(s.date.toLocal(), now)) && metricValue(s, metric) > 0)
          ChartPoint(s.date, metricValue(s, metric)),
    ];
    final recs = records(history, metrics);
    final compareMetrics = metrics.take(3).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        if (widget.showTitle) ...[
          Text(names.exercise(exercise, lang), style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
        ],
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final m in metrics)
              ChoiceChip(
                key: Key('metric.${m.name}'),
                label: Text(metricLabel(l, m, measure)),
                selected: m == metric,
                onSelected: (_) => setState(() => _metric = m),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                points.isEmpty
                    ? SizedBox(height: 120, child: Center(child: Text(l.chartNoData)))
                    : LineChart(
                        key: const Key('progress.chart'),
                        points: points,
                        invertY: lowerIsBetter(metric),
                        formatValue: (v) => formatMetric(metric, v, settings),
                      ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: RangeChips(value: _range, onChanged: (r) => setState(() => _range = r)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(l.periodTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        ExercisePeriodStats(exercise: exercise, history: history, settings: settings),
        const SizedBox(height: 8),
        ComparisonTable<ExerciseSessionStat>(
          title: l.compareTitle,
          items: history,
          dateOf: (s) => s.date,
          today: now,
          columns: [
            for (final m in compareMetrics)
              CompareColumn(
                metricLabel(l, m, measure),
                (s) => metricValue(s as ExerciseSessionStat, m),
                (v) => formatMetric(m, v, settings),
                lowerIsBetter: lowerIsBetter(m),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.recordsTitle, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final m in metrics)
                      if (recs[m] != null)
                        SizedBox(
                          width: 150,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(metricLabel(l, m, measure), style: theme.textTheme.labelMedium),
                              Text(
                                formatMetric(m, recs[m]!.value, settings),
                                key: Key('record.${m.name}'),
                                style: theme.textTheme.titleLarge,
                              ),
                              Text(
                                ml.formatShortDate(recs[m]!.stat.date.toLocal()),
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                  ],
                ),
                if (metrics.contains(ProgressMetric.oneRm)) ...[
                  const SizedBox(height: 8),
                  Text(l.recordHint, style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(l.progressRecentSessions, style: theme.textTheme.titleMedium),
        for (final s in history.reversed.take(20))
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(formatSessionDate(context, s.date)),
            subtitle: Text(
              [
                for (final m in compareMetrics)
                  if (metricValue(s, m) > 0)
                    '${metricLabel(l, m, measure)} ${formatMetric(m, metricValue(s, m), settings)}',
              ].join(' · '),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Routes.session(s.sessionId)),
          ),
      ],
    );
  }
}

/// Lista de ejercicios con historial.
class ProgressExerciseList extends ConsumerStatefulWidget {
  const ProgressExerciseList({super.key, required this.selectedId, required this.onSelect});
  final String? selectedId;
  final ValueChanged<String> onSelect;

  @override
  ConsumerState<ProgressExerciseList> createState() => _ProgressExerciseListState();
}

/// Cómo se agrupa la lista de ejercicios de Progreso.
enum ExerciseGrouping { muscle, routine }

class _ProgressExerciseListState extends ConsumerState<ProgressExerciseList> {
  String _query = '';
  ExerciseGrouping _grouping = ExerciseGrouping.muscle;

  static String _norm(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[áà]'), 'a')
      .replaceAll(RegExp('[éè]'), 'e')
      .replaceAll(RegExp('[íì]'), 'i')
      .replaceAll(RegExp('[óò]'), 'o')
      .replaceAll(RegExp('[úùü]'), 'u');

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ml = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final list = ref.watch(progressExercisesProvider).value;
    final names = ref.watch(catalogNamesProvider);
    final byId = ref.watch(exerciseByIdProvider).value ?? const <String, CatalogExercise>{};
    final groups = {for (final g in ref.watch(muscleGroupsProvider).value ?? const <MuscleGroup>[]) g.id: g};
    final routines = ref.watch(exerciseRoutinesProvider).value ?? const <String, List<Routine>>{};
    final lang = Localizations.localeOf(context).languageCode;
    if (list == null) return const Center(child: CircularProgressIndicator());
    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l.progressEmpty, textAlign: TextAlign.center),
        ),
      );
    }
    final q = _norm(_query.trim());
    String nameOf(ExerciseWithHistory e) => names.exercise(e.exercise, lang);
    final shown = [
      for (final e in list)
        if (q.isEmpty || _norm(nameOf(e)).contains(q)) e,
    ];

    // Secciones: (clave, título, ejercicios). Las de nombre van en orden
    // alfabético; "Otros" y "Sin rutina" quedan al final.
    final sections = <(String, String, List<ExerciseWithHistory>)>[];
    if (_grouping == ExerciseGrouping.muscle) {
      final map = <String?, List<ExerciseWithHistory>>{};
      for (final e in shown) {
        final g = byId[e.exercise.id]?.primaryGroupId;
        (map[groups.containsKey(g) ? g : null] ??= []).add(e);
      }
      final keys = map.keys.whereType<String>().toList()
        ..sort(
          (a, b) =>
              _norm(names.muscleGroup(groups[a]!, lang))
                  .compareTo(_norm(names.muscleGroup(groups[b]!, lang))),
        );
      for (final k in keys) {
        sections.add((k, names.muscleGroup(groups[k]!, lang), map[k]!));
      }
      if (map[null] != null) sections.add(('other', l.progressGroupOther, map[null]!));
    } else {
      final map = <String, (Routine, List<ExerciseWithHistory>)>{};
      final none = <ExerciseWithHistory>[];
      for (final e in shown) {
        final rs = routines[e.exercise.id] ?? const <Routine>[];
        if (rs.isEmpty) none.add(e);
        for (final r in rs) {
          (map[r.id] ??= (r, [])).$2.add(e);
        }
      }
      final entries = map.values.toList()..sort((a, b) => _norm(a.$1.name).compareTo(_norm(b.$1.name)));
      for (final (r, items) in entries) {
        sections.add((r.id, r.name, items));
      }
      if (none.isNotEmpty) sections.add(('none', l.progressGroupNoRoutine, none));
    }
    for (final (_, _, items) in sections) {
      items.sort((a, b) => _norm(nameOf(a)).compareTo(_norm(nameOf(b))));
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: l.catalogSearch,
              isDense: true,
              border: const OutlineInputBorder(),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<ExerciseGrouping>(
              key: const Key('progress.grouping'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: ExerciseGrouping.muscle,
                  label: Text(l.progressGroupByMuscle, key: const Key('progress.grouping.muscle')),
                ),
                ButtonSegment(
                  value: ExerciseGrouping.routine,
                  label: Text(l.progressGroupByRoutine, key: const Key('progress.grouping.routine')),
                ),
              ],
              selected: {_grouping},
              onSelectionChanged: (v) => setState(() => _grouping = v.first),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              for (final (key, title, items) in sections) ...[
                Padding(
                  key: Key('progress.section.$key'),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(
                    '$title · ${items.length}',
                    style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary),
                  ),
                ),
                for (final e in items)
                  ListTile(
                    key: Key(
                      'progress.ex.${_grouping == ExerciseGrouping.routine ? '$key.' : ''}'
                      '${e.exercise.builtinKey ?? e.exercise.id}',
                    ),
                    selected: e.exercise.id == widget.selectedId,
                    title: Text(nameOf(e)),
                    subtitle: Text(
                      [
                        l.progressSessionsCount(e.sessionCount, ml.formatShortDate(e.lastDate.toLocal())),
                        if (_grouping == ExerciseGrouping.muscle &&
                            (routines[e.exercise.id]?.isNotEmpty ?? false))
                          l.progressInRoutines(routines[e.exercise.id]!.map((r) => r.name).join(', ')),
                      ].join('\n'),
                    ),
                    onTap: () => widget.onSelect(e.exercise.id),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
