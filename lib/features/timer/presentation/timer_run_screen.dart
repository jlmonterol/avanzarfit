import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/feedback.dart';
import '../../../core/labels.dart';
import '../../../core/units.dart';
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

/// Temporizador en marcha, a pantalla completa. El color de fondo cambia
/// con la fase; suena en los 3 últimos segundos y al cambiar de fase.
class TimerRunScreen extends ConsumerStatefulWidget {
  const TimerRunScreen({super.key, required this.config});
  final TimerConfig config;

  @override
  ConsumerState<TimerRunScreen> createState() => _TimerRunScreenState();
}

class _TimerRunScreenState extends ConsumerState<TimerRunScreen> {
  /// Partes de la cadena; con una sola es un temporizador normal.
  late final List<TimerConfig> _blocks = widget.config.blocks;
  late final DateTime Function() _now = ref.read(clockProvider);
  late final DateTime _startedAt = _now();
  int _blockIndex = 0;
  late TimerRun _run = TimerRun(buildPhases(_blocks.first));

  /// Descanso final de la parte actual, mientras corre.
  TimerRun? _restRun;
  final List<TimerBlockResult> _results = [];
  bool _done = false;

  Timer? _ticker;
  TimerSnapshot? _last;
  int _amrapRounds = 0;

  /// Chipper: ejercicios terminados.
  int _chipperDone = 0;
  bool _saving = false;

  TimerConfig get _block => _blocks[_blockIndex];
  TimerMethodology get _m => _block.methodology;
  bool get _hasNext => _blockIndex + 1 < _blocks.length;
  AppFeedback get _feedback => ref.read(feedbackProvider);

  @override
  void initState() {
    super.initState();
    _run.start(_startedAt);
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  TimerRun get _active => _restRun ?? _run;

  void _tick() {
    if (_done) {
      if (mounted) setState(() {});
      return;
    }
    final now = _now();
    final s = _active.snapshot(now);
    final prev = _last;
    if (s.finished) {
      if (_restRun == null) {
        _results.add(_blockResult(now));
        if (_block.finalRestS > 0) {
          _restRun = TimerRun(finalRestPhases(_block))..start(now);
          _feedback.play(Cue.phase);
          _last = _restRun!.snapshot(now);
        } else {
          _nextBlock(now);
        }
      } else {
        _nextBlock(now);
      }
    } else {
      if (prev != null && s.index != prev.index) {
        _feedback.play(Cue.phase);
      } else {
        final r = s.remainingS;
        if (prev != null && r != null && r != prev.remainingS && r >= 1 && r <= 3) {
          _feedback.play(Cue.tick);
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
    _blockIndex++;
    _amrapRounds = 0;
    _chipperDone = 0;
    _run = TimerRun(buildPhases(_block))..start(now);
    _last = _run.snapshot(now);
    _feedback.play(Cue.phase);
  }

  void _finishAll() {
    _done = true;
    _restRun = null;
    _feedback.play(Cue.finish);
  }

  TimerBlockResult _blockResult(DateTime now) => TimerBlockResult(
    config: _block,
    completedWork: _run.completedWork(now),
    amrapRounds: _amrapRounds,
    chipperDone: _m == TimerMethodology.chipper ? _chipperDone : null,
  );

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
      _run.finish(now);
      _results.add(_blockResult(now));
    }
    _finishAll();
    _tick();
  }

  void _chipperNext() {
    final n = _block.exercises.length;
    setState(() => _chipperDone++);
    if (n == 0 || _chipperDone >= n) {
      _run.finish(_now());
    } else {
      _feedback.play(Cue.phase);
    }
    _tick();
  }

  Future<void> _save(List<TimerBlockResult> reviewed) async {
    if (_saving) return;
    setState(() => _saving = true);
    final now = _now();
    final id = await ref
        .read(timerRepositoryProvider)
        .saveChain(
          chain: widget.config,
          blocks: reviewed,
          startedAt: _startedAt,
          // Duración real de la sesión (incluye pausas), no el tiempo del timer.
          endedAt: now,
        );
    if (mounted) context.pushReplacement(Routes.session(id));
  }

  Color _background(ColorScheme cs, TimerSnapshot s) {
    final dark = cs.brightness == Brightness.dark;
    if (_done) return cs.surfaceContainerHighest;
    if (s.paused) return cs.surfaceContainerHigh;
    return switch (s.phase.kind) {
      PhaseKind.prepare => dark ? const Color(0xFF5C4A00) : const Color(0xFFFFE082),
      PhaseKind.work => dark ? const Color(0xFF1B5E20) : const Color(0xFFA5D6A7),
      PhaseKind.rest => dark ? const Color(0xFF0D47A1) : const Color(0xFF90CAF9),
      PhaseKind.cycleRest => dark ? const Color(0xFF311B92) : const Color(0xFFB39DDB),
      PhaseKind.finalRest => dark ? const Color(0xFF004D40) : const Color(0xFF80CBC4),
    };
  }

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
      final b = _blocks[_blockIndex + 1];
      final first = _exerciseName(b, b.exercises.isEmpty ? null : 0);
      return [
        l.timerPartOf(_blockIndex + 2, _blocks.length),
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
    final onBg = cs.onSurface;
    // Fases abiertas (AFAP, Chipper) cuentan hacia arriba; las demás, hacia abajo.
    final big = p.isOpen ? s.elapsedInPhaseS : s.remainingS ?? 0;
    final chipper = _m == TimerMethodology.chipper;
    final exerciseIndex = switch (p.kind) {
      PhaseKind.prepare || PhaseKind.finalRest => null,
      PhaseKind.work when chipper => _chipperDone,
      _ => p.exerciseIndex,
    };
    final name = _exerciseName(_block, exerciseIndex);
    final detail = name == null ? '' : _exerciseDetail(_block, p, exerciseIndex!);
    final nextLine = _done ? null : _nextLine(l, s);

    final Widget body;
    if (_done) {
      body = _Result(
        l: l,
        blocks: _blocks,
        results: _results,
        totalS: _now().difference(_startedAt).inSeconds,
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
      final clock = FittedBox(
        child: Text(
          formatClock(big),
          key: const Key('timer.clock'),
          style: TextStyle(
            fontSize: 140,
            fontWeight: FontWeight.w700,
            color: onBg,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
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
      ];
      final controls = Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton.filledTonal(
            key: const Key('timer.pause'),
            iconSize: 36,
            tooltip: s.paused ? l.timerResume : l.timerPause,
            icon: Icon(s.paused ? Icons.play_arrow : Icons.pause),
            onPressed: () {
              final now = _now();
              s.paused ? _active.resume(now) : _active.pause(now);
              _tick();
            },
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
                      Expanded(child: Center(child: clock)),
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
              Expanded(
                child: Center(
                  child: ShrinkColumn(children: [...header, clock, ...info]),
                ),
              ),
              const SizedBox(height: 12),
              controls,
            ],
          ),
        );
      });
    }

    return KeepScreenOn(
      child: PopScope(
        canPop: _done,
        onPopInvokedWithResult: (didPop, _) async {
          if (!didPop) await _stop();
        },
        child: Scaffold(
          backgroundColor: _background(cs, s),
          body: SafeArea(child: Center(child: body)),
        ),
      ),
    );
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

/// Resumen al terminar, con las repeticiones y el peso de cada ejercicio
/// para confirmarlos antes de guardar.
class _Result extends ConsumerStatefulWidget {
  const _Result({
    required this.l,
    required this.blocks,
    required this.results,
    required this.totalS,
    required this.saving,
    required this.onSave,
    required this.onDiscard,
  });

  final AppLocalizations l;
  final List<TimerConfig> blocks;
  final List<TimerBlockResult> results;
  final int totalS;
  final bool saving;
  final ValueChanged<List<TimerBlockResult>> onSave;
  final VoidCallback onDiscard;

  @override
  ConsumerState<_Result> createState() => _ResultState();
}

class _ResultState extends ConsumerState<_Result> {
  /// Campos de repeticiones y peso por parte y ejercicio.
  late final List<List<(TextEditingController, TextEditingController)>> _fields;
  late final WeightUnit _unit = ref.read(settingsProvider).value?.weightUnit ?? WeightUnit.kg;

  @override
  void initState() {
    super.initState();
    _fields = [
      for (final r in widget.results)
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
            reps: () => int.tryParse(_fields[b][i].$1.text),
            weightKg: () {
              final w = Units.parse(_fields[b][i].$2.text);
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

    final summary = <Widget>[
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
            Text(l.timerReviewHint, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            for (var b = 0; b < results.length; b++) ...[
              if (results.length > 1 && results[b].config.exercises.isNotEmpty)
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
