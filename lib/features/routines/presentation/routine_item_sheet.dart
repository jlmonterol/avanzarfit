import 'package:material_ui/material_ui.dart';

import '../../../core/labels.dart';
import '../../../core/units.dart';
import '../../../core/widgets/number_field.dart';
import '../../../data/db/database.dart';
import '../../../l10n/app_localizations.dart';
import '../data/routine_repository.dart';

/// Resumen corto de los objetivos de un ejercicio de la rutina, ej.
/// "4 × 8–10 · 60 kg" o "5 km · 30 min".
String itemSummary(
  AppLocalizations l,
  RoutineItemDraft it,
  MeasureType measure,
  AppSetting settings,
) {
  final parts = <String>[];
  final wu = Units.weightLabel(settings.weightUnit);
  if (measure == MeasureType.swim) {
    // "Principal · 8 × 100 m · salida 1:45".
    if (it.swimBlock != null) parts.add(l.swimBlockName(it.swimBlock!));
    if (it.targetDistanceM != null) {
      final d = '${Units.format(Units.poolToDisplay(it.targetDistanceM!, settings.poolUnit).roundToDouble())} '
          '${Units.poolLabel(settings.poolUnit)}';
      parts.add(l.swimSetTitle(it.targetSets ?? 1, d));
    }
    if (it.targetDurationS != null) parts.add(l.swimSendOffShort(clockText(it.targetDurationS)));
    if (it.restS != null && it.restS! > 0) parts.add(l.swimRestShort('${it.restS} s'));
  } else if (measure == MeasureType.distanceTime) {
    if (it.targetDistanceM != null) {
      parts.add('${Units.format(Units.metersToDisplay(it.targetDistanceM!, settings.distanceUnit))} '
          '${Units.distanceLabel(settings.distanceUnit)}');
    }
    if (it.targetDurationS != null) parts.add('${(it.targetDurationS! / 60).round()} min');
  } else {
    final reps = switch ((it.targetRepsMin, it.targetRepsMax)) {
      (final a?, final b?) when a != b => '$a–$b',
      (final a?, _) => '$a',
      (_, final b?) => '$b',
      _ => null,
    };
    final per = measure == MeasureType.holdTime
        ? (it.targetHoldS == null ? null : '${it.targetHoldS} s')
        : reps;
    if (it.targetSets != null && per != null) {
      parts.add('${it.targetSets} × $per');
    } else if (it.targetSets != null) {
      parts.add('${it.targetSets} ×');
    } else if (per != null) {
      parts.add(per);
    }
    if (it.targetWeightKg != null && it.targetWeightKg! > 0) {
      final w = Units.format(Units.kgToDisplay(it.targetWeightKg!, settings.weightUnit));
      parts.add(measure == MeasureType.weightReps ? '$w $wu' : '+$w $wu');
    }
    // El descanso se muestra aparte, con su propio botón.
  }
  return parts.join(' · ');
}

/// Hoja inferior para editar los objetivos de un ejercicio de la rutina.
/// Devuelve el borrador modificado, o null si se cancela.
Future<RoutineItemDraft?> showRoutineItemSheet(
  BuildContext context, {
  required String title,
  required RoutineItemDraft item,
  required MeasureType measure,
  required AppSetting settings,
}) =>
    showModalBottomSheet<RoutineItemDraft>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ItemSheet(title: title, item: item, measure: measure, settings: settings),
    );

class _ItemSheet extends StatefulWidget {
  const _ItemSheet({
    required this.title,
    required this.item,
    required this.measure,
    required this.settings,
  });
  final String title;
  final RoutineItemDraft item;
  final MeasureType measure;
  final AppSetting settings;

  @override
  State<_ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends State<_ItemSheet> {
  final _formKey = GlobalKey<FormState>();
  late final it = widget.item;
  late final wu = widget.settings.weightUnit;
  late final du = widget.settings.distanceUnit;

  late final _sets = TextEditingController(text: numberText(it.targetSets));
  late final _repsMin = TextEditingController(text: numberText(it.targetRepsMin));
  late final _repsMax = TextEditingController(text: numberText(it.targetRepsMax));
  late final _weight = TextEditingController(
      text: it.targetWeightKg == null ? '' : Units.format(Units.kgToDisplay(it.targetWeightKg!, wu)));
  late final _hold = TextEditingController(text: numberText(it.targetHoldS));
  late final _distance = TextEditingController(
      text: it.targetDistanceM == null ? '' : Units.format(Units.metersToDisplay(it.targetDistanceM!, du)));
  late final _duration = TextEditingController(
      text: it.targetDurationS == null ? '' : Units.format(it.targetDurationS! / 60));
  late final _rest = TextEditingController(text: numberText(it.restS));
  late final pu = widget.settings.poolUnit;
  late final _swimDistance = TextEditingController(
      text: it.targetDistanceM == null
          ? ''
          : Units.format(Units.poolToDisplay(it.targetDistanceM!, pu).roundToDouble()));
  late final _sendOff = TextEditingController(text: clockText(it.targetDurationS));
  late SwimBlock _block = it.swimBlock ?? SwimBlock.main;
  late final _notes = TextEditingController(text: it.notes);

  @override
  void dispose() {
    for (final c in [
      _sets, _repsMin, _repsMax, _weight, _hold, _distance, _duration, _rest, _notes, _swimDistance, _sendOff,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final weight = Units.parse(_weight.text);
    final distance = Units.parse(_distance.text);
    final duration = Units.parse(_duration.text);
    final m = widget.measure;
    if (m == MeasureType.swim) {
      final d = Units.parse(_swimDistance.text);
      Navigator.pop(
        context,
        RoutineItemDraft(
          id: it.id,
          exerciseId: it.exerciseId,
          targetSets: parseInt(_sets.text) ?? 1,
          targetDistanceM: d == null ? null : Units.displayToPool(d, pu),
          targetDurationS: parseMinSec(_sendOff.text),
          restS: parseInt(_rest.text),
          swimBlock: _block,
          notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        ),
      );
      return;
    }
    final cardio = m == MeasureType.distanceTime;
    Navigator.pop(
      context,
      RoutineItemDraft(
        id: it.id,
        exerciseId: it.exerciseId,
        targetSets: cardio ? null : parseInt(_sets.text),
        targetRepsMin: cardio || m == MeasureType.holdTime ? null : parseInt(_repsMin.text),
        targetRepsMax: cardio || m == MeasureType.holdTime ? null : parseInt(_repsMax.text),
        targetWeightKg: cardio || weight == null ? null : Units.displayToKg(weight, wu),
        targetHoldS: m == MeasureType.holdTime ? parseInt(_hold.text) : null,
        targetDistanceM: cardio && distance != null ? Units.displayToMeters(distance, du) : null,
        targetDurationS: cardio && duration != null ? (duration * 60).round() : null,
        restS: cardio ? null : parseInt(_rest.text),
        notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      ),
    );
  }

  Widget _row(List<Widget> children) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(child: children[i]),
            ],
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = widget.measure;
    final weightLabel = m == MeasureType.weightReps
        ? l.targetWeight(Units.weightLabel(wu))
        : l.targetExtraWeight(Units.weightLabel(wu));

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              if (m == MeasureType.swim) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: DropdownButtonFormField<SwimBlock>(
                    key: const Key('item.swimBlock'),
                isExpanded: true,
                    initialValue: _block,
                    decoration: InputDecoration(labelText: l.swimBlock),
                    items: [
                      for (final b in SwimBlock.values) DropdownMenuItem(value: b, child: Text(l.swimBlockName(b))),
                    ],
                    onChanged: (b) => setState(() => _block = b ?? _block),
                  ),
                ),
                _row([
                  NumberField(controller: _sets, label: l.swimReps, decimal: false),
                  NumberField(
                      key: const Key('item.swimDistance'),
                      controller: _swimDistance,
                      label: '${l.swimDistance} (${Units.poolLabel(pu)})',
                      decimal: false),
                ]),
                _row([
                  ClockField(controller: _sendOff, label: l.swimSendOff),
                  NumberField(controller: _rest, label: '${l.swimRest} (s)', decimal: false),
                ]),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(l.swimSendOffOrRest, style: Theme.of(context).textTheme.bodySmall),
                ),
              ] else if (m == MeasureType.distanceTime)
                _row([
                  NumberField(controller: _distance, label: l.targetDistance(Units.distanceLabel(du))),
                  NumberField(controller: _duration, label: l.targetDuration),
                ])
              else ...[
                if (m == MeasureType.holdTime)
                  _row([
                    NumberField(controller: _sets, label: l.targetSets, decimal: false),
                    NumberField(controller: _hold, label: l.targetHold, decimal: false),
                  ])
                else
                  _row([
                    NumberField(controller: _sets, label: l.targetSets, decimal: false),
                    NumberField(controller: _repsMin, label: l.targetRepsMin, decimal: false),
                    NumberField(controller: _repsMax, label: l.targetRepsMax, decimal: false),
                  ]),
                _row([
                  NumberField(controller: _weight, label: weightLabel),
                  NumberField(controller: _rest, label: l.targetRest, decimal: false),
                ]),
              ],
              TextFormField(
                controller: _notes,
                decoration: InputDecoration(labelText: l.notes),
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _save, child: Text(l.save)),
            ],
          ),
        ),
      ),
    );
  }
}
