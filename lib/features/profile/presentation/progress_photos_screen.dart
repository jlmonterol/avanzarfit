import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/units.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../data/photo_repository.dart';
import '../data/profile_repository.dart';
import 'photo_widgets.dart';

/// Proporción de las fotos de cuerpo completo (vertical).
const _photoAspect = 3 / 4;

/// Peso vigente en [date] según el historial (ordenado del más reciente al
/// más antiguo).
double? _weightAt(List<BodyWeightEntry> entries, DateTime date) {
  for (final e in entries) {
    if (!e.date.isAfter(date)) return e.weightKg;
  }
  return null;
}

String? _weightText(WidgetRef ref, DateTime date) {
  final unit = ref.watch(settingsProvider).value?.weightUnit ?? WeightUnit.kg;
  final kg = _weightAt(ref.watch(bodyWeightsProvider).value ?? const [], date);
  if (kg == null) return null;
  return '${Units.format(Units.kgToDisplay(kg, unit), decimals: 1)} ${Units.weightLabel(unit)}';
}

/// Muestra una foto a pantalla completa, con zoom.
Future<void> showPhotoViewer(BuildContext context, String name, String title) {
  return Navigator.of(context).push(MaterialPageRoute(
    fullscreenDialog: true,
    builder: (context) => Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: InteractiveViewer(
        maxScale: 5,
        child: Center(child: PhotoThumb(name: name, cacheWidth: 1600, fit: BoxFit.contain)),
      ),
    ),
  ));
}

/// Tarjeta del perfil: últimas fotos y accesos para agregar o ver todas.
class ProgressPhotosCard extends ConsumerWidget {
  const ProgressPhotosCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final ml = MaterialLocalizations.of(context);
    final entries = ref.watch(progressPhotosProvider).value ?? const [];

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(l.progressPhotosTitle, style: Theme.of(context).textTheme.titleMedium),
              subtitle: Text(l.progressPhotosHint),
              trailing: FilledButton.tonalIcon(
                key: const Key('photos.add'),
                onPressed: () => context.push(Routes.progressPhotoNew),
                icon: const Icon(Icons.add_a_photo_outlined),
                label: Text(l.progressPhotosAdd),
              ),
            ),
            if (entries.isEmpty)
              Padding(padding: const EdgeInsets.all(16), child: Text(l.progressPhotosEmpty))
            else ...[
              SizedBox(
                height: 150,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final e in entries.take(6))
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: InkWell(
                          key: Key('photos.recent.${e.id}'),
                          onTap: () => context.push(Routes.progressPhoto(e.id)),
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: PhotoThumb(
                                  name: e.front ?? e.side,
                                  width: 90,
                                  height: 120,
                                  cacheWidth: 200,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(ml.formatShortDate(e.date),
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: TextButton(
                    key: const Key('photos.all'),
                    onPressed: () => context.push(Routes.progressPhotos),
                    child: Text(l.progressPhotosSeeAll),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Todas las fotos de progreso; modo para elegir dos fechas y compararlas.
class ProgressPhotosScreen extends ConsumerStatefulWidget {
  const ProgressPhotosScreen({super.key});

  @override
  ConsumerState<ProgressPhotosScreen> createState() => _ProgressPhotosScreenState();
}

class _ProgressPhotosScreenState extends ConsumerState<ProgressPhotosScreen> {
  bool _comparing = false;
  final _selected = <String>[];

  void _toggle(String id) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else {
        if (_selected.length == 2) _selected.removeAt(0);
        _selected.add(id);
      }
    });
  }

  void _compare(List<ProgressPhoto> entries) {
    final chosen = entries.where((e) => _selected.contains(e.id)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    context.push(Routes.progressPhotoCompare(chosen[0].id, chosen[1].id));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ml = MaterialLocalizations.of(context);
    final entries = ref.watch(progressPhotosProvider).value ?? const <ProgressPhoto>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(_comparing ? l.progressPhotosCompareHint : l.progressPhotosTitle),
        actions: [
          if (entries.length >= 2)
            IconButton(
              key: const Key('photos.compareMode'),
              tooltip: l.progressPhotosCompare,
              isSelected: _comparing,
              icon: const Icon(Icons.compare_outlined),
              selectedIcon: const Icon(Icons.close),
              onPressed: () => setState(() {
                _comparing = !_comparing;
                _selected.clear();
              }),
            ),
        ],
      ),
      floatingActionButton: _comparing
          ? (_selected.length == 2
              ? FloatingActionButton.extended(
                  key: const Key('photos.compare'),
                  onPressed: () => _compare(entries),
                  icon: const Icon(Icons.compare_outlined),
                  label: Text(l.progressPhotosCompare),
                )
              : null)
          : FloatingActionButton(
              key: const Key('photos.fab'),
              tooltip: l.progressPhotosAdd,
              onPressed: () => context.push(Routes.progressPhotoNew),
              child: const Icon(Icons.add_a_photo_outlined),
            ),
      body: entries.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l.progressPhotosEmpty, textAlign: TextAlign.center),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: entries.length,
                  itemBuilder: (context, i) {
                    final e = entries[i];
                    final selected = _selected.contains(e.id);
                    final weight = _weightText(ref, e.date);
                    return Card(
                      key: Key('photos.entry.${e.id}'),
                      clipBehavior: Clip.antiAlias,
                      shape: selected
                          ? RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: Theme.of(context).colorScheme.primary, width: 3),
                            )
                          : null,
                      child: InkWell(
                        onTap: () => _comparing
                            ? _toggle(e.id)
                            : context.push(Routes.progressPhoto(e.id)),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final (name, label) in [(e.front, l.photoFront), (e.side, l.photoSide)])
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: PhotoThumb(
                                      name: name,
                                      width: 84,
                                      height: 112,
                                      cacheWidth: 200,
                                      emptyLabel: label,
                                    ),
                                  ),
                                ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(ml.formatMediumDate(e.date),
                                        style: Theme.of(context).textTheme.titleMedium),
                                    if (weight != null) Text(weight),
                                    if (e.notes.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(e.notes, maxLines: 3, overflow: TextOverflow.ellipsis),
                                    ],
                                  ],
                                ),
                              ),
                              if (_comparing)
                                Icon(selected ? Icons.check_circle : Icons.radio_button_unchecked,
                                    color: selected ? Theme.of(context).colorScheme.primary : null),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }
}

/// Crear o editar las fotos de un día.
class ProgressPhotoEditorScreen extends ConsumerStatefulWidget {
  const ProgressPhotoEditorScreen({super.key, this.entryId});
  final String? entryId;

  @override
  ConsumerState<ProgressPhotoEditorScreen> createState() => _ProgressPhotoEditorScreenState();
}

class _ProgressPhotoEditorScreenState extends ConsumerState<ProgressPhotoEditorScreen> {
  final _notes = TextEditingController();
  ProgressPhoto? _existing;
  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;
  DateTime _date = DateTime.now();
  PhotoChange _front = PhotoChange.keep;
  PhotoChange _side = PhotoChange.keep;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = widget.entryId;
    if (id != null) {
      final row = await ref.read(photoRepositoryProvider).getProgressPhoto(id);
      if (row != null) {
        _existing = row;
        _date = row.date;
        _notes.text = row.notes;
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  /// Nombre guardado de la foto si sigue vigente.
  String? _current(PhotoChange change, String? saved) => change is PhotoKeep ? saved : null;

  bool _has(PhotoChange change, String? saved) =>
      change is PhotoSet || _current(change, saved) != null;

  Future<void> _choose(bool front) async {
    final change = front ? _front : _side;
    final saved = front ? _existing?.front : _existing?.side;
    final bytes = await choosePhoto(
      context,
      ref,
      onRemove: _has(change, saved)
          ? () => setState(() {
                _dirty = true;
                front ? _front = PhotoChange.remove : _side = PhotoChange.remove;
              })
          : null,
    );
    if (bytes == null || !mounted) return;
    setState(() {
      _dirty = true;
      front ? _front = PhotoChange.set(bytes) : _side = PhotoChange.set(bytes);
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _dirty = true;
      });
    }
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    if (!_has(_front, _existing?.front) && !_has(_side, _existing?.side)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.progressPhotoNeedOne)));
      return;
    }
    setState(() => _saving = true);
    await ref.read(photoRepositoryProvider).saveProgressPhoto(
          id: _existing?.id,
          date: _date,
          front: _front,
          side: _side,
          notes: _notes.text,
        );
    if (!mounted) return;
    _dirty = false;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.saved)));
    context.pop();
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l.progressPhotoDeleteConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(
            key: const Key('photos.delete.confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref.read(photoRepositoryProvider).deleteProgressPhoto(_existing!.id);
    if (!mounted) return;
    _dirty = false;
    context.pop();
  }

  Future<void> _confirmDiscard() async {
    final l = AppLocalizations.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l.discardChanges),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.discard)),
        ],
      ),
    );
    if (discard == true && mounted) {
      _dirty = false;
      context.pop();
    }
  }

  Widget _slot(bool front) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final change = front ? _front : _side;
    final saved = _current(change, front ? _existing?.front : _existing?.side);
    final label = front ? l.photoFront : l.photoSide;
    final Widget content = switch (change) {
      PhotoSet(:final jpeg) => Image.memory(jpeg, fit: BoxFit.cover, gaplessPlayback: true),
      _ when saved != null => PhotoThumb(name: saved, cacheWidth: 800),
      _ => Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo_outlined, size: 40, color: scheme.onSurfaceVariant),
            const SizedBox(height: 8),
            Text(l.progressPhotosAdd, style: TextStyle(color: scheme.onSurfaceVariant)),
          ],
        ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: _photoAspect,
          child: Material(
            color: scheme.surfaceContainerHighest,
            clipBehavior: Clip.antiAlias,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              key: Key(front ? 'photos.slot.front' : 'photos.slot.side'),
              onTap: () => _choose(front),
              child: SizedBox.expand(child: content),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ml = MaterialLocalizations.of(context);
    final isNew = widget.entryId == null;

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isNew ? l.progressPhotoNew : l.progressPhotoEdit),
          actions: [
            if (!isNew && _existing != null)
              IconButton(
                key: const Key('photos.delete'),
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
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      InkWell(
                        onTap: _pickDate,
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: l.date,
                            suffixIcon: const Icon(Icons.event_outlined),
                          ),
                          child: Text(ml.formatMediumDate(_date)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _slot(true)),
                          const SizedBox(width: 12),
                          Expanded(child: _slot(false)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(l.progressPhotoTip, style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _notes,
                        decoration: InputDecoration(labelText: l.notes),
                        maxLines: 2,
                        onChanged: (_) => _dirty = true,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        key: const Key('photos.save'),
                        onPressed: _saving ? null : _save,
                        child: Text(l.save),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

/// Dos fechas lado a lado: frontal con frontal y lateral con lateral.
class ProgressPhotoCompareScreen extends ConsumerStatefulWidget {
  const ProgressPhotoCompareScreen({super.key, required this.firstId, required this.secondId});
  final String firstId;
  final String secondId;

  @override
  ConsumerState<ProgressPhotoCompareScreen> createState() => _ProgressPhotoCompareScreenState();
}

class _ProgressPhotoCompareScreenState extends ConsumerState<ProgressPhotoCompareScreen> {
  bool _front = true;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ml = MaterialLocalizations.of(context);
    final entries = ref.watch(progressPhotosProvider).value ?? const <ProgressPhoto>[];
    final a = entries.where((e) => e.id == widget.firstId).firstOrNull;
    final b = entries.where((e) => e.id == widget.secondId).firstOrNull;

    Widget column(ProgressPhoto e) {
      final name = _front ? e.front : e.side;
      final weight = _weightText(ref, e.date);
      final title = ml.formatMediumDate(e.date);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleSmall),
          Text(weight ?? ' ', textAlign: TextAlign.center),
          const SizedBox(height: 8),
          AspectRatio(
            aspectRatio: _photoAspect,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: GestureDetector(
                onTap: name == null ? null : () => showPhotoViewer(context, name, title),
                child: PhotoThumb(name: name, cacheWidth: 900, emptyLabel: l.progressPhotoNoPhoto),
              ),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.progressPhotosCompareTitle)),
      body: a == null || b == null
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Center(
                      child: SegmentedButton<bool>(
                        segments: [
                          ButtonSegment(value: true, label: Text(l.photoFront)),
                          ButtonSegment(value: false, label: Text(l.photoSide)),
                        ],
                        selected: {_front},
                        onSelectionChanged: (s) => setState(() => _front = s.first),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.progressPhotoDaysApart(b.date.difference(a.date).inDays.abs()),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: column(a)),
                        const SizedBox(width: 12),
                        Expanded(child: column(b)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
