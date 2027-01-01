import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/supersets.dart';
import '../../../core/units.dart';
import '../../../core/feedback.dart' show clockProvider;
import '../../../core/widgets/keep_screen_on.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../routines/data/routine_repository.dart';
import '../data/session_repository.dart';
import '../domain/superset_view.dart';
import 'active_workout.dart';
import 'exercise_log_card.dart';
import 'finish_sheet.dart';
import 'rest_timer.dart';
import 'workout_format.dart';

/// Empieza un entrenamiento (con rutina o libre) y abre su pantalla. Si ya
/// hay uno en curso, pregunta si continuarlo o descartarlo.
Future<void> startWorkout(BuildContext context, WidgetRef ref, {String? routineId}) async {
  final l = AppLocalizations.of(context);
  final repo = ref.read(sessionRepositoryProvider);
  if (routineId != null && !await ensureRoutineHasExercises(context, ref, routineId)) return;
  if (!context.mounted) return;
  final active = await repo.getActiveSession();
  if (!context.mounted) return;
  if (active != null) {
    final choice = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.workoutActiveTitle),
        content: Text(l.workoutActiveExists),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(context, 'discard'),
            child: Text(l.workoutDiscardAndStart),
          ),
          FilledButton(onPressed: () => Navigator.pop(context, 'continue'), child: Text(l.workoutContinue)),
        ],
      ),
    );
    if (choice == null || !context.mounted) return;
    if (choice == 'continue') {
      context.push(Routes.session(active.id));
      return;
    }
    await repo.deleteSession(active.id);
    ref.read(restTimerProvider.notifier).stop();
  }
  final id = await repo.startSession(routineId: routineId);
  if (context.mounted) context.push(Routes.session(id));
}

/// Una rutina sin ejercicios no se puede empezar: avisa y ofrece editarla.
/// Devuelve true si tiene al menos un ejercicio.
Future<bool> ensureRoutineHasExercises(BuildContext context, WidgetRef ref, String routineId) async {
  final routine = await ref.read(routineRepositoryProvider).getRoutine(routineId);
  if (routine == null || routine.items.isNotEmpty) return routine != null;
  if (!context.mounted) return false;
  final l = AppLocalizations.of(context);
  final edit = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('routineEmpty.dialog'),
      title: Text(routine.routine.name),
      content: Text(l.routineEmptyCannotStart),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
        FilledButton(
          key: const Key('routineEmpty.edit'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.routineAddExercises),
        ),
      ],
    ),
  );
  if (edit == true && context.mounted) context.push(Routes.routine(routineId));
  return false;
}

/// Registro de una sesión, serie por serie. Sirve para la sesión en curso y
/// para editar sesiones pasadas. Todo se guarda al instante.
class WorkoutScreen extends ConsumerWidget {
  const WorkoutScreen({super.key, required this.sessionId});
  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final detailAsync = ref.watch(sessionDetailProvider(sessionId));
    final settings = ref.watch(settingsProvider).value;
    final names = ref.watch(catalogNamesProvider);
    final lang = Localizations.localeOf(context).languageCode;
    final detail = detailAsync.value;

    if (detail == null || settings == null) {
      // Cargando, o la sesión se acaba de borrar y la pantalla se está cerrando.
      return Scaffold(
        appBar: AppBar(),
        body: detailAsync.isLoading ? const Center(child: CircularProgressIndicator()) : null,
      );
    }
    final active = detail.isActive;
    final supersets = supersetViews(detail.exercises);
    final repo = ref.read(sessionRepositoryProvider);

    final scaffold = Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(sessionTitle(l, detail.session, detail.routineName)),
            DefaultTextStyle.merge(
              style: Theme.of(context).textTheme.bodySmall,
              child: active
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _Elapsed(since: detail.session.startedAt),
                        Flexible(
                          child: Text(' · ${sessionTotalsText(l, detail, settings)}',
                              key: const Key('workout.totals'), overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    )
                  : Text(
                      [
                        formatSessionDate(context, detail.session.startedAt),
                        if (detail.session.endedAt != null)
                          l.workoutDuration(formatClock(
                              detail.session.endedAt!.difference(detail.session.startedAt).inSeconds)),
                        sessionTotalsText(l, detail, settings),
                      ].join(' · '),
                      key: const Key('workout.duration'),
                    ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            key: const Key('workout.menu'),
            onSelected: (a) async {
              switch (a) {
                case 'time':
                  await _editTime(context, ref, detail);
                case 'notes':
                  await _editNotes(context, ref, detail);
                case 'delete':
                  await _delete(context, ref, detail, active);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'time', child: Text(l.workoutDateTime)),
              if (!active) PopupMenuItem(value: 'notes', child: Text(l.notes)),
              PopupMenuItem(value: 'delete', child: Text(active ? l.workoutDiscard : l.workoutDelete)),
            ],
          ),
        ],
      ),
      bottomNavigationBar: active ? const RestBanner() : null,
      // "Terminar" flota abajo a la derecha para no tapar el título, el
      // tiempo ni los totales.
      floatingActionButton: active
          ? FloatingActionButton.extended(
              key: const Key('workout.finish'),
              onPressed: () => _finish(context, ref, detail),
              icon: const Icon(Icons.flag),
              label: Text(l.workoutFinish),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: Column(
        children: [
          if (active) const RestTopBar(),
          Expanded(
            child: ListView(
              // Espacio al final para que el botón flotante no tape nada.
              padding: EdgeInsets.fromLTRB(8, 8, 8, active ? 96 : 32),
              children: [
                if (detail.exercises.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(l.workoutEmpty, textAlign: TextAlign.center),
                  ),
                for (var i = 0; i < detail.exercises.length; i++)
                  Center(
                    key: ValueKey(detail.exercises[i].id),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: _SupersetFrame(
                        superset: supersets[i],
                        entryId: detail.exercises[i].id,
                        active: active,
                        child: ExerciseLogCard(
                          detail: detail.exercises[i],
                          name: names.exercise(detail.exercises[i].exercise, lang),
                          // Con la unidad de peso propia del ejercicio (kg o lb).
                          settings: Units.forExercise(settings, detail.exercises[i].exercise.weightUnit),
                          active: active,
                          isFirst: i == 0,
                          isLast: i == detail.exercises.length - 1,
                          superset: supersets[i],
                          canLinkNext: i + 1 < detail.exercises.length &&
                              canSuperset(detail.exercises[i].exercise.measureType) &&
                              canSuperset(detail.exercises[i + 1].exercise.measureType),
                        ),
                      ),
                    ),
                  ),
                if (!active && detail.session.notes != null)
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Card(
                        child: ListTile(
                          leading: const Icon(Icons.notes),
                          title: Text(detail.session.notes!),
                          onTap: () => _editNotes(context, ref, detail),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Center(
                  child: FilledButton.tonalIcon(
                    key: const Key('workout.addExercise'),
                    onPressed: () async {
                      final id = await context.push<String>(Routes.exercisePicker);
                      if (id != null) await repo.addExercise(sessionId, id);
                    },
                    icon: const Icon(Icons.add),
                    label: Text(l.workoutAddExercise),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    // Durante el entrenamiento la pantalla no se apaga.
    return active ? KeepScreenOn(child: scaffold) : scaffold;
  }

  Future<void> _finish(BuildContext context, WidgetRef ref, SessionDetail detail) async {
    final choice = await showFinishSheet(context, detail);
    if (choice == null || !context.mounted) return;
    if (choice.cancelled) return _remove(context, ref, active: true);
    final repo = ref.read(sessionRepositoryProvider);
    DateTime? endedAt;
    final route = routeOf(detail);
    if (choice.durationS case final seconds? when route != null) {
      await repo.confirmRoute(route.id, distanceM: choice.distanceM ?? 0, durationS: seconds);
      // Solo carrera: el entrenamiento dura lo que el recorrido.
      if (detail.exercises.every((e) => e.sets.isEmpty && e.swims.isEmpty)) {
        endedAt = detail.session.startedAt.add(Duration(seconds: seconds));
      }
    }
    await repo.finishSession(sessionId,
        keepUnmarked: choice.keepUnmarked, notes: choice.notes, endedAt: endedAt);
    ref.read(restTimerProvider.notifier).stop();
    if (!context.mounted) return;
    // En vez de volver sin más, el resumen del entrenamiento.
    context.pushReplacement(Routes.sessionSummary(sessionId));
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, SessionDetail detail, bool active) async {
    final l = AppLocalizations.of(context);
    final ok = active
        ? await confirmDiscardWorkout(context, ref, detail)
        : await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              content: Text(l.workoutDeleteConfirm),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
                FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.delete)),
              ],
            ),
          );
    if (ok != true || !context.mounted) return;
    await _remove(context, ref, active: active);
  }

  /// Sale de la pantalla y borra el entrenamiento, ya confirmado.
  Future<void> _remove(BuildContext context, WidgetRef ref, {required bool active}) async {
    final repo = ref.read(sessionRepositoryProvider);
    if (active) ref.read(restTimerProvider.notifier).stop();
    context.pop();
    await repo.deleteSession(sessionId);
  }

  Future<void> _editNotes(BuildContext context, WidgetRef ref, SessionDetail detail) async {
    final l = AppLocalizations.of(context);
    final c = TextEditingController(text: detail.session.notes);
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.notes),
        content: TextField(controller: c, autofocus: true, maxLines: 4, minLines: 1),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, c.text), child: Text(l.save)),
        ],
      ),
    );
    // No se libera aquí: el diálogo aún lo usa mientras se anima al cerrarse.
    if (text == null) return;
    await ref
        .read(sessionRepositoryProvider)
        .updateSession(sessionId, notes: Value(text.trim().isEmpty ? null : text.trim()));
  }

  /// Cambiar fecha y hora de inicio y, en sesiones terminadas, la duración.
  Future<void> _editTime(BuildContext context, WidgetRef ref, SessionDetail detail) async {
    final l = AppLocalizations.of(context);
    final start = detail.session.startedAt.toLocal();
    final date = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(start));
    if (time == null || !context.mounted) return;
    final newStart = DateTime(date.year, date.month, date.day, time.hour, time.minute);

    DateTime? newEnd;
    if (!detail.isActive) {
      final minutes = TextEditingController(
        text: '${detail.session.endedAt!.difference(detail.session.startedAt).inMinutes}',
      );
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l.workoutDurationMin),
          content: TextField(controller: minutes, autofocus: true, keyboardType: TextInputType.number),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.save)),
          ],
        ),
      );
      final m = parseIntOrNull(minutes.text);
      // No se libera aquí: el diálogo aún lo usa mientras se anima al cerrarse.
      if (ok != true) return;
      newEnd = newStart.add(Duration(minutes: m ?? 0));
    }
    await ref.read(sessionRepositoryProvider).updateSession(sessionId, startedAt: newStart, endedAt: newEnd);
  }
}

/// Tiempo transcurrido desde el inicio, actualizado cada segundo.
class _Elapsed extends ConsumerStatefulWidget {
  const _Elapsed({required this.since});
  final DateTime since;

  @override
  ConsumerState<_Elapsed> createState() => _ElapsedState();
}

class _ElapsedState extends ConsumerState<_Elapsed> {
  // Se crea al montar el widget. Antes era `late` y nunca se iniciaba,
  // así que el tiempo quedaba congelado.
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text(
        formatClock(ref.read(clockProvider)().difference(widget.since).inSeconds),
        key: const Key('workout.elapsed'),
      );
}

/// Barra a la izquierda que une las tarjetas de una superserie; la primera
/// lleva el título con la ronda y lo que sigue.
class _SupersetFrame extends StatelessWidget {
  const _SupersetFrame({required this.superset, required this.entryId, required this.active, required this.child});
  final SupersetView? superset;
  final String entryId;
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = superset;
    if (s == null) return child;
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final first = s.members.first.id == entryId;
    final next = s.next;
    final letter = supersetLetter(s.letter);
    final text = [
      l.supersetTitle(letter),
      if (active && s.rounds > 0)
        if (next == null) l.supersetDone else ...[
          l.supersetRound(next.round + 1, s.rounds),
          l.supersetNext(s.labelOf(next.member)),
        ],
    ].join(' · ');
    return Padding(
      padding: EdgeInsets.only(top: first ? 8 : 0, bottom: s.last.id == entryId ? 8 : 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: theme.colorScheme.primary, width: 4)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (first)
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                  child: Text(
                    text,
                    key: Key('superset.$letter'),
                    style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary),
                  ),
                ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
