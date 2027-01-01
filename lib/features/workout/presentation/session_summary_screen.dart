import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../achievements/presentation/celebration.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../goals/presentation/goal_widgets.dart';
import '../../progress/data/progress_repository.dart';
import '../../progress/presentation/progress_widgets.dart';
import '../data/session_repository.dart';
import '../domain/improvement.dart';
import 'active_workout.dart';
import 'workout_format.dart';

/// Mejoras de cada ejercicio de un entrenamiento terminado.
final sessionImprovementsProvider =
    FutureProvider.autoDispose.family<List<(SessionExerciseDetail, Improvement)>, String>((ref, id) async {
  final detail = await ref.watch(sessionRepositoryProvider).getSession(id);
  if (detail == null) return const [];
  final progress = ref.watch(progressRepositoryProvider);
  final out = <(SessionExerciseDetail, Improvement)>[];
  final seen = <String>{};
  for (final e in detail.exercises) {
    if (!seen.add(e.exercise.id)) continue;
    final history = await progress.exerciseHistory(e.exercise.id);
    final imp = improvementIn(history, id, e.exercise.measureType);
    if (imp != null) out.add((e, imp));
  }
  return out;
});

/// Resumen al terminar un entrenamiento: tiempo, series, volumen y en qué
/// ejercicios mejoraste frente a la vez anterior.
class SessionSummaryScreen extends ConsumerStatefulWidget {
  const SessionSummaryScreen({super.key, required this.sessionId});
  final String sessionId;

  @override
  ConsumerState<SessionSummaryScreen> createState() => _SessionSummaryScreenState();
}

class _SessionSummaryScreenState extends ConsumerState<SessionSummaryScreen> {
  String get sessionId => widget.sessionId;

  @override
  void initState() {
    super.initState();
    // Los logros ganados se celebran encima del resumen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) celebrateNewAchievements(context, ref);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final detail = ref.watch(sessionDetailProvider(sessionId)).value;
    final settings = ref.watch(settingsProvider).value;
    final improvements = ref.watch(sessionImprovementsProvider(sessionId));
    final names = ref.watch(catalogNamesProvider);
    final lang = Localizations.localeOf(context).languageCode;
    if (detail == null || settings == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    final t = sessionTotals(detail);
    final s = detail.session;
    final duration = (s.endedAt ?? DateTime.now()).difference(s.startedAt);
    // Carrera, ciclismo y natación: tiempo, distancia y velocidad promedio;
    // las series y el volumen en kg no aplican.
    final segs = detail.exercises.expand((e) => e.segments).toList();
    final cardio = segs.fold<double>(0, (a, x) => a + x.distanceM);
    final strengthSets = detail.exercises
        .expand((e) => e.sets)
        .where((x) => x.completed && !x.isWarmup)
        .length;
    final onlyDistance = isDistanceOnly(detail);
    final hasCardio = detail.exercises.any((e) => e.exercise.measureType == MeasureType.distanceTime);
    final hasSwim = detail.exercises.any((e) => e.exercise.measureType == MeasureType.swim);
    final showCardio = cardio > 0 || (onlyDistance && hasCardio);
    final showSwim = t.swimM > 0 || (onlyDistance && hasSwim && !hasCardio);
    final timedSegs = segs.where((x) => x.durationS != null);
    final cardioTimedM = timedSegs.fold<double>(0, (a, x) => a + x.distanceM);
    var cardioS = timedSegs.fold<int>(0, (a, x) => a + x.durationS!);
    var cardioSpeedM = cardioTimedM;
    if (cardioS == 0 && onlyDistance && t.swimM == 0) {
      // Sin tiempos en los tramos: el del entrenamiento.
      cardioS = duration.inSeconds;
      cardioSpeedM = cardio;
    }
    final swims = detail.exercises.expand((e) => e.swims).where((x) => x.completed && x.timeS != null);
    final swimS = swims.fold<int>(0, (a, x) => a + x.timeS! * x.reps);
    final swimTimedM = swims.fold<double>(0, (a, x) => a + x.distanceM * x.reps);

    Widget tile(String key, IconData icon, String value, String label) => Expanded(
          child: Card(
            color: theme.colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              child: Column(
                children: [
                  Icon(icon, color: theme.colorScheme.onPrimaryContainer),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(value,
                        key: Key('summary.$key'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.onPrimaryContainer)),
                  ),
                  Text(label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onPrimaryContainer)),
                ],
              ),
            ),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.summaryTitle), automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.emoji_events_outlined, size: 48),
                  const SizedBox(height: 8),
                  Text(l.summaryDone, textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
                  Text(sessionTitle(l, s, detail.routineName),
                      textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 16),
                  SessionGoals(sessionId: sessionId),
                  // Fuerza: tiempo, series y volumen. Solo distancia: no se
                  // muestran series ni volumen en kg.
                  if (!onlyDistance)
                    Row(
                      children: [
                        tile('duration', Icons.timer_outlined, formatClock(duration.inSeconds), l.summaryDuration),
                        tile('sets', Icons.repeat, '$strengthSets', l.summarySetsLabel),
                        tile('volume', Icons.fitness_center, formatWeight(t.volumeKg, settings, decimals: 0),
                            l.summaryVolumeLabel),
                      ],
                    ),
                  if (showCardio) ...[
                    Row(
                      children: [
                        tile('cardioTime', Icons.timer_outlined, cardioS > 0 ? formatClock(cardioS) : '–',
                            onlyDistance ? l.summaryDuration : l.summaryCardioTime),
                        tile('distance', Icons.route_outlined, cardio > 0 ? formatDistance(cardio, settings) : '–',
                            l.summaryDistance),
                        tile(
                            'speed',
                            Icons.speed,
                            cardioS > 0 && cardioSpeedM > 0
                                ? formatSpeed(cardioSpeedM, cardioS, settings.distanceUnit)
                                : '–',
                            l.summarySpeed),
                      ],
                    ),
                    if (cardioS > 0 && cardioSpeedM > 0)
                      Text('${l.workoutPace} ${formatPace(cardioSpeedM, cardioS, settings.distanceUnit)}',
                          key: const Key('summary.pace'), textAlign: TextAlign.center),
                  ],
                  if (showSwim) ...[
                    Row(
                      children: [
                        tile(
                            'swimTime',
                            Icons.timer_outlined,
                            swimS > 0 ? formatClock(swimS) : (onlyDistance ? formatClock(duration.inSeconds) : '–'),
                            swimS > 0 || !onlyDistance ? l.summarySwimTime : l.summaryDuration),
                        tile('swimDistance', Icons.pool, t.swimM > 0 ? formatSwimDistance(t.swimM, settings) : '–',
                            l.summaryDistance),
                        tile(
                            'swimSpeed',
                            Icons.speed,
                            swimS > 0 && swimTimedM > 0 ? formatSpeed(swimTimedM, swimS, settings.distanceUnit) : '–',
                            l.summarySpeed),
                      ],
                    ),
                    if (swimS > 0 && swimTimedM > 0)
                      Text('${l.workoutPace} ${formatSwimPace(swimS / swimTimedM * 100, settings)}',
                          key: const Key('summary.swimPace'), textAlign: TextAlign.center),
                  ],
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(l.summaryImprovements, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 8),
                          ...improvements.when(
                            loading: () => [const LinearProgressIndicator()],
                            error: (e, _) => [Text('$e')],
                            data: (list) => list.isEmpty
                                ? [Text(l.summaryNoImprovements, key: const Key('summary.none'))]
                                : [
                                    for (final (e, imp) in list)
                                      ListTile(
                                        key: Key('summary.improvement.${e.exercise.builtinKey ?? e.exercise.id}'),
                                        contentPadding: EdgeInsets.zero,
                                        leading: Icon(imp.record ? Icons.emoji_events : Icons.trending_up,
                                            color: imp.record ? const Color(0xFFF9A825) : theme.colorScheme.primary),
                                        title: Text(names.exercise(e.exercise, lang)),
                                        subtitle: Text(l.summaryImprovementLine(
                                          metricLabel(l, imp.metric, e.exercise.measureType),
                                          formatMetric(imp.metric, imp.before, settings),
                                          formatMetric(imp.metric, imp.after, settings),
                                        )),
                                        trailing: imp.record
                                            ? Text(l.summaryRecord,
                                                style: theme.textTheme.labelLarge
                                                    ?.copyWith(color: const Color(0xFFF9A825)))
                                            : null,
                                      ),
                                  ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    key: const Key('summary.done'),
                    onPressed: () => context.pop(),
                    child: Text(l.summaryClose),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
