import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/discipline_icon.dart';
import '../../../core/labels.dart';
import '../../../data/db/database.dart';
import '../../../l10n/app_localizations.dart';
import '../data/routine_repository.dart';
import '../data/split_repository.dart';

/// Rutina dentro de la división en edición: existente (con id) o nueva
/// (solo nombre; se crea vacía al guardar).
class _Entry {
  _Entry.existing(RoutineSummary r)
      : routineId = r.id,
        name = r.routine.name;
  _Entry.created(this.name) : routineId = null;

  final String? routineId;
  final String name;
}

/// Crear o editar una división: nombre, tipo y rutinas en orden de rotación.
class SplitEditorScreen extends ConsumerStatefulWidget {
  const SplitEditorScreen({super.key, this.splitId});
  final String? splitId;

  @override
  ConsumerState<SplitEditorScreen> createState() => _SplitEditorScreenState();
}

class _SplitEditorScreenState extends ConsumerState<SplitEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  SplitType _type = SplitType.upperLower;
  String? _variant = defaultVariantKey(SplitType.upperLower);
  List<_Entry> _entries = [];
  bool _loading = true;
  bool _dirty = false;

  bool get _isNew => widget.splitId == null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!_isNew) {
      final split = await ref.read(splitRepositoryProvider).getSplit(widget.splitId!);
      final grouped = await _grouped();
      if (split != null) {
        _name.text = split.name;
        _type = split.type;
        _variant = split.variant;
        final current = grouped.splits.where((s) => s.id == split.id);
        _entries = [
          if (current.isNotEmpty) for (final r in current.single.routines) _Entry.existing(r),
        ];
      }
    }
    _name.addListener(() => _dirty = true);
    if (mounted) setState(() => _loading = false);
  }

  Future<({List<SplitWithRoutines> splits, List<RoutineSummary> ungrouped})> _grouped() async =>
      groupBySplit(
        await ref.read(splitRowsProvider.future),
        await ref.read(routinesProvider.future),
      );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  SplitVariant get _currentVariant => variantFor(_type, _variant);

  List<String> get _template =>
      _currentVariant.names(Localizations.localeOf(context).languageCode);

  void _applyTemplate() => setState(() {
        final existing = {for (final e in _entries) e.name.toLowerCase()};
        _entries = [
          ..._entries,
          for (final n in _template)
            if (!existing.contains(n.toLowerCase())) _Entry.created(n),
        ];
        if (_name.text.trim().isEmpty) {
          _name.text = AppLocalizations.of(context).splitTypeName(_type);
        }
        _dirty = true;
      });

  Future<void> _addExisting() async {
    final l = AppLocalizations.of(context);
    final grouped = await _grouped();
    final taken = {for (final e in _entries) e.routineId};
    final candidates = [
      ...grouped.ungrouped,
      for (final s in grouped.splits)
        if (s.id != widget.splitId) ...s.routines,
    ].where((r) => !taken.contains(r.id)).toList();
    if (!mounted) return;
    final picked = await showModalBottomSheet<RoutineSummary>(
      context: context,
      showDragHandle: true,
      builder: (context) => candidates.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l.routinesEmpty, textAlign: TextAlign.center),
            )
          : ListView(
              shrinkWrap: true,
              children: [
                for (final r in candidates)
                  ListTile(
                    leading: DisciplineIcon(r.discipline),
                    title: Text(r.routine.name),
                    subtitle: Text(l.routineExerciseCount(r.itemCount)),
                    onTap: () => Navigator.pop(context, r),
                  ),
              ],
            ),
    );
    if (picked == null) return;
    setState(() {
      _entries = [..._entries, _Entry.existing(picked)];
      _dirty = true;
    });
  }

  Future<void> _addNew() async {
    final l = AppLocalizations.of(context);
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.splitNewRoutine),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: l.routineName),
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(l.save)),
        ],
      ),
    );
    // No se libera aquí: el diálogo aún lo usa mientras se anima al cerrarse.
    if (name == null || name.trim().isEmpty) return;
    setState(() {
      _entries = [..._entries, _Entry.created(name.trim())];
      _dirty = true;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final splits = ref.read(splitRepositoryProvider);
    final routines = ref.read(routineRepositoryProvider);
    final existingIds = [for (final e in _entries) if (e.routineId != null) e.routineId!];
    final splitId = await splits.saveSplit(
      id: widget.splitId,
      name: _name.text,
      type: _type,
      variant: _currentVariant.key,
      routineIds: existingIds,
    );
    // Crear las rutinas nuevas (vacías) y fijar el orden final.
    final ordered = <String>[];
    for (final e in _entries) {
      ordered.add(e.routineId ??
          await routines.saveRoutine(name: e.name, splitId: splitId, items: const []));
    }
    await splits.saveSplit(id: splitId, name: _name.text, type: _type, routineIds: ordered);
    _dirty = false;
    if (mounted) context.pop();
  }

  Future<void> _archive() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l.splitArchiveConfirm(_name.text)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.archive)),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(splitRepositoryProvider).archiveSplit(widget.splitId!);
    _dirty = false;
    if (mounted) context.pop();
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
    final theme = Theme.of(context);
    final template = _loading ? const <String>[] : _template;
    final missingFromTemplate = template
        .where((n) => !_entries.any((e) => e.name.toLowerCase() == n.toLowerCase()))
        .toList();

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
          title: Text(_isNew ? l.splitNew : l.splitEdit),
          actions: [
            if (!_isNew)
              IconButton(
                tooltip: l.archive,
                icon: const Icon(Icons.archive_outlined),
                onPressed: _archive,
              ),
            TextButton(key: const Key('split.save'), onPressed: _save, child: Text(l.save)),
          ],
        ),
        body: _loading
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
                              DropdownButtonFormField<SplitType>(
                                key: const Key('split.type'),
                                isExpanded: true,
                                initialValue: _type,
                                decoration: InputDecoration(labelText: l.splitType),
                                items: [
                                  for (final t in SplitType.values)
                                    DropdownMenuItem(value: t, child: Text(l.splitTypeName(t))),
                                ],
                                onChanged: (t) => setState(() {
                                  _type = t!;
                                  _variant = defaultVariantKey(t);
                                  _dirty = true;
                                }),
                              ),
                              ...[
                                const SizedBox(height: 12),
                                Text(l.splitVariant, style: theme.textTheme.titleSmall),
                                const SizedBox(height: 8),
                                SplitVariantChips(
                                  type: _type,
                                  selected: _currentVariant.key,
                                  onSelected: (v) => setState(() {
                                    _variant = v;
                                    _dirty = true;
                                  }),
                                ),
                              ],
                              const SizedBox(height: 16),
                              TextFormField(
                                key: const Key('split.name'),
                                controller: _name,
                                decoration: InputDecoration(labelText: l.splitName),
                                textCapitalization: TextCapitalization.sentences,
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty) ? l.requiredField : null,
                              ),
                              if (missingFromTemplate.isNotEmpty) ...[
                                const SizedBox(height: 16),
                                Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(l.splitSuggestTitle, style: theme.textTheme.titleSmall),
                                        const SizedBox(height: 4),
                                        Text(missingFromTemplate.join(' · ')),
                                        const SizedBox(height: 8),
                                        FilledButton.tonal(
                                          key: const Key('split.applyTemplate'),
                                          onPressed: _applyTemplate,
                                          child: Text(l.splitSuggestCreate),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 24),
                              Text(l.splitRoutines, style: theme.textTheme.titleSmall),
                              if (_entries.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  child: Text(l.splitRoutinesEmpty),
                                ),
                            ],
                          ),
                        ),
                        SliverReorderableList(
                          itemCount: _entries.length,
                          onReorderItem: (from, to) => setState(() {
                            final list = [..._entries];
                            list.insert(to, list.removeAt(from));
                            _entries = list;
                            _dirty = true;
                          }),
                          itemBuilder: (context, i) {
                            final e = _entries[i];
                            return Material(
                              key: ObjectKey(e),
                              child: ListTile(
                                leading: ReorderableDragStartListener(
                                  index: i,
                                  child: CircleAvatar(radius: 14, child: Text('${i + 1}')),
                                ),
                                title: Text(e.name),
                                trailing: IconButton(
                                  tooltip: l.delete,
                                  icon: const Icon(Icons.close),
                                  onPressed: () => setState(() {
                                    _entries = [..._entries]..removeAt(i);
                                    _dirty = true;
                                  }),
                                ),
                              ),
                            );
                          },
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.all(16),
                          sliver: SliverToBoxAdapter(
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: _addNew,
                                  icon: const Icon(Icons.add),
                                  label: Text(l.splitNewRoutine),
                                ),
                                OutlinedButton.icon(
                                  onPressed: _addExisting,
                                  icon: const Icon(Icons.playlist_add),
                                  label: Text(l.splitAddRoutine),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

/// Elegir la variante de un tipo de división; cada opción muestra sus
/// rutinas (ej. "Torso A · Pierna A · Torso B · Pierna B"). Al final está
/// "Personalizada", donde se escriben los nombres de las rutinas.
class SplitVariantChips extends StatefulWidget {
  const SplitVariantChips({
    super.key,
    required this.type,
    required this.selected,
    required this.onSelected,
  });

  final SplitType type;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  State<SplitVariantChips> createState() => _SplitVariantChipsState();
}

class _SplitVariantChipsState extends State<SplitVariantChips> {
  late final _custom = TextEditingController(text: _customText(widget.selected));

  static String _customText(String key) => key.startsWith(SplitVariant.customPrefix)
      ? variantFor(SplitType.hybrid, key).names('es').join(', ')
      : '';

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  void _emitCustom() => widget.onSelected(
      SplitVariant.custom(widget.type, _custom.text.split(RegExp(r'[,;\n]'))).key);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final isCustom = widget.selected.startsWith(SplitVariant.customPrefix);
    return RadioGroup<String>(
      groupValue: isCustom ? 'custom' : widget.selected,
      onChanged: (k) {
        if (k == null) return;
        k == 'custom' ? _emitCustom() : widget.onSelected(k);
      },
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Una opción por línea, de la más simple a la más completa.
        for (final v in variantsOf(widget.type))
          RadioListTile<String>(
            key: Key('split.variant.${v.key}'),
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: v.key,
            title: Text(v.isFree ? l.splitVariantFree : v.names(lang).join(', ')),
            subtitle: v.isFree ? null : Text(l.splitVariantCount(v.names(lang).length)),
          ),
        RadioListTile<String>(
          key: const Key('split.variant.custom'),
          contentPadding: EdgeInsets.zero,
          dense: true,
          value: 'custom',
          title: Text(l.splitVariantCustom),
          subtitle: Text(l.splitVariantCustomHint),
        ),
        if (isCustom)
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 4),
            child: TextField(
              key: const Key('split.variant.customNames'),
              controller: _custom,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l.splitVariantCustomNames,
                hintText: l.splitVariantCustomExample,
              ),
              onChanged: (_) => _emitCustom(),
            ),
          ),
      ],
      ),
    );
  }
}
