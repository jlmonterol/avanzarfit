import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/intro.dart';
import '../../../app/router.dart';
import '../../../data/db/database_provider.dart';
import '../../../core/labels.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/presentation/home_section.dart';
import '../../profile/data/profile_repository.dart';
import '../data/achievement_repository.dart';
import '../domain/achievements.dart';
import 'achievement_texts.dart';
import 'celebration.dart';
import 'medal.dart';

/// Inicio: los días de esta semana, la racha y el logro más cercano. Aparece
/// con el primer entrenamiento. También celebra lo que se gana fuera de un
/// entrenamiento (una meta de peso, por ejemplo).
class HomeAchievements extends ConsumerStatefulWidget {
  const HomeAchievements({super.key, required this.week, required this.next});

  /// Qué se muestra; con los dos apagados solo celebra.
  final bool week, next;

  @override
  ConsumerState<HomeAchievements> createState() => _HomeAchievementsState();
}

class _HomeAchievementsState extends ConsumerState<HomeAchievements> {
  late final ValueNotifier<bool> _intro = ref.read(introVisibleProvider);
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _intro.addListener(_check);
    ref.listenManual(achievementsProvider, (_, _) => _check(), fireImmediately: true);
  }

  @override
  void dispose() {
    _intro.removeListener(_check);
    super.dispose();
  }

  void _check() => WidgetsBinding.instance.addPostFrameCallback((_) async {
        // Solo con Inicio a la vista, sin el logo de arranque ni otra
        // pantalla encima.
        if (_busy || !mounted || _intro.value || !TickerMode.valuesOf(context).enabled) return;
        if (ref.read(achievementsProvider).value?.hasTrained != true) return;
        _busy = true;
        try {
          await celebrateNewAchievements(context, ref);
        } finally {
          _busy = false;
        }
      });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final state = ref.watch(achievementsProvider).value;
    final settings = ref.watch(settingsProvider).value;
    final disciplines = ref.watch(profileProvider).value?.disciplines ?? const {};
    if (!widget.week && !widget.next) return const SizedBox.shrink();
    if (state == null || settings == null || !state.hasTrained) return const SizedBox.shrink();
    final next = nextAchievement(visibleAchievements(state.all, disciplines));
    final done = state.trainedWeekdays, planned = state.plannedWeekdays;
    final fulfilled = planned.isNotEmpty && done.length >= planned.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.week)
          HomeSection(
          key: const Key('home.achievements'),
          onTap: () => context.push(Routes.achievements),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      planned.isEmpty || done.length > planned.length
                          ? l.achWeekDays(done.length)
                          : l.achWeekPlan(done.length, planned.length),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 8),
              ExcludeSemantics(
                child: Row(
                  children: [
                    for (var d = 1; d <= 7; d++)
                      Expanded(
                        child: Column(
                          children: [
                            Text(l.weekdayShort(d), style: theme.textTheme.bodySmall),
                            const SizedBox(height: 4),
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: done.contains(d)
                                    ? cs.primary
                                    : planned.contains(d) && !fulfilled
                                        ? null
                                        : cs.surfaceContainerHighest,
                                border: planned.contains(d) && !done.contains(d) && !fulfilled
                                    ? Border.all(color: cs.outline, width: 2)
                                    : null,
                              ),
                              child: done.contains(d) ? Icon(Icons.check, size: 18, color: cs.onPrimary) : null,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (fulfilled || state.streak > 1) ...[
                const SizedBox(height: 8),
                Text(
                  [if (fulfilled) l.achWeekDone, if (state.streak > 1) l.achStreakNow(state.streak)].join(' '),
                  style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ],
          ),
        ),
        if (next != null && widget.next)
          HomeSection(
            key: const Key('home.nextAchievement'),
            onTap: () => context.push(Routes.achievements),
            child: Row(
              children: [
                Medal(achievement: next, settings: settings, width: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l.achNext(achievementName(l, next, settings)), style: theme.textTheme.titleSmall),
                      const SizedBox(height: 6),
                      ExcludeSemantics(
                        child: LinearProgressIndicator(
                            value: next.fraction, minHeight: 6, borderRadius: BorderRadius.circular(3)),
                      ),
                      const SizedBox(height: 4),
                      Text(achievementProgress(l, next, settings), style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
