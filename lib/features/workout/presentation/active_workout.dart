import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/feedback.dart';
import '../../../core/widgets/discipline_icon.dart';
import '../../../core/workout_notification.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../data/session_repository.dart';
import 'finish_sheet.dart';
import 'rest_timer.dart';
import 'workout_format.dart';

/// Series hechas (sin calentamiento), volumen y metros de natación de una
/// sesión, al momento.
({int sets, double volumeKg, double swimM}) sessionTotals(SessionDetail detail) {
  var sets = 0;
  var volume = 0.0, swim = 0.0;
  for (final e in detail.exercises) {
    for (final set in e.sets) {
      if (!set.completed || set.isWarmup) continue;
      sets++;
      volume += setVolumeKg(set, e.exercise, detail.session.bodyweightKg);
    }
    for (final s in e.swims) {
      if (!s.completed) continue;
      sets++;
      swim += s.reps * s.distanceM;
    }
  }
  return (sets: sets, volumeKg: volume, swimM: swim);
}

/// Si el entrenamiento es solo de distancia (carrera, ciclismo, natación):
/// sin series de fuerza hechas y con todos sus ejercicios de distancia. Ahí
/// no aplican las series ni el volumen en kg.
bool isDistanceOnly(SessionDetail detail) {
  if (detail.exercises.isEmpty) return false;
  final strength = detail.exercises.expand((e) => e.sets).any((x) => x.completed && !x.isWarmup);
  return !strength &&
      detail.exercises.every(
          (e) => e.exercise.measureType == MeasureType.distanceTime || e.exercise.measureType == MeasureType.swim);
}

/// Metros recorridos en los tramos (carrera, ciclismo…).
double cardioDistanceM(SessionDetail detail) =>
    detail.exercises.expand((e) => e.segments).fold<double>(0, (a, x) => a + x.distanceM);

/// "8 series · 2450 kg"; en natación "6 series · 1500 m" (y ambos si se
/// mezclan). En carrera o ciclismo, la distancia recorrida.
String sessionTotalsText(AppLocalizations l, SessionDetail detail, AppSetting settings) {
  final t = sessionTotals(detail);
  final cardio = cardioDistanceM(detail);
  // Carrera o ciclismo: la distancia (las series de natación sí cuentan).
  if (isDistanceOnly(detail) && t.swimM <= 0) return formatDistance(cardio, settings);
  final base = l.workoutTotals(t.sets, formatWeight(t.volumeKg, settings, decimals: 0));
  if (t.swimM <= 0) return base;
  final swim = formatSwimDistance(t.swimM, settings);
  return t.volumeKg > 0 ? '$base · $swim' : '${base.substring(0, base.lastIndexOf(' · '))} · $swim';
}

/// Pide confirmación para cancelar el entrenamiento en curso, diciendo qué se
/// pierde. No borra nada.
Future<bool> confirmDiscardWorkout(BuildContext context, WidgetRef ref, SessionDetail detail) async {
  final l = AppLocalizations.of(context);
  final done = countSets(detail).done;
  final elapsed =
      formatMinutes(ref.read(clockProvider)().difference(detail.session.startedAt.toLocal()).inSeconds);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.workoutDiscardTitle),
      content: Text('${done > 0 ? l.workoutDiscardSets(done, elapsed) : l.workoutDiscardNoSets(elapsed)} '
          '${l.workoutDiscardConfirm}'),
      actions: [
        TextButton(
          key: const Key('activeWorkout.discardConfirm'),
          style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.workoutDiscardYes),
        ),
        FilledButton(
          key: const Key('activeWorkout.discardBack'),
          onPressed: () => Navigator.pop(context, false),
          child: Text(l.workoutDiscardNo),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Pide confirmación y cancela el entrenamiento en curso.
Future<bool> discardWorkout(BuildContext context, WidgetRef ref, String sessionId) async {
  final repo = ref.read(sessionRepositoryProvider);
  final detail = await repo.getSession(sessionId);
  if (detail == null || !context.mounted) return false;
  if (!await confirmDiscardWorkout(context, ref, detail)) return false;
  ref.read(restTimerProvider.notifier).stop();
  await repo.deleteSession(sessionId);
  return true;
}

/// Barra fija con el entrenamiento en curso, visible en las pestañas
/// mientras no se está en su pantalla: abrirlo o descartarlo.
class ActiveWorkoutBar extends ConsumerStatefulWidget {
  const ActiveWorkoutBar({super.key});

  @override
  ConsumerState<ActiveWorkoutBar> createState() => _ActiveWorkoutBarState();
}

class _ActiveWorkoutBarState extends ConsumerState<ActiveWorkoutBar> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && ref.read(activeSessionProvider).value != null) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = ref.watch(activeSessionProvider).value;
    if (active == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final detail = ref.watch(sessionDetailProvider(active.id)).value;
    final settings = ref.watch(settingsProvider).value;
    final elapsed = formatClock(ref.read(clockProvider)().difference(active.startedAt).inSeconds);
    final subtitle = [
      elapsed,
      if (detail != null && settings != null) sessionTotalsText(l, detail, settings),
    ].join(' · ');

    return Material(
      key: const Key('activeWorkout.bar'),
      color: cs.primaryContainer,
      elevation: 3,
      child: InkWell(
        onTap: () => context.push(Routes.session(active.id)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            children: [
              DisciplineIcon(
                detail?.discipline ?? Discipline.gym,
                color: cs.onPrimaryContainer,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${l.workoutInProgress} · ${sessionTitle(l, active, detail?.routineName)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(color: cs.onPrimaryContainer),
                    ),
                    Text(subtitle,
                        key: const Key('activeWorkout.subtitle'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(color: cs.onPrimaryContainer)),
                  ],
                ),
              ),
              IconButton(
                key: const Key('activeWorkout.discard'),
                tooltip: l.workoutDiscard,
                icon: Icon(Icons.close, color: cs.onPrimaryContainer),
                onPressed: () => discardWorkout(context, ref, active.id),
              ),
              FilledButton.icon(
                key: const Key('activeWorkout.open'),
                onPressed: () => context.push(Routes.session(active.id)),
                icon: const Icon(Icons.open_in_full, size: 18),
                label: Text(l.workoutOpen),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mantiene al día la notificación de Android del entrenamiento en curso
/// (tiempo, series y volumen) y la quita al terminar o descartar.
class ActiveWorkoutNotification extends ConsumerStatefulWidget {
  const ActiveWorkoutNotification({super.key, required this.child, required this.onOpen});
  final Widget child;
  final void Function(String sessionId) onOpen;

  @override
  ConsumerState<ActiveWorkoutNotification> createState() => _ActiveWorkoutNotificationState();
}

class _ActiveWorkoutNotificationState extends ConsumerState<ActiveWorkoutNotification> {
  String? _shown;

  @override
  void initState() {
    super.initState();
    ref.read(workoutNotifierProvider).init(onOpen: widget.onOpen);
  }

  void _sync(String? signature, Future<void> Function() action) {
    if (signature == _shown) return;
    _shown = signature;
    WidgetsBinding.instance.addPostFrameCallback((_) => action());
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(workoutNotifierProvider);
    final active = ref.watch(activeSessionProvider).value;
    if (active == null) {
      if (_shown != null) _sync(null, notifier.cancel);
    } else {
      final l = AppLocalizations.of(context);
      final detail = ref.watch(sessionDetailProvider(active.id)).value;
      final settings = ref.watch(settingsProvider).value;
      if (detail != null && settings != null) {
        final title = '${l.workoutInProgress} · ${sessionTitle(l, active, detail.routineName)}';
        final body = sessionTotalsText(l, detail, settings);
        final icon = disciplineNotificationIcon(detail.discipline);
        final first = _shown == null;
        _sync('${active.id}|$title|$body|$icon', () async {
          if (first) await notifier.requestPermission();
          await notifier.show(
            sessionId: active.id,
            title: title,
            body: body,
            startedAt: active.startedAt,
            channelName: l.workoutInProgress,
            icon: icon,
          );
        });
      }
    }
    return widget.child;
  }
}
