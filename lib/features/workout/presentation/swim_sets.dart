import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/labels.dart';
import '../../../core/units.dart';
import '../../../core/widgets/number_field.dart';
import '../../../data/db/database.dart';
import '../../../l10n/app_localizations.dart';
import '../data/session_repository.dart';
import 'workout_format.dart';

/// Color de cada bloque de natación (franja a la izquierda de la fila).
Color swimBlockColor(SwimBlock b) => switch (b) {
      SwimBlock.warmup => const Color(0xFFF9A825),
      SwimBlock.drill => const Color(0xFF8E24AA),
      SwimBlock.kick => const Color(0xFF00897B),
      SwimBlock.pull => const Color(0xFF3949AB),
      SwimBlock.main => const Color(0xFF1E88E5),
      SwimBlock.cooldown => const Color(0xFF7CB342),
    };

/// Series de natación de un ejercicio: bloques "8 × 100 m · salida 1:45",
/// con tiempo, ritmo y el total nadado.
class SwimSetsSection extends ConsumerWidget {
  const SwimSetsSection({super.key, required this.detail, required this.settings, required this.active});

  final SessionExerciseDetail detail;
  final AppSetting settings;
  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final repo = ref.read(sessionRepositoryProvider);
    final key = detail.exercise.builtinKey ?? detail.exercise.id;

    final done = detail.swims.where((s) => s.completed);
    final total = done.fold(0.0, (a, s) => a + s.reps * s.distanceM);
    final timed = done.where((s) => (s.timeS ?? 0) > 0);
    final timedM = timed.fold(0.0, (a, s) => a + s.reps * s.distanceM);
    final timedS = timed.fold(0, (a, s) => a + s.reps * s.timeS!);
    final lengths = swimLengths(total, settings);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final s in detail.swims)
          _SwimRow(
            key: ValueKey(s.id),
            set: s,
            settings: settings,
            active: active,
            onTap: () async {
              final r = await showSwimSetDialog(context, settings, s);
              if (r == null) return;
              await repo.updateSwimSet(s.id,
                  block: r.block,
                  reps: r.reps,
                  distanceM: r.distanceM,
                  sendOffS: r.sendOffS,
                  restS: r.restS,
                  timeS: r.timeS);
            },
            onToggle: () => repo.setSwimCompleted(s.id, !s.completed),
            onDelete: () => repo.deleteSwimSet(s.id),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 8, 0),
          child: Text(
            [
              l.swimTotals(formatSwimDistance(total, settings),
                  Units.format(double.parse(lengths.toStringAsFixed(1)))),
              if (timedM > 0) l.swimPaceAvg(formatSwimPace(timedS / timedM * 100, settings)),
            ].join(' · '),
            key: Key('swim.totals.$key'),
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: Key('log.addSwim.$key'),
            onPressed: () => repo.addSwimSet(detail.id),
            icon: const Icon(Icons.add),
            label: Text(l.swimAddSet),
          ),
        ),
      ],
    );
  }
}

class _SwimRow extends StatelessWidget {
  const _SwimRow({
    super.key,
    required this.set,
    required this.settings,
    required this.active,
    required this.onTap,
    required this.onToggle,
    required this.onDelete,
  });

  final SwimSet set;
  final AppSetting settings;
  final bool active;
  final VoidCallback onTap, onToggle, onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final s = set;
    final details = [
      if (s.sendOffS != null) l.swimSendOffShort(clockText(s.sendOffS)),
      if ((s.restS ?? 0) > 0) l.swimRestShort('${s.restS} s'),
      if ((s.timeS ?? 0) > 0) l.swimTimeShort(clockText(s.timeS)),
      if ((s.timeS ?? 0) > 0 && s.distanceM > 0) formatSwimPace(s.timeS! / s.distanceM * 100, settings),
    ];
    final doneColor = theme.brightness == Brightness.dark ? const Color(0xFF1B3A24) : const Color(0xFFDCEFD9);
    return Padding(
      padding: const EdgeInsets.only(right: 4, bottom: 4),
      child: Material(
        key: Key('swim.row.${s.id}'),
        color: s.completed && active ? doneColor : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 5, color: swimBlockColor(s.block)),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.swimBlockName(s.block).toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(color: swimBlockColor(s.block))),
                        Text(l.swimSetTitle(s.reps, formatSwimDistance(s.distanceM, settings)),
                            key: Key('swim.title.${s.id}'), style: theme.textTheme.titleMedium),
                        if (details.isNotEmpty) Text(details.join(' · '), style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
                if (active)
                  IconButton(
                    key: Key('swim.done.${s.id}'),
                    isSelected: s.completed,
                    icon: const Icon(Icons.check_circle_outline),
                    selectedIcon: Icon(Icons.check_circle, color: theme.colorScheme.primary),
                    onPressed: onToggle,
                  ),
                IconButton(
                  tooltip: l.delete,
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

typedef SwimSetValues = ({
  SwimBlock block,
  int reps,
  double distanceM,
  int? sendOffS,
  int? restS,
  int? timeS,
});

/// Editar una serie de natación: bloque, repeticiones, distancia, salida,
/// descanso y tiempo promedio por repetición.
Future<SwimSetValues?> showSwimSetDialog(BuildContext context, AppSetting settings, SwimSet set) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showDialog<SwimSetValues>(
    context: context,
    builder: (_) => _SwimDialog(settings: settings, set: set),
  );
}

class _SwimDialog extends StatefulWidget {
  const _SwimDialog({required this.settings, required this.set});
  final AppSetting settings;
  final SwimSet set;

  @override
  State<_SwimDialog> createState() => _SwimDialogState();
}

class _SwimDialogState extends State<_SwimDialog> {
  final _form = GlobalKey<FormState>();
  late SwimBlock _block = widget.set.block;
  late final pu = widget.settings.poolUnit;
  late final _reps = TextEditingController(text: '${widget.set.reps}');
  late final _distance = TextEditingController(
      text: Units.format(Units.poolToDisplay(widget.set.distanceM, pu).roundToDouble()));
  late final _sendOff = TextEditingController(text: clockText(widget.set.sendOffS));
  late final _rest = TextEditingController(text: numberText(widget.set.restS));
  late final _time = TextEditingController(text: clockText(widget.set.timeS));

  @override
  void dispose() {
    for (final c in [_reps, _distance, _sendOff, _rest, _time]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget row(Widget a, Widget b) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(children: [Expanded(child: a), const SizedBox(width: 12), Expanded(child: b)]),
        );
    return AlertDialog(
      title: Text(l.swimEditTitle),
      content: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<SwimBlock>(
                key: const Key('swim.block'),
                isExpanded: true,
                initialValue: _block,
                decoration: InputDecoration(labelText: l.swimBlock),
                items: [
                  for (final b in SwimBlock.values) DropdownMenuItem(value: b, child: Text(l.swimBlockName(b))),
                ],
                onChanged: (b) => setState(() => _block = b ?? _block),
              ),
              const SizedBox(height: 8),
              row(
                NumberField(key: const Key('swim.reps'), controller: _reps, label: l.swimReps, decimal: false, required: true),
                NumberField(
                    key: const Key('swim.distance'),
                    controller: _distance,
                    label: '${l.swimDistance} (${Units.poolLabel(pu)})',
                    decimal: false,
                    required: true),
              ),
              row(
                ClockField(key: const Key('swim.sendOff'), controller: _sendOff, label: l.swimSendOff),
                NumberField(key: const Key('swim.rest'), controller: _rest, label: '${l.swimRest} (s)', decimal: false),
              ),
              ClockField(key: const Key('swim.time'), controller: _time, label: l.swimTime),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          key: const Key('swim.save'),
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            final reps = parseInt(_reps.text) ?? 1;
            final d = Units.parse(_distance.text) ?? 0;
            Navigator.pop<SwimSetValues>(context, (
              block: _block,
              reps: reps < 1 ? 1 : reps,
              distanceM: Units.displayToPool(d, pu),
              sendOffS: parseMinSec(_sendOff.text),
              restS: parseInt(_rest.text),
              timeS: parseMinSec(_time.text),
            ));
          },
          child: Text(l.save),
        ),
      ],
    );
  }
}
