import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/dates.dart';
import '../../../core/feedback.dart';
import '../../../core/units.dart';
import '../../../core/widgets/number_field.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../data/seed/catalog_seed.dart' show CatalogNames;
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../profile/data/profile_repository.dart';
import '../../workout/presentation/workout_format.dart';
import '../data/goal_repository.dart';
import '../domain/goal_progress.dart';
import 'goal_widgets.dart';

enum _Type { strength, reps, distance, body, consistency }

/// Crear una meta, o cambiar el valor y la fecha de una que ya existe.
class GoalEditorScreen extends ConsumerStatefulWidget {
  const GoalEditorScreen({super.key, this.goalId});
  final String? goalId;

  @override
  ConsumerState<GoalEditorScreen> createState() => _GoalEditorScreenState();
}

class _GoalEditorScreenState extends ConsumerState<GoalEditorScreen> {
  final _form = GlobalKey<FormState>();
  final _target = TextEditingController();
  final _minReps = TextEditingController(text: '1');
  final _distance = TextEditingController();
  final _time = TextEditingController();
  final _weeks = TextEditingController(text: '4');
  _Type _type = _Type.strength;
  Exercise? _exercise;

  /// Qué se cambia del cuerpo: peso, grasa o un contorno.
  GoalKind _bodyKind = GoalKind.bodyWeight;
  BodySite? _site;
  int _days = 3;
  DateTime? _deadline;
  UserGoal? _editing;
  double? _baseline;
  String? _error;
  bool _ready = false, _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [_target, _minReps, _distance, _time, _weeks]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final id = widget.goalId;
    if (id != null) {
      final settings = await ref.read(settingsProvider.future);
      final g = await ref.read(goalRepositoryProvider).byId(id);
      final byId = await ref.read(exerciseByIdProvider.future);
      if (!mounted) return;
      if (g == null) {
        context.pop();
        return;
      }
      _editing = g;
      _exercise = byId[g.exerciseId]?.exercise;
      _baseline = g.startValue;
      final d = g.deadline;
      _deadline = d == null ? null : DateTime(d.year, d.month, d.day);
      switch (g.kind) {
        case GoalKind.strength:
          _type = _Type.strength;
          _minReps.text = '${g.minReps ?? 1}';
          _target.text = numberText(Units.kgToDisplay(g.target, _exerciseUnit(settings)));
        case GoalKind.reps:
          _type = _Type.reps;
          _target.text = '${g.target.round()}';
        case GoalKind.hold:
          _type = _Type.reps;
          _time.text = clockText(g.target.round());
        case GoalKind.distance || GoalKind.distanceTime:
          _type = _Type.distance;
          final timed = g.kind == GoalKind.distanceTime;
          _distance.text = numberText(_toDistance(timed ? g.distanceM! : g.target, settings));
          if (timed) _time.text = formatClock(g.target.round());
        case GoalKind.bodyWeight || GoalKind.bodyFat || GoalKind.measure:
          _type = _Type.body;
          _bodyKind = g.kind;
          _site = g.site;
          _target.text = Units.format(_toBody(g.target, settings), decimals: 1);
        case GoalKind.consistency:
          _type = _Type.consistency;
          _days = g.target.round();
          _weeks.text = '${g.weeks ?? 1}';
      }
    }
    setState(() => _ready = true);
  }

  bool get _isEdit => _editing != null;
  bool get _swim => _exercise?.measureType == MeasureType.swim;
  WeightUnit _exerciseUnit(AppSetting s) => Units.forExercise(s, _exercise?.weightUnit).weightUnit;

  double _toDistance(double m, AppSetting s) =>
      _swim ? Units.poolToDisplay(m, s.poolUnit) : Units.metersToDisplay(m, s.distanceUnit);
  double _fromDistance(double v, AppSetting s) =>
      _swim ? Units.displayToPool(v, s.poolUnit) : Units.displayToMeters(v, s.distanceUnit);

  double _toBody(double v, AppSetting s) => switch (_bodyKind) {
        GoalKind.bodyWeight => Units.kgToDisplay(v, s.weightUnit),
        GoalKind.measure => Units.cmToDisplay(v, s.weightUnit),
        _ => v,
      };
  double _fromBody(double v, AppSetting s) => switch (_bodyKind) {
        GoalKind.bodyWeight => Units.displayToKg(v, s.weightUnit),
        GoalKind.measure => Units.displayToCm(v, s.weightUnit),
        _ => v,
      };

  GoalKind get _kind => switch (_type) {
        _Type.strength => GoalKind.strength,
        _Type.reps => _exercise?.measureType == MeasureType.holdTime ? GoalKind.hold : GoalKind.reps,
        _Type.distance => _time.text.trim().isEmpty || _swim ? GoalKind.distance : GoalKind.distanceTime,
        _Type.body => _bodyKind,
        _Type.consistency => GoalKind.consistency,
      };

  /// Si el ejercicio se mide como pide el tipo de meta.
  bool _fits(Exercise e) => switch (_type) {
        _Type.strength => e.measureType == MeasureType.weightReps || e.measureType == MeasureType.bodyweightReps,
        _Type.reps => e.measureType != MeasureType.distanceTime && e.measureType != MeasureType.swim,
        _Type.distance => e.measureType == MeasureType.distanceTime || e.measureType == MeasureType.swim,
        _ => false,
      };

  double? _distanceM(AppSetting s) {
    final v = Units.parse(_distance.text);
    return v == null ? null : _fromDistance(v, s);
  }

  Future<double?> _findBaseline(AppSetting s) async {
    if (_isEdit) return _editing!.startValue;
    final kind = _kind;
    final points = await ref.read(goalRepositoryProvider).points(kind,
        exerciseId: _exercise?.id,
        site: _site,
        minReps: parseInt(_minReps.text) ?? 1,
        distanceM: _distanceM(s));
    return goalBaseline(kind, points, ref.read(clockProvider)());
  }

  /// Vuelve a buscar el punto de partida al cambiar algo.
  Future<void> _changed(AppSetting s) async {
    setState(() => _error = null);
    final kind = _kind;
    final v = await _findBaseline(s);
    if (mounted && kind == _kind) setState(() => _baseline = v);
  }

  void _setType(_Type t, AppSetting s) {
    setState(() {
      _type = t;
      _exercise = null;
      for (final c in [_target, _distance, _time]) {
        c.clear();
      }
    });
    _changed(s);
  }

  Future<void> _pickExercise(AppSetting s) async {
    final l = AppLocalizations.of(context);
    final id = await context.push<String>(Routes.exercisePicker);
    if (id == null || !mounted) return;
    final e = (await ref.read(exerciseByIdProvider.future))[id]?.exercise;
    if (e == null || !mounted) return;
    if (!_fits(e)) {
      setState(() => _error = l.goalWrongExercise(_type.name));
      return;
    }
    setState(() => _exercise = e);
    await _changed(s);
  }

  Future<void> _save(AppSetting s) async {
    final l = AppLocalizations.of(context);
    if (_saving) return;
    final needsExercise = _type != _Type.body && _type != _Type.consistency;
    if (needsExercise && _exercise == null) {
      setState(() => _error = l.goalPickExercise);
      return;
    }
    if (!_form.currentState!.validate()) return;
    final kind = _kind;
    final double target = switch (kind) {
      GoalKind.strength => Units.displayToKg(Units.parse(_target.text)!, _exerciseUnit(s)),
      GoalKind.reps => parseInt(_target.text)!.toDouble(),
      GoalKind.hold => parseMinSec(_time.text)!.toDouble(),
      GoalKind.distance => _distanceM(s)!,
      GoalKind.distanceTime => parseClock(_time.text)!.toDouble(),
      GoalKind.bodyWeight || GoalKind.bodyFat || GoalKind.measure => _fromBody(Units.parse(_target.text)!, s),
      GoalKind.consistency => _days.toDouble(),
    };
    _saving = true;
    try {
      if (!goalTargetIsAhead(kind, target, await _findBaseline(s))) {
        if (mounted) setState(() => _error = l.goalAlready);
        return;
      }
      final repo = ref.read(goalRepositoryProvider);
      final weeks = kind == GoalKind.consistency ? parseInt(_weeks.text) : null;
      if (_isEdit) {
        await repo.update(_editing!.id, target: target, weeks: weeks, deadline: _deadline);
      } else {
        await repo.create(
          kind: kind,
          target: target,
          exerciseId: needsExercise ? _exercise!.id : null,
          site: kind == GoalKind.measure ? _site : null,
          minReps: kind == GoalKind.strength ? parseInt(_minReps.text) : null,
          distanceM: kind == GoalKind.distanceTime ? _distanceM(s) : null,
          weeks: weeks,
          deadline: _deadline,
        );
      }
      if (mounted) context.pop();
    } finally {
      _saving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider).value;
    final profile = ref.watch(profileProvider).value;
    ref.watch(exerciseByIdProvider);
    final names = ref.watch(catalogNamesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(widget.goalId == null ? l.goalsNew : l.goalsEdit)),
      body: settings == null || !_ready
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!_isEdit) ...[
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              for (final t in _Type.values)
                                ChoiceChip(
                                  key: Key('goal.type.${t.name}'),
                                  label: Text(l.goalType(t.name)),
                                  selected: _type == t,
                                  onSelected: (_) => _setType(t, settings),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                        ],
                        Text(l.goalTypeHint(_type.name), style: theme.textTheme.bodySmall),
                        const SizedBox(height: 16),
                        ..._fields(l, settings, names, profile),
                        if (_baseline != null && _type != _Type.consistency) ...[
                          const SizedBox(height: 8),
                          Text(
                            isBodyGoal(_kind)
                                ? l.goalBaselineLast(goalValue(l, _kind, _baseline!, settings, _exercise))
                                : l.goalBaselineBest(goalValue(l, _kind, _baseline!, settings, _exercise)),
                            key: const Key('goal.baseline'),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                        const SizedBox(height: 16),
                        _deadlineField(l),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Text(_error!,
                              key: const Key('goal.error'), style: TextStyle(color: theme.colorScheme.error)),
                        ],
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          key: const Key('goal.save'),
                          onPressed: () => _save(settings),
                          icon: const Icon(Icons.check),
                          label: Text(l.save),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  List<Widget> _fields(AppLocalizations l, AppSetting s, CatalogNames names, Profile? profile) {
    String? positive(String? t) => (Units.parse(t ?? '') ?? 0) <= 0 ? l.invalidNumber : null;
    const gap = SizedBox(height: 12);
    final exercise = OutlinedButton.icon(
      key: const Key('goal.exercise'),
      onPressed: _isEdit ? null : () => _pickExercise(s),
      icon: const Icon(Icons.fitness_center),
      label: Text(_exercise == null
          ? l.goalPickExercise
          : names.exercise(_exercise!, Localizations.localeOf(context).languageCode)),
    );
    Widget target(String label, {bool decimal = true, double? max}) => NumberField(
          key: const Key('goal.target'),
          controller: _target,
          label: label,
          decimal: decimal,
          required: true,
          max: max,
          validator: positive,
        );

    switch (_type) {
      case _Type.strength:
        return [
          exercise,
          gap,
          target(l.goalWeight(Units.weightLabel(_exerciseUnit(s)))),
          gap,
          if (_isEdit)
            InputDecorator(
              decoration: InputDecoration(labelText: l.goalMinReps),
              child: Text(_minReps.text),
            )
          else
            Focus(
              skipTraversal: true,
              onFocusChange: (f) => f ? null : _changed(s),
              child: NumberField(
                key: const Key('goal.minReps'),
                controller: _minReps,
                label: l.goalMinReps,
                decimal: false,
                required: true,
                max: 100,
                validator: positive,
              ),
            ),
        ];
      case _Type.reps:
        return [
          exercise,
          gap,
          if (_kind == GoalKind.hold)
            ClockField(key: const Key('goal.hold'), controller: _time, label: l.goalHold, required: true)
          else
            target(l.goalReps, decimal: false, max: 10000),
        ];
      case _Type.distance:
        // Al editar no se cambia de "distancia" a "distancia en un tiempo".
        final showTime = !_swim && _editing?.kind != GoalKind.distance;
        return [
          exercise,
          gap,
          if (_editing?.kind == GoalKind.distanceTime)
            InputDecorator(
              decoration: InputDecoration(labelText: l.goalDistance(Units.distanceLabel(s.distanceUnit))),
              child: Text(_distance.text),
            )
          else
            Focus(
              skipTraversal: true,
              onFocusChange: (f) => f ? null : _changed(s),
              child: NumberField(
                key: const Key('goal.distance'),
                controller: _distance,
                label: l.goalDistance(_swim ? Units.poolLabel(s.poolUnit) : Units.distanceLabel(s.distanceUnit)),
                required: true,
                validator: positive,
              ),
            ),
          if (showTime) ...[
            gap,
            TextFormField(
              key: const Key('goal.time'),
              controller: _time,
              decoration: InputDecoration(labelText: l.goalTime, helperText: l.goalTimeHint),
              keyboardType: TextInputType.datetime,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9:]'))],
              onChanged: (_) => _changed(s),
              validator: (t) {
                final text = t?.trim() ?? '';
                if (text.isEmpty) return _isEdit ? l.requiredField : null;
                return (parseClock(text) ?? 0) <= 0 ? l.invalidNumber : null;
              },
            ),
          ],
        ];
      case _Type.body:
        final unit = switch (_bodyKind) {
          GoalKind.bodyWeight => Units.weightLabel(s.weightUnit),
          GoalKind.bodyFat => '%',
          _ => Units.heightLabel(s.weightUnit),
        };
        final height = profile?.heightCm;
        return [
          DropdownButtonFormField<(GoalKind, BodySite?)>(
            key: const Key('goal.body'),
            isExpanded: true,
            initialValue: (_bodyKind, _site),
            decoration: InputDecoration(labelText: l.goalWhat),
            items: [
              DropdownMenuItem(value: (GoalKind.bodyWeight, null), child: Text(l.goalBodyWeight)),
              DropdownMenuItem(value: (GoalKind.bodyFat, null), child: Text(l.bodyFat)),
              for (final b in BodySite.values)
                DropdownMenuItem(value: (GoalKind.measure, b), child: Text(l.measureSite(b.name))),
            ],
            onChanged: _isEdit
                ? null
                : (v) {
                    if (v == null) return;
                    setState(() {
                      _bodyKind = v.$1;
                      _site = v.$2;
                      _target.clear();
                    });
                    _changed(s);
                  },
          ),
          gap,
          target(l.goalTarget(unit), max: _bodyKind == GoalKind.bodyFat ? 75 : null),
          if (_bodyKind == GoalKind.bodyWeight && height != null && height > 0)
            // Aviso, sin impedirlo: peso por debajo de IMC 18,5.
            ListenableBuilder(
              listenable: _target,
              builder: (context, _) {
                final v = Units.parse(_target.text);
                if (v == null || v <= 0) return const SizedBox.shrink();
                final m = height / 100;
                if (_fromBody(v, s) / (m * m) >= 18.5) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(l.goalLowBmi, key: const Key('goal.lowBmi')),
                );
              },
            ),
        ];
      case _Type.consistency:
        return [
          Text(l.goalDaysPerWeek),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (var d = 1; d <= 7; d++)
                ChoiceChip(
                  key: Key('goal.days.$d'),
                  label: Text('$d'),
                  showCheckmark: false,
                  selected: _days == d,
                  onSelected: (_) => setState(() => _days = d),
                ),
            ],
          ),
          gap,
          NumberField(
            key: const Key('goal.weeks'),
            controller: _weeks,
            label: l.goalWeeks,
            decimal: false,
            required: true,
            max: 104,
            validator: positive,
          ),
        ];
    }
  }

  Widget _deadlineField(AppLocalizations l) {
    final now = ref.read(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    return InkWell(
      key: const Key('goal.deadline'),
      onTap: () async {
        final d = _deadline;
        final picked = await showDatePicker(
          context: context,
          initialDate: d ?? DateTime(today.year, today.month + 3, today.day),
          // Una meta vencida conserva su fecha hasta que se cambie.
          firstDate: d != null && d.isBefore(today) ? d : today,
          lastDate: DateTime(today.year + 10),
        );
        if (picked != null) setState(() => _deadline = picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l.goalDeadline,
          suffixIcon: _deadline == null
              ? const Icon(Icons.event)
              : IconButton(
                  key: const Key('goal.deadline.clear'),
                  tooltip: l.goalClearDeadline,
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _deadline = null),
                ),
        ),
        child: Text(_deadline == null ? l.goalNoDeadline : formatDay(context, _deadline!)),
      ),
    );
  }
}
