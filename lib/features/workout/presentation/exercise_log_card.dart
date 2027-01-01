import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/router.dart';
import '../../../core/labels.dart';
import '../../../core/widgets/rest_picker.dart';
import '../../../core/units.dart';
import '../../../data/db/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../routines/data/routine_repository.dart';
import '../../routines/presentation/routine_item_sheet.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/data/technique_repository.dart';
import '../data/session_repository.dart';
import '../domain/progression.dart';
import '../domain/superset_view.dart';
import 'progression_hint.dart';
import 'rest_timer.dart';
import 'swim_sets.dart';
import 'workout_format.dart';

/// Tarjeta de un ejercicio dentro del entrenamiento: series (fuerza,
/// calistenia, tiempo sostenido) o tramos (running, ciclismo).
/// Fila de menú con icono a la izquierda: así todas las opciones quedan
/// alineadas.
Widget _menuRow(IconData icon, String text, {bool checked = false, Color? color}) => Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: color == null ? null : TextStyle(color: color))),
        if (checked) const Icon(Icons.check, size: 20),
      ],
    );

class ExerciseLogCard extends ConsumerWidget {
  const ExerciseLogCard({
    super.key,
    required this.detail,
    required this.name,
    required this.settings,
    required this.active,
    required this.isFirst,
    required this.isLast,
    this.superset,
    this.canLinkNext = false,
  });

  /// Superserie a la que pertenece, si va unido a otro.
  final SupersetView? superset;

  /// Se puede unir con el ejercicio que le sigue.
  final bool canLinkNext;

  final SessionExerciseDetail detail;
  final String name;
  final AppSetting settings;

  /// Sesión en curso (con marcas de serie hecha y descanso) o pasada.
  final bool active;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final repo = ref.read(sessionRepositoryProvider);
    final measure = detail.exercise.measureType;
    final cardio = measure == MeasureType.distanceTime;
    final swim = measure == MeasureType.swim;
    final index = superset?.members.indexWhere((m) => m.id == detail.id) ?? -1;
    final linkedNext = superset != null && index < superset!.members.length - 1;
    final techniqueKey = detail.exercise.builtinKey;
    final hasTechnique = ref.watch(techniqueProvider).has(techniqueKey);
    void openTechnique() => context.push(Routes.technique(techniqueKey!));
    final target = detail.target;
    final targetText = target == null
        ? ''
        : itemSummary(l, RoutineItemDraft.fromRow(target), measure, settings);

    return Card(
      key: Key('log.${detail.exercise.builtinKey ?? detail.exercise.id}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Con ficha, el nombre abre la técnica.
                      InkWell(
                        key: Key('log.technique.${detail.exercise.builtinKey ?? detail.exercise.id}'),
                        borderRadius: BorderRadius.circular(8),
                        onTap: hasTechnique ? openTechnique : null,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 2),
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(superset == null ? name : '${superset!.labelOf(index)} · $name',
                                    style: theme.textTheme.titleMedium),
                              ),
                              if (hasTechnique) ...[
                                const SizedBox(width: 6),
                                Icon(Icons.info_outline,
                                    size: 18, color: theme.colorScheme.primary, semanticLabel: l.techniqueSee),
                              ],
                            ],
                          ),
                        ),
                      ),
                      Text(
                        targetText.isEmpty ? l.measure(measure) : l.workoutTarget(targetText),
                        style: theme.textTheme.bodySmall,
                      ),
                      if (!cardio && !swim && active) ...[
                        const SizedBox(height: 4),
                        Text(
                          _lastTimeText(context, l),
                          key: Key('log.lastTime.${detail.exercise.builtinKey ?? detail.exercise.id}'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  key: Key('log.history.${detail.exercise.builtinKey ?? detail.exercise.id}'),
                  tooltip: l.workoutExerciseHistory,
                  icon: const Icon(Icons.history),
                  onPressed: () => context.push(Routes.progressExercise(detail.exercise.id)),
                ),
                PopupMenuButton<String>(
                  onSelected: (a) async {
                    switch (a) {
                      case 'technique':
                        openTechnique();
                      case 'up':
                        await repo.moveExercise(detail.entry.sessionId, detail.id, -1);
                      case 'down':
                        await repo.moveExercise(detail.entry.sessionId, detail.id, 1);
                      case 'link':
                        await repo.linkNextExercise(detail.entry.sessionId, detail.id, linked: true);
                      case 'unlink':
                        await repo.linkNextExercise(detail.entry.sessionId, detail.id, linked: false);
                      case 'unlinkPrevious':
                        await repo.linkNextExercise(
                            detail.entry.sessionId, superset!.members[index - 1].id, linked: false);
                      case 'step':
                        await showProgressionStepDialog(context, ref, detail.exercise, settings,
                            referenceKg: detail.sets.fold(0.0, (a, s) => (s.weightKg ?? 0) > a ? s.weightKg! : a));
                      case 'remove':
                        await repo.removeExercise(detail.id);
                    }
                  },
                  itemBuilder: (_) => [
                    if (hasTechnique) PopupMenuItem(value: 'technique', child: Text(l.techniqueSee)),
                    if (!isFirst) PopupMenuItem(value: 'up', child: Text(l.workoutMoveUp)),
                    if (!isLast) PopupMenuItem(value: 'down', child: Text(l.workoutMoveDown)),
                    if (linkedNext)
                      PopupMenuItem(value: 'unlink', child: Text(l.supersetUnlink))
                    else if (canLinkNext)
                      PopupMenuItem(value: 'link', child: Text(l.supersetLink)),
                    if (superset != null && !linkedNext)
                      PopupMenuItem(value: 'unlinkPrevious', child: Text(l.supersetUnlinkPrevious)),
                    if (active && settings.progressionHints)
                      PopupMenuItem(
                          key: Key('log.step.${detail.exercise.builtinKey ?? detail.exercise.id}'),
                          value: 'step',
                          child: Text(l.stepMenu)),
                    PopupMenuItem(value: 'remove', child: Text(l.workoutRemoveExercise)),
                  ],
                ),
              ],
            ),
            if (active && settings.progressionHints) ProgressionHintLine(detail: detail, settings: settings),
            const SizedBox(height: 4),
            if (cardio)
              ..._segments(context, l, repo)
            else if (swim)
              SwimSetsSection(detail: detail, settings: settings, active: active)
            else
              ..._sets(context, l, ref),
          ],
        ),
      ),
    );
  }

  /// "Última vez (12 dic): 3 × 10 · 60 kg", o las series una por una si
  /// fueron distintas.
  String _lastTimeText(BuildContext context, AppLocalizations l) {
    final date = detail.previousDate;
    final sets = [for (final s in detail.previousSets) if (!s.isWarmup) s];
    if (date == null || sets.isEmpty) return l.workoutFirstTime;
    final measure = detail.exercise.measureType;
    final hold = measure == MeasureType.holdTime;
    final wu = Units.weightLabel(settings.weightUnit);
    String count(WorkoutSet s) => hold ? '${s.holdS ?? 0} s' : '${s.reps ?? 0}';
    String? weight(WorkoutSet s) {
      final w = s.weightKg;
      if (w == null || w == 0) return null;
      final text = '${Units.format(Units.kgToDisplay(w, settings.weightUnit))} $wu';
      return measure == MeasureType.weightReps ? text : '+$text';
    }

    final same = sets.every((s) => count(s) == count(sets.first) && weight(s) == weight(sets.first));
    final String text;
    if (same) {
      final w = weight(sets.first);
      text = '${sets.length} × ${count(sets.first)}${w == null ? '' : ' · $w'}';
    } else {
      text = [
        for (final s in sets) weight(s) == null ? count(s) : '${weight(s)} × ${count(s)}',
      ].join(', ');
    }
    final day = DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag())
        .format(date.toLocal());
    return l.workoutLastTime(day, text);
  }

  List<Widget> _sets(BuildContext context, AppLocalizations l, WidgetRef ref) {
    final measure = detail.exercise.measureType;
    final theme = Theme.of(context);
    final wu = Units.weightLabel(settings.weightUnit);
    final weightLabel = measure == MeasureType.weightReps ? wu : '+$wu';
    final countLabel = measure == MeasureType.holdTime ? l.workoutSeconds : l.workoutReps;
    final header = theme.textTheme.labelMedium;

    var workingNumber = 0;
    // En una superserie se descansa al completar la ronda.
    final restS = superset == null ? detail.restS : superset!.restS;
    final restEntryId = superset?.last.id ?? detail.id;
    // El esfuerzo se pregunta solo en la última serie marcada.
    WorkoutSet? lastDone;
    for (final s in detail.sets) {
      final at = s.completedAt;
      if (at != null && (lastDone == null || !at.isBefore(lastDone.completedAt!))) lastDone = s;
    }
    return [
      Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Row(
          children: [
            SizedBox(width: 44, child: Text(l.workoutSet, style: header)),
            Expanded(flex: 3, child: Text(l.workoutPrevious, style: header)),
            // "kg ▾": anotar este ejercicio en kg o lb.
            Expanded(
              flex: 3,
              child: active
                  ? _weightMenu(context, l, ref, weightLabel, header)
                  : Text(weightLabel, style: header, textAlign: TextAlign.center),
            ),
            // "Reps ▾": restablecer lo de la rutina o limpiar las casillas.
            Expanded(
              flex: 3,
              child: active && detail.sets.isNotEmpty
                  ? _countMenu(context, l, ref, countLabel, header)
                  : Text(countLabel, style: header, textAlign: TextAlign.center),
            ),
            if (active) const SizedBox(width: 48),
          ],
        ),
      ),
      for (var i = 0; i < detail.sets.length; i++)
        _SetRow(
          key: ValueKey(detail.sets[i].id),
          set: detail.sets[i],
          label: detail.sets[i].isWarmup ? l.workoutWarmupShort : '${++workingNumber}',
          previous: i < detail.previousSets.length ? detail.previousSets[i] : null,
          measure: measure,
          settings: settings,
          active: active,
          restS: superset == null ? restS : superset!.restAfter(detail.sets[i].id),
          lastDone: lastDone?.id == detail.sets[i].id,
        ),
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          TextButton.icon(
            key: Key('log.addSet.${detail.exercise.builtinKey ?? detail.exercise.id}'),
            onPressed: () => ref.read(sessionRepositoryProvider).addSet(detail.id),
            icon: const Icon(Icons.add),
            label: Text(l.workoutAddSet),
          ),
          // Descanso a mano: se abre el selector con el tiempo configurado ya
          // elegido; se puede cambiar solo para esta vez y al confirmar empieza.
          if (active)
            TextButton.icon(
              key: Key('log.rest.${detail.exercise.builtinKey ?? detail.exercise.id}'),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                // La casilla empieza desmarcada: confirmar descansa ya; marcarla
                // deja el tiempo como descanso automático de cada serie.
                final c = await pickRestChoice(context, current: restS, afterSet: false);
                if (c == null || c.seconds <= 0) return;
                final repo = ref.read(sessionRepositoryProvider);
                if (c.afterSet) {
                  // Queda como descanso automático de este ejercicio.
                  await repo.setEntryRest(restEntryId, c.seconds);
                  messenger
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(l.restAutoSet(formatRest(c.seconds)))));
                  return;
                }
                ref.read(restTimerProvider.notifier).start(c.seconds);
              },
              icon: const Icon(Icons.timer_outlined),
              label: Text(restS == null
                  ? l.workoutRestNow
                  : l.workoutRestStart(formatRest(restS))),
            ),
        ],
      ),
    ];
  }

  /// Encabezado "kg ▾": anotar en kg o en lb (se recuerda por ejercicio) o
  /// corregir lo escrito si estaba en la otra unidad. La base guarda kg.
  Widget _weightMenu(BuildContext context, AppLocalizations l, WidgetRef ref, String label, TextStyle? style) {
    final unit = settings.weightUnit;
    final other = unit == WeightUnit.kg ? WeightUnit.lb : WeightUnit.kg;
    final key = detail.exercise.builtinKey ?? detail.exercise.id;
    final hasWeights = detail.sets.any((s) => s.weightKg != null && s.weightKg! > 0);
    return PopupMenuButton<String>(
      key: Key('log.unitMenu.$key'),
      tooltip: l.weightUnitMenu,
      onOpened: () => FocusManager.instance.primaryFocus?.unfocus(),
      onSelected: (a) async {
        final catalog = ref.read(catalogRepositoryProvider);
        if (a == 'kg' || a == 'lb') {
          await catalog.setWeightUnit(detail.exercise.id, WeightUnit.values.byName(a));
          return;
        }
        // Las cifras se quedan, cambia su unidad: 45 "kg" que eran 45 lb.
        final messenger = ScaffoldMessenger.of(context);
        final repo = ref.read(sessionRepositoryProvider);
        final factor = Units.displayToKg(1, other) / Units.displayToKg(1, unit);
        final original = detail.exercise.weightUnit;
        final before = await repo.rescaleWeights(detail.id, factor);
        await catalog.setWeightUnit(detail.exercise.id, other);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text(l.weightUnitFixed(Units.weightLabel(other))),
            duration: const Duration(seconds: 5),
            persist: false,
            action: SnackBarAction(
              label: l.undo,
              onPressed: () async {
                await repo.restoreSets(before);
                await catalog.setWeightUnit(detail.exercise.id, original);
              },
            ),
          ));
      },
      itemBuilder: (_) => [
        for (final u in WeightUnit.values)
          PopupMenuItem(
            key: Key('log.unit.${u.name}.$key'),
            value: u.name,
            child: _menuRow(Icons.scale_outlined, l.weightUnitUse(Units.weightLabel(u)), checked: u == unit),
          ),
        if (hasWeights)
          PopupMenuItem(
            key: Key('log.unitFix.$key'),
            value: 'fix',
            child: _menuRow(Icons.swap_horiz, l.weightUnitFix(Units.weightLabel(other))),
          ),
      ],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(child: Text(label, style: style, overflow: TextOverflow.ellipsis)),
          const Icon(Icons.arrow_drop_down, size: 20),
        ],
      ),
    );
  }

  /// Encabezado "Reps ▾" con Restablecer (si la rutina define repeticiones
  /// o segundos) y Limpiar. Ambos se pueden deshacer.
  Widget _countMenu(BuildContext context, AppLocalizations l, WidgetRef ref, String label, TextStyle? style) {
    final hold = detail.exercise.measureType == MeasureType.holdTime;
    final t = detail.target;
    final targetReps = hold ? null : (t?.targetRepsMin ?? t?.targetRepsMax);
    final targetHold = hold ? t?.targetHoldS : null;
    final canReset = targetReps != null || targetHold != null;
    final key = detail.exercise.builtinKey ?? detail.exercise.id;
    return PopupMenuButton<String>(
      key: Key('log.countMenu.$key'),
      tooltip: l.workoutCountMenu,
      onOpened: () => FocusManager.instance.primaryFocus?.unfocus(),
      onSelected: (a) async {
        final repo = ref.read(sessionRepositoryProvider);
        final messenger = ScaffoldMessenger.of(context);
        final before = a == 'reset'
            ? await repo.resetCounts(detail.id, reps: targetReps, holdS: targetHold)
            : await repo.clearCounts(detail.id);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text(a == 'reset' ? l.workoutCountsReset : l.workoutCleared),
            // Se va sola a los 5 s aunque tenga "Deshacer".
            duration: const Duration(seconds: 5),
            persist: false,
            action: SnackBarAction(label: l.undo, onPressed: () => repo.restoreSets(before)),
          ));
      },
      itemBuilder: (_) => [
        if (canReset)
          PopupMenuItem(
            key: Key('log.reset.$key'),
            value: 'reset',
            child: _menuRow(Icons.restart_alt, l.workoutResetCounts),
          ),
        PopupMenuItem(
          key: Key('log.clear.$key'),
          value: 'clear',
          child: _menuRow(Icons.backspace_outlined, l.workoutClear),
        ),
      ],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(child: Text(label, style: style, overflow: TextOverflow.ellipsis)),
          const Icon(Icons.arrow_drop_down, size: 20),
        ],
      ),
    );
  }

  List<Widget> _segments(BuildContext context, AppLocalizations l, SessionRepository repo) {
    return [
      for (var i = 0; i < detail.segments.length; i++)
        ListTile(
          dense: true,
          contentPadding: const EdgeInsets.only(right: 4),
          leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
          title: Text([
            formatDistance(detail.segments[i].distanceM, settings),
            if (detail.segments[i].durationS case final t?) formatClock(t),
          ].join(' · ')),
          subtitle: Text(switch (detail.segments[i].durationS) {
            final t? => '${l.workoutPace} ${formatPace(detail.segments[i].distanceM, t, settings.distanceUnit)}',
            null => l.workoutNoTime,
          }),
          onTap: () async {
            final r = await showSegmentDialog(context, settings, detail.segments[i]);
            if (r != null) {
              await repo.updateSegment(detail.segments[i].id,
                  distanceM: r.distanceM, durationS: r.durationS);
            }
          },
          trailing: IconButton(
            tooltip: l.delete,
            icon: const Icon(Icons.close),
            onPressed: () => repo.deleteSegment(detail.segments[i].id),
          ),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          key: Key('log.addSegment.${detail.exercise.builtinKey ?? detail.exercise.id}'),
          onPressed: () async {
            final last = detail.segments.isEmpty ? null : detail.segments.last;
            final r = await showSegmentDialog(context, settings, null,
                initialDistanceM: last?.distanceM ?? detail.target?.targetDistanceM,
                initialDurationS: last?.durationS ?? detail.target?.targetDurationS);
            if (r != null) {
              await repo.addSegment(detail.id, distanceM: r.distanceM, durationS: r.durationS);
            }
          },
          icon: const Icon(Icons.add),
          label: Text(l.workoutAddSegment),
        ),
      ),
    ];
  }
}

/// Fila editable de una serie. Cada cambio se guarda al instante.
class _SetRow extends ConsumerStatefulWidget {
  const _SetRow({
    super.key,
    required this.set,
    required this.label,
    required this.previous,
    required this.measure,
    required this.settings,
    required this.active,
    required this.restS,
    this.lastDone = false,
  });

  final WorkoutSet set;
  final String label;
  final WorkoutSet? previous;
  final MeasureType measure;
  final AppSetting settings;
  final bool active;
  final int? restS;

  /// Es la última serie marcada como hecha del ejercicio.
  final bool lastDone;

  @override
  ConsumerState<_SetRow> createState() => _SetRowState();
}

class _SetRowState extends ConsumerState<_SetRow> {
  final _weight = TextEditingController();
  final _count = TextEditingController();
  final _weightFocus = FocusNode();
  final _countFocus = FocusNode();

  /// Pregunta de esfuerzo: al marcar la serie, o abierta desde el menú.
  bool _justDone = false;
  bool _rirOpen = false;

  /// En series de repeticiones, si se activó en Ajustes.
  bool get _usesRir => widget.settings.rirEnabled && !_hold;

  bool get _hold => widget.measure == MeasureType.holdTime;
  int? get _countValue => _hold ? widget.set.holdS : widget.set.reps;

  @override
  void initState() {
    super.initState();
    _syncFromDb(force: true);
  }

  @override
  void didUpdateWidget(_SetRow old) {
    super.didUpdateWidget(old);
    _syncFromDb();
  }

  /// Refleja en los campos lo guardado (ej. un peso propagado desde otra
  /// serie), sin pisar lo que la persona está escribiendo.
  void _syncFromDb({bool force = false}) {
    final kg = widget.set.weightKg;
    final shown = Units.parse(_weight.text);
    final dbShown = kg == null ? null : Units.kgToDisplay(kg, widget.settings.weightUnit);
    if (force || (!_weightFocus.hasFocus && !_near(shown, dbShown))) {
      _weight.text = dbShown == null ? '' : Units.format(dbShown);
    }
    if (force || (!_countFocus.hasFocus && Units.parse(_count.text)?.round() != _countValue)) {
      _count.text = _countValue?.toString() ?? '';
    }
  }

  static bool _near(double? a, double? b) =>
      (a == null && b == null) || (a != null && b != null && (a - b).abs() < 0.001);

  @override
  void dispose() {
    _weight.dispose();
    _count.dispose();
    _weightFocus.dispose();
    _countFocus.dispose();
    super.dispose();
  }

  String _previousText() {
    final p = widget.previous;
    if (p == null) return '–';
    final count = _hold ? (p.holdS == null ? null : '${p.holdS} s') : p.reps?.toString();
    final w = p.weightKg;
    if (w == null || w == 0) return count ?? '–';
    final ws = Units.format(Units.kgToDisplay(w, widget.settings.weightUnit));
    final prefix = widget.measure == MeasureType.weightReps ? '' : '+';
    return count == null ? '$prefix$ws' : '$prefix$ws × $count';
  }

  Future<void> _toggleDone() async {
    final repo = ref.read(sessionRepositoryProvider);
    final done = !widget.set.completed;
    if (done) {
      // Campos vacíos: tomar lo de la vez anterior.
      final p = widget.previous;
      if (_countValue == null && p != null) {
        await (_hold ? repo.setHold(widget.set.id, p.holdS) : repo.setReps(widget.set.id, p.reps));
      }
      if (widget.set.weightKg == null && p?.weightKg != null) {
        await repo.setWeight(widget.set.id, p!.weightKg, propagate: false);
      }
      HapticFeedback.lightImpact();
      // Solo con un descanso configurado para este ejercicio.
      final rest = widget.restS;
      if (rest != null && rest > 0) ref.read(restTimerProvider.notifier).start(rest);
    }
    setState(() {
      _justDone = done && _usesRir && !widget.set.isWarmup && effectiveRir(widget.set) == null;
      _rirOpen = false;
    });
    await repo.setCompleted(widget.set.id, done);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final repo = ref.read(sessionRepositoryProvider);
    final done = widget.active && widget.set.completed;
    final id = widget.set.id;

    Widget field(TextEditingController c, FocusNode f, bool decimal, ValueChanged<String> onChanged,
            String key) =>
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: TextField(
            key: Key(key),
            controller: c,
            focusNode: f,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.numberWithOptions(decimal: decimal),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(decimal ? r'[0-9.,]' : r'[0-9]')),
            ],
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              border: OutlineInputBorder(),
            ),
            onChanged: onChanged,
          ),
        );

    // Al fallo: la fila va en rojo, también si ya está marcada como hecha.
    final failure = widget.set.isFailure;
    final failureColor = theme.colorScheme.brightness == Brightness.dark
        ? const Color(0xFF7F1D1D)
        : const Color(0xFFFFCDD2);
    final rir = _usesRir ? effectiveRir(widget.set) : null;
    final row = Container(
      key: failure ? Key('set.row.failure.$id') : null,
      color: failure
          ? failureColor
          : done
              ? doneRowColor(theme.colorScheme)
              : null,
      padding: const EdgeInsets.only(right: 8, top: 2, bottom: 2),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: PopupMenuButton<String>(
              tooltip: l.workoutSet,
              onSelected: (a) {
                if (a == 'warmup') repo.setWarmup(id, !widget.set.isWarmup);
                if (a == 'failure') repo.setFailure(id, !widget.set.isFailure);
                if (a == 'rir') setState(() => _rirOpen = true);
                if (a == 'delete') repo.deleteSet(id);
              },
              itemBuilder: (_) => [
                // Todas con icono a la izquierda (quedan alineadas); la marca
                // ✓ a la derecha indica la opción activa.
                PopupMenuItem(
                  key: Key('set.warmup.$id'),
                  value: 'warmup',
                  child: _menuRow(Icons.whatshot_outlined, l.workoutWarmup, checked: widget.set.isWarmup),
                ),
                PopupMenuItem(
                  key: Key('set.failure.$id'),
                  value: 'failure',
                  child: _menuRow(Icons.local_fire_department, l.workoutFailure,
                      checked: widget.set.isFailure, color: const Color(0xFFD32F2F)),
                ),
                if (_usesRir)
                  PopupMenuItem(
                    key: Key('set.rir.$id'),
                    value: 'rir',
                    child: _menuRow(Icons.speed, l.rirMenu),
                  ),
                PopupMenuItem(
                  key: Key('set.delete.$id'),
                  value: 'delete',
                  child: _menuRow(Icons.delete_outline, l.workoutDeleteSet),
                ),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    Text(
                      widget.label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: failure
                            ? const Color(0xFFD32F2F)
                            : widget.set.isWarmup
                                ? theme.colorScheme.tertiary
                                : null,
                      ),
                    ),
                    if (rir != null)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(l.rirValue(rirLabel(rir)),
                            key: Key('set.rirValue.$id'), style: theme.textTheme.labelSmall),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(_previousText(), style: theme.textTheme.bodySmall, overflow: TextOverflow.ellipsis),
          ),
          Expanded(
            flex: 3,
            child: field(_weight, _weightFocus, true, (t) {
              final v = Units.parse(t);
              repo.setWeight(id, v == null ? null : Units.displayToKg(v, widget.settings.weightUnit));
            }, 'set.weight.$id'),
          ),
          Expanded(
            flex: 3,
            child: field(_count, _countFocus, false, (t) {
              final v = parseIntOrNull(t);
              _hold ? repo.setHold(id, v) : repo.setReps(id, v);
            }, 'set.count.$id'),
          ),
          if (widget.active)
            IconButton(
              key: Key('set.done.$id'),
              tooltip: l.workoutSet,
              isSelected: widget.set.completed,
              icon: const Icon(Icons.check_circle_outline),
              selectedIcon: Icon(Icons.check_circle,
                  color: failure ? const Color(0xFFD32F2F) : theme.colorScheme.primary),
              onPressed: _toggleDone,
            ),
        ],
      ),
    );
    final ask = _usesRir && (_rirOpen || (_justDone && widget.lastDone && rir == null));
    if (!ask) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row,
        Padding(
          padding: const EdgeInsets.fromLTRB(44, 4, 8, 6),
          child: Wrap(
            spacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // En su propia línea: los cinco botones quedan juntos debajo.
              SizedBox(width: double.infinity, child: Text(l.rirQuestion, style: theme.textTheme.bodySmall)),
              for (var n = 0; n <= 4; n++)
                ChoiceChip(
                  key: Key('set.rir.$n.$id'),
                  label: Text(rirLabel(n)),
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  selected: rir == n,
                  onSelected: (_) {
                    setState(() => _justDone = _rirOpen = false);
                    // Tocar el que ya estaba lo quita.
                    repo.setRir(id, rir == n ? null : n);
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}

int? parseIntOrNull(String t) => Units.parse(t)?.round();

/// Diálogo para un tramo de running o ciclismo. El tiempo es opcional.
Future<({double distanceM, int? durationS})?> showSegmentDialog(
  BuildContext context,
  AppSetting settings,
  CardioSegment? segment, {
  double? initialDistanceM,
  int? initialDurationS,
}) {
  final l = AppLocalizations.of(context);
  final formKey = GlobalKey<FormState>();
  final dist = segment?.distanceM ?? initialDistanceM;
  final dur = segment?.durationS ?? initialDurationS;
  final distance = TextEditingController(
      text: dist == null ? '' : Units.format(Units.metersToDisplay(dist, settings.distanceUnit)));
  final time = TextEditingController(text: dur == null ? '' : formatClock(dur));
  return showDialog<({double distanceM, int? durationS})>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.workoutSegment),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('segment.distance'),
              controller: distance,
              autofocus: true,
              decoration:
                  InputDecoration(labelText: l.workoutDistance(Units.distanceLabel(settings.distanceUnit))),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                final n = Units.parse(v ?? '');
                return n == null || n <= 0 ? l.invalidNumber : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('segment.time'),
              controller: time,
              decoration: InputDecoration(labelText: l.workoutTimeOptional, helperText: l.workoutTimeOptionalHint),
              keyboardType: TextInputType.datetime,
              validator: (v) {
                if ((v ?? '').trim().isEmpty) return null;
                final s = parseClock(v!);
                return s == null || s <= 0 ? l.workoutInvalidTime : null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          key: const Key('segment.save'),
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            Navigator.pop(context, (
              distanceM: Units.displayToMeters(Units.parse(distance.text)!, settings.distanceUnit),
              durationS: time.text.trim().isEmpty ? null : parseClock(time.text),
            ));
          },
          child: Text(l.save),
        ),
      ],
    ),
  );
}
