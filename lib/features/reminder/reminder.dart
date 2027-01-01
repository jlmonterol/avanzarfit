import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/feedback.dart' show clockProvider;
import '../../core/labels.dart';
import '../../core/workout_notification.dart';
import '../../data/db/database.dart';
import '../../data/db/database_provider.dart';
import '../../l10n/app_localizations.dart';
import '../routines/data/routine_repository.dart';
import '../routines/data/split_repository.dart';
import '../workout/presentation/rest_alerts.dart' show restAlertsBlockedProvider;
import 'reminder_plan.dart';

final reminderPlanProvider =
    Provider<ReminderPlan>((ref) => ReminderPlan.decode(ref.watch(settingsProvider).value?.reminderJson));

/// Días de la semana con una rutina asignada.
final _scheduledDaysProvider =
    Provider<Set<int>>((ref) => {...?ref.watch(scheduleProvider).value?.keys});

/// Cuándo empezó la última sesión, terminada o en curso.
final _lastStartProvider = StreamProvider<DateTime?>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.sessions)
        ..orderBy([(s) => OrderingTerm.desc(s.startedAt)])
        ..limit(1))
      .watchSingleOrNull()
      .map((s) => s?.startedAt);
});

final _lastTrainedProvider = StreamProvider<String?>((ref) {
  final active = activeSplitOf(ref.watch(groupedRoutinesProvider).value?.splits ?? const []);
  return ref
      .watch(routineRepositoryProvider)
      .watchLastTrained([for (final r in active?.routines ?? const <RoutineSummary>[]) r.id]);
});

/// Los avisos que deben quedar programados (null mientras se leen los datos).
final remindersProvider = Provider<List<Reminder>?>((ref) {
  final settings = ref.watch(settingsProvider);
  if (!settings.hasValue) return null;
  final plan = ref.watch(reminderPlanProvider);
  if (!plan.enabled) return const [];
  final routines = ref.watch(routinesProvider).value;
  final grouped = ref.watch(groupedRoutinesProvider).value;
  final schedule = ref.watch(scheduleProvider).value;
  final lastStart = ref.watch(_lastStartProvider);
  final lastTrained = ref.watch(_lastTrainedProvider);
  if (routines == null || grouped == null || schedule == null || !lastStart.hasValue || !lastTrained.hasValue) {
    return null;
  }
  final now = ref.watch(clockProvider)();
  final last = lastStart.value?.toLocal();
  final active = activeSplitOf(grouped.splits);
  final rest = ref.watch(restDaysProvider);
  return upcomingReminders(
    plan,
    now,
    trainedToday: last != null && DateUtils.isSameDay(last, now),
    // La misma sugerencia de Inicio, para ese día.
    routineOn: (day) => suggestFor(
      now: day,
      routines: routines,
      schedule: schedule,
      activeSplit: active,
      lastTrainedId: lastTrained.value,
      restDays: rest,
    )?.routine.routine.name,
  );
});

/// Si Android deja mostrar notificaciones.
final notificationsAllowedProvider =
    FutureProvider<bool>((ref) => ref.watch(workoutNotifierProvider).notificationsAllowed());

/// Mantiene programados los avisos: al abrir la app, al cambiar la
/// programación y al entrenar.
class ReminderScheduler extends ConsumerStatefulWidget {
  const ReminderScheduler({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<ReminderScheduler> createState() => _ReminderSchedulerState();
}

class _ReminderSchedulerState extends ConsumerState<ReminderScheduler> {
  late final AppLifecycleListener _lifecycle;
  List<TrainingReminder>? _done;

  /// De uno en uno: dos cambios seguidos no se mezclan.
  Future<void> _queue = Future.value();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onShow: () {
      if (!ref.read(workoutNotifierProvider).supportsReminders) return;
      // Pasó el tiempo, o quizá vuelve de dar el permiso.
      ref.invalidate(remindersProvider);
      ref.invalidate(notificationsAllowedProvider);
      ref.invalidate(restAlertsBlockedProvider);
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _sync(List<Reminder>? reminders) {
    if (reminders == null || !mounted) return;
    final l = AppLocalizations.of(context);
    final next = <TrainingReminder>[
      for (final r in reminders)
        (
          at: r.at,
          title: r.routine == null ? l.reminderTitle : l.reminderTitleRoutine(r.routine!),
          body: l.reminderBody,
        ),
    ];
    // Los registros se comparan por su contenido.
    if (_done != null && _done!.length == next.length && _done!.indexed.every((e) => e.$2 == next[e.$1])) return;
    _done = next;
    final notifier = ref.read(workoutNotifierProvider);
    _queue = _queue.then((_) async {
      final ok = await notifier.setReminders(next, channelName: l.reminderSetting);
      if (!ok && identical(_done, next)) _done = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (ref.read(workoutNotifierProvider).supportsReminders) {
      // También al cambiar de idioma: el texto ya va escrito en el aviso.
      Localizations.localeOf(context);
      final reminders = ref.watch(remindersProvider);
      // Al dar el permiso de alarmas, se programan de nuevo a la hora exacta.
      ref.listen(restAlertsBlockedProvider, (before, now) {
        if (before?.value == null || now.value == null || before!.value == now.value) return;
        _done = null;
        _sync(ref.read(remindersProvider));
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _sync(reminders));
    }
    return widget.child;
  }
}

/// El recordatorio en Ajustes, Entrenamiento.
class ReminderSettings extends ConsumerWidget {
  const ReminderSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final plan = ref.watch(reminderPlanProvider);
    final scheduled = ref.watch(_scheduledDaysProvider);
    final suggested = suggestedReminderDays(scheduled, ref.watch(restDaysProvider));
    final notifier = ref.read(workoutNotifierProvider);
    final blocked = plan.enabled && ref.watch(notificationsAllowedProvider).value == false;
    // Sin el permiso de alarmas, Android lo da dentro de la hora siguiente.
    final late = !blocked && (ref.watch(restAlertsBlockedProvider).value ?? false);
    final time = TimeOfDay(hour: plan.minutes ~/ 60, minute: plan.minutes % 60);
    Future<void> save(ReminderPlan p) => ref
        .read(databaseProvider)
        .updateSettings(AppSettingsCompanion(reminderJson: Value(p.encode())));

    Future<void> allow() async {
      await notifier.allowNotifications();
      ref.invalidate(notificationsAllowedProvider);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: const Key('settings.reminder'),
          title: Text(l.reminderSetting),
          subtitle: Text(l.reminderHint),
          value: plan.enabled,
          onChanged: (on) async {
            await save(plan.copyWith(enabled: on, days: plan.days.isEmpty ? suggested : null));
            if (on) await allow();
          },
        ),
        if (plan.enabled) ...[
          if (blocked)
            ListTile(
              key: const Key('settings.reminder.blocked'),
              leading: Icon(Icons.notifications_off_outlined, color: theme.colorScheme.error),
              title: Text(l.reminderBlocked),
              subtitle: Text(l.reminderBlockedHint),
              trailing: FilledButton.tonal(onPressed: allow, child: Text(l.restAlertAllow)),
            ),
          ListTile(
            key: const Key('settings.reminder.time'),
            leading: const Icon(Icons.schedule),
            title: Text(l.reminderTime),
            subtitle: Text(late ? '${time.format(context)}\n${l.reminderLate}' : time.format(context)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final t = await showTimePicker(context: context, initialTime: time);
              if (t != null) await save(plan.copyWith(minutes: t.hour * 60 + t.minute));
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Siete columnas iguales: los días quedan siempre en una línea.
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Row(
                    children: [
                      for (var d = 1; d <= 7; d++)
                        Expanded(
                          child: Center(
                            child: FilterChip(
                              key: Key('settings.reminder.day$d'),
                              showCheckmark: false,
                              labelPadding: const EdgeInsets.symmetric(horizontal: 3),
                              label: Text(l.weekdayShort(d), semanticsLabel: l.weekdayLong(d)),
                              selected: plan.days.contains(d),
                              // Al menos un día: para no recibir avisos está el
                              // interruptor.
                              onSelected: (on) {
                                final days = {...plan.days};
                                on ? days.add(d) : days.remove(d);
                                if (days.isNotEmpty) save(plan.copyWith(days: days));
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (scheduled.isNotEmpty && !setEquals(plan.days, scheduled))
                  TextButton(
                    key: const Key('settings.reminder.mine'),
                    onPressed: () => save(plan.copyWith(days: scheduled)),
                    child: Text(l.reminderUseMine),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
