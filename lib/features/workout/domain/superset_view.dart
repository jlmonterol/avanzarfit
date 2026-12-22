import 'dart:math' as math;

import '../../../core/supersets.dart';
import '../../../data/db/database.dart';
import '../data/session_repository.dart';

/// Una superserie dentro del entrenamiento: sus ejercicios, la ronda en la
/// que va y cuándo toca descansar.
class SupersetView {
  const SupersetView(this.letter, this.members);
  final int letter;
  final List<SessionExerciseDetail> members;

  String labelOf(int index) => supersetLabel((letter: letter, index: index, size: members.length));

  /// Guarda el descanso de la ronda.
  SessionExerciseDetail get last => members.last;

  /// Descanso después de cada ronda; null = sin cuenta atrás.
  int? get restS {
    final s = roundRest([for (final m in members) m.configuredRestS]) ?? 0;
    return s > 0 ? s : null;
  }

  /// Las rondas cuentan las series sin calentamiento.
  static List<WorkoutSet> _work(SessionExerciseDetail m) => [for (final s in m.sets) if (!s.isWarmup) s];

  int get rounds => members.fold(0, (a, m) => math.max(a, _work(m).length));

  /// Lo que sigue: la primera ronda con una serie sin marcar y el ejercicio
  /// (posición en [members]). Null si está completa.
  ({int round, int member})? get next {
    for (var r = 0; r < rounds; r++) {
      for (final (i, m) in members.indexed) {
        final work = _work(m);
        if (r < work.length && !work[r].completed) return (round: r, member: i);
      }
    }
    return null;
  }

  /// Descanso al marcar [setId]: solo si con ella se completa la ronda. Las
  /// de calentamiento no cierran ronda.
  int? restAfter(String setId) {
    for (final m in members) {
      final r = _work(m).indexWhere((s) => s.id == setId);
      if (r < 0) continue;
      final pending = members.any((o) {
        final work = _work(o);
        return r < work.length && !work[r].completed && work[r].id != setId;
      });
      return pending ? null : restS;
    }
    return null;
  }
}

/// Las superseries de una sesión: por cada ejercicio, la suya o null.
List<SupersetView?> supersetViews(List<SessionExerciseDetail> exercises) {
  final slots = supersetSlots([for (final e in exercises) e.entry.supersetGroup]);
  final views = <int, SupersetView>{};
  return [
    for (final (i, s) in slots.indexed)
      s == null
          ? null
          : views[s.letter] ??=
              SupersetView(s.letter, exercises.sublist(i - s.index, i - s.index + s.size)),
  ];
}
