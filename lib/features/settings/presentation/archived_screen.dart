import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/discipline_icon.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/presentation/exercise_delete.dart';
import '../../routines/data/routine_repository.dart';
import '../../routines/data/split_repository.dart';
import '../../tools/data/bilbo_repository.dart';

/// Todo lo archivado (rutinas, divisiones, ejercicios y planes Bilbo), para
/// devolverlo a sus listas.
class ArchivedScreen extends ConsumerWidget {
  const ArchivedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final names = ref.watch(catalogNamesProvider);
    final routines = ref.watch(archivedRoutinesProvider).value;
    final splits = ref.watch(archivedSplitsProvider).value;
    final plans = ref.watch(archivedBilboPlansProvider).value;
    final byId = ref.watch(exerciseByIdProvider).value;

    Widget body;
    if (routines == null || splits == null || plans == null || byId == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      String exerciseName(String id) => byId[id] == null ? '' : names.exercise(byId[id]!.exercise, lang);
      final exercises = [for (final e in byId.values) if (e.exercise.archived) e]
        ..sort((a, b) => exerciseName(a.id).compareTo(exerciseName(b.id)));

      Widget tile(String id, String name, Widget icon, Future<void> Function() restore,
              {String? hint, VoidCallback? onDelete}) => ListTile(
            key: Key('archived.$id'),
            leading: icon,
            title: Text(name),
            subtitle: hint == null ? null : Text(hint),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  key: Key('archived.restore.$id'),
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await restore();
                    messenger
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(content: Text(l.archivedRestored(name))));
                  },
                  child: Text(l.archivedRestore),
                ),
                if (onDelete != null)
                  IconButton(
                    key: Key('archived.delete.$id'),
                    tooltip: l.delete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: onDelete,
                  ),
              ],
            ),
          );

      Widget section(String title) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
            child: Text(title, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
          );

      final children = [
        if (routines.isNotEmpty) section(l.tabRoutines),
        for (final r in routines)
          tile(r.id, r.name, const Icon(Icons.list_alt), () => ref.read(routineRepositoryProvider).restoreRoutine(r.id)),
        if (splits.isNotEmpty) section(l.archivedSplits),
        for (final s in splits)
          tile(s.id, s.name, const Icon(Icons.view_week_outlined),
              () => ref.read(splitRepositoryProvider).restoreSplit(s.id),
              hint: l.archivedSplitHint),
        if (exercises.isNotEmpty) section(l.tabExercises),
        for (final e in exercises)
          tile(e.id, exerciseName(e.id), DisciplineIcon(e.exercise.discipline),
              () => ref.read(catalogRepositoryProvider).setArchived(e.id, false),
              onDelete: e.isBuiltin ? null : () => deleteExerciseFlow(context, ref, e)),
        if (plans.isNotEmpty) section(l.toolBilbo),
        for (final p in plans)
          tile(p.id, exerciseName(p.exerciseId), const Icon(Icons.bolt),
              () => ref.read(bilboRepositoryProvider).restorePlan(p.id)),
      ];
      body = children.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l.archivedEmpty, textAlign: TextAlign.center),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(padding: const EdgeInsets.only(bottom: 24), children: children),
              ),
            );
    }
    return Scaffold(appBar: AppBar(title: Text(l.archivedTitle)), body: body);
  }
}
