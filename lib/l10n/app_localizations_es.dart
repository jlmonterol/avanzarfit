// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'AvanzarFIT';

  @override
  String get navHome => 'Inicio';

  @override
  String get navRoutines => 'Rutinas';

  @override
  String get navTimer => 'Timer';

  @override
  String get navProgress => 'Progreso';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get comingSoon => 'Próximamente';

  @override
  String get homeGreeting => 'Hola';

  @override
  String get homeTodayTitle => 'Rutina de hoy';

  @override
  String get homeNoRoutineToday => 'Aún no tienes rutinas en tu plan semanal.';

  @override
  String get homeLastWorkout => 'Último entrenamiento';

  @override
  String get homeNoWorkouts => 'Todavía no registras entrenamientos.';

  @override
  String get homeFreeWorkout => 'Entrenamiento libre';

  @override
  String get homeQuickTimer => 'Temporizador rápido';

  @override
  String get routinesDescription =>
      'Aquí verás tus rutinas. Podrás crearlas, copiarlas, asignarlas a días de la semana, importarlas y compartirlas.';

  @override
  String get workoutTitle => 'Entrenar';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get languageSystem => 'Sistema';

  @override
  String get languageEs => 'Español';

  @override
  String get languageEn => 'English';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get settingsUnits => 'Unidades';

  @override
  String get settingsWeightUnit => 'Peso';

  @override
  String get settingsDistanceUnit => 'Distancia';

  @override
  String get unitKg => 'kg';

  @override
  String get unitLb => 'lb';

  @override
  String get unitKm => 'km';

  @override
  String get unitMi => 'mi';

  @override
  String get settingsData => 'Datos';

  @override
  String get settingsProfile => 'Perfil';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get edit => 'Editar';

  @override
  String get copy => 'Copiar';

  @override
  String get archive => 'Archivar';

  @override
  String get discard => 'Descartar';

  @override
  String get discardChanges => '¿Descartar los cambios?';

  @override
  String get saved => 'Guardado';

  @override
  String get requiredField => 'Campo obligatorio';

  @override
  String get invalidNumber => 'Número no válido';

  @override
  String get notes => 'Notas';

  @override
  String get date => 'Fecha';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profileFirstName => 'Nombre';

  @override
  String get profileLastName => 'Apellido';

  @override
  String get profileBirthDate => 'Fecha de nacimiento';

  @override
  String profileAge(int age) {
    return '$age años';
  }

  @override
  String profileHeight(String unit) {
    return 'Estatura ($unit)';
  }

  @override
  String get profileGoal => 'Propósito';

  @override
  String get goalMuscleGain => 'Ganancia de masa muscular';

  @override
  String get goalFatLoss => 'Pérdida de grasa';

  @override
  String get goalDefinition => 'Definición muscular';

  @override
  String get profileDisciplines => 'Disciplinas';

  @override
  String get profileHealthNote =>
      'Fecha de nacimiento, estatura y peso solo se guardan en este equipo. Solo salen de él si exportas un respaldo.';

  @override
  String get profileSetUp => 'Completa tu perfil';

  @override
  String get disciplineGym => 'Gimnasio';

  @override
  String get disciplineCalisthenics => 'Calistenia';

  @override
  String get disciplineRunning => 'Running';

  @override
  String get disciplineCycling => 'Ciclismo';

  @override
  String get bodyWeightTitle => 'Peso corporal';

  @override
  String get bodyWeightAdd => 'Registrar peso';

  @override
  String bodyWeightField(String unit) {
    return 'Peso ($unit)';
  }

  @override
  String get bodyWeightEmpty => 'Aún no registras tu peso.';

  @override
  String get tabRoutines => 'Rutinas';

  @override
  String get tabExercises => 'Ejercicios';

  @override
  String get catalogSearch => 'Buscar ejercicio (nombre u otro nombre)';

  @override
  String get catalogAll => 'Todas';

  @override
  String get catalogEmpty => 'No hay ejercicios con ese filtro.';

  @override
  String get catalogCustom => 'Propio';

  @override
  String get catalogNoGroup => 'Sin grupo muscular';

  @override
  String get exerciseNew => 'Nuevo ejercicio';

  @override
  String get exerciseEdit => 'Editar ejercicio';

  @override
  String get exerciseBuiltin =>
      'Ejercicio del catálogo base. Su nombre y datos no se pueden cambiar, pero puedes archivarlo para ocultarlo.';

  @override
  String get exerciseName => 'Nombre';

  @override
  String get exerciseDiscipline => 'Disciplina';

  @override
  String get exerciseMeasure => 'Cómo se mide';

  @override
  String get measureWeightReps => 'Peso y repeticiones';

  @override
  String get measureBodyweightReps => 'Repeticiones con peso corporal';

  @override
  String get measureHoldTime => 'Tiempo sostenido';

  @override
  String get measureDistanceTime => 'Distancia y tiempo';

  @override
  String get exercisePrimaryGroup => 'Grupo muscular principal';

  @override
  String get exerciseNewGroup => 'Nuevo grupo muscular';

  @override
  String get exerciseGroupName => 'Nombre del grupo';

  @override
  String get exerciseUsesBodyweight => 'Sumar peso corporal al volumen';

  @override
  String get exerciseArchived =>
      'Ejercicio archivado. Puedes recuperarlo en Ajustes → Archivados.';

  @override
  String get routineNew => 'Nueva rutina';

  @override
  String get routineEdit => 'Editar rutina';

  @override
  String get routineName => 'Nombre de la rutina';

  @override
  String get routinesEmpty =>
      'Aún no tienes rutinas. Crea la primera con el botón +.';

  @override
  String routineExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ejercicios',
      one: '1 ejercicio',
      zero: 'Sin ejercicios',
    );
    return '$_temp0';
  }

  @override
  String routineCopyName(String name) {
    return '$name (copia)';
  }

  @override
  String routineArchiveConfirm(String name) {
    return '¿Archivar «$name»? Sale de la lista y del plan semanal; el historial se conserva. Puedes recuperarla en Ajustes → Archivados.';
  }

  @override
  String get routineItemsEmpty => 'Agrega ejercicios con el botón de abajo.';

  @override
  String get routineAddExercise => 'Agregar ejercicio';

  @override
  String get routinePickExercise => 'Elegir ejercicio';

  @override
  String get targetSets => 'Series';

  @override
  String get targetRepsMin => 'Reps mín.';

  @override
  String get targetRepsMax => 'Reps máx.';

  @override
  String targetWeight(String unit) {
    return 'Peso ($unit)';
  }

  @override
  String targetExtraWeight(String unit) {
    return 'Lastre ($unit)';
  }

  @override
  String get targetHold => 'Tiempo (s)';

  @override
  String targetDistance(String unit) {
    return 'Distancia ($unit)';
  }

  @override
  String get targetDuration => 'Duración (min)';

  @override
  String get targetRest => 'Descanso (s)';

  @override
  String restShort(int seconds) {
    return 'desc. $seconds s';
  }

  @override
  String get weekdayShort1 => 'L';

  @override
  String get weekdayShort2 => 'M';

  @override
  String get weekdayShort3 => 'X';

  @override
  String get weekdayShort4 => 'J';

  @override
  String get weekdayShort5 => 'V';

  @override
  String get weekdayShort6 => 'S';

  @override
  String get weekdayShort7 => 'D';

  @override
  String get weekday1 => 'lunes';

  @override
  String get weekday2 => 'martes';

  @override
  String get weekday3 => 'miércoles';

  @override
  String get weekday4 => 'jueves';

  @override
  String get weekday5 => 'viernes';

  @override
  String get weekday6 => 'sábado';

  @override
  String get weekday7 => 'domingo';

  @override
  String homeGreetingName(String name) {
    return 'Hola, $name';
  }

  @override
  String get homeStart => 'Empezar entrenamiento';

  @override
  String get homeCreateRoutine => 'Crear rutina';

  @override
  String get timerTitle => 'Temporizador';

  @override
  String get tabSchedule => 'Programación';

  @override
  String get splitNew => 'Nueva división';

  @override
  String get splitEdit => 'Editar división';

  @override
  String get splitName => 'Nombre de la división';

  @override
  String get splitType => 'Tipo de división';

  @override
  String get splitTypePpl => 'Empuje-Jalón-Pierna (PPL)';

  @override
  String get splitTypeUpperLower => 'Torso-Pierna';

  @override
  String get splitTypeFullBody => 'Cuerpo completo (Full Body)';

  @override
  String get splitTypeBroSplit => 'Por grupo muscular (Weider)';

  @override
  String get splitTypeHybrid => 'Híbrida';

  @override
  String get splitRoutines => 'Rutinas de la división (en orden de rotación)';

  @override
  String get splitRoutinesEmpty => 'Esta división aún no tiene rutinas.';

  @override
  String get splitSuggestTitle => 'Rutinas sugeridas para este tipo';

  @override
  String get splitSuggestCreate => 'Crear estas rutinas vacías';

  @override
  String get splitAddRoutine => 'Agregar rutina existente';

  @override
  String get splitNewRoutine => 'Crear rutina nueva';

  @override
  String splitArchiveConfirm(String name) {
    return '¿Archivar la división «$name»? Sus rutinas se conservan y quedan sin división. Puedes recuperarla en Ajustes → Archivados.';
  }

  @override
  String get splitNone => 'Sin división';

  @override
  String get routineSplit => 'División';

  @override
  String get routinesNewWhat => '¿Qué quieres crear?';

  @override
  String get routineNewHint => 'Una sesión de entrenamiento, ej. Torso A.';

  @override
  String get splitNewHint => 'Un grupo de rutinas que rotan, ej. Torso-Pierna.';

  @override
  String get scheduleActiveSplit => 'División activa';

  @override
  String get scheduleActiveSplitHint =>
      'Si un día no tiene rutina programada, Inicio sugiere la siguiente rutina de esta división.';

  @override
  String get scheduleDays => 'Días (opcional)';

  @override
  String get scheduleDaysHint =>
      'Asigna una rutina a los días que quieras. Los días sin rutina usan la rotación de la división activa.';

  @override
  String get scheduleNoRoutine => 'Sin programar';

  @override
  String get scheduleNeedsRoutines =>
      'Primero crea rutinas en la pestaña Rutinas.';

  @override
  String homeSuggested(String split) {
    return 'Sugerida: siguiente de $split';
  }

  @override
  String get homeScheduled => 'Programada para hoy';

  @override
  String get homeChooseRoutine => 'Elegir otra rutina';

  @override
  String get homeChooseTitle => '¿Qué vas a entrenar?';

  @override
  String get workoutFree => 'Entrenamiento libre';

  @override
  String get workoutFinish => 'Terminar';

  @override
  String get workoutFinishTitle => 'Terminar entrenamiento';

  @override
  String workoutUnmarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series',
      one: '1 serie',
    );
    return 'Hay $_temp0 sin marcar.';
  }

  @override
  String get workoutUnmarkedKeep => 'Marcarlas como hechas';

  @override
  String get workoutUnmarkedDrop => 'Descartarlas';

  @override
  String get workoutSaved => 'Entrenamiento guardado';

  @override
  String get workoutDiscard => 'Descartar entrenamiento';

  @override
  String get workoutDiscardConfirm =>
      '¿Descartar este entrenamiento? Se borra todo lo registrado.';

  @override
  String get workoutDelete => 'Eliminar sesión';

  @override
  String get workoutDeleteConfirm =>
      '¿Eliminar esta sesión del historial? No se puede deshacer.';

  @override
  String get workoutEmpty =>
      'Agrega el primer ejercicio con el botón de abajo.';

  @override
  String get workoutAddExercise => 'Agregar ejercicio';

  @override
  String get workoutAddSet => 'Agregar serie';

  @override
  String get workoutAddSegment => 'Agregar tramo';

  @override
  String get workoutSet => 'Serie';

  @override
  String get workoutPrevious => 'Anterior';

  @override
  String get workoutReps => 'Reps';

  @override
  String get workoutSeconds => 'Seg.';

  @override
  String get workoutWarmupShort => 'C';

  @override
  String get workoutWarmup => 'Serie de calentamiento';

  @override
  String get workoutDeleteSet => 'Borrar serie';

  @override
  String workoutTarget(String summary) {
    return 'Objetivo: $summary';
  }

  @override
  String get workoutRemoveExercise => 'Quitar ejercicio';

  @override
  String get workoutMoveUp => 'Subir';

  @override
  String get workoutMoveDown => 'Bajar';

  @override
  String get workoutRest => 'Descanso';

  @override
  String get workoutRestSkip => 'Saltar';

  @override
  String get workoutRestDone => '¡A la siguiente serie!';

  @override
  String get workoutDateTime => 'Fecha y hora';

  @override
  String get workoutStart => 'Inicio';

  @override
  String get workoutDurationMin => 'Duración (min)';

  @override
  String get workoutSegment => 'Tramo';

  @override
  String workoutDistance(String unit) {
    return 'Distancia ($unit)';
  }

  @override
  String get workoutTime => 'Tiempo (mm:ss)';

  @override
  String get workoutPace => 'Ritmo';

  @override
  String get workoutInvalidTime => 'Usa minutos:segundos, ej. 5:30';

  @override
  String get workoutActiveTitle => 'Entrenamiento en curso';

  @override
  String get workoutContinue => 'Continuar';

  @override
  String get workoutActiveExists =>
      'Tienes un entrenamiento en curso. ¿Qué quieres hacer?';

  @override
  String get workoutDiscardAndStart => 'Descartarlo y empezar';

  @override
  String get workoutLogPast => 'Registrar entrenamiento pasado';

  @override
  String get workoutLogPastRoutine => '¿Con qué rutina?';

  @override
  String get historyTitle => 'Historial';

  @override
  String get historyEmpty => 'Aún no registras entrenamientos.';

  @override
  String get historySeeAll => 'Ver historial';

  @override
  String summaryExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ejercicios',
      one: '1 ejercicio',
    );
    return '$_temp0';
  }

  @override
  String summarySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String summaryVolume(String value) {
    return 'Volumen $value';
  }

  @override
  String summaryMinutes(int count) {
    return '$count min';
  }

  @override
  String get methodTabata => 'Tabata';

  @override
  String get methodHiit => 'Tabata HIIT';

  @override
  String get methodEmom => 'EMOM';

  @override
  String get methodEtot => 'ETOT';

  @override
  String get methodAmrap => 'AMRAP';

  @override
  String get methodAfap => 'AFAP / For Time';

  @override
  String get methodChipper => 'Chipper';

  @override
  String get methodDeathBy => 'Death By';

  @override
  String get methodCircuit => 'Circuito';

  @override
  String get methodTabataHint =>
      '20 s de trabajo y 10 s de descanso, 8 rondas.';

  @override
  String get methodHiitHint =>
      'Trabajo y descanso por rondas. Empieza con el Tabata clásico: 20 s de trabajo, 10 s de descanso, 8 rondas; cámbialo a tu medida.';

  @override
  String get methodEmomHint =>
      'Cada minuto haces el bloque y descansas lo que sobra.';

  @override
  String get methodEtotHint => 'Como EMOM, en ventanas de 30 segundos.';

  @override
  String get methodAmrapHint => 'Tantas rondas como puedas en un tiempo fijo.';

  @override
  String get methodAfapHint => 'Lo más rápido posible; el cronómetro sube.';

  @override
  String get methodChipperHint =>
      'Una lista de ejercicios en orden, por tiempo.';

  @override
  String get methodDeathByHint =>
      'Cada minuto una repetición más, hasta no completar.';

  @override
  String get methodCircuitHint =>
      'Estaciones con trabajo y descanso, por vueltas.';

  @override
  String get timerMethodologies => 'Metodologías';

  @override
  String get timerSaved => 'Guardados';

  @override
  String get timerSetup => 'Configurar';

  @override
  String get timerPrepare => 'Preparación';

  @override
  String get timerWork => 'Trabajo';

  @override
  String get timerRest => 'Descanso';

  @override
  String get timerRestStations => 'Descanso entre estaciones';

  @override
  String get timerRounds => 'Rondas';

  @override
  String get timerLaps => 'Vueltas';

  @override
  String get timerCycles => 'Bloques';

  @override
  String get timerCycleRest => 'Descanso entre bloques';

  @override
  String get timerLapRest => 'Descanso entre vueltas';

  @override
  String get timerInterval => 'Trabajo / Ventana';

  @override
  String get timerMinutes => 'Minutos';

  @override
  String get timerMaxMinutes => 'Máximo de minutos';

  @override
  String get timerStartReps => 'Repeticiones del primer minuto';

  @override
  String get timerRepsIncrement => 'Repeticiones que se suman cada minuto';

  @override
  String get timerDurationMin => 'Duración';

  @override
  String get timerCapMin => 'Límite de tiempo (vacío = sin límite)';

  @override
  String timerTotal(String time) {
    return 'Duración total: $time';
  }

  @override
  String get timerOpenEnded => 'Termina cuando lo marques';

  @override
  String get timerExercises => 'Ejercicios (opcional)';

  @override
  String get timerExercisesHint =>
      'Se registran como series al guardar el entrenamiento.';

  @override
  String get timerAddExercise => 'Agregar ejercicio';

  @override
  String get timerExerciseReps => 'Repeticiones';

  @override
  String timerExerciseWeight(String unit) {
    return 'Peso o lastre ($unit)';
  }

  @override
  String get timerStart => 'Empezar';

  @override
  String get timerSavePreset => 'Guardar configuración';

  @override
  String get timerPresetName => 'Nombre';

  @override
  String get timerPresetSaved => 'Configuración guardada';

  @override
  String timerPresetDeleteConfirm(String name) {
    return '¿Borrar la configuración «$name»?';
  }

  @override
  String get phasePrepare => 'Preparación';

  @override
  String get phaseWork => 'Trabajo';

  @override
  String get phaseRest => 'Descanso';

  @override
  String get phaseCycleRest => 'Descanso largo';

  @override
  String get phaseDone => '¡Terminado!';

  @override
  String get phasePaused => 'En pausa';

  @override
  String timerRoundOf(int round, int total) {
    return 'Ronda $round / $total';
  }

  @override
  String timerMinuteOf(int round, int total) {
    return 'Minuto $round / $total';
  }

  @override
  String timerBlockOf(int cycle, int total) {
    return 'Bloque $cycle / $total';
  }

  @override
  String timerNext(String what) {
    return 'Siguiente: $what';
  }

  @override
  String timerRepsCount(int count) {
    return '$count reps';
  }

  @override
  String get timerPause => 'Pausar';

  @override
  String get timerResume => 'Seguir';

  @override
  String get timerSkip => 'Saltar fase';

  @override
  String get timerStop => 'Detener';

  @override
  String get timerStopConfirm =>
      '¿Detener el temporizador? Lo hecho hasta ahora se puede guardar.';

  @override
  String get timerAddRound => '+1 ronda';

  @override
  String timerRoundsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rondas',
      one: '1 ronda',
    );
    return '$_temp0';
  }

  @override
  String get timerFinished => 'Terminé';

  @override
  String get timerNextExercise => 'Siguiente ejercicio';

  @override
  String get timerFailed => 'No completé';

  @override
  String timerResultTime(String time) {
    return 'Tiempo: $time';
  }

  @override
  String timerResultMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos completados',
      one: '1 minuto completado',
    );
    return '$_temp0';
  }

  @override
  String get timerSaveSession => 'Guardar entrenamiento';

  @override
  String get timerDiscard => 'Descartar';

  @override
  String get progressTabExercises => 'Ejercicios';

  @override
  String get progressTabSessions => 'Sesiones';

  @override
  String get progressTabBody => 'Cuerpo';

  @override
  String get progressEmpty =>
      'Cuando termines entrenamientos, aquí verás tu progreso.';

  @override
  String progressSessionsCount(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesiones',
      one: '1 sesión',
    );
    return '$_temp0 · última: $date';
  }

  @override
  String get progressPickExercise => 'Elige un ejercicio para ver su progreso.';

  @override
  String get metricWeight => 'Carga';

  @override
  String get metricExtraWeight => 'Lastre';

  @override
  String get metricReps => 'Reps';

  @override
  String get metricVolume => 'Volumen';

  @override
  String get metricOneRm => '1RM';

  @override
  String get metricHold => 'Tiempo';

  @override
  String get metricDistance => 'Distancia';

  @override
  String get metricPace => 'Ritmo';

  @override
  String get metricDuration => 'Duración';

  @override
  String get metricSets => 'Series';

  @override
  String get metricBodyWeight => 'Peso';

  @override
  String get range1m => '1 mes';

  @override
  String get range3m => '3 meses';

  @override
  String get range6m => '6 meses';

  @override
  String get range1y => '1 año';

  @override
  String get rangeAll => 'Todo';

  @override
  String get chartNoData => 'Sin datos en este período.';

  @override
  String get compareTitle => 'Comparación con tu última sesión';

  @override
  String get compareTitleBody => 'Comparación con tu último registro';

  @override
  String compareLatest(String date) {
    return 'Última: $date';
  }

  @override
  String get compareWeek => 'vs 1 semana';

  @override
  String get compareFortnight => 'vs 15 días';

  @override
  String get compareMonth => 'vs 1 mes';

  @override
  String get compareQuarter => 'vs 3 meses';

  @override
  String get compareHalf => 'vs 6 meses';

  @override
  String get compareYear => 'vs 1 año';

  @override
  String get compareNone => 'Sin sesión';

  @override
  String get compareNeedTwo => 'Necesitas al menos dos sesiones para comparar.';

  @override
  String get recordsTitle => 'Récords';

  @override
  String get recordHint => 'El 1RM es estimado con la fórmula de Epley.';

  @override
  String get progressRecentSessions => 'Sesiones';

  @override
  String get progressAllRoutines => 'Todas las sesiones';

  @override
  String get progressFreeOnly => 'Entrenamientos libres';

  @override
  String get bodyAdd => 'Registrar peso';

  @override
  String get bodyEmpty => 'Aún no registras tu peso corporal.';

  @override
  String bodyLatest(String value) {
    return 'Actual: $value';
  }

  @override
  String get backupExport => 'Exportar copia de seguridad';

  @override
  String get backupExportHint => 'Todos tus datos y fotos en un archivo ZIP.';

  @override
  String get backupImport => 'Importar copia de seguridad';

  @override
  String get backupImportHint => 'Desde otro equipo o una copia anterior.';

  @override
  String get backupSaved => 'Copia de seguridad guardada.';

  @override
  String fileSavedAt(String path) {
    return 'Guardado en $path';
  }

  @override
  String get backupImportTitle => 'Importar copia de seguridad';

  @override
  String backupContents(String date) {
    return 'Copia del $date';
  }

  @override
  String get backupContentsUnknownDate => 'Copia de seguridad';

  @override
  String backupCounts(int sessions, int routines, int exercises, int weights) {
    String _temp0 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions sesiones',
      one: '1 sesión',
    );
    String _temp1 = intl.Intl.pluralLogic(
      routines,
      locale: localeName,
      other: '$routines rutinas',
      one: '1 rutina',
    );
    String _temp2 = intl.Intl.pluralLogic(
      exercises,
      locale: localeName,
      other: '$exercises ejercicios propios',
      one: '1 ejercicio propio',
    );
    String _temp3 = intl.Intl.pluralLogic(
      weights,
      locale: localeName,
      other: '$weights registros',
      one: '1 registro',
    );
    return '$_temp0 · $_temp1 · $_temp2 · $_temp3 de peso';
  }

  @override
  String get backupHowTitle => '¿Cómo quieres importarla?';

  @override
  String get backupMerge => 'Combinar';

  @override
  String get backupMergeHint =>
      'Agrega lo que no tienes. Si algo está en ambos lados, queda la versión modificada más recientemente.';

  @override
  String get backupReplace => 'Reemplazar';

  @override
  String get backupReplaceHint =>
      'Borra los datos de este equipo y deja solo los de la copia.';

  @override
  String get backupReplaceConfirm =>
      'Se borrarán todos tus entrenamientos, rutinas, ejercicios propios y registros de peso de este equipo, y se cambiarán por los de la copia. No se puede deshacer. ¿Continuar?';

  @override
  String get backupReplaceTip =>
      'Si no estás seguro, exporta primero una copia de lo que tienes.';

  @override
  String get backupImported => 'Copia importada.';

  @override
  String get fileErrorNotJson => 'El archivo no es un JSON válido.';

  @override
  String get fileErrorWrongFormatBackup =>
      'El archivo no es una copia de seguridad de AvanzarFIT.';

  @override
  String get fileErrorWrongFormatRoutines =>
      'El archivo no es una rutina compartida de AvanzarFIT.';

  @override
  String get fileErrorNewer =>
      'El archivo viene de una versión más nueva de AvanzarFIT. Actualiza la app para importarlo.';

  @override
  String get fileErrorCorrupt =>
      'El archivo está dañado o incompleto. No se cambió nada.';

  @override
  String get fileErrorOpen => 'No se pudo abrir el selector de archivos.';

  @override
  String get fileErrorSave => 'No se pudo guardar el archivo.';

  @override
  String get share => 'Compartir';

  @override
  String get routineShared => 'Rutina lista para compartir.';

  @override
  String get splitShare => 'Compartir división';

  @override
  String get routinesImport => 'Importar rutinas';

  @override
  String get routinesImportTitle => 'Importar rutinas';

  @override
  String routinesImportSplit(String name, String type) {
    return 'División: $name ($type)';
  }

  @override
  String routinesImportRoutines(String names) {
    return 'Rutinas: $names';
  }

  @override
  String routinesImportNewExercises(String names) {
    return 'Ejercicios nuevos que se agregarán a tu catálogo: $names';
  }

  @override
  String get routinesImportNote =>
      'Se crean como copias nuevas; no cambian tus rutinas ni tu programación.';

  @override
  String get routinesImportAction => 'Importar';

  @override
  String routinesImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se importaron $count rutinas.',
      one: 'Se importó 1 rutina.',
    );
    return '$_temp0';
  }

  @override
  String get profileSaved => 'Perfil guardado';

  @override
  String get photoTake => 'Tomar foto';

  @override
  String get photoChoose => 'Elegir imagen';

  @override
  String get photoRemove => 'Quitar foto';

  @override
  String get photoChange => 'Cambiar foto';

  @override
  String get photoSwitchCamera => 'Cambiar de cámara';

  @override
  String get photoCapture => 'Capturar';

  @override
  String get photoCameraError => 'No se pudo usar la cámara de este equipo.';

  @override
  String get photoError => 'No se pudo abrir la imagen.';

  @override
  String get photoProcessing => 'Procesando foto…';

  @override
  String get progressPhotosTitle => 'Fotos de progreso';

  @override
  String get progressPhotosHint =>
      'Una foto frontal y una lateral de cuerpo completo, con fecha, para ver tus avances.';

  @override
  String get progressPhotosAdd => 'Agregar';

  @override
  String get progressPhotosEmpty => 'Aún no tienes fotos de progreso.';

  @override
  String get progressPhotosSeeAll => 'Ver todas';

  @override
  String get progressPhotoNew => 'Nuevas fotos';

  @override
  String get progressPhotoEdit => 'Editar fotos';

  @override
  String get photoFront => 'Frontal';

  @override
  String get photoSide => 'Lateral';

  @override
  String get progressPhotoNeedOne => 'Agrega al menos una foto.';

  @override
  String get progressPhotoDeleteConfirm =>
      '¿Eliminar las fotos de este día? No se puede deshacer.';

  @override
  String get progressPhotosCompare => 'Comparar';

  @override
  String get progressPhotosCompareHint => 'Toca dos fechas para compararlas.';

  @override
  String get progressPhotosCompareTitle => 'Comparar fotos';

  @override
  String get progressPhotoTip =>
      'Consejo: usa el mismo lugar, luz, distancia y postura en cada foto.';

  @override
  String get progressPhotoNoPhoto => 'Sin foto';

  @override
  String progressPhotoDaysApart(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días de diferencia',
      one: '1 día de diferencia',
      zero: 'Mismo día',
    );
    return '$_temp0';
  }

  @override
  String backupPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '1 foto',
      zero: 'Sin fotos',
    );
    return '$_temp0';
  }

  @override
  String get routineSplitTitle => 'División (opcional)';

  @override
  String get splitVariant => '¿Cómo la organizas?';

  @override
  String get splitVariantFree => 'Libre (tú defines las rutinas)';

  @override
  String get routineSplitSlot => '¿Qué rutina de la división es esta?';

  @override
  String get routineSplitNewHint =>
      'La división se crea al guardar. Cuando crees las demás rutinas, te aparecerán aquí como sugerencia.';

  @override
  String get exerciseAliases => 'Otros nombres (opcional)';

  @override
  String get exerciseAliasesHint => 'Separados por comas, ej. Dips, Fondos';

  @override
  String exerciseAlsoKnownAs(String names) {
    return 'También conocido como: $names';
  }

  @override
  String get timerFinalRest => 'Descanso final';

  @override
  String get timerFinalRestHint =>
      'Se hace al terminar, antes de la siguiente parte.';

  @override
  String get phaseFinalRest => 'Descanso final';

  @override
  String timerPartOf(int n, int total) {
    return 'Parte $n / $total';
  }

  @override
  String get timerChainTitle => 'Encadenar';

  @override
  String get timerChainHint =>
      'Al terminar esta parte y su descanso final, sigue la siguiente sola. Cada parte tiene su metodología, sus ejercicios o rutina y su descanso final.';

  @override
  String get timerChainAdd => 'Agregar otra parte';

  @override
  String get timerChainChoose => '¿Qué metodología sigue?';

  @override
  String get timerPartDone => 'Listo';

  @override
  String get timerUseRoutine => 'Usar una rutina';

  @override
  String timerRoutineLoaded(String name) {
    return 'Rutina: $name';
  }

  @override
  String get timerNoRoutines => 'Todavía no tienes rutinas.';

  @override
  String get timerReviewTitle => '¿Cuánto hiciste?';

  @override
  String get timerReviewHint =>
      'Revisa las repeticiones y el peso de cada ejercicio antes de guardar.';

  @override
  String timerChainSummary(String names) {
    return 'Cadena: $names';
  }

  @override
  String get timerNewConfig => 'Nueva configuración';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String get aboutDeveloper => 'Desarrollador';

  @override
  String get aboutEmail => 'Correo electrónico';

  @override
  String get aboutLocation => 'Ubicación';

  @override
  String get aboutRepository => 'Repositorio GitHub';

  @override
  String get aboutVersion => 'Versión';

  @override
  String get aboutVersionDate => 'Fecha de versión';

  @override
  String get aboutCopy => 'Copiar';

  @override
  String get aboutPrivacy => 'Política de privacidad';

  @override
  String get aboutLicenses => 'Licencias de código abierto';

  @override
  String aboutCopied(String text) {
    return 'Copiado: $text';
  }

  @override
  String aboutVersionLine(String version, String date) {
    return 'Versión $version · $date';
  }

  @override
  String get restPickTitle => 'Descanso entre series';

  @override
  String get restCustom => 'Otro tiempo';

  @override
  String get unitSeconds => 'seg';

  @override
  String get unitMinutes => 'min';

  @override
  String get restNone => 'Sin descanso';

  @override
  String get ok => 'Aceptar';

  @override
  String get restConfigure => 'Configurar descanso';

  @override
  String restOf(String time) {
    return 'Descanso: $time';
  }

  @override
  String get workoutRestNow => 'Descansar';

  @override
  String workoutRestStart(String time) {
    return 'Descansar $time';
  }

  @override
  String get routineStartQuestion => '¿Quieres comenzar el entrenamiento?';

  @override
  String get routineStart => 'Empezar';

  @override
  String workoutLastTime(String date, String sets) {
    return 'Última vez ($date): $sets';
  }

  @override
  String get workoutExerciseHistory => 'Historial del ejercicio';

  @override
  String get workoutFirstTime => 'Primera vez con este ejercicio';

  @override
  String get timerStopwatch => 'Cronómetro';

  @override
  String get timerStopwatchHint => 'Cuenta hacia arriba, con vueltas.';

  @override
  String get timerRestQuick => 'Descanso';

  @override
  String get timerRestQuickHint =>
      'Cuenta atrás para descansar; suena al terminar.';

  @override
  String get swStart => 'Iniciar';

  @override
  String get swLap => 'Vuelta';

  @override
  String get swReset => 'Reiniciar';

  @override
  String swLapN(int n) {
    return 'Vuelta $n';
  }

  @override
  String get restqChoose => '¿Cuánto vas a descansar?';

  @override
  String get restqStart => 'Empezar';

  @override
  String get restqDone => '¡A entrenar!';

  @override
  String restqRepeat(String time) {
    return 'Repetir $time';
  }

  @override
  String get restqOther => 'Otro tiempo';

  @override
  String get restqAdd30 => '+30 s';

  @override
  String get profileSex => 'Sexo';

  @override
  String get profileSexHint => 'Opcional. Lo usa la calculadora de calorías.';

  @override
  String get sexMale => 'Hombre';

  @override
  String get sexFemale => 'Mujer';

  @override
  String get toolsTitle => 'Herramientas';

  @override
  String get toolsHint => 'Calculadoras y ayudas para tu entrenamiento.';

  @override
  String get toolEnergy => 'Calorías y proteína';

  @override
  String get toolEnergyHint =>
      'Cuánto comer según tu objetivo y cuánta proteína necesitas.';

  @override
  String get energyYourData => 'Tus datos';

  @override
  String get energyUseProfile => 'Usar datos del perfil';

  @override
  String get energyAge => 'Edad (años)';

  @override
  String get energyHeight => 'Estatura (cm)';

  @override
  String get energyWeight => 'Peso (kg)';

  @override
  String get energyFat => '% de grasa corporal (opcional)';

  @override
  String get energyActivity => 'Actividad';

  @override
  String get energyFormula => 'Fórmula';

  @override
  String get energyGoal => 'Objetivo';

  @override
  String get energyProtein => 'Proteína según la actividad';

  @override
  String get energyVegetarian => 'Dieta vegetariana';

  @override
  String get energyMeals => 'Comidas al día';

  @override
  String get energyActivity0 => 'Sedentario';

  @override
  String get energyActivity1 => 'Actividad ligera';

  @override
  String get energyActivity2 => 'Actividad moderada';

  @override
  String get energyActivity3 => 'Actividad intensa';

  @override
  String get energyActivity4 => 'Actividad muy intensa';

  @override
  String get energyActivityHint0 => 'poco o ningún ejercicio, trabajo sentado';

  @override
  String get energyActivityHint1 => 'ejercicio ligero 1 a 3 días por semana';

  @override
  String get energyActivityHint2 => 'ejercicio moderado 3 a 5 días por semana';

  @override
  String get energyActivityHint3 => 'ejercicio intenso 6 o 7 días por semana';

  @override
  String get energyActivityHint4 =>
      'ejercicio muy intenso o trabajo físico y entrenamiento diario';

  @override
  String get energyFormula0 => 'Mifflin-St Jeor (1990)';

  @override
  String get energyFormula1 => 'Harris-Benedict revisada (1984)';

  @override
  String get energyFormula2 => 'Harris-Benedict original (1918)';

  @override
  String get energyFormula3 => 'Katch-McArdle (usa el % de grasa)';

  @override
  String get energyGoal0 => 'Mantener el peso';

  @override
  String get energyGoal1 => 'Bajar 0,25 kg por semana';

  @override
  String get energyGoal2 => 'Bajar 0,5 kg por semana';

  @override
  String get energyGoal3 => 'Bajar 1 kg por semana';

  @override
  String get energyGoal4 => 'Ganar músculo (superávit de 5 %)';

  @override
  String get energyGoal5 => 'Ganar músculo (superávit de 10 %)';

  @override
  String get energyProtein0 => 'Poca actividad física';

  @override
  String get energyProtein1 => 'Ejercicio aeróbico o de resistencia';

  @override
  String get energyProtein2 => 'Fuerza, para ganar músculo';

  @override
  String get energyProtein3 => 'Bajar grasa entrenando fuerza';

  @override
  String get energyProtein4 => 'Adulto mayor (65 años o más)';

  @override
  String get energyErrorAge =>
      'La edad debe estar entre 15 y 100 años: las fórmulas son para adultos y adolescentes mayores.';

  @override
  String get energyErrorHeight => 'La estatura debe estar entre 120 y 230 cm.';

  @override
  String get energyErrorWeight => 'El peso debe estar entre 30 y 300 kg.';

  @override
  String get energyErrorFat =>
      'La fórmula de Katch-McArdle necesita el % de grasa corporal (entre 3 y 70).';

  @override
  String get energyKcalDay => 'kcal al día';

  @override
  String get energyProteinDay => 'g de proteína al día';

  @override
  String energyBmr(String bmr) {
    return 'Metabolismo basal: $bmr kcal/día';
  }

  @override
  String energyTdee(String tdee, String factor) {
    return 'Gasto diario: $tdee kcal/día (× $factor)';
  }

  @override
  String energyBmi(String bmi) {
    return 'Índice de masa corporal: $bmi kg/m²';
  }

  @override
  String energyFor(String goal) {
    return 'Para «$goal»';
  }

  @override
  String energyRaised(String kcal) {
    return 'Se usa el mínimo de $kcal kcal: no conviene comer menos sin supervisión profesional.';
  }

  @override
  String energyProteinLine(
    String low,
    String high,
    String gLow,
    String gHigh,
    String perMeal,
    int meals,
  ) {
    return 'Proteína: $low a $high g al día ($gLow a $gHigh g/kg), unos $perMeal g en cada una de $meals comidas';
  }

  @override
  String energyReference(String kg) {
    return 'Con IMC de 30 o más se calcula con el peso de referencia: $kg kg.';
  }

  @override
  String get energySplit => 'Reparto';

  @override
  String get energyProteinMacro => 'Proteína';

  @override
  String get energyFatMacro => 'Grasa';

  @override
  String get energyCarbMacro => 'Carbohidratos';

  @override
  String get energyGoalsTable => 'Todos los objetivos';

  @override
  String get energyColKcal => 'kcal/día';

  @override
  String get energyColDiff => 'Diferencia';

  @override
  String get energyColRate => 'kg/semana';

  @override
  String get energyNoteBelowMin => 'bajo el mínimo';

  @override
  String get energyNoteOver1 => 'más del 1 % del peso';

  @override
  String get energyDisclaimer =>
      'Son estimaciones para adultos sanos: el gasto real puede diferir un 10 % o más. Revisa tu peso de 2 a 4 semanas y ajusta. No sustituye la indicación de un médico o nutricionista (embarazo, lactancia, diabetes, enfermedad renal...).';

  @override
  String get timeUnitSwitch => 'Cambiar entre segundos y minutos';

  @override
  String get splitVariantCustom => 'Personalizada';

  @override
  String get splitVariantCustomHint => 'Escribe los nombres de tus rutinas';

  @override
  String get splitVariantCustomNames =>
      'Nombres de las rutinas, separados por comas';

  @override
  String get splitVariantCustomExample =>
      'Ej.: Pecho-Espalda, Pierna, Hombro-Brazo';

  @override
  String splitVariantCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutinas',
      one: '1 rutina',
    );
    return '$_temp0';
  }

  @override
  String get progressTabMuscles => 'Series';

  @override
  String get musclesThisWeek => 'Esta semana';

  @override
  String get musclesWeek => 'Semana';

  @override
  String get musclesPrevWeek => 'Semana anterior';

  @override
  String get musclesNextWeek => 'Semana siguiente';

  @override
  String musclesRange(int min, int max) {
    return 'Referencia: $min a $max series por semana';
  }

  @override
  String get musclesHowCounted =>
      'Cada serie suma 1 al músculo principal y 0,5 a los secundarios. No cuentan los calentamientos.';

  @override
  String get musclesEmpty => 'No hay series registradas esta semana.';

  @override
  String musclesSummary(int optimal, int total) {
    return '$optimal de $total grupos en el rango';
  }

  @override
  String get musclesMissing => 'Sin series esta semana';

  @override
  String get musclesOptimal => 'Óptimo';

  @override
  String get musclesLow => 'Bajo';

  @override
  String get musclesHigh => 'Alto';

  @override
  String musclesPrevious(String sets) {
    return 'Semana anterior: $sets';
  }

  @override
  String get musclesRangeTitle => 'Rango de referencia';

  @override
  String get musclesRangeHint =>
      'Series por grupo muscular a la semana. 12 a 20 es la referencia más común; si estás empezando, con menos también progresas.';

  @override
  String get musclesRangeMin => 'Mínimo';

  @override
  String get musclesRangeMax => 'Máximo';

  @override
  String get musclesRangeReset => '12 a 20';

  @override
  String get musclesRangeError =>
      'El mínimo debe ser al menos 1 y no mayor que el máximo (hasta 60).';

  @override
  String get range1w => '1 semana';

  @override
  String get range15d => '15 días';

  @override
  String get rangeCustom => 'Personalizado';

  @override
  String get toolOneRm => 'Calculadora de 1RM';

  @override
  String get toolOneRmHint =>
      'Estima tu máximo a una repetición con Epley, Brzycki y Lander.';

  @override
  String get oneRmYourSet => 'Tu serie';

  @override
  String get oneRmWeight => 'Peso levantado';

  @override
  String get oneRmReps => 'Repeticiones';

  @override
  String get oneRmUseBest => 'Usar mi mejor serie';

  @override
  String oneRmFrom(String exercise, String date) {
    return 'Mejor serie de $exercise ($date)';
  }

  @override
  String oneRmNoSets(String exercise) {
    return 'No hay series con peso de 1 a 12 repeticiones registradas en $exercise.';
  }

  @override
  String get oneRmErrorWeight => 'Escribe el peso que levantaste.';

  @override
  String oneRmErrorReps(int max) {
    return 'Las repeticiones deben estar entre 1 y $max: con más, la estimación no es confiable.';
  }

  @override
  String get oneRmEstimated => '1RM estimado';

  @override
  String get oneRmAverageHint => 'Promedio de las tres fórmulas';

  @override
  String oneRmLessPrecise(int reps) {
    return 'Con más de $reps repeticiones la estimación es menos precisa.';
  }

  @override
  String get oneRmTable => 'Porcentajes de tu 1RM';

  @override
  String oneRmTableHint(String step, String unit) {
    return 'Peso redondeado a $step $unit y repeticiones aproximadas.';
  }

  @override
  String get oneRmColWeight => 'Peso';

  @override
  String get oneRmColReps => 'Reps';

  @override
  String get oneRmDisclaimer =>
      'Es una estimación: las fórmulas pierden precisión con muchas repeticiones y varían según la persona y el ejercicio. Para probar un 1RM real, calienta bien y entrena con un compañero o con los seguros puestos.';

  @override
  String get introTagline => 'Entrena · Registra · Avanza';

  @override
  String get introCopyright =>
      '© 2027 JLMLSoft · Todos los derechos reservados.';

  @override
  String get toolBilbo => 'Método Bilbo';

  @override
  String get toolBilboHint =>
      'Una serie explosiva por sesión que sube de peso. Lleva tus ciclos y tu progresión.';

  @override
  String get bilboWhatIs => '¿Qué es el método Bilbo?';

  @override
  String get bilboWhatIsHint => 'Cómo funciona, cómo progresar y precauciones.';

  @override
  String get bilboPlans => 'Tus planes';

  @override
  String get bilboNoPlans =>
      'Aún no tienes planes. Crea uno para el ejercicio que quieras progresar, por ejemplo el press de banca.';

  @override
  String get bilboNewPlan => 'Nuevo plan';

  @override
  String bilboCycleN(int n) {
    return 'Ciclo $n';
  }

  @override
  String bilboNext(String weight) {
    return 'Próxima serie: $weight';
  }

  @override
  String get bilboCycleEnded => 'Ciclo terminado';

  @override
  String get bilboExercise => 'Ejercicio';

  @override
  String get bilboChooseExercise => 'Elegir ejercicio';

  @override
  String get bilboStartWeight => 'Peso inicial';

  @override
  String get bilboIncrement => 'Aumento por sesión';

  @override
  String get bilboMinReps => 'Mínimo de repeticiones';

  @override
  String bilboSuggested(String weight, String oneRm) {
    return 'Sugerido: $weight (50 % de tu 1RM estimado de $oneRm)';
  }

  @override
  String get bilboNoOneRm =>
      'Sin series registradas de este ejercicio: escribe un peso con el que logres unas 25 a 35 repeticiones rápidas.';

  @override
  String get bilboCreate => 'Crear plan';

  @override
  String get bilboErrorExercise => 'Elige un ejercicio.';

  @override
  String get bilboErrorWeight => 'Escribe un peso mayor que 0.';

  @override
  String get bilboErrorReps => 'El mínimo debe estar entre 5 y 50.';

  @override
  String get bilboToday => 'Hoy toca';

  @override
  String get bilboTodayHint =>
      'Una sola serie, lo más rápido posible. No llegues al fallo: deja de 1 a 3 repeticiones en reserva.';

  @override
  String get bilboRegister => 'Registrar serie';

  @override
  String get bilboRepsDone => 'Repeticiones logradas';

  @override
  String get bilboWeightUsed => 'Peso usado';

  @override
  String bilboTooSoon(int hours) {
    return 'Entrenaste este ejercicio hace $hours h. El método pide al menos 48 h de descanso para el mismo músculo.';
  }

  @override
  String bilboEndedTitle(int n) {
    return 'Terminó el ciclo $n';
  }

  @override
  String bilboEndedBody(int reps, int min, int sessions, String best) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: '$reps repeticiones',
      one: '1 repetición',
    );
    String _temp1 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions sesiones',
      one: '1 sesión',
    );
    return 'Lograste $_temp0, menos del mínimo de $min. En este ciclo hiciste $_temp1 y llegaste a $best con el mínimo.';
  }

  @override
  String bilboEndedNoBest(int reps, int min) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: '$reps repeticiones',
      one: '1 repetición',
    );
    return 'Lograste $_temp0, menos del mínimo de $min.';
  }

  @override
  String bilboStartNext(int n) {
    return 'Empezar el ciclo $n';
  }

  @override
  String get bilboStartNextHint =>
      'Jesús Varela propone empezar el ciclo siguiente con el mismo peso inicial. Puedes cambiarlo.';

  @override
  String get bilboChart => 'Peso de cada serie';

  @override
  String get bilboChartHint => 'Cada ciclo va en un color.';

  @override
  String get bilboCycles => 'Ciclos';

  @override
  String bilboCycleSummary(int sessions, String start, String last, int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions sesiones',
      one: '1 sesión',
    );
    return '$_temp0 · de $start a $last · empezó con $reps reps';
  }

  @override
  String bilboCycleBest(String weight) {
    return 'Mejor peso con el mínimo: $weight';
  }

  @override
  String get bilboSets => 'Series registradas';

  @override
  String bilboSetLine(String weight, int reps) {
    return '$weight × $reps reps';
  }

  @override
  String get bilboDeleteSet => 'Borrar serie';

  @override
  String get bilboDeleteSetConfirm =>
      '¿Borrar esta serie? El plan se recalcula sin ella.';

  @override
  String get bilboSettings => 'Ajustes del plan';

  @override
  String get bilboArchive => 'Archivar plan';

  @override
  String get bilboArchiveConfirm =>
      '¿Archivar este plan? Ya no aparecerá en la lista. Puedes recuperarlo en Ajustes → Archivados.';

  @override
  String get bilboSuggestedRoutine => 'Crear rutina sugerida';

  @override
  String bilboRoutineName(String exercise) {
    return 'Bilbo · $exercise';
  }

  @override
  String get bilboRoutineBilboNote =>
      'Serie Bilbo: una sola, explosiva, sin llegar al fallo (1 a 3 en reserva). El peso lo indica Herramientas → Método Bilbo.';

  @override
  String get bilboRoutineWorkNote =>
      'Trabajo de hipertrofia después de la serie Bilbo: 8 a 12 repeticiones con tu peso habitual.';

  @override
  String get bilboRoutineCreated => 'Rutina creada en Rutinas.';

  @override
  String get bilboInfo1Title => 'En qué consiste';

  @override
  String get bilboInfo1Body =>
      'El método Bilbo lo creó Jesús Varela, campeón de press de banca. Al empezar el ejercicio haces una sola serie con un peso liviano, cerca del 50 % de tu máximo (1RM), y la haces lo más rápido posible: entre 15 y 50 repeticiones, en unos 30 a 45 segundos. En cada sesión subes un poco el peso. Con el tiempo esa misma serie te da fuerza y músculo con menos carga en las articulaciones.';

  @override
  String get bilboInfo2Title => 'Cómo progresar';

  @override
  String get bilboInfo2Body =>
      '1. Empieza con cerca del 50 % de tu 1RM: casi siempre salen de 25 a 35 repeticiones.\n2. En cada sesión sube el peso (2,5 kg es lo habitual) y repite la serie explosiva.\n3. Las repeticiones irán bajando. Mientras logres 15 o más, sigue subiendo.\n4. Cuando no llegues a 15, termina el ciclo.';

  @override
  String get bilboInfo3Title => 'Ciclos';

  @override
  String get bilboInfo3Body =>
      'Al terminar un ciclo empieza otro. Jesús Varela propone volver al mismo peso inicial del primer ciclo: como ya eres más fuerte, harás más repeticiones y llegarás más lejos. Después de un par de ciclos puedes hacer una fase de fuerza o intentar tu 1RM.';

  @override
  String get bilboInfo4Title => 'El resto de la sesión';

  @override
  String get bilboInfo4Body =>
      'Después de la serie Bilbo sigue tu entrenamiento normal: de 5 a 10 series por músculo de 8 a 12 repeticiones. Haz la serie Bilbo unas 2 veces por semana y deja al menos 48 horas antes de volver a entrenar el mismo músculo. Funciona mejor si comes un poco por encima de tu gasto.';

  @override
  String get bilboInfo5Title => 'Ejercicios';

  @override
  String get bilboInfo5Body =>
      'Nació en el press de banca, pero sirve en ejercicios que puedas hacer de forma explosiva y segura: sentadilla, press militar, fondos, dominadas y máquinas.';

  @override
  String get bilboInfo6Title => 'Precauciones';

  @override
  String get bilboInfo6Body =>
      '• Calienta bien antes de la serie.\n• No llegues al fallo: deja de 1 a 3 repeticiones en reserva.\n• La técnica va antes que la velocidad.\n• Si tienes una lesión o dolor, consulta a un profesional.';

  @override
  String get bilboInfo7Title => 'Qué dice la ciencia';

  @override
  String get bilboInfo7Body =>
      'Un estudio de 2025 en la revista Applied Sciences (MDPI) comparó en powerlifters series iniciales livianas de muchas repeticiones con el entrenamiento pesado tradicional en press de banca y encontró mejoras parecidas de fuerza y tamaño muscular. No prueba exactamente el protocolo Bilbo, pero respalda la idea.';

  @override
  String get bilboInfoApp => 'Cómo usarlo en AvanzarFIT';

  @override
  String get bilboInfoAppBody =>
      'Crea un plan para un ejercicio: la app te sugiere el peso inicial con tu 1RM estimado. Cada vez que entrenes, registra las repeticiones de tu serie Bilbo y la app te dice el peso de la próxima. Cuando termine el ciclo verás su resumen y podrás empezar el siguiente. Con \"Crear rutina sugerida\" armas una rutina con la serie Bilbo y el trabajo de 8 a 12 repeticiones.';

  @override
  String get bilboSources =>
      'Fuentes: BilboTeam (web de Jesús Varela), entrevista en Mundo Entrenamiento y el estudio de MDPI Applied Sciences (2025).';

  @override
  String get progressGroupByMuscle => 'Grupo muscular';

  @override
  String get progressGroupByRoutine => 'Rutina';

  @override
  String get progressGroupOther => 'Otros';

  @override
  String get progressGroupNoRoutine => 'Sin rutina';

  @override
  String progressInRoutines(String names) {
    return 'Rutinas: $names';
  }

  @override
  String workoutDuration(String time) {
    return 'Duración $time';
  }

  @override
  String get toolReport => 'Informe de progreso';

  @override
  String get toolReportHint =>
      'Tu resumen por semana, mes, año o fechas a tu gusto. Expórtalo como imagen o Excel.';

  @override
  String get reportFull => 'Informe completo';

  @override
  String get reportCard => 'Tarjeta';

  @override
  String get reportExportImage => 'Exportar imagen';

  @override
  String get reportExportExcel => 'Exportar Excel';

  @override
  String get reportSaved => 'Informe guardado.';

  @override
  String get reportEmpty => 'No hay entrenamientos terminados en este período.';

  @override
  String reportOf(String period) {
    return 'Informe · $period';
  }

  @override
  String reportAge(int years) {
    return '$years años';
  }

  @override
  String reportGoal(String goal) {
    return 'Objetivo: $goal';
  }

  @override
  String get reportSummary => 'Resumen';

  @override
  String get reportSessions => 'sesiones';

  @override
  String get reportDuration => 'duración total';

  @override
  String get reportSets => 'series';

  @override
  String reportVolume(String unit) {
    return 'volumen ($unit)';
  }

  @override
  String get reportTraining => 'entrenando';

  @override
  String reportVsPrevious(String change) {
    return '$change vs período anterior';
  }

  @override
  String reportMuscles(int min, int max) {
    return 'Series por grupo muscular (promedio semanal · meta $min–$max)';
  }

  @override
  String get reportNoMuscles => 'Sin series registradas por grupo muscular.';

  @override
  String get reportImproved => 'Mejoraste';

  @override
  String get reportWorsened => 'Bajaste';

  @override
  String get reportStable => 'Sin cambios';

  @override
  String get reportExercise => 'Ejercicio';

  @override
  String get reportBefore => 'Antes';

  @override
  String get reportNow => 'Ahora';

  @override
  String get reportChange => 'Cambio';

  @override
  String get reportNoChanges =>
      'Sin ejercicios para comparar con el período anterior.';

  @override
  String get reportCompareHint =>
      'Mejor marca de cada ejercicio frente al período anterior de igual duración (1RM estimado, repeticiones, tiempo o ritmo).';

  @override
  String reportGenerated(String date) {
    return 'Generado el $date';
  }

  @override
  String get reportTopGains => 'Top avances';

  @override
  String get reportMuscleGroups => 'Grupos musculares';

  @override
  String reportMuscleCount(int ok, int low, int high) {
    return '$ok en la meta · $low bajo · $high alto';
  }

  @override
  String get xlsSummary => 'Resumen';

  @override
  String get xlsMuscles => 'Series por grupo';

  @override
  String get xlsExercises => 'Ejercicios';

  @override
  String get xlsSessions => 'Sesiones';

  @override
  String get xlsBodyWeight => 'Peso corporal';

  @override
  String get xlsField => 'Dato';

  @override
  String get xlsValue => 'Valor';

  @override
  String get xlsName => 'Nombre';

  @override
  String get xlsAge => 'Edad';

  @override
  String get xlsHeight => 'Estatura (cm)';

  @override
  String get xlsGoal => 'Objetivo';

  @override
  String get xlsFrom => 'Desde';

  @override
  String get xlsTo => 'Hasta';

  @override
  String get xlsGenerated => 'Generado';

  @override
  String get xlsPeriod => 'Período';

  @override
  String get xlsDurationMin => 'Duración total (min)';

  @override
  String xlsVolume(String unit) {
    return 'Volumen total ($unit)';
  }

  @override
  String xlsPrevVolume(String unit) {
    return 'Volumen período anterior ($unit)';
  }

  @override
  String get xlsPrevSessions => 'Sesiones período anterior';

  @override
  String get xlsMuscle => 'Grupo muscular';

  @override
  String get xlsWeeklySets => 'Series por semana';

  @override
  String get xlsStatus => 'Estado';

  @override
  String get xlsMetric => 'Medida';

  @override
  String get xlsChangePct => 'Cambio %';

  @override
  String get xlsResult => 'Resultado';

  @override
  String get xlsDate => 'Fecha';

  @override
  String get xlsRoutine => 'Rutina';

  @override
  String get xlsMinutes => 'Minutos';

  @override
  String get xlsExerciseCount => 'Ejercicios';

  @override
  String get xlsSets => 'Series';

  @override
  String xlsWeight(String unit) {
    return 'Peso ($unit)';
  }

  @override
  String get workoutFailure => 'Serie al fallo';

  @override
  String get workoutFailureShort => 'F';

  @override
  String workoutTotals(int sets, String volume) {
    String _temp0 = intl.Intl.pluralLogic(
      sets,
      locale: localeName,
      other: '$sets series',
      one: '1 serie',
    );
    return '$_temp0 · $volume';
  }

  @override
  String get presetsTitle => 'Rutinas preestablecidas';

  @override
  String get presetsMenuHint =>
      'Programas listos: Torso-Pierna, Empuje-Jalón-Pierna, Full Body y Natación.';

  @override
  String get presetsHint =>
      'Solo traen los ejercicios y las series. Las repeticiones, el peso y el descanso los defines tú en cada rutina.';

  @override
  String presetsSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String get presetsAdd => 'Agregar a mis rutinas';

  @override
  String presetsAdded(String name) {
    return '«$name» quedó en tus rutinas.';
  }

  @override
  String get presetsEmptyButton => 'Ver rutinas preestablecidas';

  @override
  String get areaBack => 'Espalda';

  @override
  String get areaChest => 'Pecho';

  @override
  String get areaCore => 'Core';

  @override
  String get areaShoulders => 'Hombros';

  @override
  String get areaArms => 'Brazos';

  @override
  String get areaLegs => 'Piernas';

  @override
  String get periodLastWeek => 'Última semana';

  @override
  String get periodLast15 => 'Últimos 15 días';

  @override
  String get periodLastMonth => 'Último mes';

  @override
  String get periodLast3m => 'Últimos 3 meses';

  @override
  String get periodLast6m => 'Últimos 6 meses';

  @override
  String get periodLastYear => 'Último año';

  @override
  String get periodCurrent => 'Actual';

  @override
  String get periodPrevious => 'Anterior';

  @override
  String get periodWorkouts => 'Entrenamientos';

  @override
  String get periodDuration => 'Duración';

  @override
  String get periodSets => 'Series';

  @override
  String periodBest(String metric) {
    return 'Mejor $metric';
  }

  @override
  String get periodTitle => 'Este período frente al anterior';

  @override
  String get workoutInProgress => 'Entrenamiento en curso';

  @override
  String get workoutOpen => 'Abrir';

  @override
  String get workoutClear => 'Limpiar';

  @override
  String get workoutCleared => 'Repeticiones borradas';

  @override
  String get undo => 'Deshacer';

  @override
  String get routineEmptyCannotStart =>
      'Esta rutina no tiene ejercicios. Agrega al menos uno para poder empezarla.';

  @override
  String get routineAddExercises => 'Agregar ejercicios';

  @override
  String get homeTipTitle => 'Consejo';

  @override
  String get homeTipNext => 'Otro consejo';

  @override
  String get disciplineSwimming => 'Natación';

  @override
  String get measureSwim => 'Natación (repeticiones × distancia)';

  @override
  String get swimBlockWarmup => 'Calentamiento';

  @override
  String get swimBlockDrill => 'Técnica';

  @override
  String get swimBlockKick => 'Patada';

  @override
  String get swimBlockPull => 'Tracción';

  @override
  String get swimBlockMain => 'Principal';

  @override
  String get swimBlockCooldown => 'Vuelta a la calma';

  @override
  String get swimBlock => 'Bloque';

  @override
  String get swimReps => 'Repeticiones';

  @override
  String get swimDistance => 'Distancia de cada una';

  @override
  String get swimSendOff => 'Salida cada';

  @override
  String get swimRest => 'Descanso';

  @override
  String get swimTime => 'Tiempo promedio por repetición';

  @override
  String get swimTimeHint => 'm:ss';

  @override
  String swimSetTitle(int reps, String distance) {
    return '$reps × $distance';
  }

  @override
  String swimSendOffShort(String time) {
    return 'Salida $time';
  }

  @override
  String swimRestShort(String time) {
    return 'Descanso $time';
  }

  @override
  String swimTimeShort(String time) {
    return 'Tiempo $time';
  }

  @override
  String swimTotals(String distance, String lengths) {
    return 'Total $distance · $lengths largos';
  }

  @override
  String swimPaceAvg(String pace) {
    return 'Ritmo medio $pace';
  }

  @override
  String get swimEditTitle => 'Serie de natación';

  @override
  String get swimAddSet => 'Agregar serie';

  @override
  String get swimSendOffOrRest =>
      'Usa salida cada (intervalo fijo) o descanso entre repeticiones.';

  @override
  String get settingsPool => 'Piscina';

  @override
  String get settingsPoolHint => 'Para natación: distancias y ritmo por 100.';

  @override
  String get poolUnitM => 'Metros';

  @override
  String get poolUnitYd => 'Yardas';

  @override
  String get poolLength => 'Largo de la piscina';

  @override
  String get metricSwimDistance => 'Distancia';

  @override
  String get metricSwimPace => 'Ritmo /100';

  @override
  String get cssTitle => 'Velocidad crítica de nado (CSS)';

  @override
  String get cssSubtitle =>
      'Tu ritmo umbral por 100 a partir de un test de 400 y 200';

  @override
  String get cssIntro =>
      'Calienta bien y nada 400 al máximo; descansa de 5 a 10 minutos y nada 200 al máximo. Escribe los dos tiempos.';

  @override
  String get css400 => 'Tiempo en 400';

  @override
  String get css200 => 'Tiempo en 200';

  @override
  String get cssResult => 'Tu CSS';

  @override
  String get cssZones => 'Ritmos de entrenamiento por 100';

  @override
  String get cssZoneEasy => 'Suave / técnica';

  @override
  String get cssZoneEndurance => 'Resistencia';

  @override
  String get cssZoneThreshold => 'Umbral (CSS)';

  @override
  String get cssZoneVo2 => 'VO₂ máx / velocidad';

  @override
  String cssSendOff(String time) {
    return 'Salida sugerida para 100 a ritmo CSS: $time';
  }

  @override
  String get cssInvalid => 'El tiempo de 400 debe ser mayor que el de 200.';

  @override
  String get cssShortTitle => 'Natación · CSS';

  @override
  String get workoutCountMenu => 'Opciones de repeticiones';

  @override
  String get workoutResetCounts => 'Restablecer';

  @override
  String get workoutCountsReset => 'Repeticiones restablecidas';

  @override
  String routineDeleteTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get routineDeleteWarning =>
      'La rutina se borra para siempre, con sus ejercicios y su día en el plan semanal. No se puede deshacer.';

  @override
  String routineDeleteHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrenamientos',
      one: '1 entrenamiento',
    );
    return 'Tiene $_temp0 en el historial. Si no los borras, quedan como entrenamiento libre.';
  }

  @override
  String routineDeleteHistoryToo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'esos $count entrenamientos',
      one: 'ese entrenamiento',
    );
    return 'Borrar también $_temp0 (se pierde ese historial)';
  }

  @override
  String get routineDeleteArchiveHint =>
      'Si solo quieres quitarla de la lista sin perder nada, usa Archivar.';

  @override
  String get bodyCompositionTitle => 'Composición corporal (opcional)';

  @override
  String get bodyCompositionHint =>
      'El peso solo no dice si subiste músculo o grasa. Si tu báscula o tu examen te dan estos datos, regístralos con el mismo pesaje.';

  @override
  String bodyMuscleField(String unit) {
    return 'Masa muscular ($unit)';
  }

  @override
  String get bodyFatField => 'Grasa corporal (%)';

  @override
  String bodySkeletalField(String unit) {
    return 'Masa esquelética ($unit)';
  }

  @override
  String get bodyMassTooHigh => 'No puede ser mayor que el peso total';

  @override
  String get bodyMuscle => 'Masa muscular';

  @override
  String get bodyFat => 'Grasa corporal';

  @override
  String get bodySkeletal => 'Masa esquelética';

  @override
  String get weightUnitMenu => 'Unidad de peso de este ejercicio';

  @override
  String weightUnitUse(String unit) {
    return 'Anotar en $unit';
  }

  @override
  String weightUnitFix(String unit) {
    return 'Lo escrito estaba en $unit';
  }

  @override
  String weightUnitFixed(String unit) {
    return 'Pesos corregidos: ahora en $unit';
  }

  @override
  String get restStartButton => 'Empezar descanso';

  @override
  String get bodyAssessmentTitle => 'Evaluación';

  @override
  String get bodyBmi => 'Índice de masa corporal (IMC)';

  @override
  String get bodyFfmi => 'Índice de masa libre de grasa';

  @override
  String bodyBmiLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'low': 'Bajo',
      'normal': 'Normal',
      'high': 'Sobrepeso',
      'other': 'Obesidad',
    });
    return '$_temp0';
  }

  @override
  String bodyLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'low': 'Bajo',
      'normal': 'Normal',
      'high': 'Alto',
      'veryHigh': 'Muy alto',
      'other': 'Excelente',
    });
    return '$_temp0';
  }

  @override
  String bodyChangeSince(String date, String lean, String fat) {
    return 'Desde el $date: masa sin grasa $lean · grasa $fat';
  }

  @override
  String get bodyAssessmentNeedsFat =>
      'Registra la grasa corporal para saber si lo que cambia es músculo o grasa.';

  @override
  String get bodyAssessmentNeedsProfile =>
      'Completa tu fecha de nacimiento, sexo y estatura en el perfil para ver la evaluación completa.';

  @override
  String get bodyAssessmentOpenProfile => 'Abrir perfil';

  @override
  String get bodyAssessmentNote =>
      'El IMC no distingue músculo de grasa. El índice de masa libre de grasa (peso sin grasa ÷ estatura²) muestra cuánto músculo tienes para tu estatura. Rangos: IMC de la OMS, grasa por sexo y edad (Gallagher, 2000) y masa libre de grasa normal según Kyle y Schutz (2003). Es una guía, no un diagnóstico.';

  @override
  String get nutriTitle => 'Calculadora nutricional';

  @override
  String get nutriHint =>
      '523 alimentos: porciones, plato, vitaminas y plato saludable';

  @override
  String get nutriSearch => 'Buscar alimento';

  @override
  String get nutriGroup => 'Grupo';

  @override
  String get nutriAllGroups => 'Todos';

  @override
  String nutriResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alimentos',
      one: '1 alimento',
    );
    return '$_temp0';
  }

  @override
  String get nutriNoResults => 'Ningún alimento coincide con la búsqueda.';

  @override
  String nutriPer100(String kcal) {
    return '$kcal kcal/100 g';
  }

  @override
  String get nutriChoose => 'Elige un alimento de la lista.';

  @override
  String get nutriQty => 'Cantidad';

  @override
  String get nutriMeasure => 'Medida';

  @override
  String get nutriTypeNumber => 'Escribe un número.';

  @override
  String nutriGrams(String grams) {
    return '= $grams g';
  }

  @override
  String nutriMacros(
    String kcal,
    String protein,
    String fat,
    String carbs,
    String fiber,
  ) {
    return '$kcal kcal · Proteína $protein g · Grasa $fat g · Carbohidratos $carbs g · Fibra $fiber g';
  }

  @override
  String nutriTotal(String line) {
    return 'Total: $line';
  }

  @override
  String nutriSplit(String protein, String fat, String carbs) {
    return 'Calorías de: proteína $protein % · grasa $fat % · carbohidratos $carbs %';
  }

  @override
  String get nutriAdd => 'Agregar al plato';

  @override
  String nutriAdded(String food) {
    return '$food: agregado al plato';
  }

  @override
  String get nutriSource => 'Fuente: USDA FoodData Central';

  @override
  String nutriSourceRecord(int id) {
    return 'USDA FoodData Central · registro $id';
  }

  @override
  String get nutriSourceCopied => 'Enlace al registro del USDA copiado';

  @override
  String get nutriPlate => 'Plato';

  @override
  String get nutriClear => 'Vaciar';

  @override
  String get nutriEmpty =>
      'El plato está vacío: elige un alimento y pulsa Agregar al plato.';

  @override
  String nutriItem(String qty, String measure, String grams, String kcal) {
    return '$qty × $measure · $grams g · $kcal kcal';
  }

  @override
  String nutriGoal(
    String kcalPct,
    String kcal,
    String proteinPct,
    String protein,
  ) {
    return 'Este plato cubre el $kcalPct % de tu meta de $kcal kcal y el $proteinPct % de tus $protein g de proteína.';
  }

  @override
  String get nutriGoalMissing =>
      'Completa Calorías y proteína para ver cuánto de tu meta del día cubre este plato.';

  @override
  String get nutriMicros => 'Vitaminas y minerales';

  @override
  String get nutriMinerals => 'Minerales';

  @override
  String get nutriVitamins => 'Vitaminas';

  @override
  String get nutriAmount => 'Cantidad';

  @override
  String get nutriDaily => '% del día';

  @override
  String get nutriMicroNote =>
      '«—»: el USDA no tiene el dato (no significa cero). «≥»: a algún alimento del plato le falta el dato, así que la suma es un mínimo. % del día: valor diario de las etiquetas de la FDA para adultos; el del sodio es un límite que no conviene pasar. Fuente: USDA FoodData Central. No sustituye la indicación de un médico o nutricionista.';

  @override
  String get nutriHealthyPlate => 'Plato saludable';

  @override
  String get nutriModelMinsa => 'Minsa (Perú)';

  @override
  String get nutriModelHarvard => 'Harvard y Canadá';

  @override
  String get nutriModelMinsaHint =>
      'La mitad de verduras, un cuarto de proteínas y un cuarto de carbohidratos. La fruta y los frutos secos van fuera del plato; las legumbres cuentan como carbohidrato.';

  @override
  String get nutriModelHarvardHint =>
      'La mitad de verduras, un cuarto de proteínas y un cuarto de carbohidratos. La fruta va con las verduras; las legumbres y los frutos secos, con las proteínas.';

  @override
  String get nutriPlateCheckEmpty =>
      'Agrega alimentos al plato para compararlo con el plato saludable: la mitad de verduras, un cuarto de proteínas y un cuarto de carbohidratos.';

  @override
  String get nutriPartVegetables => 'Verduras';

  @override
  String get nutriPartProteins => 'Proteínas';

  @override
  String get nutriPartCarbs => 'Carbohidratos';

  @override
  String get nutriChartHint => 'Anillo: la meta · Centro: tu plato';

  @override
  String get unitM => 'm';

  @override
  String get restAfterSet => 'Comenzar al finalizar la serie';

  @override
  String get restAfterSetHint =>
      'El descanso empieza solo cada vez que marcas una serie como hecha, en este entrenamiento.';

  @override
  String get restApply => 'Aplicar';

  @override
  String restAutoSet(String time) {
    return 'Descanso automático: $time al marcar cada serie';
  }

  @override
  String get summaryTitle => 'Resumen';

  @override
  String get summaryDone => '¡Entrenamiento terminado!';

  @override
  String get summaryDuration => 'Tiempo total';

  @override
  String get summarySetsLabel => 'Series';

  @override
  String get summaryVolumeLabel => 'Volumen total';

  @override
  String get summaryImprovements => 'Mejoras frente a la vez anterior';

  @override
  String get summaryNoImprovements =>
      'Esta vez no superaste tu marca anterior en ningún ejercicio. ¡La constancia también cuenta!';

  @override
  String summaryImprovementLine(String metric, String before, String after) {
    return '$metric: $before → $after';
  }

  @override
  String get summaryRecord => 'Récord';

  @override
  String get summaryClose => 'Listo';

  @override
  String get scheduleRestDay => 'Descanso';

  @override
  String get homeRestDay => 'Hoy es día de descanso';

  @override
  String get homeRestDayHint =>
      'El músculo crece mientras descansas. Si igual quieres entrenar, elige una rutina.';

  @override
  String get calendarTitle => 'Calendario de entrenamientos';

  @override
  String get calendarPrev => 'Mes anterior';

  @override
  String get calendarNext => 'Mes siguiente';

  @override
  String calendarMonthCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrenamientos este mes',
      one: '1 entrenamiento este mes',
      zero: 'Sin entrenamientos este mes',
    );
    return '$_temp0';
  }

  @override
  String get calendarMonthList => 'Entrenamientos del mes';

  @override
  String get calendarNothing => 'No hay entrenamientos.';

  @override
  String get calendarRestDay => 'Día de descanso.';

  @override
  String get workoutNoTime => 'Sin tiempo';

  @override
  String get workoutTimeOptional => 'Tiempo (mm:ss, opcional)';

  @override
  String get workoutTimeOptionalHint =>
      'Si no lo sabes, déjalo vacío: al terminar lo confirmas.';

  @override
  String get routeConfirmTitle => 'Confirma tu recorrido';

  @override
  String get routeConfirmHint =>
      'Ajusta el tiempo real si terminaste antes de pulsar Terminar.';

  @override
  String get summaryCardioTime => 'Tiempo del recorrido';

  @override
  String get summaryDistance => 'Distancia';

  @override
  String get summarySpeed => 'Velocidad promedio';

  @override
  String get summarySwimTime => 'Tiempo nadando';

  @override
  String get reportByMuscle => 'Ejercicios por grupo muscular';

  @override
  String get reportTotalReps => 'Reps totales';

  @override
  String get reportMaxWeight => 'Peso máx.';

  @override
  String get reportMaxReps => 'Rep. máx.';

  @override
  String get reportOtherMuscles => 'Otros';

  @override
  String get reportDistances => 'Recorridos';

  @override
  String get reportDetailTitle => 'Detalle del entrenamiento';

  @override
  String get reportSet => 'Serie';

  @override
  String get reportWeight => 'Peso';

  @override
  String get reportRest => 'Descanso';

  @override
  String get reportWarmup => 'calent.';

  @override
  String get reportFailure => 'fallo';

  @override
  String get reportSegment => 'Tramo';

  @override
  String get reportDetail => 'Detalle';

  @override
  String get reportCustomize => 'Personalizar informe';

  @override
  String get reportCustomizeTitle => '¿Qué incluir en el informe?';

  @override
  String get reportOptByMuscle => 'Ejercicios por grupo muscular';

  @override
  String get reportOptTotalReps => 'Total de repeticiones por ejercicio';

  @override
  String get reportOptMaxWeight => 'Peso máximo por ejercicio';

  @override
  String get reportOptMaxReps => 'Repetición máxima por ejercicio';

  @override
  String get reportOptDistances => 'Recorridos (running, ciclismo, natación)';

  @override
  String get reportOptRest => 'Descanso real entre series (en el detalle)';

  @override
  String get reportOptRestHint =>
      'Tiempo entre una serie marcada y la siguiente.';

  @override
  String get reportDay => 'Elegir día';

  @override
  String get reportCycle => 'Ciclo de división';

  @override
  String reportCycleOf(String split) {
    return 'Ciclo $split';
  }

  @override
  String get reportCycleNone => 'Aún no hay entrenamientos de esa división.';

  @override
  String get reportCycleChoose => 'Elige una división';

  @override
  String get nutriSaveTitle => 'Guardar plato';

  @override
  String get nutriSaveName => 'Nombre del plato';

  @override
  String get nutriSaveNameMissing => 'Escribe un nombre.';

  @override
  String get nutriMealTime => 'Tiempo de comida';

  @override
  String nutriSaved(String name) {
    return 'Plato «$name» guardado';
  }

  @override
  String get nutriMyPlates => 'Mis platos';

  @override
  String get nutriNoSaved =>
      'Aún no tienes platos guardados. Arma un plato y toca Guardar plato.';

  @override
  String get nutriProteinShort => 'proteína';

  @override
  String get mealBreakfast => 'Desayuno';

  @override
  String get mealMidMorning => 'Media mañana';

  @override
  String get mealBrunch => 'Brunch';

  @override
  String get mealLunch => 'Almuerzo';

  @override
  String get mealAfternoon => 'Media tarde';

  @override
  String get mealDinner => 'Cena';

  @override
  String get reportDayName => 'Día';

  @override
  String get reportPeriod => 'Período';

  @override
  String reportDetailedOf(String period) {
    return 'Informe detallado · $period';
  }

  @override
  String get reportNoRoute => 'Sin recorrido registrado';

  @override
  String get reportSwimDistance => 'Distancia nadada';

  @override
  String reportSplit(String split) {
    return 'División: $split';
  }

  @override
  String get rangeToday => 'Hoy';

  @override
  String get reportOptGeneralSummary => 'Resumen inicial general';

  @override
  String get reportOptGeneralSummaryHint =>
      'Sesiones, tiempo, volumen y series de todas las disciplinas';

  @override
  String get reportOptDistanceSummary => 'Resumen inicial de recorridos';

  @override
  String get reportOptDistanceSummaryHint =>
      'Distancia, tiempo y velocidad promedio de running, ciclismo y natación';

  @override
  String get archivedTitle => 'Archivados';

  @override
  String get archivedHint =>
      'Rutinas, divisiones, ejercicios y planes que archivaste.';

  @override
  String get archivedRestore => 'Restaurar';

  @override
  String archivedRestored(String name) {
    return '«$name» volvió a su lista.';
  }

  @override
  String get archivedEmpty => 'No tienes nada archivado.';

  @override
  String get archivedSplits => 'Divisiones';

  @override
  String get archivedSplitHint => 'Vuelve sin rutinas: agrégalas al editarla.';

  @override
  String get welcomeSkip => 'Saltar';

  @override
  String get welcomeNext => 'Siguiente';

  @override
  String get welcomeDone => 'Listo';

  @override
  String get settingsGuide => 'Ver la guía de inicio';

  @override
  String get welcomeLogTitle => 'Registra';

  @override
  String get welcomeLogBody => 'Anota cada serie en segundos.';

  @override
  String get welcomeLogArt =>
      'Una persona levanta una barra y su serie queda marcada.';

  @override
  String get welcomeImproveTitle => 'Supérate';

  @override
  String get welcomeImproveBody =>
      'Ves lo que hiciste la última vez y vas por más.';

  @override
  String get welcomeImproveArt =>
      'La misma persona levantó 40 kg la última vez y 42,5 kg hoy.';

  @override
  String get welcomeDisciplinesTitle => 'A tu manera';

  @override
  String get welcomeDisciplinesBody =>
      'Cada disciplina mide tu progreso a su modo.';

  @override
  String get welcomeDisciplinesArt =>
      'Gimnasio, calistenia, running, ciclismo y natación, cada una con su medida.';

  @override
  String get welcomeProgressTitle => 'Mira tu avance';

  @override
  String get welcomeProgressBody =>
      'Récords, gráficas e informes de tu esfuerzo.';

  @override
  String get welcomeProgressArt =>
      'Una gráfica sube hasta un récord y una persona levanta un trofeo.';

  @override
  String get welcomeLastTime => 'Última vez';

  @override
  String get welcomeToday => 'Hoy';

  @override
  String get welcomeRecord => 'Récord';

  @override
  String get welcomeMeasureWeight => 'Peso';

  @override
  String get welcomeMeasureReps => 'Repeticiones';

  @override
  String get welcomeMeasurePace => 'Ritmo';

  @override
  String get welcomeMeasureDistance => 'Distancia';

  @override
  String get welcomeMeasureTime => 'Tiempo';

  @override
  String get welcomeStartTitle => '¿Cómo quieres empezar?';

  @override
  String get welcomeStartBody => 'Puedes cambiarlo todo después en Ajustes.';

  @override
  String get welcomeStartProfile => 'Crear mi perfil';

  @override
  String get welcomeStartSkip => 'Empezar sin perfil';

  @override
  String get welcomeStartImport => 'Ya tengo una copia de seguridad';

  @override
  String get welcomeProfileTitle => 'Tu perfil';

  @override
  String get welcomeProfileBody =>
      'Lo justo para empezar. El resto lo completas cuando quieras.';

  @override
  String get welcomeProfileDisciplines => '¿Qué entrenas?';

  @override
  String welcomeProfileWeight(String unit) {
    return 'Peso corporal ($unit, opcional)';
  }

  @override
  String get welcomeProfileSave => 'Empezar';

  @override
  String get settingsTraining => 'Entrenamiento';

  @override
  String get settingsProgression => 'Sugerir progresión';

  @override
  String get settingsProgressionHint =>
      'En cada ejercicio, qué intentar hoy según tus últimas veces. Tú decides si lo aplicas.';

  @override
  String get settingsRir => 'Anotar el esfuerzo (RIR)';

  @override
  String get settingsRirHint =>
      'Al marcar una serie, te pregunta cuántas repeticiones más habrías podido hacer.';

  @override
  String get rirQuestion => '¿Cuántas más podías hacer?';

  @override
  String rirValue(String n) {
    return 'RIR $n';
  }

  @override
  String get rirMenu => 'Esfuerzo (RIR)';

  @override
  String get hintApply => 'Aplicar';

  @override
  String get hintApplied => 'Sugerencia aplicada a las series sin marcar.';

  @override
  String hintGoal(String goal) {
    return 'Hoy: $goal';
  }

  @override
  String hintUp(String goal) {
    return 'Hoy: sube a $goal';
  }

  @override
  String hintUpEach(String weight) {
    return 'Hoy: sube $weight en cada serie';
  }

  @override
  String hintDown(String goal) {
    return 'Hoy: baja a $goal';
  }

  @override
  String get hintDownEach => 'Hoy: baja un 10 % en cada serie';

  @override
  String get hintRepEach => 'Hoy: busca 1 repetición más por serie';

  @override
  String get hintHoldEach => 'Hoy: busca 5 s más por serie';

  @override
  String hintCompleteSets(int n) {
    return 'Hoy: completa las $n series';
  }

  @override
  String get hintRepeat => 'Hoy: repite lo de la última vez';

  @override
  String hintTime(String distance, String time) {
    return '$distance en $time o menos';
  }

  @override
  String hintWhyTop(int n) {
    return 'Llegaste a $n repeticiones en todas las series.';
  }

  @override
  String hintWhyTopBody(int n) {
    return 'Ya dominas $n repeticiones: agrega lastre o pasa a una variante más difícil.';
  }

  @override
  String get hintWhyReserve =>
      'Te sobraron 3 o más repeticiones en cada serie.';

  @override
  String hintWhyBelow(int n) {
    return 'Cuando llegues a $n en todas, subes de peso.';
  }

  @override
  String hintWhyBelowBody(int n) {
    return 'Tu próxima meta es $n en todas las series.';
  }

  @override
  String get hintWhyStalled =>
      'Llevas 3 sesiones sin mejorar: baja un poco y vuelve a subir.';

  @override
  String get hintWhyFailure =>
      'La última vez llegaste al fallo: afianza este peso antes de subir.';

  @override
  String hintWhyLayoff(int n) {
    return 'Llevas $n días sin hacerlo: retoma con calma.';
  }

  @override
  String get hintWhyMissing => 'La última vez te faltaron series.';

  @override
  String get hintWhyHold => 'Un poco más que la última vez.';

  @override
  String get hintWhyDistance => 'Un poco más lejos que la última vez.';

  @override
  String get hintWhyPace =>
      'Ya cubres la distancia de tu rutina: ahora mejora el tiempo.';

  @override
  String get hintWhyWeekly =>
      'Ya subiste esta semana: deja que el cuerpo se adapte.';

  @override
  String get hintWhySwimPace => 'Un poco más rápido en cada repetición.';

  @override
  String get hintWhySwimReps => 'Una repetición más que la última vez.';

  @override
  String get stepMenu => 'Sugerencia de progresión…';

  @override
  String get stepEnabled => 'Sugerir en este ejercicio';

  @override
  String stepField(String unit) {
    return 'Subir de a ($unit)';
  }

  @override
  String stepHint(String step) {
    return 'Vacío: $step, el paso normal.';
  }

  @override
  String supersetTitle(String letter) {
    return 'Superserie $letter';
  }

  @override
  String supersetRound(int n, int total) {
    return 'Ronda $n de $total';
  }

  @override
  String supersetNext(String label) {
    return 'sigue $label';
  }

  @override
  String get supersetDone => 'completa';

  @override
  String get supersetLink => 'Unir con el siguiente';

  @override
  String get supersetUnlink => 'Separar del siguiente';

  @override
  String get supersetUnlinkPrevious => 'Separar del anterior';

  @override
  String supersetNoRest(String label) {
    return 'Sin descanso: sigue $label';
  }

  @override
  String supersetRest(String rest) {
    return 'Tras la ronda: $rest';
  }

  @override
  String measureSite(String site) {
    String _temp0 = intl.Intl.selectLogic(site, {
      'neck': 'Cuello',
      'chest': 'Pecho',
      'waist': 'Cintura',
      'hip': 'Cadera',
      'armLeft': 'Brazo izquierdo',
      'armRight': 'Brazo derecho',
      'thighLeft': 'Muslo izquierdo',
      'thighRight': 'Muslo derecho',
      'calfLeft': 'Pantorrilla izquierda',
      'calfRight': 'Pantorrilla derecha',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String measureHow(String site) {
    String _temp0 = intl.Intl.selectLogic(site, {
      'neck': 'Debajo de la nuez.',
      'chest': 'A la altura de los pezones, al soltar el aire.',
      'waist': 'A la altura del ombligo, sin meter el abdomen.',
      'hip': 'En la parte más ancha de los glúteos.',
      'armLeft': 'En la parte más gruesa, siempre igual: relajado o contraído.',
      'armRight': 'Igual que el izquierdo.',
      'thighLeft': 'En la parte más gruesa, de pie.',
      'thighRight': 'Igual que el izquierdo.',
      'calfLeft': 'En la parte más gruesa, de pie.',
      'calfRight': 'Igual que la izquierda.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get measuresTitle => 'Medidas corporales';

  @override
  String get measuresHint =>
      'Cuello, pecho, cintura, cadera, brazos y piernas.';

  @override
  String measuresLast(String date) {
    return 'Última: $date';
  }

  @override
  String get measuresAdd => 'Registrar medidas';

  @override
  String get measuresTip =>
      'Mide solo lo que quieras, sin apretar la cinta y a la misma hora del día.';

  @override
  String get measuresPick => 'Toca una parte del cuerpo para ver su avance.';

  @override
  String get measuresNone => 'Aún no has registrado esta medida.';

  @override
  String get measuresNeedOne => 'Escribe al menos una medida.';

  @override
  String measuresField(String site, String unit) {
    return '$site ($unit)';
  }

  @override
  String measuresPrevious(String value) {
    return 'Última vez: $value';
  }

  @override
  String measuresChange(String change, String date) {
    return '$change desde el $date';
  }

  @override
  String measuresNoChange(String date) {
    return 'Sin cambio desde el $date';
  }

  @override
  String measuresSides(String value) {
    return 'Diferencia entre lados: $value';
  }

  @override
  String get measuresHistory => 'Historial';

  @override
  String get measuresDeleted => 'Medida borrada.';

  @override
  String get measuresFront =>
      'Vista de frente: tu lado derecho está a la izquierda del dibujo.';

  @override
  String get whtrTitle => 'Cintura y estatura';

  @override
  String get whtrBelow => 'Tu cintura mide menos de la mitad de tu estatura.';

  @override
  String get whtrAbove => 'Tu cintura mide la mitad de tu estatura o más.';

  @override
  String get whtrNote =>
      'Como referencia general para adultos, se sugiere mantenerla por debajo de la mitad (0,5). No es un diagnóstico: consulta a un profesional de la salud si tienes dudas.';

  @override
  String get whtrNeeds =>
      'Agrega tu estatura en el perfil para compararla con tu cintura.';

  @override
  String get goalBodyWeight => 'Peso corporal';

  @override
  String get goalsTitle => 'Metas';

  @override
  String get goalsEmpty =>
      'Aún no tienes metas. Crea una y su avance se calculará solo con lo que registras.';

  @override
  String get goalsNew => 'Nueva meta';

  @override
  String get goalsEdit => 'Editar meta';

  @override
  String get goalsActive => 'En curso';

  @override
  String get goalsAchieved => 'Logradas';

  @override
  String goalsAchievedOn(String date) {
    return 'Lograda: $date';
  }

  @override
  String get goalsDone => '¡Meta cumplida!';

  @override
  String goalsDoneNamed(String name) {
    return '¡Meta cumplida! $name';
  }

  @override
  String get goalsDeleted => 'Meta eliminada.';

  @override
  String get goalsSeeAll => 'Ver metas';

  @override
  String get goalsPin => 'Mostrar en Inicio';

  @override
  String get goalsUnpin => 'Quitar de Inicio';

  @override
  String get goalsPinFull =>
      'En Inicio caben dos metas. Quita una para mostrar esta.';

  @override
  String goalsNow(String value) {
    return 'Ahora: $value';
  }

  @override
  String get goalsNoData => 'Sin registros todavía';

  @override
  String goalsDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Quedan $days días',
      one: 'Queda 1 día',
      zero: 'Vence hoy',
    );
    return '$_temp0';
  }

  @override
  String goalsOverdue(String date) {
    return 'Venció: $date';
  }

  @override
  String goalType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'strength': 'Fuerza',
      'reps': 'Repeticiones o tiempo',
      'distance': 'Distancia',
      'body': 'Cuerpo',
      'other': 'Constancia',
    });
    return '$_temp0';
  }

  @override
  String goalTypeHint(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'strength': 'Levantar un peso en un ejercicio.',
      'reps': 'Más repeticiones o más tiempo en una serie.',
      'distance': 'Correr, pedalear o nadar una distancia en una sesión.',
      'body': 'Peso, grasa corporal o una medida.',
      'other': 'Entrenar varios días por semana, varias semanas seguidas.',
    });
    return '$_temp0';
  }

  @override
  String goalWrongExercise(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'strength': 'Elige un ejercicio con peso.',
      'reps': 'Elige un ejercicio de repeticiones o de tiempo sostenido.',
      'other': 'Elige un ejercicio de running, ciclismo o natación.',
    });
    return '$_temp0';
  }

  @override
  String get goalPickExercise => 'Elige un ejercicio';

  @override
  String goalWeight(String unit) {
    return 'Peso ($unit)';
  }

  @override
  String get goalMinReps => 'Repeticiones con ese peso';

  @override
  String get goalReps => 'Repeticiones en una serie';

  @override
  String get goalHold => 'Tiempo en una serie';

  @override
  String goalDistance(String unit) {
    return 'Distancia ($unit)';
  }

  @override
  String get goalTime => 'Tiempo máximo (opcional)';

  @override
  String get goalTimeHint => 'Ej.: 25:00 o 1:05:00';

  @override
  String get goalWhat => 'Qué quieres cambiar';

  @override
  String goalTarget(String unit) {
    return 'Valor que quieres alcanzar ($unit)';
  }

  @override
  String get goalDaysPerWeek => 'Días por semana';

  @override
  String get goalWeeks => 'Semanas seguidas';

  @override
  String get goalDeadline => 'Fecha límite (opcional)';

  @override
  String get goalNoDeadline => 'Sin fecha';

  @override
  String get goalClearDeadline => 'Quitar fecha';

  @override
  String goalBaselineBest(String value) {
    return 'Tu mejor registro de los últimos 3 meses: $value';
  }

  @override
  String goalBaselineLast(String value) {
    return 'Tu último registro: $value';
  }

  @override
  String get goalAlready => 'Ya lo tienes. Escribe un valor mejor.';

  @override
  String get goalLowBmi =>
      'Ese peso queda por debajo del rango de referencia para tu estatura. Consulta a un profesional de la salud antes de buscarlo.';

  @override
  String goalWeightReps(String weight, int reps) {
    return '$weight × $reps';
  }

  @override
  String goalRepsValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n repeticiones',
      one: '1 repetición',
    );
    return '$_temp0';
  }

  @override
  String goalDistanceIn(String distance, String time) {
    return '$distance en $time';
  }

  @override
  String get goalConsistencyName => 'Entrenar con constancia';

  @override
  String goalConsistencyTarget(int days, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    String _temp1 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semanas seguidas',
      one: '1 semana',
    );
    return '$_temp0 por semana, $_temp1';
  }

  @override
  String goalConsistencyNow(int done, int weeks, int days, int target) {
    return 'Semanas: $done de $weeks · Esta semana: $days de $target';
  }

  @override
  String get techniqueTitle => 'Técnica';

  @override
  String get techniqueSee => 'Ver técnica';

  @override
  String techniqueMain(String muscles) {
    return 'Trabaja: $muscles';
  }

  @override
  String techniqueAlso(String muscles) {
    return 'También: $muscles';
  }

  @override
  String get techniqueSteps => 'Cómo se hace';

  @override
  String get techniqueErrors => 'Errores comunes';

  @override
  String get techniqueTip => 'Consejo de seguridad';

  @override
  String get techniqueNote =>
      'Es una guía general y no reemplaza a un entrenador. Si sientes dolor, detente y consulta a un profesional.';

  @override
  String get timerRepeat => 'Repetir la secuencia';

  @override
  String get timerRepeatTimes => 'Veces';

  @override
  String get timerRepeatHint =>
      'Repite todo en orden: preparación, rondas, descansos y partes encadenadas.';

  @override
  String get timerRepeatNoRest =>
      'Sin descanso final, la siguiente repetición empieza enseguida. Agrega uno si quieres descansar.';

  @override
  String timerRepetitions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeticiones',
      one: '1 repetición',
    );
    return '$_temp0';
  }

  @override
  String timerRepetitionOf(int n, int total) {
    return 'Repetición $n / $total';
  }

  @override
  String timerRepetitionResult(int n, String result) {
    return 'Repetición $n: $result';
  }

  @override
  String get timerReviewHintRepeat =>
      'Revisa las repeticiones y el peso antes de guardar. Valen para todas las veces que hiciste la secuencia.';

  @override
  String get timerTapPause => 'Toca para pausar';

  @override
  String get timerTapResume => 'Toca para seguir';

  @override
  String timerLeft(String time) {
    return 'Quedan $time en total';
  }

  @override
  String get timerColorsTitle => 'Colores del Timer';

  @override
  String get timerColorsHint =>
      'Se aplican a todos los temporizadores, el cronómetro y el descanso, también al que corre durante el entrenamiento.';

  @override
  String get timerColorsNormal => 'Normales';

  @override
  String get timerColorsNormalHint => 'Cambian con el modo claro u oscuro.';

  @override
  String get timerColorsHigh => 'Máxima visibilidad';

  @override
  String get timerColorsHighHint =>
      'Contraste muy alto, para verlo de lejos o a pleno sol. Se ven igual en modo claro y oscuro.';

  @override
  String get timerSchemeClassic => 'AvanzarFIT';

  @override
  String get timerSchemeOcean => 'Océano';

  @override
  String get timerSchemeSunset => 'Atardecer';

  @override
  String get timerSchemeForest => 'Bosque';

  @override
  String get timerSchemeLavender => 'Lavanda';

  @override
  String get timerSchemeTraffic => 'Semáforo';

  @override
  String get timerSchemeNeon => 'Neón sobre negro';

  @override
  String get timerSchemeBlackWhite => 'Blanco y negro';

  @override
  String get timerSchemeYellowBlack => 'Amarillo y negro';

  @override
  String get timerSchemeColorBlind => 'Azul y naranja (daltonismo)';

  @override
  String get settingsTimers => 'Temporizadores';

  @override
  String get settingsTimerVoice => 'Voz';

  @override
  String get settingsTimerVoiceHint =>
      'Además de los pitidos, una voz avisa los cambios y la cuenta regresiva en el idioma de la app. Desactivada, solo suenan los pitidos.';

  @override
  String get creatineTitle => 'Creatina';

  @override
  String get creatineHint => 'Cuánta tomar al día según tu peso';

  @override
  String get creatineIntro =>
      'Dosis de creatina monohidratada para adultos sanos, según la evidencia científica.';

  @override
  String creatineWeight(String unit) {
    return 'Tu peso ($unit)';
  }

  @override
  String get creatineHow => 'Cómo empezar';

  @override
  String get creatineNoLoading => 'Sin carga';

  @override
  String get creatineLoading => 'Con carga';

  @override
  String get creatineNoLoadingHint =>
      'La misma dosis todos los días. Es lo más sencillo y llega al mismo punto, solo que más despacio.';

  @override
  String get creatineLoadingHint =>
      'Una dosis alta los primeros días para llegar antes. Puede caer pesada al estómago; por eso se reparte en 4 tomas.';

  @override
  String get creatineLarge => 'Soy deportista de mucho peso y entreno intenso';

  @override
  String get creatineLargeHint =>
      'Algunos estudios indican que pueden necesitar de 5 a 10 g al día.';

  @override
  String get creatineCautions => 'Marca lo que se aplique a ti';

  @override
  String get creatineMinor => 'Tengo menos de 18 años';

  @override
  String get creatinePregnancy => 'Estoy en embarazo o lactancia';

  @override
  String get creatineKidney =>
      'Tengo una enfermedad de los riñones o tomo medicinas que los afectan';

  @override
  String get creatineAskFirst =>
      'Consulta primero con un profesional de la salud';

  @override
  String get creatineMinorWhy =>
      'En menores hay menos estudios. La ISSN solo la considera para jóvenes que compiten, con supervisión y buena alimentación.';

  @override
  String get creatinePregnancyWhy =>
      'No hay ensayos clínicos de calidad que confirmen que sea segura en el embarazo.';

  @override
  String get creatineKidneyWhy =>
      'Los estudios de seguridad se hicieron sobre todo en personas sanas. Tu médico debe decidirlo.';

  @override
  String creatineWeightError(String min, String max, String unit) {
    return 'Escribe un peso entre $min y $max $unit.';
  }

  @override
  String get creatineEveryDay => 'Todos los días';

  @override
  String get creatineStep1 => 'Primero: carga, de 5 a 7 días';

  @override
  String get creatineStep2 => 'Después: todos los días';

  @override
  String creatinePerDay(String amount) {
    return '$amount al día';
  }

  @override
  String creatineSplit(int count, String amount) {
    return '$count tomas de $amount, con las comidas';
  }

  @override
  String creatineRange(String min, String max) {
    return 'Rango respaldado: de $min a $max g al día';
  }

  @override
  String get creatineReadyDaily =>
      'Tus músculos se llenan de creatina en unas 4 semanas.';

  @override
  String get creatineReadyLoading =>
      'Tus músculos se llenan de creatina en cerca de una semana.';

  @override
  String creatineMonth(String amount) {
    return 'Para 30 días a dosis diaria necesitas $amount.';
  }

  @override
  String get creatineTips => 'Lo que conviene saber';

  @override
  String get creatineTipForm =>
      'Elige monohidrato: es la forma más estudiada y efectiva.';

  @override
  String get creatineTipTime =>
      'La hora no importa mucho. Lo importante es tomarla todos los días, también los de descanso.';

  @override
  String get creatineTipTraining =>
      'Ayuda sobre todo en esfuerzos cortos e intensos y a ganar fuerza y músculo si entrenas.';

  @override
  String get creatineTipWater =>
      'Con la carga puedes subir de 1 a 3 kg. Es sobre todo agua, no grasa.';

  @override
  String get creatineTipBlood =>
      'Puede subir un poco la creatinina en un examen de sangre sin que los riñones estén mal. Avisa a tu médico que la tomas.';

  @override
  String get creatineSources => 'En qué se basa';

  @override
  String get creatineSource1 =>
      'Dosis de carga y diaria, deportistas grandes, seguridad y menores de edad.';

  @override
  String get creatineSource2 =>
      'Dosis de 0,1 g por kg, carga opcional y aumento de peso.';

  @override
  String get creatineSource3 =>
      '3 g al día durante 28 días llenan el músculo casi igual que 20 g durante 6 días.';

  @override
  String get creatineSource4 =>
      'Hora de la toma, embarazo y personas vegetarianas.';

  @override
  String get creatineSource5 =>
      'Creatinina y función de los riñones: revisión con metaanálisis.';

  @override
  String get creatineDisclaimer =>
      'Información general; no reemplaza el consejo de un profesional de la salud.';

  @override
  String get aboutMessageTitle => 'Mensaje del desarrollador';

  @override
  String get aboutMessage =>
      'AvanzarFIT nace para quienes amamos el deporte, la disciplina y, seamos honestos, la excusa perfecta para desconectarnos de los pendientes del día. Aquí no hay anuncios molestos ni precios escondidos, y mucho menos te pediré tu correo electrónico (ni yo soporto llenar esos formularios). **Lo único que te va a costar aquí es terminar la última serie.** Ojalá sea una herramienta útil para tu progreso. ¡Excelente día!';
}
