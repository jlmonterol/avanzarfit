import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../l10n/app_localizations.dart';
import '../data/catalog_repository.dart';

/// Elimina un ejercicio propio, después de confirmar. Si está en uso, primero
/// pide por cuál reemplazarlo, para no dañar rutinas ni historial. Devuelve si
/// se eliminó.
Future<bool> deleteExerciseFlow(BuildContext context, WidgetRef ref, CatalogExercise exercise) async {
  final l = AppLocalizations.of(context);
  final lang = Localizations.localeOf(context).languageCode;
  final repo = ref.read(catalogRepositoryProvider);
  final names = ref.read(catalogNamesProvider);
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  final name = exercise.exercise.name;
  final usage = await repo.exerciseUsage(exercise.id);
  if (!context.mounted) return false;

  Future<bool> ask(Key key, String title, String text, String action, {bool danger = false}) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          key: key,
          scrollable: true,
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
            FilledButton(
              key: const Key('exerciseDelete.confirm'),
              style: danger
                  ? FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.error,
                      foregroundColor: Theme.of(context).colorScheme.onError,
                    )
                  : null,
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  final String done;
  if (usage.isEmpty) {
    if (!await ask(const Key('exerciseDelete.dialog'), l.routineDeleteTitle(name), l.exerciseDeleteWarning, l.delete,
        danger: true)) {
      return false;
    }
    await repo.deleteExercise(exercise.id);
    done = l.exerciseDeleted(name);
  } else {
    final where = [
      if (usage.routines > 0) l.exerciseUsageRoutines(usage.routines),
      if (usage.workouts > 0) l.exerciseUsageWorkouts(usage.workouts),
      if (usage.others > 0) l.exerciseUsageOthers(usage.others),
    ].join('\n');
    if (!await ask(const Key('exerciseReplace.dialog'), l.exerciseReplaceTitle(name),
        '${l.exerciseReplaceText}\n\n$where', l.exerciseReplaceChoose)) {
      return false;
    }
    final id = await router
        .push<String>(Routes.exerciseReplacement(exercise.id, exercise.exercise.measureType));
    final target = id == null ? null : await repo.getExercise(id);
    if (target == null || !context.mounted) return false;
    final other = names.exercise(target.exercise, lang);
    if (!await ask(const Key('exerciseReplace.confirm'), l.exerciseReplaceConfirm(other),
        '${l.exerciseReplaceResult(name, other)}\n\n$where', l.exerciseReplaceAction, danger: true)) {
      return false;
    }
    await repo.replaceExercise(exercise.id, target.id);
    done = l.exerciseReplaced(name, other);
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(done)));
  return true;
}
