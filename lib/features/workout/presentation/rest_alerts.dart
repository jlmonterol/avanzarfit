import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/feedback.dart';
import '../../../core/workout_notification.dart';
import '../../../l10n/app_localizations.dart';
import 'rest_timer.dart';

/// Avisos de fin de descanso que da Android mientras la app no está a la
/// vista: con la pantalla apagada el sistema duerme la app y sus propios
/// sonidos no llegarían.
class RestAlerts {
  /// Fin del descanso de Timer → Descanso, si hay uno en marcha.
  DateTime? timerRestEndsAt;

  final _bySystem = <DateTime>{};

  /// Si el aviso de ese descanso lo da (o ya lo dio) el sistema: la app no
  /// debe repetirlo.
  bool handledBySystem(DateTime endsAt) => _bySystem.contains(endsAt);

  /// Aviso del descanso de un entrenamiento y del de Timer.
  static const workoutSlot = 0, timerSlot = 1;
}

final restAlertsProvider = Provider<RestAlerts>((ref) => RestAlerts());

/// Si falta un permiso de Android para avisar a tiempo.
final restAlertsBlockedProvider =
    FutureProvider<bool>((ref) => ref.watch(workoutNotifierProvider).restAlertsBlocked());

/// Al salir de la app o apagar la pantalla con un descanso en marcha, deja
/// programado el aviso; al volver, lo quita y sigue avisando la app.
class RestAlertScheduler extends ConsumerStatefulWidget {
  const RestAlertScheduler({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<RestAlertScheduler> createState() => _RestAlertSchedulerState();
}

class _RestAlertSchedulerState extends ConsumerState<RestAlertScheduler> {
  late final AppLifecycleListener _lifecycle;
  bool _hidden = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _schedule, onShow: _cancel);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _schedule() async {
    _hidden = true;
    final notifier = ref.read(workoutNotifierProvider);
    if (!notifier.supportsRestAlerts) return;
    final alerts = ref.read(restAlertsProvider);
    final voice = ref.read(feedbackProvider).voiceLanguage;
    final l = AppLocalizations.of(context);
    final ends = [
      (RestAlerts.workoutSlot, ref.read(restTimerProvider)?.endsAt),
      (RestAlerts.timerSlot, alerts.timerRestEndsAt),
    ];
    for (final (slot, endsAt) in ends) {
      if (endsAt == null || !endsAt.isAfter(DateTime.now())) continue;
      final mode = await notifier.scheduleRestEnd(
        slot: slot,
        endsAt: endsAt,
        title: l.restAlertTitle,
        body: l.workoutRestDone,
        channelName: l.restAlertChannel,
        voiceLanguage: voiceLanguages.contains(voice) ? voice : null,
      );
      if (!_hidden) {
        // Se volvió a la app mientras se programaba.
        await notifier.cancelRestEnd(slot);
      } else if (mode == RestAlertMode.exact) {
        alerts._bySystem.add(endsAt);
      }
    }
  }

  void _cancel() {
    _hidden = false;
    final notifier = ref.read(workoutNotifierProvider);
    if (!notifier.supportsRestAlerts) return;
    // Los que ya sonaron se recuerdan para no repetirlos.
    ref.read(restAlertsProvider)._bySystem.removeWhere((e) => e.isAfter(DateTime.now()));
    for (final slot in const [RestAlerts.workoutSlot, RestAlerts.timerSlot]) {
      notifier.cancelRestEnd(slot);
    }
    // Quizá vuelve de dar el permiso.
    ref.invalidate(restAlertsBlockedProvider);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _HintDismissed extends Notifier<bool> {
  @override
  bool build() => false;
  void dismiss() => state = true;
}

final _hintDismissedProvider = NotifierProvider<_HintDismissed, bool>(_HintDismissed.new);

/// Durante un descanso, si falta el permiso: lo pide con un toque. Se puede
/// cerrar y no vuelve a salir hasta abrir la app de nuevo.
class RestAlertHint extends ConsumerWidget {
  const RestAlertHint({super.key, required this.color});
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(_hintDismissedProvider) || ref.watch(restAlertsBlockedProvider).value != true) {
      return const SizedBox.shrink();
    }
    final l = AppLocalizations.of(context);
    return Padding(
      key: const Key('rest.alertHint'),
      padding: const EdgeInsets.only(left: 16, right: 4),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l.restAlertHint, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color)),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  key: const Key('rest.alertHint.allow'),
                  style: TextButton.styleFrom(foregroundColor: color),
                  onPressed: () => ref.read(workoutNotifierProvider).allowRestAlerts(),
                  child: Text(l.restAlertAllow),
                ),
                IconButton(
                  key: const Key('rest.alertHint.close'),
                  color: color,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: ref.read(_hintDismissedProvider.notifier).dismiss,
                  icon: const Icon(Icons.close, size: 18),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
