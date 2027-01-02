import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/feedback.dart';
import '../../../core/workout_notification.dart';
import '../../../core/widgets/edge_color.dart';
import '../../../core/widgets/keep_screen_on.dart';
import '../../../core/widgets/rest_picker.dart';
import '../../../core/widgets/shrink_column.dart';
import '../../../l10n/app_localizations.dart';
import '../../workout/presentation/workout_format.dart';
import '../domain/timer_voice.dart';
import '../../workout/presentation/rest_alerts.dart';
import 'timer_colors.dart';

/// Reloj grande con décimas: "1:05.3".
String _clockTenths(int ms) => '${formatClock(ms ~/ 1000)}.${(ms % 1000) ~/ 100}';

TextStyle _bigClock(Color color) => TextStyle(
      fontSize: 140,
      fontWeight: FontWeight.w700,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

// ---------------------------------------------------------------------------
// Cronómetro
// ---------------------------------------------------------------------------

/// Cronómetro: cuenta hacia arriba, con pausa y vueltas.
class StopwatchScreen extends ConsumerStatefulWidget {
  const StopwatchScreen({super.key});

  @override
  ConsumerState<StopwatchScreen> createState() => _StopwatchScreenState();
}

class _StopwatchScreenState extends ConsumerState<StopwatchScreen> {
  late final DateTime Function() _now = ref.read(clockProvider);
  DateTime? _runningSince;
  int _accumulatedMs = 0;

  /// Tiempo total al marcar cada vuelta.
  final List<int> _laps = [];
  Timer? _ticker;

  bool get _running => _runningSince != null;
  int get _elapsedMs =>
      _accumulatedMs + (_running ? _now().difference(_runningSince!).inMilliseconds : 0);

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      if (_running) {
        _accumulatedMs = _elapsedMs;
        _runningSince = null;
        _ticker?.cancel();
      } else {
        _runningSince = _now();
        _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
          if (mounted) setState(() {});
        });
      }
    });
  }

  void _lap() {
    HapticFeedback.lightImpact();
    setState(() => _laps.add(_elapsedMs));
  }

  void _reset() => setState(() {
        _accumulatedMs = 0;
        _laps.clear();
      });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final elapsed = _elapsedMs;
    // El esquema de siempre deja el cronómetro en los colores de la app.
    final scheme = ref.watch(timerSchemeProvider);
    final colors = scheme.isClassic ? null : scheme.of(TimerTone.stopwatch, theme.brightness);

    final clock = FittedBox(
      child: Text(_clockTenths(elapsed), key: const Key('sw.clock'), style: _bigClock(colors?.text ?? theme.colorScheme.onSurface)),
    );
    final buttons = Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: [
        FilledButton.icon(
          key: const Key('sw.toggle'),
          style: FilledButton.styleFrom(minimumSize: const Size(150, 56)),
          onPressed: _toggle,
          icon: Icon(_running ? Icons.pause : Icons.play_arrow),
          label: Text(_running ? l.timerPause : (elapsed == 0 ? l.swStart : l.timerResume)),
        ),
        if (_running)
          OutlinedButton.icon(
            key: const Key('sw.lap'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(150, 56)),
            onPressed: _lap,
            icon: const Icon(Icons.flag_outlined),
            label: Text(l.swLap),
          )
        else if (elapsed > 0)
          OutlinedButton.icon(
            key: const Key('sw.reset'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(150, 56)),
            onPressed: _reset,
            icon: const Icon(Icons.restart_alt),
            label: Text(l.swReset),
          ),
      ],
    );
    final laps = ListView(
      key: const Key('sw.laps'),
      children: [
        for (var i = _laps.length - 1; i >= 0; i--)
          ListTile(
            dense: true,
            leading: Text(l.swLapN(i + 1), style: theme.textTheme.titleSmall?.copyWith(color: colors?.text)),
            title: Text(_clockTenths(_laps[i] - (i == 0 ? 0 : _laps[i - 1])),
                textAlign: TextAlign.center, style: theme.textTheme.titleMedium?.copyWith(color: colors?.text)),
            trailing: Text(_clockTenths(_laps[i]), style: theme.textTheme.bodyMedium?.copyWith(color: colors?.text)),
          ),
      ],
    );

    return KeepScreenOn(
      child: EdgeColor(color: colors?.background, child: ToneTheme(colors: colors, child: Scaffold(
        backgroundColor: colors?.background,
        appBar: AppBar(title: Text(l.timerStopwatch), backgroundColor: colors?.background, foregroundColor: colors?.text),
        body: SafeArea(
          child: LayoutBuilder(builder: (context, box) {
            final landscape = box.maxWidth > box.maxHeight && box.maxHeight < 700;
            if (landscape) {
              return Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Expanded(child: Center(child: clock)),
                          buttons,
                        ],
                      ),
                    ),
                  ),
                  if (_laps.isNotEmpty) Expanded(flex: 2, child: laps),
                ],
              );
            }
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Expanded(flex: 2, child: Center(child: clock)),
                  buttons,
                  const SizedBox(height: 12),
                  Expanded(flex: 3, child: laps),
                ],
              ),
            );
          }),
        ),
      ))),
    );
  }
}

// ---------------------------------------------------------------------------
// Descanso
// ---------------------------------------------------------------------------

/// Tiempos rápidos de la pantalla Descanso, en segundos.
const quickRestPresets = [60, 120, 180, 300];

/// Descanso: se elige el tiempo con un toque y corre la cuenta atrás. Suena
/// en los 3 últimos segundos y al terminar; se puede repetir con un toque.
/// Nivel de fatiga que se muestra durante el descanso, según cuánto ha
/// pasado: al empezar alto (rojo), desde el 50 % medio (naranja) y desde el
/// 85 % recuperado (verde).
enum RestLevel { high, medium, recovered }

RestLevel restLevel(double progress) => progress >= 0.85
    ? RestLevel.recovered
    : progress >= 0.5
        ? RestLevel.medium
        : RestLevel.high;

TimerTone restTone(RestLevel level) => switch (level) {
      RestLevel.high => TimerTone.restHigh,
      RestLevel.medium => TimerTone.restMedium,
      RestLevel.recovered => TimerTone.restReady,
    };

/// Colores intensos de la barra del descanso en el esquema de siempre: rojo,
/// naranja y verde.
const restBarColors = (Color(0xFFE53935), Color(0xFFFB8C00), Color(0xFF43A047));

/// Barra del descanso en tres tramos (hasta el 50 %, hasta el 85 % y el
/// resto). Lo que ya pasó se ve en color intenso; lo que falta, apagado.
class RestBar extends ConsumerWidget {
  const RestBar({super.key, required this.progress, this.height = 16, this.rounded = true});
  final double progress;
  final double height;

  /// Puntas redondeadas; sin ellas la barra va de borde a borde.
  final bool rounded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = ref.watch(timerSchemeProvider);
    final brightness = Theme.of(context).brightness;
    if (scheme.highVisibility) {
      // Un solo color bien marcado sobre el fondo del momento.
      final c = scheme.of(restTone(restLevel(progress)), brightness);
      return Container(
        key: const Key('restq.bar'),
        height: height,
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: Color.alphaBlend(c.text.withValues(alpha: 0.3), c.background),
          borderRadius: BorderRadius.circular(rounded ? height / 2 : 0),
        ),
        clipBehavior: Clip.antiAlias,
        child: FractionallySizedBox(
          widthFactor: progress.clamp(0.0, 1.0),
          heightFactor: 1,
          child: ColoredBox(color: c.accent),
        ),
      );
    }
    final (red, orange, green) = scheme.isClassic
        ? restBarColors
        : (
            scheme.of(TimerTone.restHigh, brightness).accent,
            scheme.of(TimerTone.restMedium, brightness).accent,
            scheme.of(TimerTone.restReady, brightness).accent,
          );
    const stops = [(0.0, 0.5), (0.5, 0.85), (0.85, 1.0)];
    final colors = [red, orange, green];
    return ClipRRect(
      key: const Key('restq.bar'),
      borderRadius: BorderRadius.circular(rounded ? height / 2 : 0),
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            for (var i = 0; i < 3; i++)
              Expanded(
                flex: ((stops[i].$2 - stops[i].$1) * 100).round(),
                child: LayoutBuilder(builder: (context, box) {
                  final (from, to) = stops[i];
                  final filled = ((progress - from) / (to - from)).clamp(0.0, 1.0);
                  return Stack(
                    children: [
                      Positioned.fill(child: ColoredBox(color: colors[i].withValues(alpha: 0.25))),
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        width: box.maxWidth * filled,
                        child: ColoredBox(color: colors[i]),
                      ),
                    ],
                  );
                }),
              ),
          ],
        ),
      ),
    );
  }
}

class RestCountdownScreen extends ConsumerStatefulWidget {
  const RestCountdownScreen({super.key});

  @override
  ConsumerState<RestCountdownScreen> createState() => _RestCountdownScreenState();
}

class _RestCountdownScreenState extends ConsumerState<RestCountdownScreen> {
  late final DateTime Function() _now = ref.read(clockProvider);
  AppFeedback get _feedback => ref.read(feedbackProvider);
  late final _alerts = ref.read(restAlertsProvider);

  /// Duración elegida (para repetir) y cuándo termina. Sin [_endsAt] se
  /// muestra la elección de tiempo.
  int? _durationS;
  DateTime? _endsAt;

  /// Duración total de este descanso, con los +30 s agregados (para la
  /// barra y los colores).
  int _totalS = 0;

  /// Segundos que faltaban al pausar.
  int? _pausedRemainingMs;
  bool _done = false;
  int? _lastShown;
  Timer? _ticker;

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    // Para que el sistema avise si se apaga la pantalla.
    _alerts.timerRestEndsAt = _pausedRemainingMs == null && !_done ? _endsAt : null;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _alerts.timerRestEndsAt = null;
    super.dispose();
  }

  int get _remainingMs {
    if (_pausedRemainingMs != null) return _pausedRemainingMs!;
    if (_endsAt == null) return 0;
    final ms = _endsAt!.difference(_now()).inMilliseconds;
    return ms < 0 ? 0 : ms;
  }

  int get _remainingS => (_remainingMs / 1000).ceil();

  void _start(int seconds) {
    _ticker?.cancel();
    _feedback.prepareVoice();
    _feedback.say(Voice.rest);
    setState(() {
      _durationS = seconds;
      _totalS = seconds;
      _endsAt = _now().add(Duration(seconds: seconds));
      _pausedRemainingMs = null;
      _done = false;
      _lastShown = seconds;
    });
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
  }

  void _tick() {
    if (_endsAt == null || _pausedRemainingMs != null || _done) return;
    final r = _remainingS;
    if (r != _lastShown) {
      if (r == 0) {
        _done = true;
        _ticker?.cancel();
        if (!_alerts.handledBySystem(_endsAt!)) {
          _feedback.play(Cue.finish, voice: Voice.restOver);
          ref.read(workoutNotifierProvider).cancelRestEnd(RestAlerts.timerSlot);
        }
      } else if (r <= 3) {
        _feedback.play(Cue.tick, voice: countdownVoice(r));
      } else {
        final notice = noticeVoice(remainingS: r, totalS: _totalS);
        if (notice != null) _feedback.say(notice);
      }
      _lastShown = r;
    }
    if (mounted) setState(() {});
  }

  void _togglePause() => setState(() {
        _feedback.say(_pausedRemainingMs == null ? Voice.paused : Voice.resumed);
        if (_pausedRemainingMs == null) {
          _pausedRemainingMs = _remainingMs;
        } else {
          _endsAt = _now().add(Duration(milliseconds: _pausedRemainingMs!));
          _pausedRemainingMs = null;
        }
      });

  void _add30() => setState(() {
        _totalS += 30;
        if (_pausedRemainingMs != null) {
          _pausedRemainingMs = _pausedRemainingMs! + 30000;
        } else {
          _endsAt = _endsAt!.add(const Duration(seconds: 30));
        }
      });

  void _cancel() {
    _ticker?.cancel();
    setState(() {
      _endsAt = null;
      _pausedRemainingMs = null;
      _done = false;
    });
  }

  Future<void> _custom() async {
    final s = await pickRest(context, current: _durationS, allowNone: false);
    if (s != null && s > 0) _start(s);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = ref.watch(timerSchemeProvider);
    ToneColors? colors;

    Widget body;
    Color? background;
    if (_endsAt == null) {
      // Elegir el tiempo: un toque y empieza.
      body = Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.restqChoose, textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 24),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 2.2,
                  children: [
                    for (final s in quickRestPresets)
                      FilledButton.tonal(
                        key: Key('restq.preset.$s'),
                        onPressed: () => _start(s),
                        child: Text(formatRest(s), style: theme.textTheme.headlineSmall),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  key: const Key('restq.custom'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  onPressed: _custom,
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l.restqOther),
                ),
              ],
            ),
          ),
        ),
      );
    } else {
      final paused = _pausedRemainingMs != null;
      final progress = _totalS == 0 ? 0.0 : (1 - _remainingMs / (_totalS * 1000)).clamp(0.0, 1.0);
      final level = _done ? RestLevel.recovered : restLevel(progress);
      // Toda la pantalla toma el color del nivel de fatiga.
      colors = paused && scheme.highVisibility
          ? scheme.paused(theme.colorScheme)
          : scheme.of(restTone(level), theme.brightness);
      background = colors.background;
      final onBg = colors.text;
      final info = <Widget>[
        Text(
          (_done ? l.restqDone : paused ? l.phasePaused : l.phaseRest).toUpperCase(),
          key: const Key('restq.phase'),
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium
              ?.copyWith(color: onBg, fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
        FittedBox(
          child: Text(formatClock(_remainingS), key: const Key('restq.clock'), style: _bigClock(onBg)),
        ),
        const SizedBox(height: 8),
        RestBar(progress: _done ? 1 : progress),
      ];
      final buttons = _done
          ? Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  key: const Key('restq.repeat'),
                  style: FilledButton.styleFrom(minimumSize: const Size(180, 56)),
                  onPressed: () => _start(_durationS!),
                  icon: const Icon(Icons.replay),
                  label: Text(l.restqRepeat(formatRest(_durationS!))),
                ),
                OutlinedButton.icon(
                  key: const Key('restq.other'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size(180, 56)),
                  onPressed: _cancel,
                  icon: const Icon(Icons.timer_outlined),
                  label: Text(l.restqOther),
                ),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton.filledTonal(
                  key: const Key('restq.pause'),
                  iconSize: 36,
                  tooltip: paused ? l.timerResume : l.timerPause,
                  icon: Icon(paused ? Icons.play_arrow : Icons.pause),
                  onPressed: _togglePause,
                ),
                FilledButton.tonal(
                  key: const Key('restq.add30'),
                  style: FilledButton.styleFrom(minimumSize: const Size(96, 56)),
                  onPressed: _add30,
                  child: Text(l.restqAdd30),
                ),
                IconButton.filledTonal(
                  key: const Key('restq.stop'),
                  iconSize: 36,
                  tooltip: l.timerStop,
                  icon: const Icon(Icons.stop),
                  onPressed: _cancel,
                ),
              ],
            );
      body = Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Expanded(child: Center(child: ShrinkColumn(children: info))),
            const SizedBox(height: 12),
            buttons,
          ],
        ),
      );
    }

    final scaffold = EdgeColor(color: background, child: ToneTheme(colors: scheme.isClassic ? null : colors, child: Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: Text(l.timerRestQuick),
        backgroundColor: background,
        foregroundColor: scheme.isClassic ? null : colors?.text,
      ),
      body: SafeArea(child: body),
    )));
    return _endsAt == null || _done ? scaffold : KeepScreenOn(child: scaffold);
  }
}
