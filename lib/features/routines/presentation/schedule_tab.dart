import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/labels.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../data/routine_repository.dart';
import '../data/split_repository.dart';

/// Programación: división activa (para la rotación) y, opcionalmente, una
/// rutina por día de la semana.
class ScheduleTab extends ConsumerWidget {
  const ScheduleTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final grouped = ref.watch(groupedRoutinesProvider).value;
    final schedule = ref.watch(scheduleProvider).value;
    final restDays = ref.watch(restDaysProvider);
    if (grouped == null || schedule == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final allRoutines = [
      for (final s in grouped.splits) ...s.routines,
      ...grouped.ungrouped,
    ];
    if (allRoutines.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l.scheduleNeedsRoutines, textAlign: TextAlign.center),
        ),
      );
    }
    final active = activeSplitOf(grouped.splits);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.scheduleActiveSplit, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(l.scheduleActiveSplitHint, style: theme.textTheme.bodySmall),
                const SizedBox(height: 8),
                DropdownButtonFormField<String?>(
                  key: ValueKey('active-${active?.id}'),
                  isExpanded: true,
                  initialValue: active?.id,
                  items: [
                    DropdownMenuItem(value: null, child: Text(l.splitNone)),
                    for (final s in grouped.splits)
                      DropdownMenuItem(
                        value: s.id,
                        child: Text('${s.split.name} · ${l.splitTypeName(s.split.type)}'),
                      ),
                  ],
                  onChanged: (id) => ref.read(splitRepositoryProvider).setActive(id),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  key: const Key('schedule.calendar'),
                  onPressed: () => context.push(Routes.trainingCalendar),
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(l.calendarTitle),
                ),
                const SizedBox(height: 24),
                Text(l.scheduleDays, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(l.scheduleDaysHint, style: theme.textTheme.bodySmall),
                const SizedBox(height: 8),
                for (var d = 1; d <= 7; d++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 110,
                          child: Text(_capitalize(l.weekdayLong(d)), style: theme.textTheme.bodyLarge),
                        ),
                        Expanded(
                          child: DropdownButtonFormField<String?>(
                            key: Key('schedule.day.$d'),
                            isExpanded: true,
                            initialValue: allRoutines.any((r) => r.id == schedule[d])
                                ? schedule[d]
                                : (restDays.contains(d) ? restValue : null),
                            decoration: const InputDecoration(isDense: true),
                            items: [
                              DropdownMenuItem(value: null, child: Text(l.scheduleNoRoutine)),
                              DropdownMenuItem(
                                value: restValue,
                                child: Row(children: [
                                  const Icon(Icons.bedtime_outlined, size: 18),
                                  const SizedBox(width: 8),
                                  Text(l.scheduleRestDay),
                                ]),
                              ),
                              for (final r in allRoutines)
                                DropdownMenuItem(value: r.id, child: Text(r.routine.name)),
                            ],
                            onChanged: (id) async {
                              final rest = id == restValue;
                              await ref.read(routineRepositoryProvider).setScheduledRoutine(d, rest ? null : id);
                              await setRestDay(ref.read(databaseProvider), d, rest);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Valor de "Descanso" en la lista de cada día.
  static const restValue = '__rest__';

  static String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
