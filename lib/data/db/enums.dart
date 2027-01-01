/// Enumeraciones guardadas en la base como texto (por nombre).
///
/// Importante: cambiar el nombre de un valor rompe los datos guardados y los
/// respaldos. Solo se agregan valores nuevos, nunca se renombran.
library;

enum Discipline { gym, calisthenics, bands, running, cycling, swimming }

/// Disciplinas deportivas que se eligen en el perfil y en la guía de inicio.
/// `bands` es una categoría exclusiva del catálogo de ejercicios y rutinas.
const profileDisciplines = [
  Discipline.gym,
  Discipline.calisthenics,
  Discipline.running,
  Discipline.cycling,
  Discipline.swimming,
];

/// Disciplina que representa a un entrenamiento o a una rutina: la de la
/// mayoría de sus ejercicios; si empatan, la del primero. Sin ejercicios,
/// gimnasio.
Discipline dominantDiscipline(Iterable<Discipline> disciplines) {
  final count = <Discipline, int>{};
  Discipline? first;
  for (final d in disciplines) {
    first ??= d;
    count[d] = (count[d] ?? 0) + 1;
  }
  if (first == null) return Discipline.gym;
  var best = first;
  for (final e in count.entries) {
    if (e.value > count[best]!) best = e.key;
  }
  return best;
}

enum Goal { muscleGain, fatLoss, definition }

/// Sexo, para fórmulas que lo usan (calorías). Opcional en el perfil.
enum Sex { male, female }

/// Cómo se mide un ejercicio, y por lo tanto qué campos pide el registro.
enum MeasureType {
  /// Series de repeticiones con carga (gimnasio).
  weightReps,

  /// Repeticiones con peso corporal y lastre opcional (calistenia).
  bodyweightReps,

  /// Tiempo sostenido, ej. plancha o L-sit.
  holdTime,

  /// Distancia y tiempo (running y ciclismo).
  distanceTime,

  /// Natación: bloques de repeticiones × distancia con salida, descanso y
  /// tiempo (v9).
  swim,
}

/// Parte de una sesión de natación.
enum SwimBlock {
  /// Calentamiento.
  warmup,

  /// Técnica (drills).
  drill,

  /// Patada (con tabla o aletas).
  kick,

  /// Tracción (pull buoy, palas).
  pull,

  /// Serie principal.
  main,

  /// Vuelta a la calma.
  cooldown,
}

/// Unidad de la piscina: metros o yardas.
enum PoolUnit { m, yd }

/// Tipo de división (cómo se reparten las rutinas en la semana).
enum SplitType { ppl, upperLower, fullBody, broSplit, hybrid }

enum SessionSource { manual, timer }

enum TimerMethodology {
  /// Ya no se ofrece: se unió con HIIT en "Tabata HIIT". Se conserva para
  /// leer configuraciones guardadas antes.
  tabata,
  emom,
  amrap,
  afap,
  hiit,
  chipper,
  deathBy,
  etot,
  circuit,
}

enum AppThemeMode { system, light, dark }

enum WeightUnit { kg, lb }

/// Unidad de distancia (cardio). Con metros, el ritmo se da por km.
enum DistanceUnit { km, mi, m }

/// Tiempo de comida de un plato guardado.
enum MealTime { breakfast, midMorning, brunch, lunch, afternoon, dinner }

/// Contornos del cuerpo que se miden con cinta (v18).
enum BodySite {
  neck,
  chest,
  waist,
  hip,
  armLeft,
  armRight,
  thighLeft,
  thighRight,
  calfLeft,
  calfRight,
}

/// Qué persigue una meta (v19).
enum GoalKind {
  /// Peso en un ejercicio con un mínimo de repeticiones.
  strength,

  /// Repeticiones en una serie.
  reps,

  /// Tiempo sostenido en una serie.
  hold,

  /// Distancia en una sesión.
  distance,

  /// Una distancia en cierto tiempo.
  distanceTime,
  bodyWeight,
  bodyFat,

  /// Un contorno del cuerpo.
  measure,

  /// Días de entrenamiento por semana, varias semanas seguidas.
  consistency,
}
