import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'converters.dart';
import 'enums.dart';

const _uuid = Uuid();

/// Públicas porque el código generado por drift las referencia.
String newId() => _uuid.v4();
DateTime nowUtc() => DateTime.now().toUtc();

/// Identificador UUID en texto: permite fusionar respaldos sin duplicar.
mixin UuidPrimaryKey on Table {
  TextColumn get id => text().clientDefault(newId)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Fechas de creación y modificación en UTC. Al fusionar un respaldo, si un
/// registro existe en ambos lados gana el `updatedAt` más reciente.
mixin Timestamps on Table {
  DateTimeColumn get createdAt => dateTime().clientDefault(nowUtc)();
  DateTimeColumn get updatedAt => dateTime().clientDefault(nowUtc)();
}

// ---------------------------------------------------------------------------
// Ajustes y perfil
// ---------------------------------------------------------------------------

/// Preferencias del equipo (una sola fila, id = 1). No viajan en el respaldo:
/// cada equipo conserva su idioma, tema y unidades.
class AppSettings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// Código de idioma ('es', 'en'); null = idioma del sistema.
  TextColumn get language => text().nullable()();
  TextColumn get themeMode =>
      textEnum<AppThemeMode>().withDefault(Constant(AppThemeMode.system.name))();
  TextColumn get weightUnit =>
      textEnum<WeightUnit>().withDefault(Constant(WeightUnit.kg.name))();
  TextColumn get distanceUnit =>
      textEnum<DistanceUnit>().withDefault(Constant(DistanceUnit.km.name))();

  /// Últimos datos de la calculadora de calorías y proteína (JSON).
  TextColumn get energyJson => text().nullable()();

  /// Plato de la calculadora nutricional y su modelo (v12), en JSON.
  TextColumn get nutritionJson => text().nullable()();

  /// Días de descanso de la programación (1 = lunes … 7 = domingo),
  /// separados por comas (v13).
  TextColumn get restWeekdays => text().withDefault(const Constant(''))();

  /// Qué secciones lleva el informe (v14), en JSON; null = las de siempre.
  TextColumn get reportOptionsJson => text().nullable()();

  /// Rango de referencia de series por grupo muscular a la semana (v6).
  IntColumn get weeklySetsMin => integer().withDefault(const Constant(12))();
  IntColumn get weeklySetsMax => integer().withDefault(const Constant(20))();

  /// Piscina para natación (v9): unidad y largo (25 o 50).
  TextColumn get poolUnit => textEnum<PoolUnit>().withDefault(Constant(PoolUnit.m.name))();
  IntColumn get poolLength => integer().withDefault(const Constant(25))();

  /// Preguntar el esfuerzo (RIR) al marcar cada serie (v16).
  BoolColumn get rirEnabled => boolean().withDefault(const Constant(false))();

  /// Mostrar la sugerencia de progresión al entrenar (v16).
  BoolColumn get progressionHints => boolean().withDefault(const Constant(true))();

  /// Tema de colores de la app (v23); ver `AppColor`.
  TextColumn get appColor => text().withDefault(const Constant('green'))();

  /// Si se celebran los logros al ganarlos (v23).
  BoolColumn get celebrations => boolean().withDefault(const Constant(true))();

  /// Esquema de colores de los temporizadores (v20); ver `TimerSchemeId`.
  TextColumn get timerColors => text().withDefault(const Constant('classic'))();

  /// Voz en los temporizadores, además de los pitidos (v21).
  BoolColumn get timerVoice => boolean().withDefault(const Constant(true))();

  /// Registro de comida (v24): vista en resumen (anillos) o con detalle.
  /// `foodOnHome` ya no se usa: desde la v27 está en [homeParts].
  BoolColumn get foodSummaryView => boolean().withDefault(const Constant(false))();
  BoolColumn get foodOnHome => boolean().withDefault(const Constant(true))();

  /// Copia automática de este equipo (v25), en JSON; ver `BackupPlan`.
  TextColumn get backupJson => text().nullable()();

  /// Recordatorio para entrenar (v26), en JSON; ver `ReminderPlan`.
  TextColumn get reminderJson => text().nullable()();

  /// Apartados visibles en Inicio (v27), separados por comas; ver `HomePart`.
  TextColumn get homeParts => text().withDefault(const Constant('tip'))();

  /// Ya se vio la guía de la primera vez (v15).
  BoolColumn get welcomeDone => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Perfil de la persona (una sola fila). Fecha de nacimiento, estatura y peso
/// son datos de salud: solo salen del equipo en un respaldo que ella exporte.
class Profiles extends Table with UuidPrimaryKey, Timestamps {
  TextColumn get firstName => text().withDefault(const Constant(''))();
  TextColumn get lastName => text().withDefault(const Constant(''))();
  DateTimeColumn get birthDate => dateTime().nullable()();
  RealColumn get heightCm => real().nullable()();
  TextColumn get goal => textEnum<Goal>().nullable()();
  TextColumn get disciplines => text()
      .map(const DisciplineSetConverter())
      .withDefault(const Constant(''))();

  /// Nombre del archivo de la foto de perfil (carpeta de fotos de la app).
  TextColumn get photo => text().nullable()();

  /// Opcional: lo usa la calculadora de calorías.
  TextColumn get sex => textEnum<Sex>().nullable()();
}

/// Fotos de progreso de un día: frontal y lateral de cuerpo completo. Los
/// valores son nombres de archivo en la carpeta de fotos de la app.
@TableIndex(name: 'idx_progress_photo_date', columns: {#date})
class ProgressPhotos extends Table with UuidPrimaryKey, Timestamps {
  DateTimeColumn get date => dateTime()();
  TextColumn get front => text().nullable()();
  TextColumn get side => text().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
}

@TableIndex(name: 'idx_body_weight_date', columns: {#date})
class BodyWeightEntries extends Table with UuidPrimaryKey, Timestamps {
  DateTimeColumn get date => dateTime()();
  RealColumn get weightKg => real()();

  /// Composición corporal opcional, del mismo pesaje (v10): masa muscular
  /// y masa esquelética en kg, grasa corporal en %.
  RealColumn get muscleMassKg => real().nullable()();
  RealColumn get bodyFatPct => real().nullable()();
  RealColumn get skeletalMassKg => real().nullable()();
}

/// Medida de un contorno del cuerpo (v18), siempre en cm. Un registro por
/// contorno y día.
@TableIndex(name: 'idx_body_measurements_site_date', columns: {#site, #date})
class BodyMeasurements extends Table with UuidPrimaryKey, Timestamps {
  DateTimeColumn get date => dateTime()();
  TextColumn get site => textEnum<BodySite>()();
  RealColumn get valueCm => real()();
}

// ---------------------------------------------------------------------------
// Catálogo
// ---------------------------------------------------------------------------

/// Grupo muscular. Los del catálogo base tienen `builtinKey` (su nombre se
/// traduce en la app); los propios tienen `name`.
class MuscleGroups extends Table with UuidPrimaryKey, Timestamps {
  TextColumn get builtinKey => text().nullable().unique()();
  TextColumn get name => text().nullable()();
}

class Exercises extends Table with UuidPrimaryKey, Timestamps {
  TextColumn get builtinKey => text().nullable().unique()();

  /// Nombre de los ejercicios propios. En los base se usa la traducción de
  /// `builtinKey` y este campo queda como respaldo.
  TextColumn get name => text()();
  TextColumn get discipline => textEnum<Discipline>()();
  TextColumn get measureType => textEnum<MeasureType>()();

  /// Si es verdadero, el peso corporal se suma a la carga al calcular volumen.
  BoolColumn get usesBodyweight =>
      boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  /// Otros nombres de un ejercicio propio, separados por comas (ej. "Dips,
  /// Fondos"), para encontrarlo al buscar. Los del catálogo base vienen en la
  /// semilla. Agregado en el esquema v4.
  TextColumn get aliases => text().withDefault(const Constant(''))();

  /// Unidad en la que se anota el peso de este ejercicio (ej. una máquina
  /// con discos en libras). Null = la de Ajustes. Solo cambia cómo se
  /// escribe y se ve: la base guarda siempre kg. Agregado en el esquema v11.
  TextColumn get weightUnit => textEnum<WeightUnit>().nullable()();

  /// Cuánto sube el peso en la sugerencia de progresión, en kg (v16). Null =
  /// el paso por defecto; 0 = no sugerir en este ejercicio.
  RealColumn get progressionStepKg => real().nullable()();
}

class ExerciseMuscleGroups extends Table {
  TextColumn get exerciseId =>
      text().references(Exercises, #id, onDelete: KeyAction.cascade)();
  TextColumn get muscleGroupId =>
      text().references(MuscleGroups, #id, onDelete: KeyAction.cascade)();
  BoolColumn get isPrimary => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {exerciseId, muscleGroupId};
}

/// Meta (v19). El avance y la fecha en que se logró no se guardan: se
/// calculan con los registros. Los valores van en unidades internas (kg, cm,
/// metros, segundos, %).
class UserGoals extends Table with UuidPrimaryKey, Timestamps {
  TextColumn get kind => textEnum<GoalKind>()();
  TextColumn get exerciseId => text().nullable().references(Exercises, #id)();
  TextColumn get site => textEnum<BodySite>().nullable()();

  /// Lo que se quiere alcanzar; en constancia, los días por semana y en
  /// distancia con tiempo, los segundos.
  RealColumn get target => real()();

  /// Repeticiones mínimas con el peso (fuerza).
  IntColumn get minReps => integer().nullable()();

  /// Distancia que se quiere hacer en el tiempo [target].
  RealColumn get distanceM => real().nullable()();

  /// Semanas seguidas (constancia).
  IntColumn get weeks => integer().nullable()();

  /// Valor que se tenía al crearla; null si no había registros.
  RealColumn get startValue => real().nullable()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get deadline => dateTime().nullable()();

  /// Si se muestra en Inicio (hasta dos).
  BoolColumn get onHome => boolean().withDefault(const Constant(false))();
}

/// Logros ya celebrados (v23). El id es la clave del logro (`bench.100`). Si
/// está ganado o no se calcula con el historial.
class SeenAchievements extends Table with UuidPrimaryKey, Timestamps {}

/// Días programados de una semana (v23), para saber si se cumplió aunque la
/// programación cambie después. El id es la fecha de su lunes (`2026-12-28`).
class WeekPlans extends Table with UuidPrimaryKey, Timestamps {
  /// Días separados por comas (1 = lunes).
  TextColumn get weekdays => text()();
}

// ---------------------------------------------------------------------------
// Rutinas
// ---------------------------------------------------------------------------

/// División: grupo de rutinas que rotan en orden (ej. Torso-Pierna con
/// Torso A, Pierna A, Torso B, Pierna B). Agregada en el esquema v2.
class Splits extends Table with UuidPrimaryKey, Timestamps {
  TextColumn get name => text()();
  TextColumn get type => textEnum<SplitType>()();

  /// Variante de la plantilla del tipo (ej. 'ul4' = Torso A, Pierna A, Torso
  /// B, Pierna B). Null en las anteriores al esquema v4: se usa la primera.
  TextColumn get variant => text().nullable()();
  TextColumn get notes => text().nullable()();

  /// La división activa define la rotación que sugiere Inicio. Solo una a la vez.
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

/// Rutina: plantilla de una sesión. No lleva días; la programación es aparte.
class Routines extends Table with UuidPrimaryKey, Timestamps {
  TextColumn get name => text()();
  TextColumn get notes => text().nullable()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  /// División a la que pertenece y su lugar en la rotación (esquema v2).
  TextColumn get splitId => text()
      .nullable()
      .references(Splits, #id, onDelete: KeyAction.setNull)();
  IntColumn get splitPosition => integer().nullable()();
}

/// Programación opcional: qué rutina toca cada día (1 = lunes … 7 = domingo).
/// La app asigna como máximo una rutina por día.
class RoutineWeekdays extends Table {
  TextColumn get routineId =>
      text().references(Routines, #id, onDelete: KeyAction.cascade)();
  IntColumn get weekday =>
      integer().check(const CustomExpression<bool>('weekday BETWEEN 1 AND 7'))();

  @override
  Set<Column<Object>> get primaryKey => {routineId, weekday};
}

@TableIndex(name: 'idx_routine_items_routine', columns: {#routineId})
class RoutineItems extends Table with UuidPrimaryKey, Timestamps {
  TextColumn get routineId =>
      text().references(Routines, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get exerciseId => text().references(Exercises, #id)();
  IntColumn get targetSets => integer().nullable()();
  IntColumn get targetRepsMin => integer().nullable()();
  IntColumn get targetRepsMax => integer().nullable()();
  RealColumn get targetWeightKg => real().nullable()();
  IntColumn get targetHoldS => integer().nullable()();
  RealColumn get targetDistanceM => real().nullable()();
  IntColumn get targetDurationS => integer().nullable()();
  IntColumn get restS => integer().nullable()();

  /// Ejercicios con el mismo número se hacen en superserie.
  IntColumn get supersetGroup => integer().nullable()();
  TextColumn get notes => text().nullable()();

  /// Bloque de natación (v9); en natación [targetSets] son repeticiones,
  /// [targetDistanceM] la distancia de cada una y [targetDurationS] la salida.
  TextColumn get swimBlock => textEnum<SwimBlock>().nullable()();
}

// ---------------------------------------------------------------------------
// Sesiones (todo entrenamiento, incluido el del temporizador)
// ---------------------------------------------------------------------------

@TableIndex(name: 'idx_sessions_started', columns: {#startedAt})
class Sessions extends Table with UuidPrimaryKey, Timestamps {
  TextColumn get routineId => text()
      .nullable()
      .references(Routines, #id, onDelete: KeyAction.setNull)();
  TextColumn get source => textEnum<SessionSource>()
      .withDefault(Constant(SessionSource.manual.name))();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  TextColumn get notes => text().nullable()();

  /// Peso corporal vigente en la fecha de la sesión (para el volumen).
  RealColumn get bodyweightKg => real().nullable()();

  /// Configuración del temporizador, si la sesión vino de él.
  TextColumn get timerConfigJson => text().nullable()();
}

@TableIndex(name: 'idx_session_exercises_session', columns: {#sessionId})
@TableIndex(name: 'idx_session_exercises_exercise', columns: {#exerciseId})
class SessionExercises extends Table with UuidPrimaryKey, Timestamps {
  TextColumn get sessionId =>
      text().references(Sessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId => text().references(Exercises, #id)();
  IntColumn get position => integer()();
  TextColumn get notes => text().nullable()();

  /// Descanso automático elegido durante el entrenamiento (v13): null = el
  /// de la rutina; 0 = ninguno; > 0 = segundos al marcar cada serie.
  IntColumn get restS => integer().nullable()();

  /// Superserie dentro de este entrenamiento (v17), copiada de la rutina:
  /// ejercicios seguidos con el mismo número.
  IntColumn get supersetGroup => integer().nullable()();
}

/// Serie de fuerza o calistenia.
@TableIndex(name: 'idx_sets_session_exercise', columns: {#sessionExerciseId})
class WorkoutSets extends Table with UuidPrimaryKey, Timestamps {
  TextColumn get sessionExerciseId =>
      text().references(SessionExercises, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  IntColumn get reps => integer().nullable()();

  /// Carga (gimnasio) o lastre (calistenia), en kg.
  RealColumn get weightKg => real().nullable()();

  /// Tiempo sostenido, en segundos.
  IntColumn get holdS => integer().nullable()();
  BoolColumn get isWarmup => boolean().withDefault(const Constant(false))();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();

  /// Serie llevada al fallo (esquema v8).
  BoolColumn get isFailure => boolean().withDefault(const Constant(false))();

  /// Repeticiones en reserva (v16): cuántas más se habrían podido hacer.
  /// 0 = al fallo (igual que [isFailure]); 4 = 4 o más; null = sin anotar.
  IntColumn get rir => integer().nullable()();

  /// Cuándo se marcó como hecha (v14), para medir el descanso real.
  DateTimeColumn get completedAt => dateTime().nullable()();
}

/// Serie de natación (v9): [reps] × [distanceM] (por repetición, siempre en
/// metros), con salida cada [sendOffS] o [restS] de descanso, y el tiempo
/// promedio por repetición [timeS].
@TableIndex(name: 'idx_swim_session_exercise', columns: {#sessionExerciseId})
class SwimSets extends Table with UuidPrimaryKey, Timestamps {
  TextColumn get sessionExerciseId =>
      text().references(SessionExercises, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get block => textEnum<SwimBlock>().withDefault(Constant(SwimBlock.main.name))();
  IntColumn get reps => integer().withDefault(const Constant(1))();
  RealColumn get distanceM => real()();
  IntColumn get sendOffS => integer().nullable()();
  IntColumn get restS => integer().nullable()();
  IntColumn get timeS => integer().nullable()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
}

/// Tramo de running o ciclismo.
@TableIndex(name: 'idx_cardio_session_exercise', columns: {#sessionExerciseId})
class CardioSegments extends Table with UuidPrimaryKey, Timestamps {
  TextColumn get sessionExerciseId =>
      text().references(SessionExercises, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  RealColumn get distanceM => real()();

  /// Tiempo del tramo; opcional desde v14 (el corredor puede no tenerlo).
  IntColumn get durationS => integer().nullable()();
}

/// Plato guardado de la calculadora nutricional (v14): nombre, tiempo de
/// comida y los alimentos con su cantidad y medida, en JSON.
class SavedPlates extends Table with UuidPrimaryKey, Timestamps {
  TextColumn get name => text()();
  TextColumn get meal => textEnum<MealTime>()();
  TextColumn get itemsJson => text()();
}

/// Alimento propio (v24): lo que dice la etiqueta de una porción.
class CustomFoods extends Table with UuidPrimaryKey, Timestamps {
  TextColumn get name => text()();
  TextColumn get portionName => text()();
  RealColumn get portionGrams => real()();
  RealColumn get kcal => real()();
  RealColumn get proteinG => real()();
  RealColumn get carbsG => real()();
  RealColumn get fatG => real()();
}

/// Lo que se comió (v24). Guarda sus propios valores: el historial no cambia
/// si después se corrige o se borra el alimento.
@TableIndex(name: 'idx_food_entries_day', columns: {#day})
class FoodEntries extends Table with UuidPrimaryKey, Timestamps {
  /// Día local, como `2026-12-31`: no se mueve al cambiar de zona horaria.
  TextColumn get day => text()();
  TextColumn get meal => textEnum<MealTime>()();
  TextColumn get name => text()();

  /// De dónde salió: la base de fábrica o un alimento propio. Sin clave
  /// foránea, porque el alimento se puede borrar.
  IntColumn get foodId => integer().nullable()();
  TextColumn get customFoodId => text().nullable()();
  RealColumn get qty => real()();

  /// Medida elegida (nombre en inglés, como en los platos) y cuánto pesa.
  TextColumn get measure => text()();
  RealColumn get unitGrams => real()();
  RealColumn get kcal => real()();
  RealColumn get proteinG => real()();
  RealColumn get carbsG => real()();
  RealColumn get fatG => real()();
}

// ---------------------------------------------------------------------------
// Temporizador
// ---------------------------------------------------------------------------

class TimerPresets extends Table with UuidPrimaryKey, Timestamps {
  TextColumn get name => text()();
  TextColumn get methodology => textEnum<TimerMethodology>()();
  TextColumn get configJson => text()();
}

// ---------------------------------------------------------------------------
// Herramientas: método Bilbo (esquema v7)
// ---------------------------------------------------------------------------

/// Plan del método Bilbo para un ejercicio: una serie explosiva por sesión
/// con un peso que sube cada vez, hasta no lograr el mínimo de repeticiones.
class BilboPlans extends Table with UuidPrimaryKey, Timestamps {
  TextColumn get exerciseId => text().references(Exercises, #id)();

  /// Peso con el que empieza cada ciclo, en kg.
  RealColumn get startWeightKg => real()();

  /// Cuánto sube el peso en cada sesión, en kg.
  RealColumn get incrementKg => real().withDefault(const Constant(2.5))();

  /// Con menos repeticiones que esto termina el ciclo.
  IntColumn get minReps => integer().withDefault(const Constant(15))();

  /// Ciclo en curso (1, 2, 3…).
  IntColumn get cycle => integer().withDefault(const Constant(1))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

/// Serie Bilbo registrada.
@TableIndex(name: 'idx_bilbo_entries_plan', columns: {#planId})
class BilboEntries extends Table with UuidPrimaryKey, Timestamps {
  TextColumn get planId => text().references(BilboPlans, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get date => dateTime()();
  IntColumn get cycle => integer()();
  RealColumn get weightKg => real()();
  IntColumn get reps => integer()();
}
