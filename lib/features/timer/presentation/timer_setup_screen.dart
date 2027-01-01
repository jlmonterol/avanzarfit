import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/labels.dart';
import '../../../core/units.dart';
import '../../../data/db/database_provider.dart';
import '../../../data/db/enums.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../routines/data/routine_repository.dart';
import '../data/timer_repository.dart';
import '../domain/timer_config.dart';
import 'time_field.dart';
import 'timer_screen.dart';

/// Ajustes de una metodología y sus ejercicios, antes de empezar.
class TimerSetupScreen extends ConsumerStatefulWidget {
  const TimerSetupScreen({super.key, required this.args});
  final TimerSetupArgs args;

  @override
  ConsumerState<TimerSetupScreen> createState() => _TimerSetupScreenState();
}

class _TimerSetupScreenState extends ConsumerState<TimerSetupScreen> {
  late TimerConfig _config = widget.args.config;
  late String? _presetId = widget.args.presetId;
  late String? _presetName = widget.args.presetName;

  TimerMethodology get _m => _config.methodology;
  bool get _isPart => widget.args.part != null;

  void _update(TimerConfig c) => setState(() => _config = c);

  /// Reemplaza los ejercicios por los de una rutina, con sus repeticiones y
  /// peso objetivo.
  Future<void> _useRoutine() async {
    final l = AppLocalizations.of(context);
    final routines = ref.read(routinesProvider).value ?? const [];
    final id = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: routines.isEmpty
            ? Padding(padding: const EdgeInsets.all(24), child: Text(l.timerNoRoutines))
            : ListView(
                shrinkWrap: true,
                children: [
                  for (final r in routines)
                    ListTile(
                      key: Key('timer.routine.${r.id}'),
                      leading: const Icon(Icons.list_alt),
                      title: Text(r.routine.name),
                      subtitle: Text(l.routineExerciseCount(r.itemCount)),
                      onTap: () => Navigator.pop(context, r.id),
                    ),
                ],
              ),
      ),
    );
    if (id == null) return;
    final exercises = await ref.read(timerRepositoryProvider).exercisesFromRoutine(id);
    _update(_config.copyWith(exercises: exercises, routineId: () => id));
  }

  /// Agrega una parte a la cadena: se elige la metodología y se configura.
  Future<void> _addPart() async {
    final l = AppLocalizations.of(context);
    final m = await showModalBottomSheet<TimerMethodology>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(l.timerChainChoose, style: Theme.of(context).textTheme.titleMedium),
            ),
            for (final m in offeredMethodologies)
              ListTile(
                key: Key('chain.method.${m.name}'),
                leading: Icon(methodologyIcon(m)),
                title: Text(l.methodology(m)),
                onTap: () => Navigator.pop(context, m),
              ),
          ],
        ),
      ),
    );
    if (m == null || !mounted) return;
    // Sin cuenta regresiva: el descanso final de la parte anterior la reemplaza.
    final part = await _editPart(TimerConfig.defaults(m).copyWith(prepareS: 0), _config.then.length + 2);
    if (part != null) _update(_config.copyWith(then: [..._config.then, part]));
  }

  Future<TimerConfig?> _editPart(TimerConfig part, int number) =>
      context.push<TimerConfig>(Routes.timerSetup, extra: TimerSetupArgs(part, part: number));

  Future<void> _addExercise() async {
    final id = await context.push<String>(Routes.exercisePicker);
    if (id == null) return;
    _update(
      _config.copyWith(
        exercises: [
          ..._config.exercises,
          TimerExercise(exerciseId: id),
        ],
      ),
    );
  }

  Future<void> _editExercise(int i) async {
    final l = AppLocalizations.of(context);
    final settings = ref.read(settingsProvider).value!;
    final e = _config.exercises[i];
    final reps = TextEditingController(text: e.reps?.toString() ?? '');
    final weight = TextEditingController(
      text: e.weightKg == null ? '' : Units.format(Units.kgToDisplay(e.weightKg!, settings.weightUnit)),
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('timerEx.reps'),
              controller: reps,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: l.timerExerciseReps),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: weight,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l.timerExerciseWeight(Units.weightLabel(settings.weightUnit)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(
            key: const Key('timerEx.save'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.save),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final w = Units.parse(weight.text);
    final list = [..._config.exercises];
    list[i] = e.copyWith(
      reps: () => int.tryParse(reps.text),
      weightKg: () => w == null ? null : Units.displayToKg(w, settings.weightUnit),
    );
    _update(_config.copyWith(exercises: list));
  }

  Future<void> _savePreset() async {
    final l = AppLocalizations.of(context);
    final name = TextEditingController(text: _presetName ?? l.methodology(_m));
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.timerSavePreset),
        content: TextField(
          key: const Key('preset.name'),
          controller: name,
          autofocus: true,
          decoration: InputDecoration(labelText: l.timerPresetName),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(
            key: const Key('preset.save'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.save),
          ),
        ],
      ),
    );
    if (ok != true || name.text.trim().isEmpty) return;
    final id = await ref
        .read(timerRepositoryProvider)
        .savePreset(id: _presetId, name: name.text, config: _config);
    setState(() {
      _presetId = id;
      _presetName = name.text.trim();
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.timerPresetSaved)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider).value;
    final names = ref.watch(catalogNamesProvider);
    final exercises = ref.watch(exerciseByIdProvider).value ?? const {};
    final lang = Localizations.localeOf(context).languageCode;
    final c = _config;

    Widget timeField(String key, String label, int value, ValueChanged<int> onChanged, {int min = 0}) =>
        TimeField(
            key: Key('timer.$key'),
            label: label,
            seconds: value,
            min: min,
            startInSeconds: key == 'prepare',
            onChanged: (v) => onChanged(v ?? min));

    Widget intField(String key, String label, int value, ValueChanged<int> onChanged, {int min = 0}) =>
        _IntField(key: Key('timer.$key'), label: label, value: value, min: min, onChanged: onChanged);

    final fields = <Widget>[
      timeField('prepare', l.timerPrepare, c.prepareS, (v) => _update(c.copyWith(prepareS: v))),
      ...switch (_m) {
        TimerMethodology.tabata || TimerMethodology.hiit => [
          timeField('work', l.timerWork, c.workS, (v) => _update(c.copyWith(workS: v)), min: 1),
          timeField('rest', l.timerRest, c.restS, (v) => _update(c.copyWith(restS: v))),
          intField('rounds', l.timerRounds, c.rounds, (v) => _update(c.copyWith(rounds: v)), min: 1),
          intField('cycles', l.timerCycles, c.cycles, (v) => _update(c.copyWith(cycles: v)), min: 1),
          if (c.cycles > 1)
            timeField('cycleRest', l.timerCycleRest, c.cycleRestS, (v) => _update(c.copyWith(cycleRestS: v))),
        ],
        TimerMethodology.circuit => [
          timeField('work', l.timerWork, c.workS, (v) => _update(c.copyWith(workS: v)), min: 1),
          timeField('rest', l.timerRestStations, c.restS, (v) => _update(c.copyWith(restS: v))),
          intField('rounds', l.timerLaps, c.rounds, (v) => _update(c.copyWith(rounds: v)), min: 1),
          timeField('cycleRest', l.timerLapRest, c.cycleRestS, (v) => _update(c.copyWith(cycleRestS: v))),
        ],
        TimerMethodology.emom || TimerMethodology.etot => [
          timeField(
            'interval',
            l.timerInterval,
            c.intervalS,
            (v) => _update(c.copyWith(intervalS: v)),
            min: 5,
          ),
          intField('rounds', l.timerRounds, c.rounds, (v) => _update(c.copyWith(rounds: v)), min: 1),
        ],
        TimerMethodology.deathBy => [
          intField(
            'startReps',
            l.timerStartReps,
            c.startReps,
            (v) => _update(c.copyWith(startReps: v)),
            min: 1,
          ),
          intField(
            'increment',
            l.timerRepsIncrement,
            c.repsIncrement,
            (v) => _update(c.copyWith(repsIncrement: v)),
            min: 1,
          ),
          intField('rounds', l.timerMaxMinutes, c.rounds, (v) => _update(c.copyWith(rounds: v)), min: 1),
        ],
        TimerMethodology.amrap => [
          TimeField(
            key: const Key('timer.cap'),
            label: l.timerDurationMin,
            seconds: c.timeCapS ?? 720,
            min: 1,
            onChanged: (v) => _update(c.copyWith(timeCapS: () => v ?? 60)),
          ),
        ],
        TimerMethodology.afap || TimerMethodology.chipper => [
          TimeField(
            key: const Key('timer.cap'),
            label: l.timerCapMin,
            seconds: c.timeCapS,
            optional: true,
            onChanged: (v) => _update(c.copyWith(timeCapS: () => v)),
          ),
        ],
      },
      timeField('finalRest', l.timerFinalRest, c.finalRestS, (v) => _update(c.copyWith(finalRestS: v))),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_isPart ? l.methodology(_m) : _presetName ?? l.methodology(_m)),
        actions: [
          if (!_isPart)
            IconButton(
              key: const Key('timer.savePreset'),
              tooltip: l.timerSavePreset,
              icon: const Icon(Icons.bookmark_add_outlined),
              onPressed: _savePreset,
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: _isPart
              ? FilledButton.icon(
                  key: const Key('timer.partDone'),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  onPressed: () => context.pop(_config),
                  icon: const Icon(Icons.check),
                  label: Text(l.timerPartDone),
                )
              : FilledButton.icon(
                  key: const Key('timer.start'),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  onPressed: () => context.push(Routes.timerRun, extra: _config),
                  icon: const Icon(Icons.play_arrow),
                  label: Text('${l.timerStart} · ${chainDurationText(l, c)}'),
                ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.methodologyHint(_m), style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  for (final f in fields) Padding(padding: const EdgeInsets.only(bottom: 12), child: f),
                  if (!_isPart) ...[
                    const SizedBox(height: 8),
                    Text(l.timerRepeat, style: theme.textTheme.titleSmall),
                    Text(
                      c.repeat > 1 && c.blocks.last.finalRestS == 0
                          ? l.timerRepeatNoRest
                          : l.timerRepeatHint,
                      key: const Key('timer.repeatHint'),
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    intField('repeat', l.timerRepeatTimes, c.repeat, (v) => _update(_config.copyWith(repeat: v)), min: 1),
                    const Divider(height: 32),
                  ] else
                    const SizedBox(height: 8),
                  Text(l.timerExercises, style: theme.textTheme.titleSmall),
                  Text(l.timerExercisesHint, style: theme.textTheme.bodySmall),
                  if (routineName(ref, c.routineId) case final name?)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Chip(
                        key: const Key('timer.routineChip'),
                        avatar: const Icon(Icons.list_alt, size: 18),
                        label: Text(l.timerRoutineLoaded(name)),
                        onDeleted: () => _update(c.copyWith(routineId: () => null)),
                      ),
                    ),
                  const SizedBox(height: 4),
                  for (var i = 0; i < c.exercises.length; i++)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
                      title: Text(
                        exercises[c.exercises[i].exerciseId] == null
                            ? '…'
                            : names.exercise(exercises[c.exercises[i].exerciseId]!.exercise, lang),
                      ),
                      subtitle: Text(
                        [
                          if (c.exercises[i].reps != null) l.timerRepsCount(c.exercises[i].reps!),
                          if (c.exercises[i].weightKg != null && settings != null)
                            '${Units.format(Units.kgToDisplay(c.exercises[i].weightKg!, settings.weightUnit))} '
                                '${Units.weightLabel(settings.weightUnit)}',
                        ].join(' · '),
                      ),
                      onTap: () => _editExercise(i),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (i > 0)
                            IconButton(
                              tooltip: l.workoutMoveUp,
                              icon: const Icon(Icons.arrow_upward),
                              onPressed: () {
                                final list = [...c.exercises];
                                list.insert(i - 1, list.removeAt(i));
                                _update(c.copyWith(exercises: list));
                              },
                            ),
                          IconButton(
                            tooltip: l.delete,
                            icon: const Icon(Icons.close),
                            onPressed: () => _update(c.copyWith(exercises: [...c.exercises]..removeAt(i))),
                          ),
                        ],
                      ),
                    ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      key: const Key('timer.addExercise'),
                      onPressed: _addExercise,
                      icon: const Icon(Icons.add),
                      label: Text(l.timerAddExercise),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      key: const Key('timer.useRoutine'),
                      onPressed: _useRoutine,
                      icon: const Icon(Icons.list_alt),
                      label: Text(l.timerUseRoutine),
                    ),
                  ),
                  if (!_isPart) ...[
                    const Divider(height: 32),
                    Text(l.timerChainTitle, style: theme.textTheme.titleSmall),
                    Text(l.timerChainHint, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 4),
                    for (var i = 0; i < c.then.length; i++)
                      ListTile(
                        key: Key('chain.part.$i'),
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(methodologyIcon(c.then[i].methodology)),
                        title: Text(
                          '${l.timerPartOf(i + 2, c.then.length + 1)} · '
                          '${l.methodology(c.then[i].methodology)}',
                        ),
                        subtitle: Text(partSummary(l, ref, c.then[i], lang)),
                        onTap: () async {
                          final edited = await _editPart(c.then[i], i + 2);
                          if (edited == null) return;
                          final list = [..._config.then]..[i] = edited;
                          _update(_config.copyWith(then: list));
                        },
                        trailing: IconButton(
                          key: Key('chain.remove.$i'),
                          tooltip: l.delete,
                          icon: const Icon(Icons.close),
                          onPressed: () => _update(_config.copyWith(then: [..._config.then]..removeAt(i))),
                        ),
                      ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        key: const Key('chain.add'),
                        onPressed: _addPart,
                        icon: const Icon(Icons.add_link),
                        label: Text(l.timerChainAdd),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Número entero con botones − y +.
class _IntField extends StatefulWidget {
  const _IntField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
  });

  final String label;
  final int value;
  final int min;
  final ValueChanged<int> onChanged;

  @override
  State<_IntField> createState() => _IntFieldState();
}

class _IntFieldState extends State<_IntField> {
  late final _c = TextEditingController(text: '${widget.value}');
  final _focus = FocusNode();

  @override
  void didUpdateWidget(_IntField old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus && int.tryParse(_c.text) != widget.value) _c.text = '${widget.value}';
  }

  @override
  void dispose() {
    _c.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _set(int v) {
    final clamped = v < widget.min ? widget.min : v;
    _c.text = '$clamped';
    widget.onChanged(clamped);
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.value >= 60 ? 5 : 1;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _c,
            focusNode: _focus,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: widget.label),
            onChanged: (t) {
              final v = int.tryParse(t);
              if (v != null && v >= widget.min) widget.onChanged(v);
            },
          ),
        ),
        IconButton(tooltip: '−', icon: const Icon(Icons.remove), onPressed: () => _set(widget.value - step)),
        IconButton(tooltip: '+', icon: const Icon(Icons.add), onPressed: () => _set(widget.value + step)),
      ],
    );
  }
}
