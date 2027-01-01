import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/discipline_icon.dart';
import '../../../core/labels.dart';
import '../../../data/db/database.dart';
import '../../../data/seed/catalog_seed.dart';
import '../../../l10n/app_localizations.dart';
import '../data/catalog_repository.dart';
import '../domain/exercise_search.dart';
import 'muscle_figure.dart';

/// Lista del catálogo con búsqueda y filtro por disciplina, agrupada por
/// grupo muscular (fuerza) o por disciplina (running y ciclismo).
/// Se usa en la pestaña Ejercicios y al elegir un ejercicio para una rutina.
class ExerciseList extends ConsumerStatefulWidget {
  const ExerciseList({super.key, required this.onTap, this.bottomPadding = 88, this.where});

  final ValueChanged<CatalogExercise> onTap;

  /// Limita los ejercicios que se muestran.
  final bool Function(CatalogExercise)? where;

  /// Espacio al final para que el botón flotante no tape el último elemento.
  final double bottomPadding;

  @override
  ConsumerState<ExerciseList> createState() => _ExerciseListState();
}

class _ExerciseListState extends ConsumerState<ExerciseList> {
  Discipline? _discipline;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final names = ref.watch(catalogNamesProvider);
    final seedByKey = {
      for (final s in ref.watch(seedCatalogProvider).value?.exercises ?? const <SeedExercise>[])
        s.key: s.groups,
    };
    final exercises = ref.watch(exercisesProvider).value ?? const [];
    final groupRows = {
      for (final g in ref.watch(muscleGroupsProvider).value ?? const <MuscleGroup>[]) g.id: g,
    };
    String groupName(String? id) {
      final g = groupRows[id];
      return g == null ? l.catalogNoGroup : names.muscleGroup(g, lang);
    }

    String nameOf(CatalogExercise e) => names.exercise(e.exercise, lang);
    bool isCardio(CatalogExercise e) =>
        e.exercise.discipline == Discipline.running ||
        e.exercise.discipline == Discipline.cycling ||
        e.exercise.discipline == Discipline.swimming;

    final tokens = searchTokens(_query);
    final scored = [
      for (final e in exercises)
        if ((_discipline == null || e.exercise.discipline == _discipline) && (widget.where?.call(e) ?? true))
          (e, searchScore(tokens, nameOf(e), names.searchNames(e.exercise))),
    ].where((x) => x.$2 > 0).toList();

    // En un ejercicio, también los otros músculos; en una sección, solo el suyo.
    Widget figureOf(CatalogExercise e, double height, {bool all = true}) => isCardio(e)
        ? SizedBox(
            width: height,
            height: height,
            child: Center(
              child: DisciplineIcon(e.exercise.discipline, color: theme.colorScheme.primary, size: height * 0.6),
            ),
          )
        : MuscleFigure(
            groupKey: groupRows[e.primaryGroupId]?.builtinKey,
            also: all ? [for (final g in e.otherGroupIds) ?groupRows[g]?.builtinKey] : const [],
            height: height,
          );

    Widget tile(CatalogExercise e, {bool withFigure = false}) {
      final seedGroups = seedByKey[e.exercise.builtinKey];
      final also = isCardio(e)
          ? ''
          : seedGroups != null
              ? [for (final k in seedGroups.skip(1)) (names.lookup(k, lang) ?? k).toLowerCase()].join(', ')
              : [for (final g in e.otherGroupIds) groupName(g).toLowerCase()].join(', ');
      return ListTile(
        key: Key('exercise.${e.exercise.builtinKey ?? e.id}'),
        leading: isCardio(e) && !withFigure ? null : figureOf(e, 44),
        title: Text(nameOf(e)),
        subtitle: Text([
          if (withFigure && !isCardio(e)) groupName(e.primaryGroupId),
          if (also.isNotEmpty) l.techniqueAlso(also),
          if (_discipline == null) l.discipline(e.exercise.discipline),
          l.measure(e.exercise.measureType),
        ].join(' · ')),
        trailing: e.isBuiltin
            ? null
            : Chip(label: Text(l.catalogCustom), visualDensity: VisualDensity.compact),
        onTap: () => widget.onTap(e),
      );
    }

    final rows = <Widget>[];
    if (tokens.isNotEmpty) {
      // Buscando: lista única, primero lo que mejor coincide.
      scored.sort((a, b) {
        final s = b.$2.compareTo(a.$2);
        return s != 0 ? s : nameOf(a.$1).compareTo(nameOf(b.$1));
      });
      for (final (e, _) in scored) {
        rows.add(tile(e, withFigure: true));
      }
    } else {
      // Sin búsqueda: secciones por grupo muscular (o disciplina en cardio),
      // cada una con su silueta.
      String sectionOf(CatalogExercise e) =>
          isCardio(e) ? l.discipline(e.exercise.discipline) : groupName(e.primaryGroupId);
      final sorted = [for (final (e, _) in scored) e]..sort((a, b) {
          final s = sectionOf(a).compareTo(sectionOf(b));
          return s != 0 ? s : nameOf(a).compareTo(nameOf(b));
        });
      String? current;
      for (final e in sorted) {
        final section = sectionOf(e);
        if (section != current) {
          current = section;
          rows.add(Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Row(
              children: [
                figureOf(e, 56, all: false),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(section,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(color: theme.colorScheme.primary)),
                ),
              ],
            ),
          ));
        }
        rows.add(tile(e));
      }
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            decoration: InputDecoration(
              hintText: l.catalogSearch,
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              for (final d in <Discipline?>[null, ...Discipline.values])
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    key: Key('catalog.discipline.${d?.name ?? 'all'}'),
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
          child: rows.isEmpty
              ? Center(child: Text(l.catalogEmpty))
              : ListView(
                  padding: EdgeInsets.only(bottom: widget.bottomPadding),
                  children: rows,
                ),
        ),
      ],
    );
  }
}
