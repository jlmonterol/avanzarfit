/// Método Bilbo (Jesús María Varela): una serie explosiva por sesión, sin llegar
/// al fallo, con un peso que sube en cada sesión mientras se logre el
/// mínimo de repeticiones. Cuando ya no se logra, termina el ciclo.
library;

import 'one_rm.dart';

/// Peso inicial sugerido: la mitad del 1RM.
const bilboStartPercent = 0.5;
const bilboDefaultMinReps = 15;
const bilboMaxReps = 50;

/// Horas de descanso que pide el método antes de repetir el músculo.
const bilboRestHours = 48;

/// Una serie Bilbo registrada.
typedef BilboSet = ({DateTime date, int cycle, double weightKg, int reps});

/// Lo que toca en el ciclo en curso.
class BilboStatus {
  const BilboStatus({required this.nextWeightKg, required this.cycleEnded, required this.sets});

  /// Peso de la próxima serie; null si el ciclo terminó.
  final double? nextWeightKg;

  /// La última serie no llegó al mínimo de repeticiones.
  final bool cycleEnded;

  /// Series del ciclo en curso, de la primera a la última.
  final List<BilboSet> sets;
}

BilboStatus bilboStatus({
  required int cycle,
  required double startWeightKg,
  required double incrementKg,
  required int minReps,
  required Iterable<BilboSet> sets,
}) {
  final current = [for (final s in sets) if (s.cycle == cycle) s]..sort((a, b) => a.date.compareTo(b.date));
  if (current.isEmpty) return BilboStatus(nextWeightKg: startWeightKg, cycleEnded: false, sets: current);
  final last = current.last;
  if (last.reps < minReps) return BilboStatus(nextWeightKg: null, cycleEnded: true, sets: current);
  return BilboStatus(nextWeightKg: last.weightKg + incrementKg, cycleEnded: false, sets: current);
}

/// Resumen de un ciclo.
class BilboCycle {
  const BilboCycle({
    required this.cycle,
    required this.sessions,
    required this.startWeightKg,
    required this.lastWeightKg,
    required this.bestWeightKg,
    required this.firstReps,
    required this.from,
    required this.to,
  });

  final int cycle, sessions;
  final double startWeightKg, lastWeightKg;

  /// Peso más alto con el que se logró el mínimo de repeticiones (null si
  /// ninguna serie lo logró).
  final double? bestWeightKg;
  final int firstReps;
  final DateTime from, to;
}

/// Ciclos con series, del más reciente al más antiguo.
List<BilboCycle> bilboCycles(Iterable<BilboSet> sets, int minReps) {
  final byCycle = <int, List<BilboSet>>{};
  for (final s in sets) {
    (byCycle[s.cycle] ??= []).add(s);
  }
  final out = <BilboCycle>[];
  for (final e in byCycle.entries) {
    final list = e.value..sort((a, b) => a.date.compareTo(b.date));
    final reached = [for (final s in list) if (s.reps >= minReps) s.weightKg];
    out.add(BilboCycle(
      cycle: e.key,
      sessions: list.length,
      startWeightKg: list.first.weightKg,
      lastWeightKg: list.last.weightKg,
      bestWeightKg: reached.isEmpty ? null : reached.reduce((a, b) => a > b ? a : b),
      firstReps: list.first.reps,
      from: list.first.date,
      to: list.last.date,
    ));
  }
  return out..sort((a, b) => b.cycle.compareTo(a.cycle));
}

/// Peso inicial sugerido a partir del 1RM, redondeado a los discos.
double bilboSuggestedStart(double oneRmKg, double stepKg) {
  final w = roundToStep(oneRmKg * bilboStartPercent, stepKg);
  return w < stepKg ? stepKg : w;
}

/// Si aún no han pasado las horas de descanso desde [last].
bool bilboTooSoon(DateTime? last, DateTime now) =>
    last != null && now.difference(last).inMinutes < bilboRestHours * 60;
