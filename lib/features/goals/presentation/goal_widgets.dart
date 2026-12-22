import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/dates.dart';
import '../../../core/feedback.dart';
import '../../../core/units.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../progress/presentation/measurements_screen.dart' show formatLength;
import '../../workout/presentation/workout_format.dart';
import '../data/goal_repository.dart';
import '../domain/goal_progress.dart';

/// Nombre de la meta: el ejercicio, o qué se mide.
String goalName(BuildContext context, WidgetRef ref, UserGoal g, Exercise? exercise) {
  final l = AppLocalizations.of(context);
  return switch (g.kind) {
    GoalKind.bodyWeight => l.goalBodyWeight,
    GoalKind.bodyFat => l.bodyFat,
    GoalKind.measure => l.measureSite((g.site ?? BodySite.waist).name),
    GoalKind.consistency => l.goalConsistencyName,
    _ => exercise == null
        ? '…'
        : ref.read(catalogNamesProvider).exercise(exercise, Localizations.localeOf(context).languageCode),
  };
}

/// Un valor de la meta con su unidad ("100 kg", "10 repeticiones", "5 km").
String goalValue(AppLocalizations l, GoalKind kind, double v, AppSetting settings, Exercise? exercise) =>
    switch (kind) {
      GoalKind.strength =>
        formatWeight(v, Units.forExercise(settings, exercise?.weightUnit)),
      GoalKind.reps => l.goalRepsValue(v.round()),
      GoalKind.hold || GoalKind.distanceTime => formatClock(v.round()),
      GoalKind.distance => exercise?.measureType == MeasureType.swim
          ? formatSwimDistance(v, settings)
          : formatDistance(v, settings),
      GoalKind.bodyWeight => formatWeight(v, settings, decimals: 1),
      GoalKind.bodyFat => '${Units.format(v, decimals: 1)} %',
      GoalKind.measure => formatLength(v, settings),
      GoalKind.consistency => '${v.round()}',
    };

/// Lo que se quiere alcanzar ("100 kg × 5", "5 km en 25:00").
String goalTargetText(AppLocalizations l, UserGoal g, AppSetting settings, Exercise? exercise) {
  final value = goalValue(l, g.kind, g.target, settings, exercise);
  return switch (g.kind) {
    GoalKind.strength when (g.minReps ?? 1) > 1 => l.goalWeightReps(value, g.minReps!),
    GoalKind.distanceTime =>
      l.goalDistanceIn(goalValue(l, GoalKind.distance, g.distanceM ?? 0, settings, exercise), value),
    GoalKind.consistency => l.goalConsistencyTarget(g.target.round(), g.weeks ?? 1),
    _ => value,
  };
}

IconData goalIcon(GoalKind k) => switch (k) {
      GoalKind.strength => Icons.fitness_center,
      GoalKind.reps => Icons.repeat,
      GoalKind.hold => Icons.timer_outlined,
      GoalKind.distance || GoalKind.distanceTime => Icons.route_outlined,
      GoalKind.bodyWeight || GoalKind.bodyFat => Icons.monitor_weight_outlined,
      GoalKind.measure => Icons.straighten,
      GoalKind.consistency => Icons.event_available,
    };

/// Nombre, objetivo, barra de avance y plazo de una meta.
class GoalTile extends ConsumerWidget {
  const GoalTile({super.key, required this.status, required this.settings, this.trailing});
  final GoalStatus status;
  final AppSetting settings;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final g = status.goal, p = status.progress;
    final small = theme.textTheme.bodySmall;
    final now = p.current;

    Widget? deadline() {
      final d = g.deadline;
      if (d == null) return null;
      final day = DateTime(d.year, d.month, d.day);
      final today = dayOf(ref.read(clockProvider)());
      // Horas redondeadas a días: un cambio de hora no descuadra la cuenta.
      final left = (day.difference(today).inHours / 24).round();
      return Text(
        left < 0 ? l.goalsOverdue(formatDay(context, day)) : l.goalsDaysLeft(left),
        key: Key('goal.deadline.${g.id}'),
        style: small?.copyWith(color: left < 0 ? theme.colorScheme.error : null),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(p.achieved ? Icons.emoji_events : goalIcon(g.kind),
                  color: p.achieved ? const Color(0xFFF9A825) : theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(goalName(context, ref, g, status.exercise), style: theme.textTheme.titleSmall),
                    Text(goalTargetText(l, g, settings, status.exercise),
                        key: Key('goal.target.${g.id}'), style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              if (!p.achieved)
                Text('${(p.fraction * 100).floor()} %',
                    key: Key('goal.percent.${g.id}'), style: theme.textTheme.titleSmall),
              ?trailing,
            ],
          ),
          const SizedBox(height: 6),
          if (p.achieved)
            Text(l.goalsAchievedOn(formatDay(context, p.achievedOn!)),
                key: Key('goal.achieved.${g.id}'), style: small)
          else ...[
            ExcludeSemantics(
              child: LinearProgressIndicator(
                value: p.fraction,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              children: [
                Text(
                  g.kind == GoalKind.consistency
                      ? l.goalConsistencyNow(p.weeksDone, g.weeks ?? 1, p.daysThisWeek, g.target.round())
                      : now == null
                          ? l.goalsNoData
                          : l.goalsNow(goalValue(l, g.kind, now, settings, status.exercise)),
                  key: Key('goal.now.${g.id}'),
                  style: small,
                ),
                ?deadline(),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Las metas elegidas para Inicio (hasta dos). Sin metas no ocupa espacio.
class HomeGoals extends ConsumerWidget {
  const HomeGoals({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    ref.watch(catalogNamesProvider);
    final settings = ref.watch(settingsProvider).value;
    final goals = (ref.watch(goalStatusesProvider).value ?? const <GoalStatus>[])
        .where((s) => s.goal.onHome && !s.progress.achieved)
        .take(GoalRepository.maxOnHome)
        .toList();
    if (settings == null || goals.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Card(
        key: const Key('home.goals'),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(Routes.goals),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(l.goalsTitle, style: Theme.of(context).textTheme.titleMedium)),
                    const Icon(Icons.chevron_right),
                  ],
                ),
                for (final s in goals) GoalTile(status: s, settings: settings),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Metas que se cumplieron con un entrenamiento, para su resumen.
class SessionGoals extends ConsumerWidget {
  const SessionGoals({super.key, required this.sessionId});
  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    ref.watch(catalogNamesProvider);
    final settings = ref.watch(settingsProvider).value;
    final goals = (ref.watch(goalStatusesProvider).value ?? const <GoalStatus>[])
        .where((s) => s.progress.achievedSessionId == sessionId)
        .toList();
    if (settings == null || goals.isEmpty) return const SizedBox.shrink();
    return Card(
      key: const Key('summary.goals'),
      margin: const EdgeInsets.only(bottom: 16),
      color: theme.colorScheme.tertiaryContainer,
      child: Column(
        children: [
          for (final s in goals)
            ListTile(
              leading: const Icon(Icons.emoji_events, color: Color(0xFFF9A825)),
              textColor: theme.colorScheme.onTertiaryContainer,
              title: Text(l.goalsDone, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${goalName(context, ref, s.goal, s.exercise)}: '
                  '${goalTargetText(l, s.goal, settings, s.exercise)}'),
            ),
        ],
      ),
    );
  }
}

/// Guarda un pesaje o unas medidas y avisa si con eso se cumplió una meta.
Future<void> withGoalNotice(BuildContext context, WidgetRef ref, Future<void> Function() save) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  final repo = ref.read(goalRepositoryProvider);
  Future<List<GoalStatus>> achieved() async =>
      [for (final s in await repo.statuses()) if (s.progress.achieved) s];
  final before = {for (final s in await achieved()) s.goal.id};
  await save();
  final fresh = [for (final s in await achieved()) if (!before.contains(s.goal.id)) s];
  if (fresh.isEmpty || !context.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      key: const Key('goals.notice'),
      content: Text(l.goalsDoneNamed(
          fresh.map((s) => goalName(context, ref, s.goal, s.exercise)).join(', '))),
      duration: const Duration(seconds: 6),
      persist: false,
      action: SnackBarAction(label: l.goalsSeeAll, onPressed: () => router.push(Routes.goals)),
    ));
}
