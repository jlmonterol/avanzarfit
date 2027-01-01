import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/units.dart';
import '../../../core/widgets/number_field.dart';
import '../../../data/db/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../data/session_repository.dart';
import '../domain/progression.dart';
import 'workout_format.dart';

/// Línea "Hoy: sube a 62,5 kg × 8" con el porqué y el botón Aplicar.
class ProgressionHintLine extends ConsumerWidget {
  const ProgressionHintLine({super.key, required this.detail, required this.settings});
  final SessionExerciseDetail detail;

  /// Con la unidad de peso propia del ejercicio.
  final AppSetting settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exercise = detail.exercise;
    if (detail.inBilbo) return const SizedBox.shrink();
    final hint = progressionHint(
      measure: exercise.measureType,
      history: detail.history,
      now: detail.startedAt ?? DateTime.now(),
      unit: settings.weightUnit,
      discipline: exercise.discipline,
      stepKg: exercise.progressionStepKg,
      target: detail.target,
    );
    if (hint == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final key = exercise.builtinKey ?? exercise.id;
    final pending = pendingGoals(detail, hint);

    return Padding(
      padding: const EdgeInsets.only(top: 6, right: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
          child: Row(
            children: [
              Icon(
                switch (hint.action) {
                  HintAction.deload => Icons.trending_down,
                  HintAction.repeat || HintAction.completeSets => Icons.trending_flat,
                  _ => Icons.trending_up,
                },
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hintTitle(l, hint, exercise.measureType, settings),
                      key: Key('hint.$key'),
                      style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.onSecondaryContainer),
                    ),
                    Text(
                      [
                        hintReason(l, hint, exercise.measureType, discipline: exercise.discipline),
                        if (hint.assumedRange case final r?) l.hintRange(r.min, r.max),
                      ].join(' '),
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSecondaryContainer),
                    ),
                  ],
                ),
              ),
              if (pending.isNotEmpty)
                TextButton(
                  key: Key('hint.apply.$key'),
                  onPressed: () async {
                    FocusManager.instance.primaryFocus?.unfocus();
                    final repo = ref.read(sessionRepositoryProvider);
                    final messenger = ScaffoldMessenger.of(context);
                    final before = await repo.applyGoals(pending);
                    messenger
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(
                        content: Text(l.hintApplied),
                        duration: const Duration(seconds: 5),
                        persist: false,
                        action: SnackBarAction(label: l.undo, onPressed: () => repo.restoreSets(before)),
                      ));
                  },
                  child: Text(l.hintApply),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Metas de las series sin marcar que aún no tienen lo sugerido.
Map<String, SetGoal> pendingGoals(SessionExerciseDetail detail, ProgressionHint hint) {
  if (hint.goals.isEmpty) return const {};
  final result = <String, SetGoal>{};
  var n = 0;
  for (final (i, s) in detail.sets.indexed) {
    // Sin rutina, las series se copian de la última vez con su calentamiento.
    final copiedWarmup =
        detail.target == null && i < detail.previousSets.length && detail.previousSets[i].isWarmup;
    if (s.isWarmup || copiedWarmup) continue;
    final g = hint.goals[n < hint.goals.length ? n : hint.goals.length - 1];
    n++;
    if (s.completed) continue;
    final same = (g.weightKg == null || ((s.weightKg ?? 0) - g.weightKg!).abs() < 0.01) &&
        (g.reps == null || s.reps == g.reps) &&
        (g.holdS == null || s.holdS == g.holdS);
    if (!same) result[s.id] = g;
  }
  return result;
}

String hintTitle(AppLocalizations l, ProgressionHint h, MeasureType measure, AppSetting settings) {
  // Con peso corporal, el peso es lastre: "+2,5 kg × 8".
  String goal() {
    final g = h.goals.first;
    if (g.holdS != null) return '${g.holdS} s';
    final w = g.weightKg ?? 0;
    if (w <= 0) return '${g.reps} ${l.workoutReps.toLowerCase()}';
    return '${measure == MeasureType.weightReps ? '' : '+'}${formatWeight(w, settings)} × ${g.reps}';
  }

  return switch (h.action) {
    HintAction.weight => h.deltaKg <= 0 && h.goals.isNotEmpty
        ? l.hintUpBand(h.goals.first.reps ?? 10)
        : (h.uniform ? l.hintUp(goal()) : l.hintUpEach(formatWeight(h.deltaKg, settings))),
    HintAction.deload => h.uniform ? l.hintDown(goal()) : l.hintDownEach,
    HintAction.reps => h.uniform
        ? l.hintGoal(goal())
        : (h.someAtTop ? l.hintRepBelow(h.targetReps) : l.hintRepEach),
    HintAction.hold => h.uniform ? l.hintGoal(goal()) : l.hintHoldEach,
    HintAction.completeSets => l.hintCompleteSets(h.targetSets),
    HintAction.repeat => l.hintRepeat,
    HintAction.distance => l.hintGoal(formatDistance(h.distanceM, settings)),
    HintAction.pace => l.hintGoal(l.hintTime(formatDistance(h.distanceM, settings), formatClock(h.durationS))),
    HintAction.swimPace => l.hintGoal(l.hintTime(
        '${h.swimReps} × ${formatSwimDistance(h.distanceM, settings)}', formatClock(h.durationS))),
    HintAction.swimReps => l.hintGoal('${h.swimReps} × ${formatSwimDistance(h.distanceM, settings)}'),
  };
}

String hintReason(AppLocalizations l, ProgressionHint h, MeasureType measure,
    {Discipline discipline = Discipline.gym}) {
  // Calistenia que todavía va sin lastre, o bandas anotadas solo por repeticiones.
  final unloadedBody = measure == MeasureType.bodyweightReps &&
      h.goals.any((g) => (g.weightKg ?? 0) - h.deltaKg <= 0.01);
  final unloadedBand = discipline == Discipline.bands &&
      h.goals.isNotEmpty &&
      h.goals.every((g) => (g.weightKg ?? 0) <= 0.01);
  return switch (h.reason) {
    HintReason.topReached => unloadedBand
        ? l.hintWhyTopBand(h.targetReps)
        : (unloadedBody ? l.hintWhyTopBody(h.targetReps) : l.hintWhyTop(h.targetReps)),
    HintReason.reserve => l.hintWhyReserve,
    HintReason.belowTop =>
      (unloadedBody || unloadedBand) ? l.hintWhyBelowBody(h.targetReps) : l.hintWhyBelow(h.targetReps),
    HintReason.stalled => l.hintWhyStalled,
    HintReason.failure => l.hintWhyFailure,
    HintReason.layoff => l.hintWhyLayoff(h.days),
    HintReason.missingSets => l.hintWhyMissing,
    HintReason.hold => l.hintWhyHold,
    HintReason.moreDistance => l.hintWhyDistance,
    HintReason.betterPace => l.hintWhyPace,
    HintReason.weekly => l.hintWhyWeekly,
    HintReason.swimPace => l.hintWhySwimPace,
    HintReason.swimReps => l.hintWhySwimReps,
  };
}

/// Apagar la sugerencia de un ejercicio o cambiar de a cuánto sube el peso.
Future<void> showProgressionStepDialog(
  BuildContext context,
  WidgetRef ref,
  Exercise exercise,
  AppSetting settings, {
  double referenceKg = 0,
}) async {
  final repo = ref.read(catalogRepositoryProvider);
  final result = await showDialog<({double? stepKg})>(
    context: context,
    builder: (_) => _StepDialog(exercise: exercise, settings: settings, referenceKg: referenceKg),
  );
  if (result != null) await repo.setProgressionStep(exercise.id, result.stepKg);
}

class _StepDialog extends StatefulWidget {
  const _StepDialog({required this.exercise, required this.settings, required this.referenceKg});
  final Exercise exercise;
  final AppSetting settings;
  final double referenceKg;

  @override
  State<_StepDialog> createState() => _StepDialogState();
}

class _StepDialogState extends State<_StepDialog> {
  final _form = GlobalKey<FormState>();
  late bool _on = widget.exercise.progressionStepKg != 0;
  late final _step = TextEditingController(
      text: switch (widget.exercise.progressionStepKg) {
    final kg? when kg > 0 => Units.format(Units.kgToDisplay(kg, widget.settings.weightUnit)),
    _ => '',
  });

  @override
  void dispose() {
    _step.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final unit = widget.settings.weightUnit;
    final weighted = widget.exercise.measureType == MeasureType.weightReps ||
        widget.exercise.measureType == MeasureType.bodyweightReps;
    return AlertDialog(
      title: Text(l.settingsProgression),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SwitchListTile(
              key: const Key('step.enabled'),
              contentPadding: EdgeInsets.zero,
              title: Text(l.stepEnabled),
              value: _on,
              onChanged: (v) => setState(() => _on = v),
            ),
            if (_on && weighted) ...[
              const SizedBox(height: 8),
              NumberField(
                key: const Key('step.value'),
                controller: _step,
                label: l.stepField(Units.weightLabel(unit)),
                max: 50,
              ),
              const SizedBox(height: 6),
              Text(l.stepHint(formatWeight(defaultStepKg(widget.referenceKg, unit), widget.settings)),
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          key: const Key('step.save'),
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            final v = Units.parse(_step.text);
            Navigator.pop(context, (
              stepKg: !_on ? 0.0 : (v == null || v <= 0 ? null : Units.displayToKg(v, unit)),
            ));
          },
          child: Text(l.save),
        ),
      ],
    );
  }
}
