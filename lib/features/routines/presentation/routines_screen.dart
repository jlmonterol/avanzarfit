import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/discipline_icon.dart';
import '../../../core/widgets/fit_tab.dart';

import '../../../app/router.dart';
import '../../../core/labels.dart';
import '../../../l10n/app_localizations.dart';
import '../../workout/presentation/workout_screen.dart';
import '../../backup/presentation/file_flows.dart';
import '../../catalog/presentation/exercise_list.dart';
import '../data/routine_repository.dart';
import '../data/split_repository.dart';
import 'schedule_tab.dart';

/// Rutinas (agrupadas por división), Programación y catálogo de ejercicios.
class RoutinesScreen extends StatefulWidget {
  const RoutinesScreen({super.key});

  @override
  State<RoutinesScreen> createState() => _RoutinesScreenState();
}

class _RoutinesScreenState extends State<RoutinesScreen>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 3, vsync: this)
    ..addListener(() => setState(() {}));

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _createOnRoutinesTab() async {
    final l = AppLocalizations.of(context);
    final route = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(l.routinesNewWhat, style: Theme.of(context).textTheme.titleMedium),
            ),
            ListTile(
              key: const Key('create.routine'),
              leading: const Icon(Icons.fitness_center),
              title: Text(l.routineNew),
              subtitle: Text(l.routineNewHint),
              onTap: () => Navigator.pop(context, Routes.routineNew),
            ),
            ListTile(
              key: const Key('create.split'),
              leading: const Icon(Icons.view_week_outlined),
              title: Text(l.splitNew),
              subtitle: Text(l.splitNewHint),
              onTap: () => Navigator.pop(context, Routes.splitNew),
            ),
            ListTile(
              key: const Key('create.presets'),
              leading: const Icon(Icons.auto_awesome_outlined),
              title: Text(l.presetsTitle),
              subtitle: Text(l.presetsMenuHint),
              onTap: () => Navigator.pop(context, Routes.routinePresets),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (route != null && mounted) context.push(route);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fab = switch (_tabs.index) {
      0 => FloatingActionButton(
          key: const Key('routines.fab'),
          tooltip: l.routineNew,
          onPressed: _createOnRoutinesTab,
          child: const Icon(Icons.add),
        ),
      2 => FloatingActionButton(
          key: const Key('exercises.fab'),
          tooltip: l.exerciseNew,
          onPressed: () => context.push(Routes.exerciseNew),
          child: const Icon(Icons.add),
        ),
      _ => null,
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(l.navRoutines),
        actions: [
          if (_tabs.index == 0)
            Consumer(
              builder: (context, ref, _) => IconButton(
                key: const Key('routines.import'),
                tooltip: l.routinesImport,
                icon: const Icon(Icons.file_download_outlined),
                onPressed: () => importRoutines(context, ref),
              ),
            ),
        ],
        bottom: TabBar(
          controller: _tabs,
          labelPadding: const EdgeInsets.symmetric(horizontal: 8),
          tabs: [
            fitTab(l.tabRoutines),
            fitTab(l.tabSchedule),
            fitTab(l.tabExercises),
          ],
        ),
      ),
      floatingActionButton: fab,
      body: TabBarView(
        controller: _tabs,
        children: [
          const _RoutineList(),
          const ScheduleTab(),
          ExerciseList(onTap: (e) => context.push(Routes.exercise(e.id))),
        ],
      ),
    );
  }
}

class _RoutineList extends ConsumerWidget {
  const _RoutineList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final grouped = ref.watch(groupedRoutinesProvider).value;
    final schedule = ref.watch(scheduleProvider).value ?? const {};
    if (grouped == null) return const Center(child: CircularProgressIndicator());
    if (grouped.splits.isEmpty && grouped.ungrouped.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.routinesEmpty, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                key: const Key('routines.presets'),
                onPressed: () => context.push(Routes.routinePresets),
                icon: const Icon(Icons.auto_awesome_outlined),
                label: Text(l.presetsEmptyButton),
              ),
            ],
          ),
        ),
      );
    }

    // Días programados de cada rutina, para mostrarlos en su tarjeta.
    final daysOf = <String, List<int>>{};
    schedule.forEach((day, id) => (daysOf[id] ??= []).add(day));

    Widget routineTile(RoutineSummary r, {int? position}) {
      final days = (daysOf[r.id] ?? [])..sort();
      final subtitle = [
        l.routineExerciseCount(r.itemCount),
        if (days.isNotEmpty) days.map(l.weekdayLong).join(', '),
      ].join(' · ');
      return ListTile(
        leading: position == null
            ? DisciplineIcon(r.discipline)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(radius: 14, child: Text('$position')),
                  const SizedBox(width: 8),
                  DisciplineIcon(r.discipline),
                ],
              ),
        title: Text(r.routine.name),
        subtitle: Text(subtitle),
        onTap: () => askToStart(context, ref, r),
        trailing: _RoutineMenu(routine: r),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
      children: [
        _Constrained(
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              key: const Key('routines.balance'),
              leading: const Icon(Icons.balance),
              title: Text(l.balanceTitle),
              subtitle: Text(l.balanceHint),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Routes.planBalance),
            ),
          ),
        ),
        for (final s in grouped.splits)
          _Constrained(
            child: Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListTile(
                    title: Text(s.split.name, style: Theme.of(context).textTheme.titleMedium),
                    subtitle: Text(l.splitTypeName(s.split.type)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          key: Key('split.share.${s.id}'),
                          tooltip: l.splitShare,
                          icon: const Icon(Icons.share_outlined),
                          onPressed: () => shareSplit(context, ref, s.id, s.split.name),
                        ),
                        IconButton(
                          tooltip: l.splitEdit,
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => context.push(Routes.split(s.id)),
                        ),
                      ],
                    ),
                  ),
                  if (s.routines.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Text(l.splitRoutinesEmpty),
                    ),
                  for (var i = 0; i < s.routines.length; i++)
                    routineTile(s.routines[i], position: i + 1),
                ],
              ),
            ),
          ),
        if (grouped.ungrouped.isNotEmpty)
          _Constrained(
            child: Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (grouped.splits.isNotEmpty)
                    ListTile(
                      title: Text(l.splitNone, style: Theme.of(context).textTheme.titleMedium),
                    ),
                  for (final r in grouped.ungrouped) routineTile(r),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Constrained extends StatelessWidget {
  const _Constrained({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: child),
      );
}

class _RoutineMenu extends ConsumerWidget {
  const _RoutineMenu({required this.routine});
  final RoutineSummary routine;

  Future<void> _archive(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l.routineArchiveConfirm(routine.routine.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.archive)),
        ],
      ),
    );
    if (ok == true) await ref.read(routineRepositoryProvider).archiveRoutine(routine.id);
  }

  /// Eliminar para siempre. Si la rutina tiene entrenamientos en el
  /// historial, se advierte y se puede elegir borrarlos también.
  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(routineRepositoryProvider);
    final sessions = await repo.sessionCount(routine.id);
    if (!context.mounted) return;
    var withHistory = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          key: const Key('routineDelete.dialog'),
          title: Text(l.routineDeleteTitle(routine.routine.name)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.routineDeleteWarning),
              if (sessions > 0) ...[
                const SizedBox(height: 12),
                Text(l.routineDeleteHistory(sessions)),
                CheckboxListTile(
                  key: const Key('routineDelete.history'),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: withHistory,
                  onChanged: (v) => setState(() => withHistory = v ?? false),
                  title: Text(l.routineDeleteHistoryToo(sessions)),
                ),
              ],
              const SizedBox(height: 8),
              Text(l.routineDeleteArchiveHint, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
            FilledButton(
              key: const Key('routineDelete.confirm'),
              style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.delete),
            ),
          ],
        ),
      ),
    );
    if (ok == true) await repo.deleteRoutine(routine.id, deleteSessions: withHistory);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      key: Key('routine.menu.${routine.id}'),
      onSelected: (action) async {
        switch (action) {
          case 'delete':
            await _delete(context, ref);
          case 'edit':
            context.push(Routes.routine(routine.id));
          case 'share':
            await shareRoutine(context, ref, routine.id, routine.routine.name);
          case 'copy':
            await ref
                .read(routineRepositoryProvider)
                .copyRoutine(routine.id, l.routineCopyName(routine.routine.name));
          case 'archive':
            await _archive(context, ref);
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'edit', child: Text(l.edit)),
        PopupMenuItem(value: 'copy', child: Text(l.copy)),
        PopupMenuItem(value: 'share', child: Text(l.share)),
        PopupMenuItem(value: 'archive', child: Text(l.archive)),
        PopupMenuItem(
          key: const Key('routine.delete'),
          value: 'delete',
          child: Text(l.delete, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ),
      ],
    );
  }
}

/// Al tocar una rutina: empezar el entrenamiento con ella o editarla.
Future<void> askToStart(BuildContext context, WidgetRef ref, RoutineSummary r) async {
  final l = AppLocalizations.of(context);
  final choice = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('routineStart.dialog'),
      title: Text(r.routine.name),
      // Una rutina sin ejercicios no se puede entrenar: solo editarla.
      content: Text(r.itemCount == 0 ? l.routineEmptyCannotStart : l.routineStartQuestion),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        TextButton(
          key: const Key('routineStart.edit'),
          onPressed: () => Navigator.pop(context, 'edit'),
          child: Text(l.edit),
        ),
        FilledButton.icon(
          key: const Key('routineStart.start'),
          onPressed: r.itemCount == 0 ? null : () => Navigator.pop(context, 'start'),
          icon: const Icon(Icons.play_arrow),
          label: Text(l.routineStart),
        ),
      ],
    ),
  );
  if (!context.mounted) return;
  switch (choice) {
    case 'start':
      await startWorkout(context, ref, routineId: r.id);
    case 'edit':
      context.push(Routes.routine(r.id));
  }
}
