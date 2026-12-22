import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/labels.dart';
import '../../../core/supersets.dart';
import '../../../core/units.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../core/widgets/rest_picker.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../data/routine_repository.dart';
import '../data/split_repository.dart';
import 'routine_item_sheet.dart';
import 'split_editor_screen.dart' show SplitVariantChips;

/// Crear o editar una rutina: nombre, días del plan semanal y ejercicios.
class RoutineEditorScreen extends ConsumerStatefulWidget {
  const RoutineEditorScreen({super.key, this.routineId});
  final String? routineId;

  @override
  ConsumerState<RoutineEditorScreen> createState() => _RoutineEditorScreenState();
}

class _RoutineEditorScreenState extends ConsumerState<RoutineEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _notes = TextEditingController();
  String? _splitId;
  String? _originalSplitId;

  /// Crear una división nueva al guardar (tipo y variante elegidos aquí).
  bool _creatingSplit = false;
  SplitType _newType = SplitType.upperLower;
  late String _newVariant = defaultVariantKey(_newType);
  List<RoutineItemDraft> _items = [];
  bool _loading = true;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.routineId != null) {
      final d = await ref.read(routineRepositoryProvider).getRoutine(widget.routineId!);
      if (d != null) {
        _name.text = d.routine.name;
        _notes.text = d.routine.notes ?? '';
        _splitId = d.routine.splitId;
        _originalSplitId = d.routine.splitId;
        _items = d.items.map(RoutineItemDraft.fromRow).toList();
      }
    }
    _name.addListener(_markDirty);
    _notes.addListener(_markDirty);
    if (mounted) setState(() => _loading = false);
  }

  void _markDirty() => _dirty = true;

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  String _exerciseName(String id) {
    final e = ref.read(exerciseByIdProvider).value?[id];
    if (e == null) return '…';
    return ref.read(catalogNamesProvider).exercise(e.exercise, Localizations.localeOf(context).languageCode);
  }

  /// Ajustes con la unidad de peso propia del ejercicio (kg o lb).
  AppSetting _settingsOf(AppSetting s, String id) =>
      Units.forExercise(s, ref.read(exerciseByIdProvider).value?[id]?.exercise.weightUnit);

  MeasureType _measureOf(String id) =>
      ref.read(exerciseByIdProvider).value?[id]?.exercise.measureType ?? MeasureType.weightReps;

  Future<void> _addExercise() async {
    final id = await context.push<String>(Routes.exercisePicker);
    if (id == null || !mounted) return;
    final settings = ref.read(settingsProvider).value!;
    // Natación: empieza con 4 × 100 de serie principal.
    RoutineItemDraft initial() => _measureOf(id) == MeasureType.swim
        ? RoutineItemDraft(
            exerciseId: id,
            targetSets: 4,
            targetDistanceM: Units.displayToPool(100, settings.poolUnit),
            swimBlock: SwimBlock.main,
          )
        : RoutineItemDraft(exerciseId: id);
    final draft = await showRoutineItemSheet(
      context,
      title: _exerciseName(id),
      item: initial(),
      measure: _measureOf(id),
      settings: _settingsOf(settings, id),
    );
    // Aunque se cierre la hoja sin guardar, el ejercicio se agrega sin objetivos.
    setState(() {
      _items = [..._items, draft ?? initial()];
      _dirty = true;
    });
  }

  Future<void> _editItem(int index) async {
    final it = _items[index];
    final draft = await showRoutineItemSheet(
      context,
      title: _exerciseName(it.exerciseId),
      item: it,
      measure: _measureOf(it.exerciseId),
      settings: _settingsOf(ref.read(settingsProvider).value!, it.exerciseId),
    );
    if (draft == null) return;
    draft.supersetGroup = it.supersetGroup;
    setState(() {
      _items = [..._items]..[index] = draft;
      _dirty = true;
    });
  }

  List<int?> get _groups => [for (final it in _items) it.supersetGroup];

  void _setGroups(List<int?> groups) {
    for (final (i, g) in groups.indexed) {
      _items[i].supersetGroup = g;
    }
    _dirty = true;
  }

  /// Une o separa el ejercicio con el siguiente. El descanso de la ronda es
  /// el del último: si no tiene, toma el de los otros.
  void _link(int i, bool linked) => setState(() {
    _setGroups(linkNext(_groups, i, linked: linked));
    final slot = supersetSlots(_groups)[i];
    if (!linked || slot == null) return;
    final start = i - slot.index;
    final last = _items[start + slot.size - 1];
    last.restS ??= roundRest([for (var k = 0; k < slot.size; k++) _items[start + k].restS]);
  });

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final splits = ref.read(splitRepositoryProvider);
    var splitId = _splitId;
    if (_creatingSplit) {
      splitId = await splits.saveSplit(
        name: l.splitTypeName(_newType),
        type: _newType,
        variant: variantFor(_newType, _newVariant).key,
        routineIds: const [],
      );
    }
    await ref
        .read(routineRepositoryProvider)
        .saveRoutine(
          id: widget.routineId,
          name: _name.text,
          notes: _notes.text,
          splitId: splitId,
          items: _items,
        );
    // Al entrar a una división, ocupar su lugar en la rotación de la plantilla.
    if (splitId != null && splitId != _originalSplitId) {
      await splits.sortByTemplate(splitId, lang);
    }
    _dirty = false;
    if (mounted) context.pop();
  }

  /// Rutinas de la plantilla que aún no existen en la división elegida.
  List<String> _freeSlots(List<SplitWithRoutines> splits) {
    final lang = Localizations.localeOf(context).languageCode;
    if (_creatingSplit) return variantFor(_newType, _newVariant).names(lang);
    final split = splits.where((s) => s.id == _splitId).firstOrNull;
    if (split == null) return const [];
    final taken = {
      for (final r in split.routines)
        if (r.routine.id != widget.routineId) r.routine.name.trim().toLowerCase(),
    };
    return [
      for (final n in variantFor(split.split.type, split.split.variant).names(lang))
        if (!taken.contains(n.toLowerCase())) n,
    ];
  }

  void _pickSlot(String name) => setState(() {
    _name.text = name;
    _dirty = true;
  });

  Widget _splitSection(List<SplitWithRoutines> splits) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final slots = _freeSlots(splits);
    final current = _name.text.trim().toLowerCase();

    void choose({String? splitId, bool create = false}) => setState(() {
      _splitId = splitId;
      _creatingSplit = create;
      _dirty = true;
    });

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.routineSplitTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  key: const Key('routine.split.none'),
                  label: Text(l.splitNone),
                  selected: _splitId == null && !_creatingSplit,
                  onSelected: (_) => choose(),
                ),
                for (final sp in splits)
                  ChoiceChip(
                    key: Key('routine.split.${sp.id}'),
                    label: Text(sp.split.name),
                    selected: _splitId == sp.id && !_creatingSplit,
                    onSelected: (_) => choose(splitId: sp.id),
                  ),
                ChoiceChip(
                  key: const Key('routine.split.new'),
                  avatar: const Icon(Icons.add, size: 18),
                  label: Text(l.splitNew),
                  selected: _creatingSplit,
                  onSelected: (_) => choose(create: true),
                ),
              ],
            ),
            if (_creatingSplit) ...[
              const SizedBox(height: 16),
              Text(l.splitType, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in SplitType.values)
                    ChoiceChip(
                      key: Key('routine.split.type.${t.name}'),
                      label: Text(l.splitTypeName(t)),
                      selected: _newType == t,
                      onSelected: (_) => setState(() {
                        _newType = t;
                        _newVariant = defaultVariantKey(t);
                      }),
                    ),
                ],
              ),
              ...[
                const SizedBox(height: 16),
                Text(l.splitVariant, style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                SplitVariantChips(
                  type: _newType,
                  selected: _newVariant,
                  onSelected: (v) => setState(() => _newVariant = v),
                ),
              ],
              const SizedBox(height: 8),
              Text(l.routineSplitNewHint, style: theme.textTheme.bodySmall),
            ],
            if (slots.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(l.routineSplitSlot, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final n in slots)
                    ChoiceChip(
                      key: Key('routine.slot.$n'),
                      label: Text(n),
                      selected: current == n.toLowerCase(),
                      onSelected: (_) => _pickSlot(n),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<bool> _confirmDiscard() async {
    if (!_dirty) return true;
    final l = AppLocalizations.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l.discardChanges),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
              FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.discard)),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value;
    final splits = ref.watch(groupedRoutinesProvider).value?.splits ?? const [];
    // Mantener los nombres actualizados si el catálogo termina de cargar.
    ref.watch(exerciseByIdProvider);
    ref.watch(catalogNamesProvider);

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) {
          _dirty = false;
          context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.routineId == null ? l.routineNew : l.routineEdit),
          actions: [TextButton(key: const Key('routine.save'), onPressed: _save, child: Text(l.save))],
        ),
        floatingActionButton: _loading
            ? null
            : FloatingActionButton.extended(
                key: const Key('routine.addExercise'),
                onPressed: _addExercise,
                icon: const Icon(Icons.add),
                label: Text(l.routineAddExercise),
              ),
        body: _loading || settings == null
            ? const Center(child: CircularProgressIndicator())
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Form(
                    key: _formKey,
                    child: CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.all(16),
                          sliver: SliverList.list(
                            children: [
                              _splitSection(splits),
                              const SizedBox(height: 16),
                              TextFormField(
                                key: const Key('routine.name'),
                                controller: _name,
                                decoration: InputDecoration(labelText: l.routineName),
                                textCapitalization: TextCapitalization.sentences,
                                onChanged: (_) => setState(() {}),
                                validator: (v) => (v == null || v.trim().isEmpty) ? l.requiredField : null,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _notes,
                                decoration: InputDecoration(labelText: l.notes),
                                maxLines: 2,
                              ),
                              const SizedBox(height: 16),
                              if (_items.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 24),
                                  child: Text(l.routineItemsEmpty, textAlign: TextAlign.center),
                                ),
                            ],
                          ),
                        ),
                        SliverReorderableList(
                          itemCount: _items.length,
                          onReorderItem: (from, to) => setState(() {
                            final list = [..._items];
                            final item = list.removeAt(from);
                            list.insert(to, item);
                            _items = list;
                            _setGroups(
                              supersetsAfterDrop(
                                _groups,
                                to,
                                canJoin: canSuperset(_measureOf(item.exerciseId)),
                              ),
                            );
                          }),
                          itemBuilder: (context, i) {
                            final it = _items[i];
                            final summary = itemSummary(
                              l,
                              it,
                              _measureOf(it.exerciseId),
                              _settingsOf(settings, it.exerciseId),
                            );
                            final slots = supersetSlots(_groups);
                            final slot = slots[i];
                            // En una superserie se descansa después del último.
                            final restsAfter = slot == null || slot.index == slot.size - 1;
                            final rest = slot == null
                                ? it.restS
                                : roundRest([for (var k = i - slot.index; k <= i; k++) _items[k].restS]);
                            final linked = !restsAfter;
                            final canLink =
                                i + 1 < _items.length &&
                                canSuperset(_measureOf(it.exerciseId)) &&
                                canSuperset(_measureOf(_items[i + 1].exerciseId));
                            final theme = Theme.of(context);
                            return Material(
                              key: ObjectKey(it),
                              shape: slot == null
                                  ? null
                                  : Border(left: BorderSide(color: theme.colorScheme.primary, width: 4)),
                              child: ListTile(
                                leading: ReorderableDragStartListener(
                                  index: i,
                                  child: const Icon(Icons.drag_handle),
                                ),
                                title: Text(
                                  slot == null
                                      ? _exerciseName(it.exerciseId)
                                      : '${supersetLabel(slot)} · ${_exerciseName(it.exerciseId)}',
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (summary.isNotEmpty) Text(summary),
                                    // Descanso propio de cada ejercicio: sin
                                    // él no hay cuenta atrás al entrenar.
                                    if (_measureOf(it.exerciseId) != MeasureType.distanceTime &&
                                        _measureOf(it.exerciseId) != MeasureType.swim)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Wrap(
                                          spacing: 8,
                                          runSpacing: 4,
                                          crossAxisAlignment: WrapCrossAlignment.center,
                                          children: [
                                            if (!restsAfter)
                                              Text(l.supersetNoRest(supersetLabel(slots[i + 1]!)))
                                            else
                                              ActionChip(
                                                key: Key('routine.item.rest.$i'),
                                                avatar: const Icon(Icons.timer_outlined, size: 18),
                                                label: Text(
                                                  (rest ?? 0) <= 0
                                                      ? l.restConfigure
                                                      : slot == null
                                                      ? l.restOf(formatRest(rest!))
                                                      : l.supersetRest(formatRest(rest!)),
                                                ),
                                                visualDensity: VisualDensity.compact,
                                                onPressed: () async {
                                                  final s = await pickRest(context, current: rest);
                                                  if (s == null) return;
                                                  setState(() {
                                                    it.restS = s == 0 ? null : s;
                                                    // El descanso de la ronda es uno solo.
                                                    for (var k = 1; slot != null && k <= slot.index; k++) {
                                                      _items[i - k].restS = null;
                                                    }
                                                    _dirty = true;
                                                  });
                                                },
                                              ),
                                            if (canLink || linked)
                                              ActionChip(
                                                key: Key('routine.item.link.$i'),
                                                avatar: Icon(linked ? Icons.link_off : Icons.link, size: 18),
                                                label: Text(linked ? l.supersetUnlink : l.supersetLink),
                                                visualDensity: VisualDensity.compact,
                                                onPressed: () => _link(i, !linked),
                                              ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                                onTap: () => _editItem(i),
                                trailing: IconButton(
                                  tooltip: l.delete,
                                  icon: const Icon(Icons.close),
                                  onPressed: () => setState(() {
                                    _items = [..._items]..removeAt(i);
                                    _setGroups(normalizeSupersets(_groups));
                                  }),
                                ),
                              ),
                            );
                          },
                        ),
                        const SliverToBoxAdapter(child: SizedBox(height: 96)),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
