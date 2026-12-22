import '../../../data/db/enums.dart';

/// Ejercicio dentro de un temporizador: estación de circuito, bloque de
/// EMOM, paso de un Chipper, etc.
class TimerExercise {
  const TimerExercise({required this.exerciseId, this.reps, this.weightKg});

  final String exerciseId;
  final int? reps;

  /// Carga o lastre en kg.
  final double? weightKg;

  TimerExercise copyWith({int? Function()? reps, double? Function()? weightKg}) => TimerExercise(
        exerciseId: exerciseId,
        reps: reps == null ? this.reps : reps(),
        weightKg: weightKg == null ? this.weightKg : weightKg(),
      );

  Map<String, Object?> toJson() => {
        'exerciseId': exerciseId,
        if (reps != null) 'reps': reps,
        if (weightKg != null) 'weightKg': weightKg,
      };

  factory TimerExercise.fromJson(Map<String, Object?> j) => TimerExercise(
        exerciseId: j['exerciseId']! as String,
        reps: (j['reps'] as num?)?.toInt(),
        weightKg: (j['weightKg'] as num?)?.toDouble(),
      );
}

/// Metodologías que se ofrecen (Tabata quedó dentro de Tabata HIIT).
final offeredMethodologies = [
  for (final m in TimerMethodology.values)
    if (m != TimerMethodology.tabata) m,
];

/// Configuración de un temporizador. Cada metodología usa solo algunos
/// campos; [TimerConfig.defaults] da valores típicos para cada una.
class TimerConfig {
  const TimerConfig({
    required this.methodology,
    this.prepareS = 10,
    this.workS = 20,
    this.restS = 10,
    this.rounds = 8,
    this.cycles = 1,
    this.cycleRestS = 60,
    this.intervalS = 60,
    this.timeCapS,
    this.startReps = 1,
    this.repsIncrement = 1,
    this.exercises = const [],
    this.finalRestS = 0,
    this.routineId,
    this.then = const [],
    this.repeat = 1,
  });

  final TimerMethodology methodology;

  /// Cuenta regresiva antes de empezar.
  final int prepareS;

  /// Trabajo y descanso (Tabata, HIIT, circuito).
  final int workS;
  final int restS;

  /// Rondas: intervalos en Tabata/HIIT, vueltas en circuito, minutos en
  /// EMOM/ETOT/Death By (máximo en Death By).
  final int rounds;

  /// Tabata/HIIT: bloques completos repetidos, con [cycleRestS] entre ellos.
  /// Circuito: [cycleRestS] es el descanso entre vueltas.
  final int cycles;
  final int cycleRestS;

  /// Ventana de EMOM (60 s), ETOT (30 s) y Death By (60 s).
  final int intervalS;

  /// Duración del AMRAP; límite opcional en AFAP y Chipper.
  final int? timeCapS;

  /// Death By: repeticiones del primer minuto y cuántas se suman cada minuto.
  final int startReps;
  final int repsIncrement;

  final List<TimerExercise> exercises;

  /// Descanso al terminar el bloque (0 = sin descanso final).
  final int finalRestS;

  /// Rutina de la que salieron los ejercicios: la sesión guardada queda
  /// asociada a ella.
  final String? routineId;

  /// Partes que siguen a esta, en orden, cada una con su metodología,
  /// ejercicios y descanso final. Solo lo usa la primera de la cadena.
  final List<TimerConfig> then;

  /// Cuántas veces se hace la secuencia completa: todas las partes, con su
  /// preparación y sus descansos. Solo lo usa la primera de la cadena.
  final int repeat;

  /// Esta parte sola: sin las siguientes ni repeticiones.
  TimerConfig get single => then.isEmpty && repeat == 1 ? this : copyWith(then: const [], repeat: 1);

  /// Todas las partes de la cadena (una repetición), empezando por esta.
  List<TimerConfig> get blocks => [single, ...then];

  static TimerConfig defaults(TimerMethodology m) => switch (m) {
        TimerMethodology.tabata => TimerConfig(methodology: m),
        // Tabata HIIT: empieza con el Tabata clásico (20 s / 10 s × 8).
        TimerMethodology.hiit => TimerConfig(methodology: m),
        TimerMethodology.circuit =>
          TimerConfig(methodology: m, workS: 45, restS: 15, rounds: 3, cycleRestS: 90),
        TimerMethodology.emom => TimerConfig(methodology: m, rounds: 10),
        TimerMethodology.etot => TimerConfig(methodology: m, rounds: 20, intervalS: 30),
        TimerMethodology.deathBy => TimerConfig(methodology: m, rounds: 30),
        TimerMethodology.amrap => TimerConfig(methodology: m, timeCapS: 12 * 60),
        TimerMethodology.afap => TimerConfig(methodology: m),
        TimerMethodology.chipper => TimerConfig(methodology: m),
      };

  TimerConfig copyWith({
    int? prepareS,
    int? workS,
    int? restS,
    int? rounds,
    int? cycles,
    int? cycleRestS,
    int? intervalS,
    int? Function()? timeCapS,
    int? startReps,
    int? repsIncrement,
    List<TimerExercise>? exercises,
    int? finalRestS,
    String? Function()? routineId,
    List<TimerConfig>? then,
    int? repeat,
  }) =>
      TimerConfig(
        methodology: methodology,
        prepareS: prepareS ?? this.prepareS,
        workS: workS ?? this.workS,
        restS: restS ?? this.restS,
        rounds: rounds ?? this.rounds,
        cycles: cycles ?? this.cycles,
        cycleRestS: cycleRestS ?? this.cycleRestS,
        intervalS: intervalS ?? this.intervalS,
        timeCapS: timeCapS == null ? this.timeCapS : timeCapS(),
        startReps: startReps ?? this.startReps,
        repsIncrement: repsIncrement ?? this.repsIncrement,
        exercises: exercises ?? this.exercises,
        finalRestS: finalRestS ?? this.finalRestS,
        routineId: routineId == null ? this.routineId : routineId(),
        then: then ?? this.then,
        repeat: repeat ?? this.repeat,
      );

  Map<String, Object?> toJson() => {
        'methodology': methodology.name,
        'prepareS': prepareS,
        'workS': workS,
        'restS': restS,
        'rounds': rounds,
        'cycles': cycles,
        'cycleRestS': cycleRestS,
        'intervalS': intervalS,
        if (timeCapS != null) 'timeCapS': timeCapS,
        'startReps': startReps,
        'repsIncrement': repsIncrement,
        'exercises': [for (final e in exercises) e.toJson()],
        if (finalRestS > 0) 'finalRestS': finalRestS,
        if (routineId != null) 'routineId': routineId,
        if (repeat > 1) 'repeat': repeat,
        if (then.isNotEmpty) 'then': [for (final b in then) b.single.toJson()],
      };

  factory TimerConfig.fromJson(Map<String, Object?> j) {
    final saved = TimerMethodology.values.byName(j['methodology']! as String);
    final d = defaults(saved);
    // Lo guardado como Tabata se abre como Tabata HIIT, con los mismos tiempos.
    final m = saved == TimerMethodology.tabata ? TimerMethodology.hiit : saved;
    int i(String k, int fallback) => (j[k] as num?)?.toInt() ?? fallback;
    return TimerConfig(
      methodology: m,
      prepareS: i('prepareS', d.prepareS),
      workS: i('workS', d.workS),
      restS: i('restS', d.restS),
      rounds: i('rounds', d.rounds),
      cycles: i('cycles', d.cycles),
      cycleRestS: i('cycleRestS', d.cycleRestS),
      intervalS: i('intervalS', d.intervalS),
      timeCapS: (j['timeCapS'] as num?)?.toInt(),
      startReps: i('startReps', d.startReps),
      repsIncrement: i('repsIncrement', d.repsIncrement),
      exercises: [
        for (final e in (j['exercises'] as List? ?? const []))
          TimerExercise.fromJson((e as Map).cast<String, Object?>()),
      ],
      finalRestS: i('finalRestS', 0),
      routineId: j['routineId'] as String?,
      repeat: i('repeat', 1),
      then: [
        for (final b in (j['then'] as List? ?? const []))
          TimerConfig.fromJson((b as Map).cast<String, Object?>()).single,
      ],
    );
  }
}
