import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/presentation/muscle_figure.dart';
import '../../progress/domain/muscle_sets.dart';
import '../../progress/presentation/muscle_sets_view.dart';
import '../data/plan_balance_data.dart';
import '../data/routine_repository.dart';
import '../data/split_repository.dart';
import '../domain/plan_balance.dart';

/// Equilibrio semanal: simula la semana con las rutinas creadas y muestra las
/// series de cada músculo. No cambia las rutinas ni la programación.
class PlanBalanceScreen extends ConsumerStatefulWidget {
  const PlanBalanceScreen({super.key});

  @override
  ConsumerState<PlanBalanceScreen> createState() => _PlanBalanceScreenState();
}

class _PlanBalanceScreenState extends ConsumerState<PlanBalanceScreen> {
  /// Músculos con el detalle abierto.
  final _open = <String>{};

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value;
    final groups = ref.watch(muscleGroupsProvider).value;
    final grouped = ref.watch(groupedRoutinesProvider).value;
    final items = ref.watch(plannedExercisesProvider).value;
    final loaded = settings != null &&
        groups != null &&
        grouped != null &&
        items != null &&
        ref.watch(scheduleProvider).hasValue;

    Widget body;
    if (!loaded) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      final counted = {for (final i in items) i.routineId};
      final routines = [
        for (final r in [for (final s in grouped.splits) ...s.routines, ...grouped.ungrouped])
          if (counted.contains(r.id)) r,
      ];
      if (routines.isEmpty) {
        body = Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l.balanceEmpty, key: const Key('balance.empty'), textAlign: TextAlign.center),
          ),
        );
      } else {
        final scheduled = ref.watch(scheduledTimesProvider);
        final changed = ref.watch(simulatedTimesProvider);
        final times = {for (final r in routines) r.id: changed[r.id] ?? scheduled[r.id] ?? 0};
        final plan = _plan(routines, times, hasSchedule: routines.any((r) => scheduled.containsKey(r.id)),
            changed: changed.isNotEmpty);
        final result = _result(settings, groups, items, routines, times);
        body = LayoutBuilder(
          builder: (context, box) => box.maxWidth >= 840
              ? Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: ListView(padding: const EdgeInsets.all(16), children: plan)),
                        Expanded(
                          flex: 3,
                          child: ListView(padding: const EdgeInsets.fromLTRB(0, 16, 16, 24), children: result),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  key: const Key('balance.list'),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    for (final w in [...plan, const SizedBox(height: 8), ...result])
                      Center(
                        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720),
                            child: SizedBox(width: double.infinity, child: w)),
                      ),
                  ],
                ),
        );
      }
    }
    return Scaffold(appBar: AppBar(title: Text(l.balanceTitle)), body: SafeArea(child: body));
  }

  /// Las rutinas y sus veces por semana.
  List<Widget> _plan(List<RoutineSummary> routines, Map<String, int> times,
      {required bool hasSchedule, required bool changed}) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final notifier = ref.read(simulatedTimesProvider.notifier);
    return [
      Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.balanceTimes, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  hasSchedule ? l.balanceFromSchedule : l.balanceNoSchedule,
                  key: const Key('balance.source'),
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
              const SizedBox(height: 8),
              for (final r in routines)
                Row(
                  children: [
                    Expanded(child: Text(r.routine.name, style: theme.textTheme.bodyLarge)),
                    IconButton(
                      key: Key('balance.less.${r.id}'),
                      tooltip: l.balanceLess(r.routine.name),
                      icon: const Icon(Icons.remove),
                      onPressed: times[r.id]! > 0 ? () => notifier.set(r.id, times[r.id]! - 1) : null,
                    ),
                    SizedBox(
                      width: 28,
                      child: Text('${times[r.id]}',
                          key: Key('balance.times.${r.id}'),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium),
                    ),
                    IconButton(
                      key: Key('balance.more.${r.id}'),
                      tooltip: l.balanceMore(r.routine.name),
                      icon: const Icon(Icons.add),
                      onPressed: times[r.id]! < 7 ? () => notifier.set(r.id, times[r.id]! + 1) : null,
                    ),
                  ],
                ),
              if (changed)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    key: const Key('balance.reset'),
                    icon: const Icon(Icons.restart_alt),
                    label: Text(hasSchedule ? l.balanceResetSchedule : l.balanceResetZero),
                    onPressed: notifier.reset,
                  ),
                ),
            ],
          ),
        ),
      ),
    ];
  }

  List<Widget> _result(AppSetting settings, List<MuscleGroup> groups, List<PlannedExercise> items,
      List<RoutineSummary> routines, Map<String, int> times) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final lang = Localizations.localeOf(context).languageCode;
    final names = ref.watch(catalogNamesProvider);
    final byId = ref.watch(exerciseByIdProvider).value ?? const {};
    final min = settings.weeklySetsMin, max = settings.weeklySetsMax;
    final total = times.values.fold(0, (a, b) => a + b);
    if (total == 0) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text(l.balanceNothing,
              key: const Key('balance.nothing'), textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
        ),
      ];
    }
    String exerciseName(String id) => byId[id] == null ? '' : names.exercise(byId[id]!.exercise, lang);
    final balance = planBalance(items, times);
    final routineName = {for (final r in routines) r.id: r.routine.name};
    final listed = listedMuscles(groups);
    final done = [for (final g in listed) if (balance.containsKey(g.id)) g];
    final missing = [for (final g in listed) if (!balance.containsKey(g.id)) g];
    final enough = done.where((g) => totalSets(balance[g.id]) >= min).length;
    final uncounted = {
      for (final i in items)
        if ((times[i.routineId] ?? 0) > 0 && i.primaryGroupId == null && i.otherGroupIds.isEmpty)
          exerciseName(i.exerciseId),
    };
    return [
      Text(l.balanceSummary(enough, listed.length, min),
          key: const Key('balance.summary'), style: theme.textTheme.titleMedium),
      Text(l.balanceWorkouts(total), key: const Key('balance.workouts'), style: muted),
      const SizedBox(height: 8),
      Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          key: const Key('balance.range'),
          leading: const Icon(Icons.track_changes_outlined),
          title: Text(l.musclesRange(min, max)),
          subtitle: Text(l.balanceHowCounted),
          trailing: const Icon(Icons.edit_outlined),
          onTap: () => editSetsRange(context, ref, settings),
        ),
      ),
      const SizedBox(height: 8),
      for (final g in done)
        _BalanceRow(
          key: Key('balance.row.${g.builtinKey ?? g.id}'),
          group: g,
          name: names.muscleGroup(g, lang),
          contributions: balance[g.id]!,
          min: min,
          max: max,
          exerciseName: exerciseName,
          routineName: (id) => routineName[id] ?? '',
          open: _open.contains(g.id),
          onTap: () => setState(() => _open.remove(g.id) || _open.add(g.id)),
        ),
      if (missing.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(l.balanceMissing, style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text([for (final g in missing) names.muscleGroup(g, lang)].join(' · '),
            key: const Key('balance.missing'), style: muted),
      ],
      if (uncounted.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(l.balanceUncounted(uncounted.join(', ')), key: const Key('balance.uncounted'), style: muted),
      ],
      const SizedBox(height: 16),
      Text(l.balanceNote, style: muted),
    ];
  }
}

class _BalanceRow extends StatelessWidget {
  const _BalanceRow({
    super.key,
    required this.group,
    required this.name,
    required this.contributions,
    required this.min,
    required this.max,
    required this.exerciseName,
    required this.routineName,
    required this.open,
    required this.onTap,
  });

  final MuscleGroup group;
  final String name;
  final List<Contribution> contributions;
  final int min, max;
  final String Function(String id) exerciseName, routineName;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final sets = totalSets(contributions);
    String n(double v) => formatSets(v, locale);
    final status = setsStatus(sets, min, max);
    final color = setsTextColor(status, cs);
    // No se dice que sobran: quien prioriza un músculo puede querer más series.
    final label = switch (status) {
      SetsStatus.optimal => l.balanceInRange,
      SetsStatus.high => l.balanceAbove(n(sets - max)),
      _ => l.balanceBelow(n(min - sets)),
    };
    final key = group.builtinKey ?? group.id;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  MuscleFigure(groupKey: group.builtinKey, height: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(name, style: theme.textTheme.titleSmall)),
                            Text(n(sets),
                                key: Key('balance.sets.$key'),
                                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        SetsBar(sets: sets, min: min, max: max, color: setsBarColor(status, cs)),
                        const SizedBox(height: 4),
                        Text(label,
                            key: Key('balance.status.$key'),
                            style: theme.textTheme.bodySmall?.copyWith(color: color, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(open ? Icons.expand_less : Icons.expand_more,
                      color: cs.onSurfaceVariant, semanticLabel: open ? l.balanceHide : l.balanceShow),
                ],
              ),
              if (open) ...[
                const Divider(height: 20),
                for (final c in contributions)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(exerciseName(c.item.exerciseId), style: theme.textTheme.bodyMedium),
                              Text(
                                [
                                  routineName(c.item.routineId),
                                  l.summarySets(c.item.sets),
                                  if (c.times > 1) l.balanceTimesAWeek(c.times),
                                  if (!c.isPrimary) l.balanceSecondary,
                                ].join(' · '),
                                style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(n(c.sets), style: theme.textTheme.titleSmall),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
