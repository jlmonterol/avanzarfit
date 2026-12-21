import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/labels.dart';
import '../../../data/db/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../data/routine_presets.dart';

/// Programas listos para empezar sin armar las rutinas a mano.
class RoutinePresetsScreen extends ConsumerStatefulWidget {
  const RoutinePresetsScreen({super.key});

  @override
  ConsumerState<RoutinePresetsScreen> createState() => _RoutinePresetsScreenState();
}

class _RoutinePresetsScreenState extends ConsumerState<RoutinePresetsScreen> {
  bool _busy = false;

  Future<void> _add(PresetProgram p) async {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    setState(() => _busy = true);
    await ref.read(routinePresetServiceProvider).add(p, lang);
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.presetsAdded(p.name(lang)))));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final names = ref.watch(catalogNamesProvider);
    final byKey = {
      for (final e in ref.watch(exercisesProvider).value ?? const <CatalogExercise>[])
        if (e.exercise.builtinKey != null) e.exercise.builtinKey!: e.exercise,
    };
    String exerciseName(String key) => switch (byKey[key]) {
          final Exercise e => names.exercise(e, lang),
          _ => key,
        };

    return Scaffold(
      appBar: AppBar(title: Text(l.presetsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l.presetsHint, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          for (final p in routinePresets)
            Card(
              key: Key('preset.${p.key}'),
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                leading: Icon(p.type == null ? Icons.pool : Icons.view_week_outlined),
                title: Text(p.name(lang), style: theme.textTheme.titleMedium),
                subtitle: Text(p.type == null
                    ? l.disciplineSwimming
                    : '${l.splitTypeName(p.type!)} · ${l.splitVariantCount(p.routines.length)}'),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final r in p.routines) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 4),
                      child: Text(r.name(lang),
                          style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
                    ),
                    for (final i in r.items)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text.rich(TextSpan(children: [
                                TextSpan(text: exerciseName(i.exerciseKey)),
                                if (i.note(lang) != null)
                                  TextSpan(
                                      text: ' · ${i.note(lang)}',
                                      style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
                              ])),
                            ),
                            Text(
                                i.isSwim
                                    ? '${l.swimBlockName(i.block!)} · ${l.swimSetTitle(i.sets, '${i.distanceM!.round()} m')}'
                                    : l.presetsSets(i.sets),
                                style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                  ],
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    key: Key('preset.add.${p.key}'),
                    onPressed: _busy ? null : () => _add(p),
                    icon: const Icon(Icons.playlist_add),
                    label: Text(l.presetsAdd),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
