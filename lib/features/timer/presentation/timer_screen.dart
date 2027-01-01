import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/labels.dart';
import '../../../data/db/enums.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../routines/data/routine_repository.dart';
import '../../workout/presentation/workout_format.dart';
import '../data/timer_repository.dart';
import '../domain/timer_config.dart';
import '../domain/timer_engine.dart';

/// Datos que recibe la pantalla de configuración.
class TimerSetupArgs {
  const TimerSetupArgs(this.config, {this.presetId, this.presetName, this.part});
  final TimerConfig config;
  final String? presetId;
  final String? presetName;

  /// Número de la parte de una cadena que se edita (2, 3…). La pantalla
  /// devuelve la configuración al cerrar en vez de empezar.
  final int? part;
}

IconData methodologyIcon(TimerMethodology m) => switch (m) {
  TimerMethodology.tabata => Icons.timer,
  TimerMethodology.hiit => Icons.bolt,
  TimerMethodology.emom => Icons.update,
  TimerMethodology.etot => Icons.av_timer,
  TimerMethodology.amrap => Icons.repeat,
  TimerMethodology.afap => Icons.speed,
  TimerMethodology.chipper => Icons.format_list_numbered,
  TimerMethodology.deathBy => Icons.trending_up,
  TimerMethodology.circuit => Icons.loop,
};

/// Duración total para mostrar, o "termina cuando lo marques".
String configDurationText(AppLocalizations l, TimerConfig c) {
  final total = totalDurationS(buildPhases(c));
  return total == null ? l.timerOpenEnded : l.timerTotal(formatClock(total));
}

/// Duración de toda la secuencia (partes, descansos finales y repeticiones).
String chainDurationText(AppLocalizations l, TimerConfig c) {
  var total = 0;
  for (final b in c.blocks) {
    final t = totalDurationS(buildPhases(b));
    if (t == null) return l.timerOpenEnded;
    total += t + b.finalRestS;
  }
  return l.timerTotal(formatClock(total * c.repeat));
}

/// Nombre de la rutina con ese id, si existe.
String? routineName(WidgetRef ref, String? id) {
  if (id == null) return null;
  for (final r in ref.watch(routinesProvider).value ?? const <RoutineSummary>[]) {
    if (r.id == id) return r.routine.name;
  }
  return null;
}

/// Resumen de una parte: rutina o ejercicios, duración y descanso final.
String partSummary(AppLocalizations l, WidgetRef ref, TimerConfig b, String lang) {
  final names = ref.watch(catalogNamesProvider);
  final byId = ref.watch(exerciseByIdProvider).value ?? const {};
  final routine = routineName(ref, b.routineId);
  final exercises = [
    for (final e in b.exercises)
      if (byId[e.exerciseId] case final ex?) names.exercise(ex.exercise, lang),
  ];
  return [
    if (routine != null) l.timerRoutineLoaded(routine) else if (exercises.isNotEmpty) exercises.join(', '),
    configDurationText(l, b),
    if (b.finalRestS > 0) '${l.phaseFinalRest} ${formatClock(b.finalRestS)}',
  ].join(' · ');
}

/// Pestaña Temporizador: configuraciones guardadas y las metodologías.
class TimerScreen extends ConsumerWidget {
  const TimerScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, TimerPresetEntry p) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l.timerPresetDeleteConfirm(p.preset.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(
              key: const Key('preset.deleteConfirm'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.delete)),
        ],
      ),
    );
    if (ok == true) await ref.read(timerRepositoryProvider).deletePreset(p.preset.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final presets = ref.watch(timerPresetsProvider).value ?? const [];

    // Cada metodología con sus configuraciones guardadas debajo. Una cadena
    // queda en la metodología de su primera parte.
    Widget methodCard(TimerMethodology m) {
      final saved = [for (final p in presets) if (p.config.methodology == m) p];
      return Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            ListTile(
              key: Key('timer.method.${m.name}'),
              leading: Icon(methodologyIcon(m)),
              title: Text(l.methodology(m)),
              subtitle: Text(l.methodologyHint(m)),
              trailing: Icon(saved.isEmpty ? Icons.chevron_right : Icons.add),
              onTap: () =>
                  context.push(Routes.timerSetup, extra: TimerSetupArgs(TimerConfig.defaults(m))),
            ),
            for (final p in saved)
              ListTile(
                key: Key('timer.preset.${p.preset.id}'),
                contentPadding: const EdgeInsets.only(left: 56, right: 8),
                leading: Icon(p.config.then.isEmpty ? Icons.bookmark_outline : Icons.link,
                    color: theme.colorScheme.primary),
                title: Text(p.preset.name),
                subtitle: Text([
                  if (p.config.then.isNotEmpty)
                    l.timerChainSummary(
                        [for (final b in p.config.blocks) l.methodology(b.methodology)].join(' → ')),
                  if (p.config.repeat > 1) l.timerRepetitions(p.config.repeat),
                  if (routineName(ref, p.config.routineId) case final r?) l.timerRoutineLoaded(r),
                  chainDurationText(l, p.config),
                ].join(' · ')),
                onTap: () => context.push(Routes.timerSetup,
                    extra: TimerSetupArgs(p.config, presetId: p.preset.id, presetName: p.preset.name)),
                trailing: IconButton(
                  key: Key('timer.presetDelete.${p.preset.id}'),
                  tooltip: l.delete,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(context, ref, p),
                ),
              ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l.timerTitle),
        actions: [
          IconButton(
            key: const Key('timer.colors'),
            tooltip: l.timerColorsTitle,
            icon: const Icon(Icons.palette_outlined),
            onPressed: () => context.push(Routes.timerColors),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Herramientas rápidas: sin configurar nada.
                  Row(
                    children: [
                      Expanded(
                        child: _QuickCard(
                          key: const Key('timer.stopwatch'),
                          icon: Icons.timer_outlined,
                          title: l.timerStopwatch,
                          hint: l.timerStopwatchHint,
                          onTap: () => context.push(Routes.stopwatch),
                        ),
                      ),
                      Expanded(
                        child: _QuickCard(
                          key: const Key('timer.quickRest'),
                          icon: Icons.hourglass_bottom,
                          title: l.timerRestQuick,
                          hint: l.timerRestQuickHint,
                          onTap: () => context.push(Routes.quickRest),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (final m in offeredMethodologies) methodCard(m),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({super.key, required this.icon, required this.title, required this.hint, required this.onTap});
  final IconData icon;
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.secondaryContainer,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 32, color: theme.colorScheme.onSecondaryContainer),
              const SizedBox(height: 8),
              Text(title,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: theme.colorScheme.onSecondaryContainer)),
              Text(hint,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSecondaryContainer)),
            ],
          ),
        ),
      ),
    );
  }
}
