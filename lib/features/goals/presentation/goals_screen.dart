import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../home/data/home_parts.dart';
import '../../home/domain/home_part.dart';
import '../data/goal_repository.dart';
import 'goal_widgets.dart';

enum _Action { pin, edit, delete }

/// Progreso → Metas: las que están en curso y las logradas.
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  Future<void> _run(BuildContext context, WidgetRef ref, GoalStatus s, _Action a) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(goalRepositoryProvider);
    switch (a) {
      case _Action.edit:
        await context.push(Routes.goal(s.goal.id));
      case _Action.pin:
        final parts = ref.read(homePartsProvider);
        final show = !s.goal.onHome || !parts.contains(HomePart.goals);
        if (await repo.setOnHome(s.goal.id, show)) {
          // Si Inicio no mostraba las metas, ahora sí.
          if (show && !parts.contains(HomePart.goals)) {
            await setHomePart(ref.read(databaseProvider), HomePart.goals, true);
          }
          return;
        }
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l.goalsPinFull)));
      case _Action.delete:
        await repo.delete(s.goal.id);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text(l.goalsDeleted),
            duration: const Duration(seconds: 5),
            persist: false,
            action: SnackBarAction(label: l.undo, onPressed: () => repo.restore(s.goal)),
          ));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    ref.watch(catalogNamesProvider);
    final settings = ref.watch(settingsProvider).value;
    final all = ref.watch(goalStatusesProvider).value;
    final goalsOnHome = ref.watch(homePartsProvider).contains(HomePart.goals);

    Widget section(String title, List<GoalStatus> goals) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
              child: Text(title, style: theme.textTheme.titleMedium),
            ),
            for (final s in goals)
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
                  child: GoalTile(
                    status: s,
                    settings: settings!,
                    trailing: PopupMenuButton<_Action>(
                      key: Key('goal.menu.${s.goal.id}'),
                      onSelected: (a) => _run(context, ref, s, a),
                      itemBuilder: (_) => [
                        if (!s.progress.achieved)
                          PopupMenuItem(
                            value: _Action.pin,
                            child: Text(s.goal.onHome && goalsOnHome ? l.goalsUnpin : l.goalsPin),
                          ),
                        PopupMenuItem(value: _Action.edit, child: Text(l.edit)),
                        PopupMenuItem(value: _Action.delete, child: Text(l.delete)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );

    final active = [for (final s in all ?? const <GoalStatus>[]) if (!s.progress.achieved) s];
    // Las logradas, de la más reciente a la más antigua.
    final achieved = [for (final s in all ?? const <GoalStatus>[]) if (s.progress.achieved) s]
      ..sort((a, b) => b.progress.achievedOn!.compareTo(a.progress.achievedOn!));

    return Scaffold(
      appBar: AppBar(title: Text(l.goalsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('goals.new'),
        onPressed: () => context.push(Routes.goalNew),
        icon: const Icon(Icons.add),
        label: Text(l.goalsNew),
      ),
      body: settings == null || all == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (all.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
                            child: Column(
                              children: [
                                Icon(Icons.flag_outlined, size: 48, color: theme.colorScheme.primary),
                                const SizedBox(height: 12),
                                Text(l.goalsEmpty, key: const Key('goals.empty'), textAlign: TextAlign.center),
                              ],
                            ),
                          ),
                        if (active.isNotEmpty) section(l.goalsActive, active),
                        if (achieved.isNotEmpty) section(l.goalsAchieved, achieved),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
