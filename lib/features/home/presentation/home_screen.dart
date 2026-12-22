import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/widgets/discipline_icon.dart';
import '../../../core/labels.dart';
import '../../../l10n/app_localizations.dart';
import '../../goals/presentation/goal_widgets.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/presentation/photo_widgets.dart';
import '../../routines/data/routine_repository.dart';
import '../../routines/data/split_repository.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../workout/data/session_repository.dart';
import '../../workout/presentation/workout_format.dart';
import '../../workout/presentation/workout_screen.dart';
import 'tip_card.dart';

/// Inicio: saludo, rutina sugerida para hoy (programada o siguiente de la
/// rotación), elegir otra, entrenamiento en curso, último entrenamiento y
/// accesos rápidos.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final profile = ref.watch(profileProvider).value;
    final routines = ref.watch(routinesProvider).value;
    final suggestion = ref.watch(todaySuggestionProvider);
    final name = profile?.firstName.trim() ?? '';
    final active = ref.watch(activeSessionProvider).value;
    final last = ref.watch(lastSessionProvider).value;
    final settings = ref.watch(settingsProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l.appTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                    child: Row(
                      children: [
                        ProfileAvatar(
                          radius: 32,
                          onTap: () => context.push(Routes.profile),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name.isEmpty ? l.homeGreeting : l.homeGreetingName(name),
                                style: theme.textTheme.headlineSmall,
                              ),
                              Text(
                                MaterialLocalizations.of(context).formatFullDate(DateTime.now()),
                                style: theme.textTheme.bodyMedium
                                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (profile == null)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.person_outline),
                        title: Text(l.profileSetUp),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(Routes.profile),
                      ),
                    ),
                  if (active != null)
                    Card(
                      color: theme.colorScheme.primaryContainer,
                      child: ListTile(
                        key: const Key('home.continue'),
                        leading: DisciplineIcon(
                            ref.watch(sessionDetailProvider(active.id)).value?.discipline ?? Discipline.gym),
                        title: Text(l.workoutActiveTitle),
                        subtitle: Text(formatSessionDate(context, active.startedAt)),
                        trailing: FilledButton(
                          onPressed: () => context.push(Routes.session(active.id)),
                          child: Text(l.workoutContinue),
                        ),
                        onTap: () => context.push(Routes.session(active.id)),
                      ),
                    ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${l.homeTodayTitle} · ${l.weekdayLong(DateTime.now().weekday)}',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          ..._todayContent(context, ref, l, routines, suggestion),
                        ],
                      ),
                    ),
                  ),
                  const HomeGoals(),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.homeLastWorkout, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 8),
                          if (last == null || settings == null)
                            Text(l.homeNoWorkouts)
                          else
                            ListTile(
                              key: const Key('home.lastWorkout'),
                              contentPadding: EdgeInsets.zero,
                              leading: DisciplineIcon(last.discipline),
                              title: Text(sessionTitle(l, last.session, last.routineName)),
                              subtitle: Text('${formatSessionDate(context, last.session.startedAt)}\n'
                                  '${sessionSummaryLine(l, last, settings)}'),
                              isThreeLine: true,
                              onTap: () => context.push(Routes.session(last.session.id)),
                            ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              key: const Key('home.history'),
                              onPressed: () => context.push(Routes.history),
                              child: Text(l.historySeeAll),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    key: const Key('home.free'),
                    onPressed: () => startWorkout(context, ref),
                    icon: const Icon(Icons.add),
                    label: Text(l.homeFreeWorkout),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => context.go(Routes.timer),
                    icon: const Icon(Icons.timer_outlined),
                    label: Text(l.homeQuickTimer),
                  ),
                  const SizedBox(height: 16),
                  const TipCard(),
                  const SizedBox(height: 8),
                  Card(
                    key: const Key('home.tools'),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      leading: const Icon(Icons.handyman_outlined),
                      title: Text(l.toolsTitle),
                      subtitle: Text(l.toolsHint),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(Routes.tools),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _todayContent(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
    List<RoutineSummary>? routines,
    AsyncValue<TodaySuggestion?> suggestion,
  ) {
    if (routines == null || suggestion.isLoading) return const [LinearProgressIndicator()];

    if (routines.isEmpty) {
      return [
        Text(l.homeNoRoutineToday),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          onPressed: () => context.push(Routes.routineNew),
          icon: const Icon(Icons.add),
          label: Text(l.homeCreateRoutine),
        ),
      ];
    }

    final s = suggestion.value;
    final rest = ref.watch(todayIsRestProvider);
    return [
      if (rest) ...[
        Row(
          key: const Key('home.restDay'),
          children: [
            const Icon(Icons.bedtime_outlined),
            const SizedBox(width: 8),
            Expanded(child: Text(l.homeRestDay, style: Theme.of(context).textTheme.titleMedium)),
          ],
        ),
        const SizedBox(height: 4),
        Text(l.homeRestDayHint),
        const SizedBox(height: 8),
      ],
      if (s != null) ...[
        Text(
          s.reason == SuggestionReason.scheduled
              ? l.homeScheduled
              : l.homeSuggested(s.split!.split.name),
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            DisciplineIcon(s.routine.discipline, size: 28),
            const SizedBox(width: 8),
            Expanded(child: Text(s.routine.routine.name, style: Theme.of(context).textTheme.headlineSmall)),
          ],
        ),
        Text(l.routineExerciseCount(s.routine.itemCount)),
        const SizedBox(height: 8),
        FilledButton.icon(
          key: const Key('home.start'),
          onPressed: () => startWorkout(context, ref, routineId: s.routine.id),
          icon: const Icon(Icons.play_arrow),
          label: Text(l.homeStart),
        ),
        const SizedBox(height: 8),
      ],
      OutlinedButton.icon(
        key: const Key('home.choose'),
        onPressed: () => _chooseRoutine(context, ref, l),
        icon: const Icon(Icons.list),
        label: Text(s == null ? l.homeChooseTitle : l.homeChooseRoutine),
      ),
    ];
  }

  /// Hoja con todas las rutinas, agrupadas por división, para elegir cuál
  /// entrenar hoy.
  Future<void> _chooseRoutine(BuildContext context, WidgetRef ref, AppLocalizations l) async {
    final grouped = ref.read(groupedRoutinesProvider).value;
    if (grouped == null) return;
    final id = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (context, controller) => ListView(
          controller: controller,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(l.homeChooseTitle, style: Theme.of(context).textTheme.titleMedium),
            ),
            for (final sp in grouped.splits)
              if (sp.routines.isNotEmpty) ...[
                _SheetHeader('${sp.split.name} · ${l.splitTypeName(sp.split.type)}'),
                for (final r in sp.routines)
                  ListTile(
                    leading: DisciplineIcon(r.discipline),
                    title: Text(r.routine.name),
                    subtitle: Text(l.routineExerciseCount(r.itemCount)),
                    onTap: () => Navigator.pop(context, r.id),
                  ),
              ],
            if (grouped.ungrouped.isNotEmpty) ...[
              if (grouped.splits.any((sp) => sp.routines.isNotEmpty)) _SheetHeader(l.splitNone),
              for (final r in grouped.ungrouped)
                ListTile(
                  leading: DisciplineIcon(r.discipline),
                  title: Text(r.routine.name),
                  subtitle: Text(l.routineExerciseCount(r.itemCount)),
                  onTap: () => Navigator.pop(context, r.id),
                ),
            ],
          ],
        ),
      ),
    );
    if (id != null && context.mounted) await startWorkout(context, ref, routineId: id);
  }
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(text,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary)),
      );
}
