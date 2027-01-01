import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/widgets/discipline_icon.dart';
import '../../../core/labels.dart';
import '../../../l10n/app_localizations.dart';
import '../../achievements/presentation/home_achievements.dart';
import '../../goals/presentation/goal_widgets.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/presentation/photo_widgets.dart';
import '../../routines/data/split_repository.dart';
import '../../../data/db/database_provider.dart';
import '../../workout/data/session_repository.dart';
import '../../workout/presentation/workout_format.dart';
import '../../workout/presentation/workout_screen.dart';
import '../../settings/presentation/settings_screen.dart' show SettingsGroup;
import '../data/home_parts.dart';
import '../domain/home_part.dart';
import 'home_backup.dart';
import 'home_food.dart';
import 'home_section.dart';
import 'tip_card.dart';
import 'today_hero.dart';

/// Inicio: lo de hoy en grande, accesos rápidos y, debajo, los apartados que
/// la persona eligió ([HomePart]). En pantallas anchas va en dos columnas.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final profile = ref.watch(profileProvider).value;
    final name = profile?.firstName.trim() ?? '';
    final last = ref.watch(lastSessionProvider).value;
    final settings = ref.watch(settingsProvider).value;
    final parts = ref.watch(homePartsProvider);

    final header = Row(
      children: [
        ProfileAvatar(radius: 24, onTap: () => context.push(Routes.profile)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(name.isEmpty ? l.homeGreeting : l.homeGreetingName(name),
                    style: theme.textTheme.titleLarge),
              ),
              Text(
                MaterialLocalizations.of(context).formatFullDate(DateTime.now()),
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );

    final main = [
      if (profile == null)
        Card(
          margin: const EdgeInsets.only(bottom: 12),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(l.profileSetUp),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Routes.profile),
          ),
        ),
      TodayHero(onChoose: () => _chooseRoutine(context, ref, l)),
      const SizedBox(height: 16),
      _QuickActions([
        (key: 'home.free', icon: Icons.add, label: l.homeFree, hint: l.homeFreeWorkout, onTap: () => startWorkout(context, ref)),
        (key: 'home.timer', icon: Icons.timer_outlined, label: l.timerTitle, hint: l.timerTitle, onTap: () => context.go(Routes.timer)),
        (key: 'home.history', icon: Icons.history, label: l.historyTitle, hint: l.historyTitle, onTap: () => context.push(Routes.history)),
        (key: 'home.tools', icon: Icons.handyman_outlined, label: l.toolsTitle, hint: l.toolsTitle, onTap: () => context.push(Routes.tools)),
      ]),
      const SizedBox(height: 16),
    ];

    final more = [
      const HomeBackup(),
      if (parts.contains(HomePart.food)) const HomeFood(),
      // Siempre montado: también celebra los logros.
      HomeAchievements(week: parts.contains(HomePart.week), next: parts.contains(HomePart.next)),
      if (parts.contains(HomePart.goals)) const HomeGoals(),
      if (parts.contains(HomePart.last) && last != null && settings != null)
        HomeSection(
          key: const Key('home.lastWorkout'),
          onTap: () => context.push(Routes.session(last.session.id)),
          child: Row(
            children: [
              DisciplineIcon(last.discipline),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.homeLastWorkout, style: theme.textTheme.bodySmall),
                    Text(sessionTitle(l, last.session, last.routineName), style: theme.textTheme.titleMedium),
                    Text(
                      '${formatSessionDate(context, last.session.startedAt)}\n${sessionSummaryLine(l, last, settings)}',
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      if (parts.contains(HomePart.tip)) const HomeTip(),
      Center(
        child: TextButton.icon(
          key: const Key('home.customize'),
          icon: const Icon(Icons.tune),
          label: Text(l.homeCustomize),
          onPressed: () => context.push(Routes.settingsGroup(SettingsGroup.home)),
        ),
      ),
    ];

    Widget column(List<Widget> children) =>
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(builder: (context, box) {
          final wide = box.maxWidth >= 760;
          return ListView(
            padding: wide ? const EdgeInsets.all(28) : const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 1080 : 640),
                  child: column([
                    header,
                    const SizedBox(height: 16),
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: column(main)),
                          const SizedBox(width: 32),
                          Expanded(flex: 2, child: column(more)),
                        ],
                      )
                    else ...[...main, ...more],
                  ]),
                ),
              ),
            ],
          );
        }),
      ),
    );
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

typedef _Action = ({String key, IconData icon, String label, String hint, VoidCallback onTap});

/// Accesos rápidos: cuatro en fila, o de a dos si la letra es grande.
class _QuickActions extends StatelessWidget {
  const _QuickActions(this.actions);
  final List<_Action> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    Widget button(_Action a) => Semantics(
          button: true,
          label: a.hint,
          excludeSemantics: true,
          onTap: a.onTap,
          child: InkWell(
            key: Key(a.key),
            borderRadius: BorderRadius.circular(18),
            onTap: a.onTap,
            child: Column(
              children: [
                Container(
                  height: 48,
                  alignment: Alignment.center,
                  decoration:
                      BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(18)),
                  child: Icon(a.icon, color: cs.onPrimaryContainer),
                ),
                const SizedBox(height: 6),
                FittedBox(fit: BoxFit.scaleDown, child: Text(a.label, style: theme.textTheme.labelMedium)),
              ],
            ),
          ),
        );
    return LayoutBuilder(builder: (context, box) {
      final perRow = box.maxWidth / MediaQuery.textScalerOf(context).scale(12) < 22 ? 2 : 4;
      return Column(
        children: [
          for (var i = 0; i < actions.length; i += perRow) ...[
            if (i > 0) const SizedBox(height: 12),
            Row(
              children: [
                for (var j = i; j < i + perRow; j++) ...[
                  if (j > i) const SizedBox(width: 8),
                  Expanded(child: button(actions[j])),
                ],
              ],
            ),
          ],
        ],
      );
    });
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
