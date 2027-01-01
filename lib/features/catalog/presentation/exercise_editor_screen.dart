import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/labels.dart';
import '../../../data/db/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../data/seed/catalog_seed.dart';
import '../data/catalog_repository.dart';
import '../data/technique_repository.dart';
import 'exercise_delete.dart';
import 'muscle_figure.dart';

/// Crear, editar o eliminar un ejercicio propio. Los del catálogo base solo se
/// pueden ver y archivar.
class ExerciseEditorScreen extends ConsumerStatefulWidget {
  const ExerciseEditorScreen({super.key, this.exerciseId});
  final String? exerciseId;

  @override
  ConsumerState<ExerciseEditorScreen> createState() => _ExerciseEditorScreenState();
}

class _ExerciseEditorScreenState extends ConsumerState<ExerciseEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _notes = TextEditingController();
  final _aliases = TextEditingController();
  Discipline _discipline = Discipline.gym;
  MeasureType _measure = MeasureType.weightReps;
  bool _usesBodyweight = false;
  String? _groupId;
  CatalogExercise? _loaded;
  bool _loading = true;

  bool get _isNew => widget.exerciseId == null;
  bool get _readOnly => _loaded?.isBuiltin ?? false;

  /// Nombres alternativos de un ejercicio del catálogo base.
  List<String> _builtinAliases(CatalogNames names) {
    final e = _loaded?.exercise;
    if (e == null) return const [];
    final lang = Localizations.localeOf(context).languageCode;
    final main = names.exercise(e, lang).toLowerCase();
    final seen = <String>{main, e.name.toLowerCase()};
    return [
      for (final n in names.searchNames(e))
        if (seen.add(n.toLowerCase())) n,
    ];
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!_isNew) {
      final e = await ref.read(catalogRepositoryProvider).getExercise(widget.exerciseId!);
      if (e != null) {
        _loaded = e;
        _name.text = e.exercise.name;
        _notes.text = e.exercise.notes ?? '';
        _aliases.text = splitAliases(e.exercise.aliases).join(', ');
        _discipline = e.exercise.discipline;
        _measure = e.exercise.measureType;
        _usesBodyweight = e.exercise.usesBodyweight;
        _groupId = e.primaryGroupId;
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    _aliases.dispose();
    super.dispose();
  }

  Future<void> _newGroup() async {
    final l = AppLocalizations.of(context);
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.exerciseNewGroup),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: l.exerciseGroupName),
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(l.save),
          ),
        ],
      ),
    );
    // No se libera aquí: el diálogo aún lo usa mientras se anima al cerrarse.
    if (name == null || name.trim().isEmpty) return;
    final id = await ref.read(catalogRepositoryProvider).addMuscleGroup(name);
    setState(() => _groupId = id);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final cardio = _measure == MeasureType.distanceTime;
    await ref.read(catalogRepositoryProvider).saveExercise(
          id: widget.exerciseId,
          name: _name.text,
          discipline: _discipline,
          measureType: _measure,
          usesBodyweight: _usesBodyweight && !cardio && _measure != MeasureType.swim,
          primaryGroupId: cardio ? null : _groupId,
          notes: _notes.text,
          aliases: splitAliases(_aliases.text),
        );
    if (mounted) context.pop();
  }

  Future<void> _archive() async {
    await ref.read(catalogRepositoryProvider).setArchived(widget.exerciseId!, true);
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.exerciseArchived)));
    context.pop();
  }

  Future<void> _delete() async {
    if (await deleteExerciseFlow(context, ref, _loaded!) && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final names = ref.watch(catalogNamesProvider);
    final groups = [...?ref.watch(muscleGroupsProvider).value]
      ..sort((a, b) => names.muscleGroup(a, lang).compareTo(names.muscleGroup(b, lang)));
    final seedGroups = ref
            .watch(seedCatalogProvider)
            .value
            ?.exercises
            .where((e) => e.key == _loaded?.exercise.builtinKey)
            .firstOrNull
            ?.groups ??
        const <String>[];
    final cardio = _measure == MeasureType.distanceTime;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? l.exerciseNew : (_readOnly ? names.exercise(_loaded!.exercise, lang) : l.exerciseEdit)),
        actions: [
          if (!_isNew)
            IconButton(
              tooltip: l.archive,
              icon: const Icon(Icons.archive_outlined),
              onPressed: _archive,
            ),
          if (_loaded != null && !_readOnly)
            IconButton(
              key: const Key('exercise.delete'),
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (_readOnly) ...[
                        if (!cardio && seedGroups.isNotEmpty) ...[
                          MuscleSummary(
                            key: const Key('exercise.muscles'),
                            groups: seedGroups,
                            nameOf: (g) => names.lookup(g, lang) ?? g,
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (ref.watch(techniqueProvider).has(_loaded?.exercise.builtinKey)) ...[
                          FilledButton.tonalIcon(
                            key: const Key('exercise.technique'),
                            onPressed: () => context.push(Routes.technique(_loaded!.exercise.builtinKey!)),
                            icon: const Icon(Icons.menu_book_outlined),
                            label: Text(l.techniqueSee),
                          ),
                          const SizedBox(height: 8),
                        ],
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(l.exerciseBuiltin),
                          ),
                        ),
                        if (_builtinAliases(names).isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(l.exerciseAlsoKnownAs(_builtinAliases(names).join(', '))),
                          ),
                        const SizedBox(height: 12),
                      ],
                      if (!_readOnly)
                        TextFormField(
                          key: const Key('exercise.name'),
                          controller: _name,
                          decoration: InputDecoration(labelText: l.exerciseName),
                          textCapitalization: TextCapitalization.sentences,
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? l.requiredField : null,
                        ),
                      if (!_readOnly) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const Key('exercise.aliases'),
                          controller: _aliases,
                          decoration: InputDecoration(
                            labelText: l.exerciseAliases,
                            helperText: l.exerciseAliasesHint,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      DropdownButtonFormField<Discipline>(
                        isExpanded: true,
                        initialValue: _discipline,
                        decoration: InputDecoration(labelText: l.exerciseDiscipline),
                        items: [
                          for (final d in Discipline.values)
                            DropdownMenuItem(value: d, child: Text(l.discipline(d))),
                        ],
                        onChanged: _readOnly
                            ? null
                            : (d) => setState(() {
                                  _discipline = d!;
                                  _measure = defaultMeasureFor(d);
                                  _usesBodyweight = _measure == MeasureType.bodyweightReps;
                                }),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<MeasureType>(
                        key: ValueKey('measure-$_discipline'),
                        isExpanded: true,
                        initialValue: _measure,
                        decoration: InputDecoration(labelText: l.exerciseMeasure),
                        items: [
                          for (final m in MeasureType.values)
                            DropdownMenuItem(value: m, child: Text(l.measure(m))),
                        ],
                        onChanged: _readOnly
                            ? null
                            : (m) => setState(() {
                                  _measure = m!;
                                  _usesBodyweight = m == MeasureType.bodyweightReps;
                                }),
                      ),
                      if (!cardio) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String?>(
                                key: ValueKey('group-$_groupId'),
                                isExpanded: true,
                                initialValue: _groupId,
                                decoration: InputDecoration(labelText: l.exercisePrimaryGroup),
                                items: [
                                  DropdownMenuItem(value: null, child: Text(l.catalogNoGroup)),
                                  for (final g in groups)
                                    DropdownMenuItem(
                                        value: g.id, child: Text(names.muscleGroup(g, lang))),
                                ],
                                onChanged: _readOnly ? null : (g) => setState(() => _groupId = g),
                              ),
                            ),
                            if (!_readOnly)
                              IconButton(
                                tooltip: l.exerciseNewGroup,
                                icon: const Icon(Icons.add),
                                onPressed: _newGroup,
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l.exerciseUsesBodyweight),
                          value: _usesBodyweight,
                          onChanged: _readOnly ? null : (v) => setState(() => _usesBodyweight = v),
                        ),
                      ],
                      if (!_readOnly) ...[
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _notes,
                          decoration: InputDecoration(labelText: l.notes),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          key: const Key('exercise.save'),
                          onPressed: _save,
                          child: Text(l.save),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
