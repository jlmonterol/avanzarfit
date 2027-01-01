import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/feedback.dart';
import '../../../core/workout_notification.dart';
import '../../../l10n/app_localizations.dart';
import '../../timer/domain/timer_voice.dart';
import '../../timer/presentation/quick_timers.dart' show RestBar, RestLevel, restLevel, restTone;
import '../../timer/presentation/timer_colors.dart';
import 'rest_alerts.dart';
import 'workout_format.dart';

/// Descanso en curso: termina en [endsAt]. Se guarda la hora de fin (no un
/// contador) para que siga bien aunque la pantalla se reconstruya.
class RestState {
  const RestState(this.endsAt, this.totalS);
  final DateTime endsAt;
  final int totalS;

  /// Segundos que faltan, redondeados hacia arriba (negativo si ya terminó).
  int get remainingS => (endsAt.difference(DateTime.now()).inMilliseconds / 1000).ceil();

  /// Parte del descanso ya cumplida, de 0 a 1 (como en Timer → Descanso).
  double get progress {
    if (totalS <= 0) return 1;
    final left = endsAt.difference(DateTime.now()).inMilliseconds / 1000;
    return (1 - left / totalS).clamp(0.0, 1.0);
  }
}

class RestTimer extends Notifier<RestState?> {
  @override
  RestState? build() => null;

  void start(int seconds) => state = RestState(DateTime.now().add(Duration(seconds: seconds)), seconds);

  void add(int seconds) {
    final s = state;
    if (s == null) return;
    final endsAt = s.endsAt.add(Duration(seconds: seconds));
    if (endsAt.isBefore(DateTime.now())) {
      state = null;
    } else {
      state = RestState(endsAt, s.totalS + seconds);
    }
  }

  void stop() => state = null;
}

final restTimerProvider = NotifierProvider<RestTimer, RestState?>(RestTimer.new);

/// Barra inferior con la cuenta regresiva del descanso. Al llegar a cero
/// vibra, suena y avisa durante unos segundos.
class RestBanner extends ConsumerStatefulWidget {
  const RestBanner({super.key});

  @override
  ConsumerState<RestBanner> createState() => _RestBannerState();
}

class _RestBannerState extends ConsumerState<RestBanner> {
  Timer? _ticker;
  DateTime? _notifiedFor;
  int? _lastRemaining;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
  }

  void _tick() {
    final rest = ref.read(restTimerProvider);
    if (rest == null) return;
    final remaining = rest.remainingS;
    if (remaining != _lastRemaining) {
      final feedback = ref.read(feedbackProvider);
      final count = countdownVoice(remaining);
      if (count != null) {
        feedback.play(Cue.tick, voice: count);
      } else {
        final notice = noticeVoice(remainingS: remaining, totalS: rest.totalS);
        if (notice != null) feedback.say(notice);
      }
    }
    _lastRemaining = remaining;
    if (remaining <= 0 && _notifiedFor != rest.endsAt) {
      _notifiedFor = rest.endsAt;
      if (!ref.read(restAlertsProvider).handledBySystem(rest.endsAt)) {
        ref.read(feedbackProvider).play(Cue.phase, voice: Voice.restOver);
        // Uno aproximado del sistema llegaría después: ya no hace falta.
        ref.read(workoutNotifierProvider).cancelRestEnd(RestAlerts.workoutSlot);
      }
    }
    // Quitar el aviso unos segundos después de terminar.
    if (rest.remainingS <= -4) ref.read(restTimerProvider.notifier).stop();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rest = ref.watch(restTimerProvider);
    if (rest == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final remaining = rest.remainingS;
    final done = remaining <= 0;
    final notifier = ref.read(restTimerProvider.notifier);

    // El fondo pasa de rojo a naranja (50 %) y a verde (85 %), como en
    // Timer → Descanso.
    final level = done ? RestLevel.recovered : restLevel(rest.progress);
    final scheme = ref.watch(timerSchemeProvider);
    final colors = scheme.of(restTone(level), theme.brightness);
    final onColor = colors.text;
    return ToneTheme(colors: scheme.isClassic ? null : colors, child: Material(
      key: Key('rest.banner.${level.name}'),
      color: colors.background,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RestBar(
              key: const Key('rest.bar'),
              progress: done ? 1 : rest.progress,
              height: 8,
              rounded: false,
            ),
            if (!done) RestAlertHint(color: onColor),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              // Con letra grande los botones bajan a otra línea.
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      done ? l.workoutRestDone : '${l.workoutRest}  ${formatClock(remaining)}',
                      key: const Key('rest.label'),
                      style: theme.textTheme.titleMedium?.copyWith(color: onColor),
                    ),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (!done) ...[
                          TextButton(
                            style: TextButton.styleFrom(foregroundColor: onColor),
                            onPressed: () => notifier.add(-15),
                            child: const Text('−15'),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(foregroundColor: onColor),
                            onPressed: () => notifier.add(15),
                            child: const Text('+15'),
                          ),
                        ],
                        FilledButton.tonal(onPressed: notifier.stop, child: Text(l.workoutRestSkip)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ));
  }
}

/// Barra del descanso bajo el encabezado del entrenamiento, para verla
/// aunque la lista esté desplazada. No ocupa espacio si no hay descanso.
class RestTopBar extends ConsumerStatefulWidget {
  const RestTopBar({super.key});

  @override
  ConsumerState<RestTopBar> createState() => _RestTopBarState();
}

class _RestTopBarState extends ConsumerState<RestTopBar> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (mounted && ref.read(restTimerProvider) != null) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rest = ref.watch(restTimerProvider);
    if (rest == null) return const SizedBox.shrink();
    return RestBar(
      key: const Key('rest.bar.top'),
      progress: rest.remainingS <= 0 ? 1 : rest.progress,
      height: 6,
      rounded: false,
    );
  }
}
