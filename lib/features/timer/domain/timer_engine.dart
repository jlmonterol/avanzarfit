import '../../../data/db/enums.dart';
import 'timer_config.dart';

/// [finalRest] es el descanso al terminar una parte; corre aparte, después
/// de ella (ver [finalRestPhases]).
enum PhaseKind { prepare, work, rest, cycleRest, finalRest }

/// Una fase del temporizador. [durationS] null = fase abierta que cuenta
/// hacia arriba hasta que la persona la termina (AFAP, Chipper).
class TimerPhase {
  const TimerPhase({
    required this.kind,
    required this.durationS,
    this.round = 0,
    this.totalRounds = 0,
    this.cycle = 0,
    this.totalCycles = 0,
    this.exerciseIndex,
    this.reps,
  });

  final PhaseKind kind;
  final int? durationS;

  /// Ronda actual (desde 1) y total, para mostrar "3 / 8".
  final int round;
  final int totalRounds;
  final int cycle;
  final int totalCycles;

  /// Ejercicio de la configuración que toca en esta fase, si hay.
  final int? exerciseIndex;

  /// Repeticiones de esta fase (Death By).
  final int? reps;

  bool get isOpen => durationS == null;
}

/// Traduce una configuración a la secuencia de fases que recorre el motor.
List<TimerPhase> buildPhases(TimerConfig c) {
  final phases = <TimerPhase>[];
  if (c.prepareS > 0) phases.add(TimerPhase(kind: PhaseKind.prepare, durationS: c.prepareS));
  final n = c.exercises.length;
  int? ex(int i) => n == 0 ? null : i % n;

  switch (c.methodology) {
    case TimerMethodology.tabata:
    case TimerMethodology.hiit:
      for (var cy = 1; cy <= c.cycles; cy++) {
        for (var r = 1; r <= c.rounds; r++) {
          phases.add(TimerPhase(
            kind: PhaseKind.work,
            durationS: c.workS,
            round: r,
            totalRounds: c.rounds,
            cycle: cy,
            totalCycles: c.cycles,
            exerciseIndex: ex(r - 1),
          ));
          final lastInCycle = r == c.rounds;
          if (!lastInCycle && c.restS > 0) {
            phases.add(TimerPhase(
              kind: PhaseKind.rest,
              durationS: c.restS,
              round: r,
              totalRounds: c.rounds,
              cycle: cy,
              totalCycles: c.cycles,
              exerciseIndex: ex(r),
            ));
          }
        }
        if (cy < c.cycles && c.cycleRestS > 0) {
          phases.add(TimerPhase(
            kind: PhaseKind.cycleRest,
            durationS: c.cycleRestS,
            cycle: cy,
            totalCycles: c.cycles,
            exerciseIndex: ex(0),
          ));
        }
      }
    case TimerMethodology.circuit:
      final stations = n == 0 ? 1 : n;
      for (var r = 1; r <= c.rounds; r++) {
        for (var s = 0; s < stations; s++) {
          phases.add(TimerPhase(
            kind: PhaseKind.work,
            durationS: c.workS,
            round: r,
            totalRounds: c.rounds,
            exerciseIndex: ex(s),
          ));
          if (s < stations - 1 && c.restS > 0) {
            phases.add(TimerPhase(
              kind: PhaseKind.rest,
              durationS: c.restS,
              round: r,
              totalRounds: c.rounds,
              exerciseIndex: ex(s + 1),
            ));
          }
        }
        if (r < c.rounds && c.cycleRestS > 0) {
          phases.add(TimerPhase(
            kind: PhaseKind.cycleRest,
            durationS: c.cycleRestS,
            round: r,
            totalRounds: c.rounds,
            exerciseIndex: ex(0),
          ));
        }
      }
    case TimerMethodology.emom:
    case TimerMethodology.etot:
      // Una ventana por ronda: se hace el bloque y se descansa lo que sobra.
      // Con varios ejercicios se alternan ventana a ventana.
      for (var r = 1; r <= c.rounds; r++) {
        phases.add(TimerPhase(
          kind: PhaseKind.work,
          durationS: c.intervalS,
          round: r,
          totalRounds: c.rounds,
          exerciseIndex: ex(r - 1),
        ));
      }
    case TimerMethodology.deathBy:
      // Cada minuto suma repeticiones hasta que no se completa; [rounds] es
      // el máximo de minutos.
      for (var r = 1; r <= c.rounds; r++) {
        phases.add(TimerPhase(
          kind: PhaseKind.work,
          durationS: c.intervalS,
          round: r,
          totalRounds: c.rounds,
          exerciseIndex: ex(0),
          reps: c.startReps + (r - 1) * c.repsIncrement,
        ));
      }
    case TimerMethodology.amrap:
      phases.add(TimerPhase(kind: PhaseKind.work, durationS: c.timeCapS ?? 12 * 60));
    case TimerMethodology.afap:
    case TimerMethodology.chipper:
      phases.add(TimerPhase(kind: PhaseKind.work, durationS: c.timeCapS, exerciseIndex: ex(0)));
  }
  return phases;
}

/// Descanso final de una parte como una fase propia, para recorrerlo con su
/// propio [TimerRun] (se puede pausar o saltar). Vacío si no tiene.
List<TimerPhase> finalRestPhases(TimerConfig c) => [
      if (c.finalRestS > 0) TimerPhase(kind: PhaseKind.finalRest, durationS: c.finalRestS),
    ];

/// Duración total en segundos, o null si termina cuando la persona decide.
int? totalDurationS(List<TimerPhase> phases) {
  var total = 0;
  for (final p in phases) {
    if (p.durationS == null) return null;
    total += p.durationS!;
  }
  return total;
}

/// Si la parte puede acabar antes de tiempo porque la persona lo decide: su
/// duración es solo un máximo.
bool endsEarly(TimerMethodology m) => switch (m) {
      TimerMethodology.afap || TimerMethodology.chipper || TimerMethodology.deathBy => true,
      _ => false,
    };

/// Estado del temporizador en un instante.
class TimerSnapshot {
  const TimerSnapshot({
    required this.index,
    required this.elapsedInPhaseMs,
    required this.totalElapsedMs,
    required this.finished,
    required this.paused,
    required this.phase,
  });

  final int index;
  final int elapsedInPhaseMs;
  final int totalElapsedMs;
  final bool finished;
  final bool paused;
  final TimerPhase phase;

  /// Segundos que faltan en la fase (redondeado hacia arriba), o null si es
  /// una fase abierta.
  int? get remainingS => phase.durationS == null
      ? null
      : ((phase.durationS! * 1000 - elapsedInPhaseMs) / 1000).ceil().clamp(0, phase.durationS!);

  /// Parte de la fase que ya pasó, de 0 a 1. Una fase abierta da una vuelta
  /// por minuto.
  double get fraction {
    final d = phase.durationS;
    if (d == null) return elapsedInPhaseMs % 60000 / 60000;
    return d == 0 ? 1 : (elapsedInPhaseMs / (d * 1000)).clamp(0.0, 1.0);
  }

  /// Segundos transcurridos en la fase.
  int get elapsedInPhaseS => elapsedInPhaseMs ~/ 1000;
}

/// Recorre las fases contra el reloj del sistema: el tiempo se calcula a
/// partir de la hora de inicio, no sumando ticks, así no se desfasa si la
/// app queda en segundo plano. Pausa, salto y fin se guardan como ajustes
/// a ese cálculo.
class TimerRun {
  TimerRun(this.phases) : assert(phases.isNotEmpty) {
    var acc = 0;
    for (final p in phases) {
      _starts.add(acc);
      acc += (p.durationS ?? 0) * 1000;
    }
  }

  final List<TimerPhase> phases;
  final List<int> _starts = [];

  DateTime? _startedAt;
  DateTime? _pausedAt;
  int _pausedMs = 0;

  /// Milisegundos agregados al saltar fases.
  int _skipMs = 0;

  /// Fin manual (terminar fase abierta, detener o "no completé").
  int? _finishedAtMs;

  bool get started => _startedAt != null;
  bool get isPaused => _pausedAt != null;

  void start(DateTime now) => _startedAt ??= now;

  void pause(DateTime now) {
    if (_startedAt == null || _pausedAt != null || _finishedAtMs != null) return;
    _pausedAt = now;
  }

  void resume(DateTime now) {
    if (_pausedAt == null) return;
    _pausedMs += now.difference(_pausedAt!).inMilliseconds;
    _pausedAt = null;
  }

  int _elapsedMs(DateTime now) {
    if (_startedAt == null) return 0;
    if (_finishedAtMs != null) return _finishedAtMs!;
    final ref = _pausedAt ?? now;
    return ref.difference(_startedAt!).inMilliseconds - _pausedMs + _skipMs;
  }

  /// Pasa a la fase siguiente. En la última (o en una abierta) termina.
  void skip(DateTime now) {
    final s = snapshot(now);
    if (s.finished) return;
    if (s.phase.isOpen || s.index == phases.length - 1) {
      finish(now);
      return;
    }
    _skipMs += _starts[s.index + 1] - _elapsedMs(now);
  }

  /// Termina en este instante (lo hecho hasta aquí queda registrado).
  void finish(DateTime now) {
    if (_finishedAtMs != null) return;
    _finishedAtMs = _elapsedMs(now);
    _pausedAt = null;
  }

  /// Milisegundos realmente corridos con el temporizador activo: descuenta
  /// pausas, tiempo saltado entre fases y cualquier exceso tras terminar.
  int activeDurationMs(DateTime now) {
    final ms = snapshot(now).totalElapsedMs - _skipMs;
    return ms < 0 ? 0 : ms;
  }

  TimerSnapshot snapshot(DateTime now) {
    final elapsed = _elapsedMs(now);
    final manualEnd = _finishedAtMs != null;
    // Fase actual: la última que ya empezó.
    var i = 0;
    while (i + 1 < phases.length && _starts[i + 1] <= elapsed) {
      final p = phases[i];
      if (p.isOpen) break;
      i++;
    }
    final phase = phases[i];
    var inPhase = elapsed - _starts[i];
    var finished = manualEnd;
    if (phase.durationS != null && inPhase >= phase.durationS! * 1000) {
      // Pasó el final de la última fase con duración.
      if (i == phases.length - 1) {
        finished = true;
        inPhase = phase.durationS! * 1000;
      }
    }
    return TimerSnapshot(
      index: i,
      elapsedInPhaseMs: inPhase,
      totalElapsedMs: finished && !manualEnd ? _starts[i] + inPhase : elapsed,
      finished: finished,
      paused: isPaused,
      phase: phase,
    );
  }

  /// Fases de trabajo terminadas (completas) por índice de ejercicio, para
  /// registrar series al guardar. Una fase abierta o interrumpida cuenta si
  /// ya empezó.
  List<TimerPhase> completedWork(DateTime now) {
    final s = snapshot(now);
    final done = <TimerPhase>[];
    for (var i = 0; i < phases.length; i++) {
      final p = phases[i];
      if (p.kind != PhaseKind.work) continue;
      final complete = i < s.index || (i == s.index && (s.finished && !_isManualCut(s, p)));
      if (complete) done.add(p);
    }
    return done;
  }

  /// En una fase con duración, terminar a mitad no la cuenta como hecha;
  /// en una abierta sí (se terminó al marcarla).
  bool _isManualCut(TimerSnapshot s, TimerPhase p) =>
      p.durationS != null && s.elapsedInPhaseMs < p.durationS! * 1000;
}
