import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../achievements/presentation/celebration.dart';
import '../../../app/router.dart';
import '../../../core/feedback.dart';
import '../../../core/labels.dart';
import '../../../core/units.dart';
import '../../../core/widgets/edge_color.dart';
import '../../../core/widgets/keep_screen_on.dart';
import '../../../core/widgets/shrink_column.dart';
import '../../../data/db/database_provider.dart';
import '../../../data/db/enums.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../workout/presentation/workout_format.dart';
import '../data/timer_repository.dart';
import '../domain/timer_config.dart';
import '../domain/timer_engine.dart';
import '../domain/timer_voice.dart';
import 'timer_colors.dart';

/// Temporizador en marcha, a pantalla completa. El color de fondo cambia
/// con la fase; suena en los 3 últimos segundos y al cambiar de fase.
class TimerRunScreen extends ConsumerStatefulWidget {
  const TimerRunScreen({super.key, required this.config});
  final TimerConfig config;

  @override
  ConsumerState<TimerRunScreen> createState() => _TimerRunScreenState();
}

class _TimerRunScreenState extends ConsumerState<TimerRunScreen> {
  /// Partes de la cadena (una repetición); con una sola es un temporizador
  /// normal.
  late final List<TimerConfig> _blocks = widget.config.blocks;
  late final DateTime Function() _now = ref.read(clockProvider);
  late final DateTime _startedAt = _now();

  /// Posición en la secuencia completa: las partes de la primera repetición,
  /// luego las de la segunda, etc.
  int _step = 0;
  late TimerRun _run = TimerRun(buildPhases(_blocks.first));

  /// Descanso final de la parte actual, mientras corre.
  TimerRun? _restRun;
  final List<TimerBlockResult> _results = [];
  int _totalActiveMs = 0;
  DateTime? _endedAt;
  bool _done = false;

  Timer? _ticker;
  TimerSnapshot? _last;
  int _amrapRounds = 0;

  /// Chipper: ejercicios terminados.
  int _chipperDone = 0;
  bool _saving = false;

  int get _repeat => widget.config.repeat;
  int get _blockIndex => _step % _blocks.length;
  int get _repetition => _step ~/ _blocks.length + 1;
  TimerConfig get _block => _blocks[_blockIndex];
  TimerMethodology get _m => _block.methodology;
  bool get _hasNext => _step + 1 < _blocks.length * _repeat;
  AppFeedback get _feedback => ref.read(feedbackProvider);

  @override
  void initState() {
    super.initState();
    _run.start(_startedAt);
    _feedback.prepareVoice();
    _feedback.say(_phaseVoice(0));
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  TimerRun get _active => _restRun ?? _run;

  Voice _phaseVoice(int index) => voiceForPhase(_active.phases, index, _m);

  /// Al llegar a otra parte o repetición. Sin preparación se empieza a
  /// trabajar de una vez, y si es corta la frase larga taparía el "tres".
  Voice _blockVoice() {
    if (_run.phases.first.kind != PhaseKind.prepare || _block.prepareS < 6) return _phaseVoice(0);
    return _blockIndex == 0 ? Voice.newRepetition : Voice.nextPart;
  }

  void _tick() {
    if (_done) return;
    final now = _now();
    final s = _active.snapshot(now);
    final prev = _last;
    if (s.finished) {
      if (_restRun == null) {
        _totalActiveMs += _run.activeDurationMs(now);
        _results.add(_blockResult(now));
        if (_block.finalRestS > 0) {
          _restRun = TimerRun(finalRestPhases(_block))..start(now);
          _feedback.play(Cue.phase, voice: Voice.finalRest);
          _last = _restRun!.snapshot(now);
        } else {
          _nextBlock(now);
        }
      } else {
        _totalActiveMs += _restRun!.activeDurationMs(now);
        _nextBlock(now);
      }
    } else {
      if (prev != null && s.index != prev.index) {
        _feedback.play(Cue.phase, voice: _phaseVoice(s.index));
      } else {
        final r = s.remainingS;
        if (prev != null && r != null && r != prev.remainingS) {
          final count = countdownVoice(r);
          if (count != null) {
            _feedback.play(Cue.tick, voice: count);
          } else if (s.phase.kind != PhaseKind.prepare) {
            // La mitad solo en los trabajos de un tirón (AMRAP y con límite).
            final notice = noticeVoice(
              remainingS: r,
              totalS: s.phase.durationS!,
              halfway: s.phase.kind == PhaseKind.work && _run.phases.where((p) => p.kind == PhaseKind.work).length == 1,
            );
            if (notice != null) _feedback.say(notice);
          }
        }
      }
      _last = s;
    }
    if (mounted) setState(() {});
  }

  /// Pasa a la parte siguiente, o termina si era la última.
  void _nextBlock(DateTime now) {
    _restRun = null;
    if (!_hasNext) {
      _finishAll();
      return;
    }
    _step++;
    _amrapRounds = 0;
    _chipperDone = 0;
    _run = TimerRun(buildPhases(_block))..start(now);
    _last = _run.snapshot(now);
    _feedback.play(Cue.phase, voice: _blockVoice());
  }

  void _finishAll() {
    _done = true;
    _restRun = null;
    _ticker?.cancel();
    _ticker = null;
    _endedAt = _startedAt.add(Duration(milliseconds: _totalActiveMs));
    _feedback.play(Cue.finish, voice: Voice.finished);
  }

  TimerBlockResult _blockResult(DateTime now) => TimerBlockResult(
    config: _block,
    completedWork: _run.completedWork(now),
    amrapRounds: _amrapRounds,
    chipperDone: _m == TimerMethodology.chipper ? _chipperDone : null,
    workS: math.max(0, _run.snapshot(now).totalElapsedMs ~/ 1000 - _block.prepareS),
  );

  void _togglePause() {
    if (_done) return;
    final now = _now();
    final paused = _active.isPaused;
    paused ? _active.resume(now) : _active.pause(now);
    _feedback.say(paused ? Voice.resumed : Voice.paused);
    _tick();
  }

  /// Segundos que faltan de toda la secuencia, o null si alguna parte puede
  /// acabar antes.
  int? _remainingTotalS(TimerSnapshot s) {
    var total = s.remainingS;
    if (total == null || (_restRun == null && endsEarly(_m))) return null;
    if (_restRun == null) {
      for (final p in _run.phases.skip(s.index + 1)) {
        total = total! + p.durationS!;
      }
      total = total! + _block.finalRestS;
    }
    for (var i = _step + 1; i < _blocks.length * _repeat; i++) {
      final b = _blocks[i % _blocks.length];
      final t = totalDurationS(buildPhases(b));
      if (t == null || endsEarly(b.methodology)) return null;
      total = total! + t + b.finalRestS;
    }
    return total;
  }

  Future<bool> _confirmStop() async {
    final l = AppLocalizations.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            content: Text(l.timerStopConfirm),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
              FilledButton(
                key: const Key('timer.stopConfirm'),
                onPressed: () => Navigator.pop(context, true),
                child: Text(l.timerStop),
              ),
            ],
          ),
        ) ??
        false;
  }

  /// Detener termina toda la cadena; lo hecho hasta aquí queda.
  Future<void> _stop() async {
    if (_done || !await _confirmStop()) return;
    final now = _now();
    if (_restRun == null) {
      // Una repetición que no pasó de la preparación no se cuenta.
      final started = _run.snapshot(now).phase.kind != PhaseKind.prepare;
      _run.finish(now);
      if (started || _results.isEmpty) {
        _totalActiveMs += _run.activeDurationMs(now);
        _results.add(_blockResult(now));
      }
    } else {
      _restRun!.finish(now);
      _totalActiveMs += _restRun!.activeDurationMs(now);
    }
    _finishAll();
    if (mounted) setState(() {});
  }

  void _chipperNext() {
    final n = _block.exercises.length;
    setState(() => _chipperDone++);
    if (n == 0 || _chipperDone >= n) {
      _run.finish(_now());
    } else {
      _feedback.play(Cue.phase, voice: Voice.nextExercise);
    }
    _tick();
  }

  Future<void> _save(List<TimerBlockResult> reviewed) async {
    if (_saving) return;
    setState(() => _saving = true);
    final endedAt = _endedAt ?? _startedAt.add(Duration(milliseconds: _totalActiveMs));
    final id = await ref
        .read(timerRepositoryProvider)
        .saveChain(
          chain: widget.config,
          blocks: reviewed,
          startedAt: _startedAt,
          endedAt: endedAt,
        );
    if (!mounted) return;
    await celebrateNewAchievements(context, ref, then: () {
      if (mounted) context.pushReplacement(Routes.session(id));
    });
  }

  /// Fondo, texto y círculo según la fase y el esquema elegido.
  ToneColors _colors(ColorScheme cs, TimerScheme scheme, TimerSnapshot s) =>
      s.paused ? scheme.paused(cs) : scheme.of(toneOf(s.phase.kind), cs.brightness);

  String _phaseLabel(AppLocalizations l, TimerSnapshot s) {
    if (s.paused) return l.phasePaused;
    return switch (s.phase.kind) {
      PhaseKind.prepare => l.phasePrepare,
      PhaseKind.work => l.phaseWork,
      PhaseKind.rest => l.phaseRest,
      PhaseKind.cycleRest => l.phaseCycleRest,
      PhaseKind.finalRest => l.phaseFinalRest,
    };
  }

  String _progressLabel(AppLocalizations l, TimerPhase p) {
    final parts = <String>[
      if (_repeat > 1) l.timerRepetitionOf(_repetition, _repeat),
      if (_blocks.length > 1) l.timerPartOf(_blockIndex + 1, _blocks.length),
      l.methodology(_m),
    ];
    if (p.totalCycles > 1) parts.add(l.timerBlockOf(p.cycle, p.totalCycles));
    if (p.totalRounds > 0 && p.round > 0) {
      final minute = _m == TimerMethodology.emom || _m == TimerMethodology.deathBy;
      parts.add(minute ? l.timerMinuteOf(p.round, p.totalRounds) : l.timerRoundOf(p.round, p.totalRounds));
    }
    return parts.join(' · ');
  }

  String? _exerciseName(TimerConfig block, int? i) {
    final list = block.exercises;
    if (i == null || i >= list.length) return null;
    final ex = ref.read(exerciseByIdProvider).value?[list[i].exerciseId];
    if (ex == null) return null;
    return ref.read(catalogNamesProvider).exercise(ex.exercise, Localizations.localeOf(context).languageCode);
  }

  /// Repeticiones y peso del ejercicio, para mostrar debajo del nombre.
  String _exerciseDetail(TimerConfig block, TimerPhase p, int i) {
    final l = AppLocalizations.of(context);
    final settings = ref.read(settingsProvider).value;
    final e = block.exercises[i];
    final reps = p.reps ?? e.reps;
    final w = e.weightKg;
    return [
      if (reps != null) l.timerRepsCount(reps),
      if (w != null && settings != null)
        '${Units.format(Units.kgToDisplay(w, settings.weightUnit))} ${Units.weightLabel(settings.weightUnit)}',
    ].join(' · ');
  }

  String? _nextLine(AppLocalizations l, TimerSnapshot s) {
    String withTime(String what, int? seconds) => seconds == null ? what : '$what $seconds s';
    String nextPart() {
      final next = _step + 1, part = next % _blocks.length;
      final b = _blocks[part];
      final first = _exerciseName(b, b.exercises.isEmpty ? null : 0);
      return [
        // Al empezar otra repetición, eso es lo que hay que saber.
        if (part == 0)
          l.timerRepetitionOf(next ~/ _blocks.length + 1, _repeat)
        else
          l.timerPartOf(part + 1, _blocks.length),
        l.methodology(b.methodology),
        ?first,
      ].join(' · ');
    }

    if (_restRun != null) return _hasNext ? l.timerNext(nextPart()) : null;
    if (s.index + 1 >= _run.phases.length || s.phase.isOpen) {
      if (_block.finalRestS > 0) return l.timerNext(withTime(l.phaseFinalRest, _block.finalRestS));
      return _hasNext ? l.timerNext(nextPart()) : null;
    }
    final next = _run.phases[s.index + 1];
    final what = switch (next.kind) {
      PhaseKind.prepare => l.phasePrepare,
      PhaseKind.work => _exerciseName(_block, next.exerciseIndex) ?? l.phaseWork,
      PhaseKind.rest => l.phaseRest,
      PhaseKind.cycleRest => l.phaseCycleRest,
      PhaseKind.finalRest => l.phaseFinalRest,
    };
    return l.timerNext(withTime(what, next.durationS));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    // Suscribirse a los nombres: así se muestran apenas cargan.
    ref.watch(exerciseByIdProvider);
    ref.watch(catalogNamesProvider);
    final s = _last ?? _active.snapshot(_now());
    final p = s.phase;
    final scheme = ref.watch(timerSchemeProvider);
    final colors = _colors(cs, scheme, s);
    final onBg = colors.text;
    // Fases abiertas (AFAP, Chipper) cuentan hacia arriba; las demás, hacia abajo.
    final big = p.isOpen ? s.elapsedInPhaseS : s.remainingS ?? 0;
    final chipper = _m == TimerMethodology.chipper;
    final exerciseIndex = switch (p.kind) {
      PhaseKind.prepare || PhaseKind.finalRest => null,
      PhaseKind.work when chipper => _chipperDone,
      _ => p.exerciseIndex,
    };
    // En AMRAP y AFAP se hacen todos en cada ronda: se muestra la lista.
    final list = p.kind == PhaseKind.work && _block.exercises.length > 1 &&
            (_m == TimerMethodology.amrap || _m == TimerMethodology.afap)
        ? _block.exercises
        : const <TimerExercise>[];
    final single = _m == TimerMethodology.amrap && p.kind == PhaseKind.work && _block.exercises.length == 1;
    final name = list.isNotEmpty ? null : _exerciseName(_block, single ? 0 : exerciseIndex);
    final detail = name == null ? '' : _exerciseDetail(_block, p, single ? 0 : exerciseIndex!);
    final nextLine = _done ? null : _nextLine(l, s);
    final left = _done ? null : _remainingTotalS(s);

    final Widget body;
    if (_done) {
      body = _Result(
        l: l,
        blocks: _blocks,
        repeat: _repeat,
        results: _results,
        totalS: _totalActiveMs ~/ 1000,
        saving: _saving,
        onSave: _save,
        onDiscard: () => context.pop(),
      );
    } else {
      final header = <Widget>[
        Text(
          _progressLabel(l, p),
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(color: onBg),
        ),
        const SizedBox(height: 8),
        Text(
          _phaseLabel(l, s).toUpperCase(),
          key: const Key('timer.phase'),
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium?.copyWith(
            color: onBg,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ];
      Widget clock(double size) => TimerRing(
        size: size,
        fraction: s.fraction,
        time: formatClock(big),
        paused: s.paused,
        color: onBg,
        accent: colors.accent,
        onTap: _togglePause,
      );
      final info = <Widget>[
        if (name != null) ...[
          Text(
            name,
            key: const Key('timer.exerciseName'),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.displaySmall?.copyWith(
              color: onBg,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          if (detail.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(detail,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(color: onBg)),
          ],
        ],
        if (list.isNotEmpty)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              key: const Key('timer.exerciseList'),
              children: [
                for (var i = 0; i < list.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(_exerciseName(_block, i) ?? '…',
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(color: onBg, fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 12),
                        Text(_exerciseDetail(_block, p, i),
                            style: theme.textTheme.titleMedium?.copyWith(color: onBg)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        if (nextLine != null) ...[
          const SizedBox(height: 12),
          Text(
            nextLine,
            key: const Key('timer.nextLine'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(color: onBg),
          ),
        ],
        if (_restRun == null && _actionButton(l, p).isNotEmpty) ...[
          const SizedBox(height: 20),
          ..._actionButton(l, p),
        ],
        if (left != null && left != s.remainingS) ...[
          const SizedBox(height: 8),
          Text(
            l.timerLeft(formatClock(left)),
            key: const Key('timer.left'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: onBg),
          ),
        ],
      ];
      final controls = Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton.filledTonal(
            key: const Key('timer.pause'),
            iconSize: 36,
            tooltip: s.paused ? l.timerResume : l.timerPause,
            icon: Icon(s.paused ? Icons.play_arrow : Icons.pause),
            onPressed: _togglePause,
          ),
          IconButton.filledTonal(
            key: const Key('timer.skip'),
            iconSize: 36,
            tooltip: l.timerSkip,
            icon: const Icon(Icons.skip_next),
            onPressed: s.paused
                ? null
                : () {
                    _active.skip(_now());
                    _tick();
                  },
          ),
          IconButton.filledTonal(
            key: const Key('timer.stop'),
            iconSize: 36,
            tooltip: l.timerStop,
            icon: const Icon(Icons.stop),
            onPressed: _stop,
          ),
        ],
      );

      body = LayoutBuilder(builder: (context, box) {
        // Acostado (o con poca altura): reloj a la izquierda y el resto a la
        // derecha. Cada lado se encoge si no cabe, así nunca se desborda.
        final landscape = box.maxWidth > box.maxHeight && box.maxHeight < 700;
        if (landscape) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Column(
                    children: [
                      ShrinkColumn(children: header),
                      const SizedBox(height: 8),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, side) => Center(child: clock(math.min(side.maxWidth, side.maxHeight))),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 4,
                  child: Column(
                    children: [
                      Expanded(child: Center(child: ShrinkColumn(children: info))),
                      const SizedBox(height: 8),
                      controls,
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: box.maxHeight * 0.24),
                child: ShrinkColumn(children: header),
              ),
              const SizedBox(height: 12),
              // El círculo conserva su tamaño: si falta sitio, se encoge lo de
              // abajo. Con una lista de ejercicios le deja un poco más.
              clock(math.min(
                  math.min(box.maxWidth - 48, box.maxHeight * (list.isNotEmpty ? 0.36 : 0.44)), 420)),
              const SizedBox(height: 16),
              Expanded(
                child: Align(alignment: Alignment.topCenter, child: ShrinkColumn(children: info)),
              ),
              const SizedBox(height: 12),
              controls,
            ],
          ),
        );
      });
    }

    final background = _done ? cs.surfaceContainerHighest : colors.background;
    final page = EdgeColor(color: background, child: PopScope(
      canPop: _done,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) await _stop();
      },
      child: Scaffold(
        backgroundColor: background,
        body: ToneTheme(
          colors: _done || scheme.isClassic ? null : colors,
          child: SafeArea(child: Center(child: body)),
        ),
      ),
    ));
    return _done ? page : KeepScreenOn(child: page);
  }

  /// Botón principal según la metodología (sumar ronda, terminar, etc.).
  List<Widget> _actionButton(AppLocalizations l, TimerPhase p) {
    if (p.kind != PhaseKind.work) return const [];
    final style = FilledButton.styleFrom(minimumSize: const Size(220, 64));
    return switch (_m) {
      TimerMethodology.amrap => [
        FilledButton.icon(
          key: const Key('timer.addRound'),
          style: style,
          onPressed: () {
            setState(() => _amrapRounds++);
            _feedback.play(Cue.tick);
          },
          icon: const Icon(Icons.add),
          label: Text('${l.timerAddRound}  ·  ${l.timerRoundsDone(_amrapRounds)}'),
        ),
      ],
      TimerMethodology.afap => [
        FilledButton.icon(
          key: const Key('timer.done'),
          style: style,
          onPressed: () {
            _run.finish(_now());
            _tick();
          },
          icon: const Icon(Icons.flag),
          label: Text(l.timerFinished),
        ),
      ],
      TimerMethodology.chipper => [
        FilledButton.icon(
          key: const Key('timer.next'),
          style: style,
          onPressed: _chipperNext,
          icon: const Icon(Icons.check),
          label: Text(_chipperDone + 1 >= _block.exercises.length ? l.timerFinished : l.timerNextExercise),
        ),
      ],
      TimerMethodology.deathBy => [
        OutlinedButton.icon(
          key: const Key('timer.failed'),
          style: OutlinedButton.styleFrom(minimumSize: const Size(220, 56)),
          onPressed: () {
            _run.finish(_now());
            _tick();
          },
          icon: const Icon(Icons.close),
          label: Text(l.timerFailed),
        ),
      ],
      _ => const [],
    };
  }
}

/// Reloj dentro de un círculo que se completa con la fase. Un toque en
/// cualquier parte de adentro pausa o sigue.
class TimerRing extends StatelessWidget {
  const TimerRing({
    super.key,
    required this.size,
    required this.fraction,
    required this.time,
    required this.paused,
    required this.color,
    required this.accent,
    required this.onTap,
  });

  final double size, fraction;
  final String time;
  final bool paused;
  final Color color, accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _RingPainter(fraction: fraction, track: color.withValues(alpha: 0.15), accent: accent),
        // Recortado: solo responde dentro del círculo.
        child: ClipOval(child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: const Key('timer.ring'),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(size * 0.14),
              child: Center(
                child: FittedBox(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        time,
                        key: const Key('timer.clock'),
                        style: TextStyle(
                          fontSize: 90,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                          color: color,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(paused ? Icons.play_arrow : Icons.pause, size: 20, color: color),
                          const SizedBox(width: 4),
                          Text(
                            paused ? l.timerTapResume : l.timerTapPause,
                            key: const Key('timer.ringHint'),
                            style: TextStyle(fontSize: 17, color: color),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        )),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.fraction, required this.track, required this.accent});
  final double fraction;
  final Color track, accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.shortestSide * 0.06;
    final rect = (Offset.zero & size).deflate(w / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(rect, paint..color = track);
    if (fraction > 0) {
      canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * fraction, false, paint..color = accent);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction || old.track != track || old.accent != accent;
}

/// Resumen al terminar, con las repeticiones y el peso de cada ejercicio
/// para confirmarlos antes de guardar.
class _Result extends ConsumerStatefulWidget {
  const _Result({
    required this.l,
    required this.blocks,
    required this.repeat,
    required this.results,
    required this.totalS,
    required this.saving,
    required this.onSave,
    required this.onDiscard,
  });

  final AppLocalizations l;
  final List<TimerConfig> blocks;

  /// Repeticiones configuradas; [results] trae las partes de cada una.
  final int repeat;
  final List<TimerBlockResult> results;
  final int totalS;
  final bool saving;
  final ValueChanged<List<TimerBlockResult>> onSave;
  final VoidCallback onDiscard;

  @override
  ConsumerState<_Result> createState() => _ResultState();
}

class _ResultState extends ConsumerState<_Result> {
  /// Partes a las que se llegó: se revisan una vez, aunque se repitan.
  late final int _parts = math.min(widget.results.length, widget.blocks.length);

  /// Campos de repeticiones y peso por parte y ejercicio.
  late final List<List<(TextEditingController, TextEditingController)>> _fields;
  late final WeightUnit _unit = ref.read(settingsProvider).value?.weightUnit ?? WeightUnit.kg;

  @override
  void initState() {
    super.initState();
    _fields = [
      for (final r in widget.results.take(_parts))
        [
          for (final e in r.config.exercises)
            (
              TextEditingController(text: e.reps?.toString() ?? ''),
              TextEditingController(
                text: e.weightKg == null ? '' : Units.format(Units.kgToDisplay(e.weightKg!, _unit)),
              ),
            ),
        ],
    ];
  }

  @override
  void dispose() {
    for (final block in _fields) {
      for (final (a, b) in block) {
        a.dispose();
        b.dispose();
      }
    }
    super.dispose();
  }

  List<TimerBlockResult> _reviewed() => [
    for (var b = 0; b < widget.results.length; b++)
      widget.results[b].withExercises([
        for (var i = 0; i < widget.results[b].config.exercises.length; i++)
          widget.results[b].config.exercises[i].copyWith(
            reps: () => int.tryParse(_fields[b % _parts][i].$1.text),
            weightKg: () {
              final w = Units.parse(_fields[b % _parts][i].$2.text);
              return w == null ? null : Units.displayToKg(w, _unit);
            },
          ),
      ]),
  ];

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final theme = Theme.of(context);
    final exercises = ref.watch(exerciseByIdProvider).value ?? const {};
    final names = ref.watch(catalogNamesProvider);
    final lang = Localizations.localeOf(context).languageCode;
    final results = widget.results;
    final anyExercise = results.any((r) => r.config.exercises.isNotEmpty);

    /// Lo que se logró en un bloque, si depende de la persona.
    String? achieved(TimerBlockResult r) => switch (r.config.methodology) {
      TimerMethodology.amrap => l.timerRoundsDone(r.amrapRounds),
      TimerMethodology.deathBy => l.timerResultMinutes(r.completedWork.length),
      TimerMethodology.afap || TimerMethodology.chipper => formatClock(r.workS),
      _ => null,
    };

    final repeated = <Widget>[
      if (widget.repeat > 1) ...[
        Text(
          [
            l.timerRepetitions((results.length / widget.blocks.length).ceil()),
            [for (final b in widget.blocks) l.methodology(b.methodology)].join(' → '),
          ].join(' · '),
          key: const Key('timer.repeatSummary'),
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        for (var b = 0; b < _parts; b++)
          if (achieved(results[b]) != null) ...[
            if (widget.blocks.length > 1)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${l.timerPartOf(b + 1, widget.blocks.length)} · ${l.methodology(results[b].config.methodology)}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall,
                ),
              ),
            for (var i = b; i < results.length; i += widget.blocks.length)
              Text(
                l.timerRepetitionResult(i ~/ widget.blocks.length + 1, achieved(results[i])!),
                textAlign: TextAlign.center,
              ),
          ],
      ],
    ];

    final summary = <Widget>[
      if (widget.repeat > 1) ...repeated else
      for (var b = 0; b < results.length; b++)
        Text(
          [
            if (widget.blocks.length > 1) l.timerPartOf(b + 1, widget.blocks.length),
            l.methodology(results[b].config.methodology),
            if (results[b].config.methodology == TimerMethodology.amrap)
              l.timerRoundsDone(results[b].amrapRounds),
            if (results[b].config.methodology == TimerMethodology.deathBy)
              l.timerResultMinutes(results[b].completedWork.length),
          ].join(' · '),
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
    ];

    Widget exerciseRow(int b, int i) {
      final e = results[b].config.exercises[i];
      final ex = exercises[e.exerciseId];
      final type = ex?.exercise.measureType;
      final showReps = type != MeasureType.holdTime && type != MeasureType.distanceTime && type != MeasureType.swim;
      final showWeight = type != MeasureType.distanceTime && type != MeasureType.swim;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Text(
                ex == null ? '…' : names.exercise(ex.exercise, lang),
                style: theme.textTheme.bodyLarge,
              ),
            ),
            const SizedBox(width: 8),
            if (showReps)
              Expanded(
                flex: 2,
                child: TextField(
                  key: Key('review.reps.$b.$i'),
                  controller: _fields[b][i].$1,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l.timerExerciseReps, isDense: true),
                ),
              )
            else
              const Spacer(flex: 2),
            const SizedBox(width: 8),
            if (showWeight)
              Expanded(
                flex: 2,
                child: TextField(
                  key: Key('review.weight.$b.$i'),
                  controller: _fields[b][i].$2,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: l.timerExerciseWeight(Units.weightLabel(_unit)),
                    isDense: true,
                  ),
                ),
              )
            else
              const Spacer(flex: 2),
          ],
        ),
      );
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(24),
        children: [
          Icon(Icons.emoji_events_outlined, size: 72, color: theme.colorScheme.primary),
          const SizedBox(height: 12),
          Text(l.phaseDone, textAlign: TextAlign.center, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 8),
          ...summary,
          const SizedBox(height: 8),
          Text(
            l.timerResultTime(formatClock(widget.totalS)),
            key: const Key('timer.resultTime'),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          if (anyExercise) ...[
            const SizedBox(height: 24),
            Text(l.timerReviewTitle, style: theme.textTheme.titleMedium),
            Text(widget.repeat > 1 ? l.timerReviewHintRepeat : l.timerReviewHint, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            for (var b = 0; b < _parts; b++) ...[
              if (_parts > 1 && results[b].config.exercises.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 8),
                  child: Text(
                    '${l.timerPartOf(b + 1, widget.blocks.length)} · '
                    '${l.methodology(results[b].config.methodology)}',
                    style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary),
                  ),
                ),
              for (var i = 0; i < results[b].config.exercises.length; i++) exerciseRow(b, i),
            ],
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            key: const Key('timer.save'),
            onPressed: widget.saving ? null : () => widget.onSave(_reviewed()),
            icon: const Icon(Icons.save),
            label: Text(l.timerSaveSession),
          ),
          const SizedBox(height: 8),
          TextButton(
            key: const Key('timer.discard'),
            onPressed: widget.onDiscard,
            child: Text(l.timerDiscard),
          ),
        ],
      ),
    );
  }
}
