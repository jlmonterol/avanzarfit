import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/dates.dart';
import '../../../core/units.dart';
import '../../../core/widgets/number_field.dart';
import '../../../data/db/enums.dart';
import '../../../l10n/app_localizations.dart';
import '../../goals/presentation/goal_widgets.dart';
import '../data/profile_repository.dart';

/// Pide un pesaje (peso total y, opcionalmente, masa muscular, grasa
/// corporal y masa esquelética) y lo guarda. Se usa en Progreso → Cuerpo y
/// en el Perfil. Devuelve true si se guardó.
Future<bool> recordBodyWeight(BuildContext context, WidgetRef ref, WeightUnit unit) async {
  final r = await showDialog<_BodyReading>(
    context: context,
    builder: (_) => BodyWeightDialog(weightUnit: unit),
  );
  if (r == null || !context.mounted) return false;
  double? kg(double? v) => v == null ? null : Units.displayToKg(v, unit);
  final repo = ref.read(profileRepositoryProvider);
  await withGoalNotice(
    context,
    ref,
    () => repo.addBodyWeight(
      r.date,
      kg(r.weight)!,
      muscleMassKg: kg(r.muscle),
      bodyFatPct: r.fatPct,
      skeletalMassKg: kg(r.skeletal),
    ),
  );
  return true;
}

typedef _BodyReading = ({DateTime date, double weight, double? muscle, double? fatPct, double? skeletal});

class BodyWeightDialog extends StatefulWidget {
  const BodyWeightDialog({super.key, required this.weightUnit});
  final WeightUnit weightUnit;

  @override
  State<BodyWeightDialog> createState() => _BodyWeightDialogState();
}

class _BodyWeightDialogState extends State<BodyWeightDialog> {
  final _formKey = GlobalKey<FormState>();
  final _weight = TextEditingController();
  final _muscle = TextEditingController();
  final _fat = TextEditingController();
  final _skeletal = TextEditingController();
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    for (final c in [_weight, _muscle, _fat, _skeletal]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Una masa no puede ser mayor que el peso total.
  String? _mass(String? text) {
    final v = Units.parse(text ?? '');
    final w = Units.parse(_weight.text);
    if (v == null || w == null) return null;
    return v > w ? AppLocalizations.of(context).bodyMassTooHigh : null;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final unit = Units.weightLabel(widget.weightUnit);
    return AlertDialog(
      key: const Key('bodyWeight.dialog'),
      title: Text(l.bodyWeightAdd),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NumberField(
              key: const Key('bodyWeight.weight'),
              controller: _weight,
              label: l.bodyWeightField(unit),
              required: true,
              autofocus: true,
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (picked != null) setState(() => _date = picked);
              },
              child: InputDecorator(
                decoration: InputDecoration(labelText: l.date),
                child: Text(formatDay(context, _date)),
              ),
            ),
            const SizedBox(height: 16),
            Text(l.bodyCompositionTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(l.bodyCompositionHint, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            NumberField(
              key: const Key('bodyWeight.muscle'),
              controller: _muscle,
              label: l.bodyMuscleField(unit),
              validator: _mass,
            ),
            const SizedBox(height: 12),
            NumberField(
              key: const Key('bodyWeight.fat'),
              controller: _fat,
              label: l.bodyFatField,
              max: 75,
            ),
            const SizedBox(height: 12),
            NumberField(
              key: const Key('bodyWeight.skeletal'),
              controller: _skeletal,
              label: l.bodySkeletalField(unit),
              validator: _mass,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          key: const Key('bodyWeight.save'),
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop<_BodyReading>(context, (
              date: _date,
              weight: Units.parse(_weight.text)!,
              muscle: Units.parse(_muscle.text),
              fatPct: Units.parse(_fat.text),
              skeletal: Units.parse(_skeletal.text),
            ));
          },
          child: Text(l.save),
        ),
      ],
    );
  }
}
