import '../../../core/feedback.dart';
import '../../../data/db/enums.dart';
import 'timer_engine.dart';

/// Qué dice la voz en cada momento de los temporizadores.

/// Al empezar la fase [index]: su nombre, o "Última ronda" en la última.
Voice voiceForPhase(List<TimerPhase> phases, int index, TimerMethodology m) {
  final p = phases[index];
  return switch (p.kind) {
    PhaseKind.prepare => Voice.prepare,
    PhaseKind.rest => Voice.rest,
    PhaseKind.cycleRest => Voice.longRest,
    PhaseKind.finalRest => Voice.finalRest,
    PhaseKind.work => _startsLastRound(phases, index, m) ? Voice.lastRound : Voice.work,
  };
}

/// Primer trabajo de la última ronda. En Death By las rondas son un máximo:
/// no se sabe cuál será la última.
bool _startsLastRound(List<TimerPhase> phases, int index, TimerMethodology m) {
  final p = phases[index];
  if (m == TimerMethodology.deathBy || p.totalRounds < 2) return false;
  if (p.round != p.totalRounds || p.cycle != p.totalCycles) return false;
  // En un circuito la ronda tiene varias estaciones: solo la primera.
  return !phases.take(index).any((q) => q.kind == PhaseKind.work && q.round == p.round && q.cycle == p.cycle);
}

/// "Tres, dos, uno" del final de una fase; null en los demás segundos.
Voice? countdownVoice(int remainingS) => switch (remainingS) {
      3 => Voice.three,
      2 => Voice.two,
      1 => Voice.one,
      _ => null,
    };

/// Avisos a mitad de camino: "Diez segundos" en lo que dura más de medio
/// minuto y, con [halfway], "Mitad del tiempo" desde los dos minutos.
Voice? noticeVoice({required int remainingS, required int totalS, bool halfway = false}) {
  if (remainingS == 10 && totalS > 30) return Voice.tenSeconds;
  if (halfway && totalS >= 120 && remainingS == totalS ~/ 2) return Voice.halfway;
  return null;
}
