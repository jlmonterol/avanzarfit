import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/labels.dart';
import '../../../core/units.dart';
import '../../../core/widgets/discipline_icon.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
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
  Discipline? _discipline;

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

  String _itemTarget(AppLocalizations l, PresetItem i, DistanceUnit distanceUnit, PoolUnit poolUnit) {
    if (i.isSwim) {
      final d = '${Units.format(Units.poolToDisplay(i.distanceM!, poolUnit).roundToDouble())} '
          '${Units.poolLabel(poolUnit)}';
      return '${l.swimBlockName(i.block!)} · ${l.swimSetTitle(i.sets!, d)}';
    }
    if (i.isCardio) {
      return [
        if (i.distanceM != null)
          '${Units.format(Units.metersToDisplay(i.distanceM!, distanceUnit))} ${Units.distanceLabel(distanceUnit)}',
        if (i.durationMin != null) '${i.durationMin} min',
      ].join(' · ');
    }
    return l.presetsSets(i.sets!);
  }

  String _programSubtitle(AppLocalizations l, PresetProgram p) {
    final parts = <String>[
      l.discipline(p.discipline),
      if (p.type != null) l.splitTypeName(p.type!),
      if (p.type != null || p.routines.length > 1) l.splitVariantCount(p.routines.length),
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final settings = ref.watch(settingsProvider).value;
    final distanceUnit = settings?.distanceUnit ?? DistanceUnit.km;
    final poolUnit = settings?.poolUnit ?? PoolUnit.m;
    final names = ref.watch(catalogNamesProvider);
    final byKey = {
      for (final e in ref.watch(exercisesProvider).value ?? const <CatalogExercise>[])
        if (e.exercise.builtinKey != null) e.exercise.builtinKey!: e.exercise,
    };
    String exerciseName(String key) => switch (byKey[key]) {
          final Exercise e => names.exercise(e, lang),
          _ => key,
        };
    final filtered = [
      for (final p in routinePresets)
        if (_discipline == null || p.discipline == _discipline) p,
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l.presetsTitle)),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                for (final d in <Discipline?>[null, ...Discipline.values])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      key: Key('presets.discipline.${d?.name ?? 'all'}'),
                      showCheckmark: d == null,
                      avatar: d == null ? null : DisciplineIcon(d, size: 18),
                      label: Text(d == null ? l.catalogAll : l.discipline(d)),
                      selected: _discipline == d,
                      onSelected: (_) => setState(() => _discipline = d),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.presetsHint, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 12),
                  for (final p in filtered)
                    Card(
                      key: Key('preset.${p.key}'),
                      clipBehavior: Clip.antiAlias,
                      child: ExpansionTile(
                        leading: DisciplineIcon(p.discipline),
                        title: Text(p.name(lang), style: theme.textTheme.titleMedium),
                        subtitle: Text(_programSubtitle(l, p)),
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
                                    const SizedBox(width: 8),
                                    Text(_itemTarget(l, i, distanceUnit, poolUnit),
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
            ),
          ),
        ],
      ),
    );
  }
}
