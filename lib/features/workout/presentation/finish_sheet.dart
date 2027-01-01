import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/feedback.dart' show clockProvider;
import '../../../core/units.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../data/session_repository.dart';
import 'active_workout.dart';
import 'workout_format.dart';

/// Lo que se decidió en la ventana de terminar un entrenamiento.
class FinishChoice {
  const FinishChoice.save({required this.keepUnmarked, required this.notes, this.distanceM, this.durationS})
      : cancelled = false;
  const FinishChoice.cancelWorkout()
      : cancelled = true,
        keepUnmarked = false,
        notes = '',
        distanceM = null,
        durationS = null;

  /// Cancelar el entrenamiento: no se guarda nada (ya se confirmó).
  final bool cancelled;

  /// Guardar también las series sin marcar, como hechas.
  final bool keepUnmarked;
  final String notes;

  /// Recorrido confirmado, si el entrenamiento tiene uno.
  final double? distanceM;
  final int? durationS;
}

/// Series (de fuerza y de natación) marcadas y totales de un entrenamiento.
({int done, int total}) countSets(SessionDetail d) {
  final marks = [
    for (final e in d.exercises) ...[
      for (final s in e.sets) s.completed,
      for (final s in e.swims) s.completed,
    ],
  ];
  return (done: marks.where((m) => m).length, total: marks.length);
}

/// El único ejercicio de distancia y tiempo del entrenamiento, si hay uno: al
/// terminar se confirma su recorrido.
SessionExerciseDetail? routeOf(SessionDetail d) {
  final cardio = [
    for (final e in d.exercises)
      if (e.exercise.measureType == MeasureType.distanceTime) e,
  ];
  return cardio.length == 1 ? cardio.single : null;
}

/// Pregunta cómo terminar el entrenamiento. Devuelve null si se sigue
/// entrenando.
Future<FinishChoice?> showFinishSheet(BuildContext context, SessionDetail detail) =>
    showModalBottomSheet<FinishChoice>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _FinishSheet(detail: detail),
    );

class _FinishSheet extends ConsumerStatefulWidget {
  const _FinishSheet({required this.detail});
  final SessionDetail detail;

  @override
  ConsumerState<_FinishSheet> createState() => _FinishSheetState();
}

class _FinishSheetState extends ConsumerState<_FinishSheet> {
  final _routeKey = GlobalKey<FormState>();
  late final AppSetting? _settings = ref.read(settingsProvider).value;
  late final int _elapsedS =
      ref.read(clockProvider)().difference(widget.detail.session.startedAt.toLocal()).inSeconds;

  // Carrera, ciclismo…: se confirma el recorrido (distancia y tiempo real),
  // porque el reloj del entrenamiento sigue corriendo hasta terminar.
  late final SessionExerciseDetail? _route = _settings == null ? null : routeOf(widget.detail);
  late final List<CardioSegment> _segments = _route?.segments ?? const [];

  late final _notes = TextEditingController(text: widget.detail.session.notes);
  late final _distance = TextEditingController(
      text: _segments.isEmpty
          ? ''
          : Units.format(Units.metersToDisplay(
              _segments.fold(0.0, (a, s) => a + s.distanceM), _settings!.distanceUnit)));
  late final _time = TextEditingController(
      text: formatClock(_segments.isNotEmpty && _segments.every((s) => s.durationS != null)
          ? _segments.fold<int>(0, (a, s) => a + s.durationS!)
          : _elapsedS));

  @override
  void dispose() {
    _notes.dispose();
    _distance.dispose();
    _time.dispose();
    super.dispose();
  }

  void _save({required bool keepUnmarked}) {
    if (_route != null && !_routeKey.currentState!.validate()) return;
    final d = _route == null ? null : Units.parse(_distance.text);
    Navigator.pop(
      context,
      FinishChoice.save(
        keepUnmarked: keepUnmarked,
        notes: _notes.text,
        distanceM: _route == null
            ? null
            : d == null
                ? 0
                : Units.displayToMeters(d, _settings!.distanceUnit),
        durationS: _route == null ? null : parseClock(_time.text),
      ),
    );
  }

  Future<void> _cancelWorkout() async {
    final ok = await confirmDiscardWorkout(context, ref, widget.detail);
    if (ok && mounted) Navigator.pop(context, const FinishChoice.cancelWorkout());
  }

  /// «Curl femoral (2), Peso muerto (3)».
  String _pending(String lang) {
    final names = ref.read(catalogNamesProvider);
    return [
      for (final e in widget.detail.exercises)
        if (e.sets.where((s) => !s.completed).length + e.swims.where((s) => !s.completed).length case final n
            when n > 0)
          '${names.exercise(e.exercise, lang)} ($n)',
    ].join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final (:done, :total) = countSets(widget.detail);
    final pending = total - done;
    // Hay algo hecho que vale la pena guardar solo: series marcadas o tramos.
    final hasRoute = widget.detail.exercises.any((e) => e.segments.isNotEmpty) || _route != null;

    final title = total == 0
        ? l.workoutFinishTitle
        : pending == 0
            ? l.finishAllDone
            : done == 0
                ? l.finishNoneDone
                : l.finishSomeDone(done, total);

    return SingleChildScrollView(
      key: const Key('finish.sheet'),
      padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(title, style: theme.textTheme.titleLarge)),
          const SizedBox(height: 4),
          Text(
            [formatMinutes(_elapsedS), if (pending > 0) l.finishUnmarked(pending)].join(' · '),
            style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          if (total > 0) ...[
            const SizedBox(height: 10),
            ExcludeSemantics(
              child: LinearProgressIndicator(
                value: done / total,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
          if (pending > 0 && done > 0) ...[
            const SizedBox(height: 8),
            Text(
              l.finishPending(_pending(Localizations.localeOf(context).languageCode)),
              key: const Key('finish.pending'),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
          if (_route != null) ...[
            const SizedBox(height: 16),
            Text(l.routeConfirmTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(l.routeConfirmHint, style: theme.textTheme.bodySmall),
            Form(
              key: _routeKey,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('route.distance'),
                      controller: _distance,
                      enabled: _segments.length <= 1,
                      decoration: InputDecoration(
                          labelText: l.workoutDistance(Units.distanceLabel(_settings!.distanceUnit))),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        if ((v ?? '').trim().isEmpty) return null;
                        final n = Units.parse(v!);
                        return n == null || n < 0 ? l.invalidNumber : null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      key: const Key('route.time'),
                      controller: _time,
                      decoration: InputDecoration(labelText: l.workoutTime),
                      keyboardType: TextInputType.datetime,
                      validator: (v) {
                        final s = parseClock(v ?? '');
                        return s == null || s <= 0 ? l.workoutInvalidTime : null;
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          TextField(
            key: const Key('finish.notes'),
            controller: _notes,
            decoration: InputDecoration(labelText: l.finishNotes),
            maxLines: 3,
            minLines: 1,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 16),
          if (pending == 0) ...[
            FilledButton(
              key: const Key('finish.confirm'),
              onPressed: () => _save(keepUnmarked: false),
              child: Text(l.finishSave),
            ),
            const SizedBox(height: 4),
            TextButton(
              key: const Key('finish.continue'),
              onPressed: () => Navigator.pop(context),
              child: Text(l.finishContinue),
            ),
          ] else ...[
            // Se resalta guardar solo lo marcado: nunca da por hecha una serie
            // que no se hizo. Sin nada hecho no se resalta ninguna opción.
            if (done > 0 || hasRoute)
              _Option(
                key: const Key('finish.drop'),
                icon: Icons.check,
                title: l.finishOnlyDone,
                subtitle: done > 0 ? l.finishOnlyDoneHint(done, pending) : l.finishOnlyRouteHint(pending),
                highlighted: true,
                onTap: () => _save(keepUnmarked: false),
              ),
            _Option(
              key: const Key('finish.keep'),
              icon: Icons.done_all,
              title: done > 0 || hasRoute ? l.finishAllForgot : l.finishNoneForgot,
              subtitle: l.finishForgotHint(total),
              onTap: () => _save(keepUnmarked: true),
            ),
            _Option(
              key: const Key('finish.continue'),
              icon: Icons.arrow_back,
              title: l.finishContinue,
              subtitle: l.finishContinueHint,
              onTap: () => Navigator.pop(context),
            ),
          ],
          const Divider(height: 24),
          TextButton(
            key: const Key('finish.cancelWorkout'),
            style: TextButton.styleFrom(foregroundColor: cs.error),
            onPressed: _cancelWorkout,
            child: Text(l.workoutDiscard),
          ),
        ],
      ),
    );
  }
}

/// Opción con su consecuencia escrita debajo.
class _Option extends StatelessWidget {
  const _Option({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlighted = false,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = highlighted ? cs.onPrimaryContainer : cs.onSurface;
    return Semantics(
      button: true,
      child: Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 10),
        color: highlighted ? cs.primaryContainer : Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: highlighted ? cs.primary : cs.outlineVariant, width: highlighted ? 2 : 1),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: theme.textTheme.titleSmall?.copyWith(color: color, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: color)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
