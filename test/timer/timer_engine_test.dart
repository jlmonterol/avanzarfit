import 'package:avanzarfit/data/db/enums.dart';
import 'package:avanzarfit/features/timer/domain/timer_config.dart';
import 'package:avanzarfit/features/timer/domain/timer_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime(2026, 12, 20, 10);
  DateTime at(num seconds) => t0.add(Duration(milliseconds: (seconds * 1000).round()));
  List<String> kinds(List<TimerPhase> ps) =>
      [for (final p in ps) '${p.kind.name}${p.durationS ?? '∞'}'];

  group('fases por metodología', () {
    test('Tabata: 10 s de preparación y 8 × (20 trabajo / 10 descanso) sin descanso final', () {
      final ps = buildPhases(TimerConfig.defaults(TimerMethodology.tabata));
      expect(ps.first.kind, PhaseKind.prepare);
      expect(ps.where((p) => p.kind == PhaseKind.work), hasLength(8));
      expect(ps.where((p) => p.kind == PhaseKind.rest), hasLength(7));
      expect(ps.last.kind, PhaseKind.work);
      expect(totalDurationS(ps), 10 + 8 * 20 + 7 * 10);
    });

    test('Tabata con 2 bloques agrega el descanso entre bloques', () {
      final c = TimerConfig.defaults(TimerMethodology.tabata)
          .copyWith(prepareS: 0, rounds: 2, cycles: 2, cycleRestS: 60);
      expect(kinds(buildPhases(c)),
          ['work20', 'rest10', 'work20', 'cycleRest60', 'work20', 'rest10', 'work20']);
    });

    test('circuito: estaciones con descanso, vueltas con descanso entre vueltas', () {
      final c = TimerConfig.defaults(TimerMethodology.circuit).copyWith(
        prepareS: 0,
        rounds: 2,
        exercises: const [TimerExercise(exerciseId: 'a'), TimerExercise(exerciseId: 'b')],
      );
      final ps = buildPhases(c);
      expect(kinds(ps), ['work45', 'rest15', 'work45', 'cycleRest90', 'work45', 'rest15', 'work45']);
      expect([for (final p in ps) p.exerciseIndex], [0, 1, 1, 0, 0, 1, 1]);
    });

    test('EMOM alterna los ejercicios minuto a minuto; ETOT usa ventanas de 30 s', () {
      final emom = buildPhases(TimerConfig.defaults(TimerMethodology.emom).copyWith(
        prepareS: 0,
        rounds: 4,
        exercises: const [TimerExercise(exerciseId: 'a'), TimerExercise(exerciseId: 'b')],
      ));
      expect(kinds(emom), List.filled(4, 'work60'));
      expect([for (final p in emom) p.exerciseIndex], [0, 1, 0, 1]);
      final etot = buildPhases(TimerConfig.defaults(TimerMethodology.etot).copyWith(prepareS: 0));
      expect(etot.first.durationS, 30);
      expect(etot, hasLength(20));
    });

    test('Death By suma repeticiones cada minuto', () {
      final ps = buildPhases(TimerConfig.defaults(TimerMethodology.deathBy)
          .copyWith(prepareS: 0, startReps: 2, repsIncrement: 2));
      expect([for (final p in ps.take(4)) p.reps], [2, 4, 6, 8]);
      expect(ps, hasLength(30));
    });

    test('AMRAP es una cuenta regresiva; AFAP y Chipper son abiertos salvo límite', () {
      expect(kinds(buildPhases(TimerConfig.defaults(TimerMethodology.amrap).copyWith(prepareS: 0))),
          ['work720']);
      expect(kinds(buildPhases(TimerConfig.defaults(TimerMethodology.afap))), ['prepare10', 'work∞']);
      expect(
          kinds(buildPhases(
              TimerConfig.defaults(TimerMethodology.chipper).copyWith(timeCapS: () => 900))),
          ['prepare10', 'work900']);
    });

    test('la configuración se guarda y se lee en JSON', () {
      final c = TimerConfig.defaults(TimerMethodology.circuit).copyWith(
        rounds: 4,
        timeCapS: () => 300,
        exercises: const [TimerExercise(exerciseId: 'x', reps: 12, weightKg: 20)],
      );
      final back = TimerConfig.fromJson(c.toJson());
      expect(back.toJson(), c.toJson());
      expect(back.exercises.single.weightKg, 20);
    });
  });

  group('motor', () {
    final tabata = buildPhases(TimerConfig.defaults(TimerMethodology.tabata));

    test('avanza por el reloj: fase, tiempo restante y fin', () {
      final run = TimerRun(tabata)..start(t0);
      var s = run.snapshot(at(3));
      expect((s.phase.kind, s.remainingS), (PhaseKind.prepare, 7));
      s = run.snapshot(at(10));
      expect((s.phase.kind, s.phase.round, s.remainingS), (PhaseKind.work, 1, 20));
      s = run.snapshot(at(10 + 20 + 4.5));
      expect((s.phase.kind, s.remainingS), (PhaseKind.rest, 6));
      s = run.snapshot(at(10 + 8 * 20 + 7 * 10 + 5));
      expect(s.finished, isTrue);
      expect(s.totalElapsedMs, (10 + 8 * 20 + 7 * 10) * 1000);
      expect(run.completedWork(at(999)), hasLength(8));
    });

    test('la pausa congela el tiempo', () {
      final run = TimerRun(tabata)..start(t0);
      run.pause(at(5));
      expect(run.snapshot(at(60)).remainingS, 5);
      run.resume(at(60));
      expect(run.snapshot(at(62)).remainingS, 3);
    });

    test('saltar pasa al inicio de la fase siguiente', () {
      final run = TimerRun(tabata)..start(t0);
      run.skip(at(2));
      final s = run.snapshot(at(2));
      expect((s.phase.kind, s.remainingS), (PhaseKind.work, 20));
      expect(run.snapshot(at(7)).remainingS, 15);
    });

    test('detener a mitad: solo cuentan las fases de trabajo completas', () {
      final run = TimerRun(tabata)..start(t0);
      // Prep 10 + work 20 + rest 10 + 5 s de la segunda ronda.
      run.finish(at(45));
      expect(run.snapshot(at(100)).finished, isTrue);
      expect(run.completedWork(at(100)), hasLength(1));
    });

    test('fase abierta (AFAP): cuenta hacia arriba hasta terminarla', () {
      final run = TimerRun(buildPhases(TimerConfig.defaults(TimerMethodology.afap)))..start(t0);
      var s = run.snapshot(at(10 + 600));
      expect((s.phase.kind, s.remainingS, s.elapsedInPhaseS, s.finished),
          (PhaseKind.work, null, 600, false));
      run.skip(at(10 + 754));
      s = run.snapshot(at(2000));
      expect(s.finished, isTrue);
      expect(s.elapsedInPhaseS, 754);
      expect(run.completedWork(at(2000)), hasLength(1));
    });

    test('Death By: al no completar el minuto 5 se registran 4 minutos', () {
      final run = TimerRun(buildPhases(
          TimerConfig.defaults(TimerMethodology.deathBy).copyWith(prepareS: 0)))
        ..start(t0);
      run.finish(at(4 * 60 + 30));
      final done = run.completedWork(at(999));
      expect([for (final p in done) p.reps], [1, 2, 3, 4]);
    });
  });
}
