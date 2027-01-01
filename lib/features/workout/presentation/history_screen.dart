import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/widgets/discipline_icon.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../routines/data/routine_repository.dart';
import '../data/session_repository.dart';
import 'workout_screen.dart' show ensureRoutineHasExercises;
import 'workout_format.dart';

/// Historial de sesiones terminadas, por mes. Desde aquí se abren para
/// editarlas y se registran entrenamientos pasados.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(AppLocalizations.of(context).historyTitle)),
        body: const HistoryView(),
      );
}

/// Lista de entrenamientos por mes, con el botón para registrar uno pasado.
/// Se usa en su pantalla y en la pestaña Historial de Progreso.
class HistoryView extends ConsumerWidget {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final history = ref.watch(historyProvider).value;
    final settings = ref.watch(settingsProvider).value;
    final ml = MaterialLocalizations.of(context);

    Widget body;
    if (history == null || settings == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (history.isEmpty) {
      body = Center(child: Text(l.historyEmpty));
    } else {
      final children = <Widget>[];
      String? month;
      for (final s in history) {
        final m = ml.formatMonthYear(s.session.startedAt.toLocal());
        if (m != month) {
          month = m;
          children.add(Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(m,
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: Theme.of(context).colorScheme.primary)),
          ));
        }
        children.add(ListTile(
          leading: DisciplineIcon(s.discipline),
          title: Text(sessionTitle(l, s.session, s.routineName)),
          subtitle: Text('${formatSessionDate(context, s.session.startedAt)}\n'
              '${sessionSummaryLine(l, s, settings)}'),
          isThreeLine: true,
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(Routes.session(s.session.id)),
        ));
      }
      body = ListView(
        padding: const EdgeInsets.only(bottom: 88),
        children: [
          for (final c in children)
            Center(
              child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: c),
            ),
        ],
      );
    }

    return Stack(
      children: [
        Positioned.fill(child: body),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            key: const Key('history.logPast'),
            heroTag: null,
            onPressed: () => _logPast(context, ref),
            icon: const Icon(Icons.edit_calendar),
            label: Text(l.workoutLogPast),
          ),
        ),
      ],
    );
  }

  Future<void> _logPast(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(now));
    if (time == null || !context.mounted) return;

    final routines = await ref.read(routinesProvider.future);
    if (!context.mounted) return;
    // '' = entrenamiento libre.
    final routineId = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.5,
        builder: (context, controller) => ListView(
          controller: controller,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(l.workoutLogPastRoutine, style: Theme.of(context).textTheme.titleMedium),
            ),
            ListTile(
              leading: const Icon(Icons.add),
              title: Text(l.workoutFree),
              onTap: () => Navigator.pop(context, ''),
            ),
            for (final r in routines)
              ListTile(
                leading: DisciplineIcon(r.discipline),
                title: Text(r.routine.name),
                onTap: () => Navigator.pop(context, r.id),
              ),
          ],
        ),
      ),
    );
    if (routineId == null || !context.mounted) return;
    if (routineId.isNotEmpty && !await ensureRoutineHasExercises(context, ref, routineId)) return;
    final id = await ref.read(sessionRepositoryProvider).startSession(
          routineId: routineId.isEmpty ? null : routineId,
          startedAt: DateTime(date.year, date.month, date.day, time.hour, time.minute),
          finished: true,
        );
    if (context.mounted) context.push(Routes.session(id));
  }
}
