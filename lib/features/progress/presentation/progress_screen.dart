import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/fit_tab.dart';

import '../../../app/router.dart';
import '../../../core/widgets/line_chart.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../workout/data/session_repository.dart';
import '../../workout/presentation/workout_format.dart';
import '../domain/progress_math.dart';
import '../../workout/presentation/history_screen.dart';
import 'exercise_progress.dart';
import 'muscle_sets_view.dart';
import 'period_overview.dart';
import 'progress_widgets.dart';

/// Progreso: por ejercicio, por sesión, series por músculo e historial;
/// arriba, Cuerpo e Informe.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.navProgress),
          actions: [
            // Logros, Metas, Cuerpo y el informe arriba: las pestañas quedan con más aire.
            IconButton(
              key: const Key('progress.achievements'),
              tooltip: l.achTitle,
              icon: const Icon(Icons.emoji_events_outlined),
              onPressed: () => context.push(Routes.achievements),
            ),
            IconButton(
              key: const Key('progress.goals'),
              tooltip: l.goalsTitle,
              icon: const Icon(Icons.flag_outlined),
              onPressed: () => context.push(Routes.goals),
            ),
            IconButton(
              key: const Key('progress.body'),
              tooltip: l.progressTabBody,
              icon: const Icon(Icons.accessibility_new),
              onPressed: () => context.push(Routes.body),
            ),
            IconButton(
              key: const Key('progress.report'),
              tooltip: l.toolReport,
              icon: const Icon(Icons.summarize_outlined),
              onPressed: () => context.push(Routes.report),
            ),
            const SizedBox(width: 4),
          ],
          bottom: TabBar(
            // Las cuatro siempre a la vista, aun en teléfonos angostos.
            labelPadding: const EdgeInsets.symmetric(horizontal: 4),
            tabs: [
              fitTab(l.progressTabExercises),
              fitTab(l.progressTabSessions),
              fitTab(l.progressTabMuscles, key: const Key('progress.tab.muscles')),
              fitTab(l.historyTitle, key: const Key('progress.tab.history')),
            ],
          ),
        ),
        body: const TabBarView(
            children: [_ExercisesTab(), _SessionsTab(), MuscleSetsView(), HistoryView()]),
      ),
    );
  }
}

class _ExercisesTab extends StatefulWidget {
  const _ExercisesTab();

  @override
  State<_ExercisesTab> createState() => _ExercisesTabState();
}

class _ExercisesTabState extends State<_ExercisesTab> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return LayoutBuilder(builder: (context, c) {
      // En pantallas anchas, lista y detalle lado a lado.
      if (c.maxWidth >= 840) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 320,
              child: ProgressExerciseList(
                selectedId: _selected,
                onSelect: (id) => setState(() => _selected = id),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: _selected == null
                  ? Center(child: Text(l.progressPickExercise))
                  : Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 820),
                        child: ExerciseProgressView(exerciseId: _selected!, showTitle: true),
                      ),
                    ),
            ),
          ],
        );
      }
      return ProgressExerciseList(
        selectedId: null,
        onSelect: (id) => context.push(Routes.progressExercise(id)),
      );
    });
  }
}

/// Sesiones: volumen en el tiempo y comparación de la última sesión, para
/// todas o para una rutina.
class _SessionsTab extends ConsumerStatefulWidget {
  const _SessionsTab();

  @override
  ConsumerState<_SessionsTab> createState() => _SessionsTabState();
}

class _SessionsTabState extends ConsumerState<_SessionsTab> {
  /// null = todas; '' = libres/temporizador; otro = id de rutina.
  String? _routine;
  ChartPeriod _range = const ChartPeriod(ChartRange.all);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value;
    final history = ref.watch(historyProvider).value;
    if (settings == null || history == null) return const Center(child: CircularProgressIndicator());
    if (history.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l.progressEmpty, textAlign: TextAlign.center),
        ),
      );
    }
    final routines = <String, String>{
      for (final s in history)
        if (s.session.routineId != null && s.routineName != null) s.session.routineId!: s.routineName!,
    };
    final selected = _routine == null || _routine == '' || routines.containsKey(_routine) ? _routine : null;
    final chrono = [
      for (final s in history.reversed)
        if (selected == null || (s.session.routineId ?? '') == selected) s,
    ];
    final now = DateTime.now();
    final hasVolume = chrono.any((s) => s.volumeKg > 0);
    // Running, ciclismo y natación: tiempo, distancia y velocidad promedio en
    // lugar de volumen y series.
    double distanceOf(SessionSummary s) => s.distanceM + s.swimDistanceM;
    final distanceMode = !hasVolume &&
        chrono.isNotEmpty &&
        chrono.every((s) =>
            distanceOf(s) > 0 ||
            s.discipline == Discipline.running ||
            s.discipline == Discipline.cycling ||
            s.discipline == Discipline.swimming);
    int secondsOf(SessionSummary s) => s.duration?.inSeconds ?? 0;
    double valueOf(SessionSummary s) => hasVolume
        ? s.volumeKg
        : distanceMode
            ? distanceOf(s)
            : (s.duration?.inMinutes ?? 0).toDouble();
    String formatValue(double v) => hasVolume
        ? formatWeight(v, settings, decimals: 0)
        : distanceMode
            ? formatDistance(v, settings)
            : l.summaryMinutes(v.round());
    final points = [
      for (final s in chrono)
        if ((_range.contains(s.session.startedAt.toLocal(), now)) && valueOf(s) > 0)
          ChartPoint(s.session.startedAt, valueOf(s)),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PeriodOverview(key: Key('sessions.overview')),
                const SizedBox(height: 24),
                DropdownButtonFormField<String?>(
                  key: ValueKey('routineFilter-$selected'),
                  isExpanded: true,
                  initialValue: selected,
                  items: [
                    DropdownMenuItem(value: null, child: Text(l.progressAllRoutines)),
                    for (final e in routines.entries)
                      DropdownMenuItem(value: e.key, child: Text(e.value)),
                    DropdownMenuItem(value: '', child: Text(l.progressFreeOnly)),
                  ],
                  onChanged: (v) => setState(() => _routine = v),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 12, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 8, bottom: 8),
                          child: Text(hasVolume ? l.metricVolume : (distanceMode ? l.summaryDistance : l.metricDuration),
                              style: Theme.of(context).textTheme.titleSmall),
                        ),
                        points.isEmpty
                            ? SizedBox(height: 120, child: Center(child: Text(l.chartNoData)))
                            : LineChart(points: points, formatValue: formatValue),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: RangeChips(value: _range, onChanged: (r) => setState(() => _range = r)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ComparisonTable<SessionSummary>(
                  title: l.compareTitle,
                  items: chrono,
                  dateOf: (s) => s.session.startedAt,
                  today: now,
                  columns: distanceMode
                      ? [
                          CompareColumn(l.summaryDuration, (s) => secondsOf(s as SessionSummary).toDouble(),
                              (v) => formatClock(v.round())),
                          CompareColumn(l.summaryDistance, (s) => distanceOf(s as SessionSummary),
                              (v) => formatDistance(v, settings)),
                          CompareColumn(l.summarySpeed, (s) {
                            final x = s as SessionSummary;
                            return secondsOf(x) > 0 ? distanceOf(x) / secondsOf(x) : 0;
                          }, (v) => v > 0 ? formatSpeed(v * 3600, 3600, settings.distanceUnit) : '–'),
                        ]
                      : [
                    CompareColumn(l.metricVolume, (s) => (s as SessionSummary).volumeKg,
                        (v) => formatWeight(v, settings, decimals: 0)),
                    CompareColumn(l.metricSets, (s) => (s as SessionSummary).setCount.toDouble(),
                        (v) => v.round().toString()),
                    CompareColumn(l.metricDuration,
                        (s) => ((s as SessionSummary).duration?.inMinutes ?? 0).toDouble(),
                        (v) => l.summaryMinutes(v.round())),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
