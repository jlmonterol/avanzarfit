import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'AvanzarFIT'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navHome;

  /// No description provided for @navRoutines.
  ///
  /// In es, this message translates to:
  /// **'Rutinas'**
  String get navRoutines;

  /// No description provided for @navTimer.
  ///
  /// In es, this message translates to:
  /// **'Timer'**
  String get navTimer;

  /// No description provided for @navProgress.
  ///
  /// In es, this message translates to:
  /// **'Progreso'**
  String get navProgress;

  /// No description provided for @navSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get navSettings;

  /// No description provided for @comingSoon.
  ///
  /// In es, this message translates to:
  /// **'Próximamente'**
  String get comingSoon;

  /// No description provided for @homeGreeting.
  ///
  /// In es, this message translates to:
  /// **'Hola'**
  String get homeGreeting;

  /// No description provided for @homeTodayTitle.
  ///
  /// In es, this message translates to:
  /// **'Rutina de hoy'**
  String get homeTodayTitle;

  /// No description provided for @homeFree.
  ///
  /// In es, this message translates to:
  /// **'Libre'**
  String get homeFree;

  /// No description provided for @homeStartedAt.
  ///
  /// In es, this message translates to:
  /// **'Empezó a las {time}.'**
  String homeStartedAt(String time);

  /// No description provided for @homeSetsDone.
  ///
  /// In es, this message translates to:
  /// **'Llevas {done} de {total, plural, =1{1 serie} other{{total} series}}.'**
  String homeSetsDone(int done, int total);

  /// No description provided for @homeLastTook.
  ///
  /// In es, this message translates to:
  /// **'La última vez: {time}.'**
  String homeLastTook(String time);

  /// No description provided for @homeFirstRoutine.
  ///
  /// In es, this message translates to:
  /// **'Crea tu primera rutina'**
  String get homeFirstRoutine;

  /// No description provided for @homeFirstRoutineHint.
  ///
  /// In es, this message translates to:
  /// **'Así sabrás qué entrenar cada día.'**
  String get homeFirstRoutineHint;

  /// No description provided for @homeRestTitle.
  ///
  /// In es, this message translates to:
  /// **'A recuperarte'**
  String get homeRestTitle;

  /// No description provided for @homeBackTomorrow.
  ///
  /// In es, this message translates to:
  /// **'Vuelves mañana'**
  String get homeBackTomorrow;

  /// No description provided for @homeBackOn.
  ///
  /// In es, this message translates to:
  /// **'Vuelves el {day}'**
  String homeBackOn(String day);

  /// No description provided for @homeNextIs.
  ///
  /// In es, this message translates to:
  /// **'Te toca {name}.'**
  String homeNextIs(String name);

  /// No description provided for @homeRestWhy.
  ///
  /// In es, this message translates to:
  /// **'El músculo crece mientras descansas.'**
  String get homeRestWhy;

  /// No description provided for @homeTrainAnyway.
  ///
  /// In es, this message translates to:
  /// **'Entrenar igual'**
  String get homeTrainAnyway;

  /// No description provided for @homeNothingPlanned.
  ///
  /// In es, this message translates to:
  /// **'No tienes una rutina programada para hoy.'**
  String get homeNothingPlanned;

  /// No description provided for @homeChooseButton.
  ///
  /// In es, this message translates to:
  /// **'Elegir rutina'**
  String get homeChooseButton;

  /// No description provided for @homeLastWorkout.
  ///
  /// In es, this message translates to:
  /// **'Último entrenamiento'**
  String get homeLastWorkout;

  /// No description provided for @homeFreeWorkout.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento libre'**
  String get homeFreeWorkout;

  /// No description provided for @routinesDescription.
  ///
  /// In es, this message translates to:
  /// **'Aquí verás tus rutinas. Podrás crearlas, copiarlas, asignarlas a días de la semana, importarlas y compartirlas.'**
  String get routinesDescription;

  /// No description provided for @workoutTitle.
  ///
  /// In es, this message translates to:
  /// **'Entrenar'**
  String get workoutTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get languageSystem;

  /// No description provided for @languageEs.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get languageEs;

  /// No description provided for @languageEn.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @settingsTheme.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @settingsUnits.
  ///
  /// In es, this message translates to:
  /// **'Unidades'**
  String get settingsUnits;

  /// No description provided for @settingsWeightUnit.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get settingsWeightUnit;

  /// No description provided for @settingsDistanceUnit.
  ///
  /// In es, this message translates to:
  /// **'Distancia'**
  String get settingsDistanceUnit;

  /// No description provided for @unitKg.
  ///
  /// In es, this message translates to:
  /// **'Kilogramos'**
  String get unitKg;

  /// No description provided for @unitLb.
  ///
  /// In es, this message translates to:
  /// **'Libras'**
  String get unitLb;

  /// No description provided for @unitKm.
  ///
  /// In es, this message translates to:
  /// **'Kilómetros'**
  String get unitKm;

  /// No description provided for @unitMi.
  ///
  /// In es, this message translates to:
  /// **'Millas'**
  String get unitMi;

  /// No description provided for @settingsProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get settingsProfile;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @copy.
  ///
  /// In es, this message translates to:
  /// **'Copiar'**
  String get copy;

  /// No description provided for @archive.
  ///
  /// In es, this message translates to:
  /// **'Archivar'**
  String get archive;

  /// No description provided for @discard.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get discard;

  /// No description provided for @discardChanges.
  ///
  /// In es, this message translates to:
  /// **'¿Descartar los cambios?'**
  String get discardChanges;

  /// No description provided for @saved.
  ///
  /// In es, this message translates to:
  /// **'Guardado'**
  String get saved;

  /// No description provided for @requiredField.
  ///
  /// In es, this message translates to:
  /// **'Campo obligatorio'**
  String get requiredField;

  /// No description provided for @invalidNumber.
  ///
  /// In es, this message translates to:
  /// **'Número no válido'**
  String get invalidNumber;

  /// No description provided for @notes.
  ///
  /// In es, this message translates to:
  /// **'Notas'**
  String get notes;

  /// No description provided for @date.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get date;

  /// No description provided for @profileTitle.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get profileTitle;

  /// No description provided for @profileFirstName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get profileFirstName;

  /// No description provided for @profileLastName.
  ///
  /// In es, this message translates to:
  /// **'Apellido'**
  String get profileLastName;

  /// No description provided for @profileBirthDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha de nacimiento'**
  String get profileBirthDate;

  /// No description provided for @profileAge.
  ///
  /// In es, this message translates to:
  /// **'{age} años'**
  String profileAge(int age);

  /// No description provided for @profileHeight.
  ///
  /// In es, this message translates to:
  /// **'Estatura ({unit})'**
  String profileHeight(String unit);

  /// No description provided for @profileGoal.
  ///
  /// In es, this message translates to:
  /// **'Propósito'**
  String get profileGoal;

  /// No description provided for @goalMuscleGain.
  ///
  /// In es, this message translates to:
  /// **'Ganancia de masa muscular'**
  String get goalMuscleGain;

  /// No description provided for @goalFatLoss.
  ///
  /// In es, this message translates to:
  /// **'Pérdida de grasa'**
  String get goalFatLoss;

  /// No description provided for @goalDefinition.
  ///
  /// In es, this message translates to:
  /// **'Definición muscular'**
  String get goalDefinition;

  /// No description provided for @profileDisciplines.
  ///
  /// In es, this message translates to:
  /// **'Disciplinas'**
  String get profileDisciplines;

  /// No description provided for @profileHealthNote.
  ///
  /// In es, this message translates to:
  /// **'Fecha de nacimiento, estatura y peso solo se guardan en este equipo. Solo salen de él si exportas un respaldo.'**
  String get profileHealthNote;

  /// No description provided for @profileSetUp.
  ///
  /// In es, this message translates to:
  /// **'Completa tu perfil'**
  String get profileSetUp;

  /// No description provided for @disciplineGym.
  ///
  /// In es, this message translates to:
  /// **'Gimnasio'**
  String get disciplineGym;

  /// No description provided for @disciplineCalisthenics.
  ///
  /// In es, this message translates to:
  /// **'Calistenia'**
  String get disciplineCalisthenics;

  /// No description provided for @disciplineBands.
  ///
  /// In es, this message translates to:
  /// **'Bandas'**
  String get disciplineBands;

  /// No description provided for @disciplineRunning.
  ///
  /// In es, this message translates to:
  /// **'Running'**
  String get disciplineRunning;

  /// No description provided for @disciplineCycling.
  ///
  /// In es, this message translates to:
  /// **'Ciclismo'**
  String get disciplineCycling;

  /// No description provided for @bodyWeightTitle.
  ///
  /// In es, this message translates to:
  /// **'Peso corporal'**
  String get bodyWeightTitle;

  /// No description provided for @bodyWeightAdd.
  ///
  /// In es, this message translates to:
  /// **'Registrar peso'**
  String get bodyWeightAdd;

  /// No description provided for @bodyWeightField.
  ///
  /// In es, this message translates to:
  /// **'Peso ({unit})'**
  String bodyWeightField(String unit);

  /// No description provided for @bodyWeightEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no registras tu peso.'**
  String get bodyWeightEmpty;

  /// No description provided for @tabRoutines.
  ///
  /// In es, this message translates to:
  /// **'Rutinas'**
  String get tabRoutines;

  /// No description provided for @tabExercises.
  ///
  /// In es, this message translates to:
  /// **'Ejercicios'**
  String get tabExercises;

  /// No description provided for @catalogSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar ejercicio (nombre u otro nombre)'**
  String get catalogSearch;

  /// No description provided for @catalogAll.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get catalogAll;

  /// No description provided for @catalogEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay ejercicios con ese filtro.'**
  String get catalogEmpty;

  /// No description provided for @catalogCustom.
  ///
  /// In es, this message translates to:
  /// **'Propio'**
  String get catalogCustom;

  /// No description provided for @catalogNoGroup.
  ///
  /// In es, this message translates to:
  /// **'Sin grupo muscular'**
  String get catalogNoGroup;

  /// No description provided for @exerciseNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo ejercicio'**
  String get exerciseNew;

  /// No description provided for @exerciseEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar ejercicio'**
  String get exerciseEdit;

  /// No description provided for @exerciseBuiltin.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio del catálogo base. Su nombre y datos no se pueden cambiar, pero puedes archivarlo para ocultarlo.'**
  String get exerciseBuiltin;

  /// No description provided for @exerciseName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get exerciseName;

  /// No description provided for @exerciseDiscipline.
  ///
  /// In es, this message translates to:
  /// **'Disciplina'**
  String get exerciseDiscipline;

  /// No description provided for @exerciseMeasure.
  ///
  /// In es, this message translates to:
  /// **'Cómo se mide'**
  String get exerciseMeasure;

  /// No description provided for @measureWeightReps.
  ///
  /// In es, this message translates to:
  /// **'Peso y repeticiones'**
  String get measureWeightReps;

  /// No description provided for @measureBodyweightReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones con peso corporal'**
  String get measureBodyweightReps;

  /// No description provided for @measureHoldTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo sostenido'**
  String get measureHoldTime;

  /// No description provided for @measureDistanceTime.
  ///
  /// In es, this message translates to:
  /// **'Distancia y tiempo'**
  String get measureDistanceTime;

  /// No description provided for @exercisePrimaryGroup.
  ///
  /// In es, this message translates to:
  /// **'Grupo muscular principal'**
  String get exercisePrimaryGroup;

  /// No description provided for @exerciseNewGroup.
  ///
  /// In es, this message translates to:
  /// **'Nuevo grupo muscular'**
  String get exerciseNewGroup;

  /// No description provided for @exerciseGroupName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del grupo'**
  String get exerciseGroupName;

  /// No description provided for @exerciseUsesBodyweight.
  ///
  /// In es, this message translates to:
  /// **'Sumar peso corporal al volumen'**
  String get exerciseUsesBodyweight;

  /// No description provided for @exerciseArchived.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio archivado. Puedes recuperarlo en Ajustes → Archivados.'**
  String get exerciseArchived;

  /// No description provided for @routineNew.
  ///
  /// In es, this message translates to:
  /// **'Nueva rutina'**
  String get routineNew;

  /// No description provided for @routineEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar rutina'**
  String get routineEdit;

  /// No description provided for @routineName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la rutina'**
  String get routineName;

  /// No description provided for @routinesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes rutinas. Crea la primera con el botón +.'**
  String get routinesEmpty;

  /// No description provided for @routineExerciseCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin ejercicios} =1{1 ejercicio} other{{count} ejercicios}}'**
  String routineExerciseCount(int count);

  /// No description provided for @routineCopyName.
  ///
  /// In es, this message translates to:
  /// **'{name} (copia)'**
  String routineCopyName(String name);

  /// No description provided for @routineArchiveConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Archivar «{name}»? Sale de la lista y del plan semanal; el historial se conserva. Puedes recuperarla en Ajustes → Archivados.'**
  String routineArchiveConfirm(String name);

  /// No description provided for @routineItemsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Agrega ejercicios con el botón de abajo.'**
  String get routineItemsEmpty;

  /// No description provided for @routineAddExercise.
  ///
  /// In es, this message translates to:
  /// **'Agregar ejercicio'**
  String get routineAddExercise;

  /// No description provided for @routinePickExercise.
  ///
  /// In es, this message translates to:
  /// **'Elegir ejercicio'**
  String get routinePickExercise;

  /// No description provided for @targetSets.
  ///
  /// In es, this message translates to:
  /// **'Series'**
  String get targetSets;

  /// No description provided for @targetRepsMin.
  ///
  /// In es, this message translates to:
  /// **'Reps mín.'**
  String get targetRepsMin;

  /// No description provided for @targetRepsMax.
  ///
  /// In es, this message translates to:
  /// **'Reps máx.'**
  String get targetRepsMax;

  /// No description provided for @targetWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso ({unit})'**
  String targetWeight(String unit);

  /// No description provided for @targetExtraWeight.
  ///
  /// In es, this message translates to:
  /// **'Lastre ({unit})'**
  String targetExtraWeight(String unit);

  /// No description provided for @targetHold.
  ///
  /// In es, this message translates to:
  /// **'Tiempo (s)'**
  String get targetHold;

  /// No description provided for @targetDistance.
  ///
  /// In es, this message translates to:
  /// **'Distancia ({unit})'**
  String targetDistance(String unit);

  /// No description provided for @targetDuration.
  ///
  /// In es, this message translates to:
  /// **'Duración (min)'**
  String get targetDuration;

  /// No description provided for @targetRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso (s)'**
  String get targetRest;

  /// No description provided for @restShort.
  ///
  /// In es, this message translates to:
  /// **'desc. {seconds} s'**
  String restShort(int seconds);

  /// No description provided for @weekdayShort1.
  ///
  /// In es, this message translates to:
  /// **'L'**
  String get weekdayShort1;

  /// No description provided for @weekdayShort2.
  ///
  /// In es, this message translates to:
  /// **'M'**
  String get weekdayShort2;

  /// No description provided for @weekdayShort3.
  ///
  /// In es, this message translates to:
  /// **'X'**
  String get weekdayShort3;

  /// No description provided for @weekdayShort4.
  ///
  /// In es, this message translates to:
  /// **'J'**
  String get weekdayShort4;

  /// No description provided for @weekdayShort5.
  ///
  /// In es, this message translates to:
  /// **'V'**
  String get weekdayShort5;

  /// No description provided for @weekdayShort6.
  ///
  /// In es, this message translates to:
  /// **'S'**
  String get weekdayShort6;

  /// No description provided for @weekdayShort7.
  ///
  /// In es, this message translates to:
  /// **'D'**
  String get weekdayShort7;

  /// No description provided for @weekday1.
  ///
  /// In es, this message translates to:
  /// **'lunes'**
  String get weekday1;

  /// No description provided for @weekday2.
  ///
  /// In es, this message translates to:
  /// **'martes'**
  String get weekday2;

  /// No description provided for @weekday3.
  ///
  /// In es, this message translates to:
  /// **'miércoles'**
  String get weekday3;

  /// No description provided for @weekday4.
  ///
  /// In es, this message translates to:
  /// **'jueves'**
  String get weekday4;

  /// No description provided for @weekday5.
  ///
  /// In es, this message translates to:
  /// **'viernes'**
  String get weekday5;

  /// No description provided for @weekday6.
  ///
  /// In es, this message translates to:
  /// **'sábado'**
  String get weekday6;

  /// No description provided for @weekday7.
  ///
  /// In es, this message translates to:
  /// **'domingo'**
  String get weekday7;

  /// No description provided for @homeGreetingName.
  ///
  /// In es, this message translates to:
  /// **'Hola, {name}'**
  String homeGreetingName(String name);

  /// No description provided for @homeStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar entrenamiento'**
  String get homeStart;

  /// No description provided for @homeCreateRoutine.
  ///
  /// In es, this message translates to:
  /// **'Crear rutina'**
  String get homeCreateRoutine;

  /// No description provided for @timerTitle.
  ///
  /// In es, this message translates to:
  /// **'Temporizador'**
  String get timerTitle;

  /// No description provided for @tabSchedule.
  ///
  /// In es, this message translates to:
  /// **'Programación'**
  String get tabSchedule;

  /// No description provided for @splitNew.
  ///
  /// In es, this message translates to:
  /// **'Nueva división'**
  String get splitNew;

  /// No description provided for @splitEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar división'**
  String get splitEdit;

  /// No description provided for @splitName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la división'**
  String get splitName;

  /// No description provided for @splitType.
  ///
  /// In es, this message translates to:
  /// **'Tipo de división'**
  String get splitType;

  /// No description provided for @splitTypePpl.
  ///
  /// In es, this message translates to:
  /// **'Empuje-Jalón-Pierna (PPL)'**
  String get splitTypePpl;

  /// No description provided for @splitTypeUpperLower.
  ///
  /// In es, this message translates to:
  /// **'Torso-Pierna'**
  String get splitTypeUpperLower;

  /// No description provided for @splitTypeFullBody.
  ///
  /// In es, this message translates to:
  /// **'Cuerpo completo (Full Body)'**
  String get splitTypeFullBody;

  /// No description provided for @splitTypeBroSplit.
  ///
  /// In es, this message translates to:
  /// **'Por grupo muscular (Weider)'**
  String get splitTypeBroSplit;

  /// No description provided for @splitTypeHybrid.
  ///
  /// In es, this message translates to:
  /// **'Híbrida'**
  String get splitTypeHybrid;

  /// No description provided for @splitRoutines.
  ///
  /// In es, this message translates to:
  /// **'Rutinas de la división (en orden de rotación)'**
  String get splitRoutines;

  /// No description provided for @splitRoutinesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Esta división aún no tiene rutinas.'**
  String get splitRoutinesEmpty;

  /// No description provided for @splitSuggestTitle.
  ///
  /// In es, this message translates to:
  /// **'Rutinas sugeridas para este tipo'**
  String get splitSuggestTitle;

  /// No description provided for @splitSuggestCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear estas rutinas vacías'**
  String get splitSuggestCreate;

  /// No description provided for @splitAddRoutine.
  ///
  /// In es, this message translates to:
  /// **'Agregar rutina existente'**
  String get splitAddRoutine;

  /// No description provided for @splitNewRoutine.
  ///
  /// In es, this message translates to:
  /// **'Crear rutina nueva'**
  String get splitNewRoutine;

  /// No description provided for @splitArchiveConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Archivar la división «{name}»? Sus rutinas se conservan y quedan sin división. Puedes recuperarla en Ajustes → Archivados.'**
  String splitArchiveConfirm(String name);

  /// No description provided for @splitNone.
  ///
  /// In es, this message translates to:
  /// **'Sin división'**
  String get splitNone;

  /// No description provided for @routineSplit.
  ///
  /// In es, this message translates to:
  /// **'División'**
  String get routineSplit;

  /// No description provided for @routinesNewWhat.
  ///
  /// In es, this message translates to:
  /// **'¿Qué quieres crear?'**
  String get routinesNewWhat;

  /// No description provided for @routineNewHint.
  ///
  /// In es, this message translates to:
  /// **'Una sesión de entrenamiento, ej. Torso A.'**
  String get routineNewHint;

  /// No description provided for @splitNewHint.
  ///
  /// In es, this message translates to:
  /// **'Un grupo de rutinas que rotan, ej. Torso-Pierna.'**
  String get splitNewHint;

  /// No description provided for @scheduleActiveSplit.
  ///
  /// In es, this message translates to:
  /// **'División activa'**
  String get scheduleActiveSplit;

  /// No description provided for @scheduleActiveSplitHint.
  ///
  /// In es, this message translates to:
  /// **'Si un día no tiene rutina programada, Inicio sugiere la siguiente rutina de esta división.'**
  String get scheduleActiveSplitHint;

  /// No description provided for @scheduleDays.
  ///
  /// In es, this message translates to:
  /// **'Días (opcional)'**
  String get scheduleDays;

  /// No description provided for @scheduleDaysHint.
  ///
  /// In es, this message translates to:
  /// **'Asigna una rutina a los días que quieras. Los días sin rutina usan la rotación de la división activa.'**
  String get scheduleDaysHint;

  /// No description provided for @scheduleNoRoutine.
  ///
  /// In es, this message translates to:
  /// **'Sin programar'**
  String get scheduleNoRoutine;

  /// No description provided for @scheduleNeedsRoutines.
  ///
  /// In es, this message translates to:
  /// **'Primero crea rutinas en la pestaña Rutinas.'**
  String get scheduleNeedsRoutines;

  /// No description provided for @homeSuggested.
  ///
  /// In es, this message translates to:
  /// **'Sugerida: siguiente de {split}'**
  String homeSuggested(String split);

  /// No description provided for @homeScheduled.
  ///
  /// In es, this message translates to:
  /// **'Programada para hoy'**
  String get homeScheduled;

  /// No description provided for @homeChooseRoutine.
  ///
  /// In es, this message translates to:
  /// **'Elegir otra rutina'**
  String get homeChooseRoutine;

  /// No description provided for @homeChooseTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Qué vas a entrenar?'**
  String get homeChooseTitle;

  /// No description provided for @workoutFree.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento libre'**
  String get workoutFree;

  /// No description provided for @workoutFinish.
  ///
  /// In es, this message translates to:
  /// **'Terminar'**
  String get workoutFinish;

  /// No description provided for @workoutFinishTitle.
  ///
  /// In es, this message translates to:
  /// **'Terminar entrenamiento'**
  String get workoutFinishTitle;

  /// No description provided for @workoutSaved.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento guardado'**
  String get workoutSaved;

  /// No description provided for @workoutDiscard.
  ///
  /// In es, this message translates to:
  /// **'Cancelar entrenamiento'**
  String get workoutDiscard;

  /// No description provided for @workoutDiscardConfirm.
  ///
  /// In es, this message translates to:
  /// **'No contará en tu historial ni en tu progreso. No se puede deshacer.'**
  String get workoutDiscardConfirm;

  /// No description provided for @workoutDelete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar sesión'**
  String get workoutDelete;

  /// No description provided for @workoutDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar esta sesión del historial? No se puede deshacer.'**
  String get workoutDeleteConfirm;

  /// No description provided for @workoutEmpty.
  ///
  /// In es, this message translates to:
  /// **'Agrega el primer ejercicio con el botón de abajo.'**
  String get workoutEmpty;

  /// No description provided for @workoutAddExercise.
  ///
  /// In es, this message translates to:
  /// **'Agregar ejercicio'**
  String get workoutAddExercise;

  /// No description provided for @workoutAddSet.
  ///
  /// In es, this message translates to:
  /// **'Agregar serie'**
  String get workoutAddSet;

  /// No description provided for @workoutAddSegment.
  ///
  /// In es, this message translates to:
  /// **'Agregar tramo'**
  String get workoutAddSegment;

  /// No description provided for @workoutSet.
  ///
  /// In es, this message translates to:
  /// **'Serie'**
  String get workoutSet;

  /// No description provided for @workoutPrevious.
  ///
  /// In es, this message translates to:
  /// **'Anterior'**
  String get workoutPrevious;

  /// No description provided for @workoutReps.
  ///
  /// In es, this message translates to:
  /// **'Reps'**
  String get workoutReps;

  /// No description provided for @workoutSeconds.
  ///
  /// In es, this message translates to:
  /// **'Seg.'**
  String get workoutSeconds;

  /// No description provided for @workoutWarmupShort.
  ///
  /// In es, this message translates to:
  /// **'C'**
  String get workoutWarmupShort;

  /// No description provided for @workoutWarmup.
  ///
  /// In es, this message translates to:
  /// **'Serie de calentamiento'**
  String get workoutWarmup;

  /// No description provided for @workoutDeleteSet.
  ///
  /// In es, this message translates to:
  /// **'Borrar serie'**
  String get workoutDeleteSet;

  /// No description provided for @workoutTarget.
  ///
  /// In es, this message translates to:
  /// **'Objetivo: {summary}'**
  String workoutTarget(String summary);

  /// No description provided for @workoutRemoveExercise.
  ///
  /// In es, this message translates to:
  /// **'Quitar ejercicio'**
  String get workoutRemoveExercise;

  /// No description provided for @workoutMoveUp.
  ///
  /// In es, this message translates to:
  /// **'Subir'**
  String get workoutMoveUp;

  /// No description provided for @workoutMoveDown.
  ///
  /// In es, this message translates to:
  /// **'Bajar'**
  String get workoutMoveDown;

  /// No description provided for @workoutRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso'**
  String get workoutRest;

  /// No description provided for @workoutRestSkip.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get workoutRestSkip;

  /// No description provided for @workoutRestDone.
  ///
  /// In es, this message translates to:
  /// **'¡A la siguiente serie!'**
  String get workoutRestDone;

  /// No description provided for @workoutDateTime.
  ///
  /// In es, this message translates to:
  /// **'Fecha y hora'**
  String get workoutDateTime;

  /// No description provided for @workoutStart.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get workoutStart;

  /// No description provided for @workoutDurationMin.
  ///
  /// In es, this message translates to:
  /// **'Duración (min)'**
  String get workoutDurationMin;

  /// No description provided for @workoutSegment.
  ///
  /// In es, this message translates to:
  /// **'Tramo'**
  String get workoutSegment;

  /// No description provided for @workoutDistance.
  ///
  /// In es, this message translates to:
  /// **'Distancia ({unit})'**
  String workoutDistance(String unit);

  /// No description provided for @workoutTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo (mm:ss)'**
  String get workoutTime;

  /// No description provided for @workoutPace.
  ///
  /// In es, this message translates to:
  /// **'Ritmo'**
  String get workoutPace;

  /// No description provided for @workoutInvalidTime.
  ///
  /// In es, this message translates to:
  /// **'Usa minutos:segundos, ej. 5:30'**
  String get workoutInvalidTime;

  /// No description provided for @workoutActiveTitle.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento en curso'**
  String get workoutActiveTitle;

  /// No description provided for @workoutContinue.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get workoutContinue;

  /// No description provided for @workoutActiveExists.
  ///
  /// In es, this message translates to:
  /// **'Tienes un entrenamiento en curso. ¿Qué quieres hacer?'**
  String get workoutActiveExists;

  /// No description provided for @workoutDiscardAndStart.
  ///
  /// In es, this message translates to:
  /// **'Descartarlo y empezar'**
  String get workoutDiscardAndStart;

  /// No description provided for @workoutLogPast.
  ///
  /// In es, this message translates to:
  /// **'Registrar entrenamiento pasado'**
  String get workoutLogPast;

  /// No description provided for @workoutLogPastRoutine.
  ///
  /// In es, this message translates to:
  /// **'¿Con qué rutina?'**
  String get workoutLogPastRoutine;

  /// No description provided for @historyTitle.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no registras entrenamientos.'**
  String get historyEmpty;

  /// No description provided for @summaryExercises.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 ejercicio} other{{count} ejercicios}}'**
  String summaryExercises(int count);

  /// No description provided for @summarySets.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 serie} other{{count} series}}'**
  String summarySets(int count);

  /// No description provided for @summaryVolume.
  ///
  /// In es, this message translates to:
  /// **'Volumen {value}'**
  String summaryVolume(String value);

  /// No description provided for @summaryMinutes.
  ///
  /// In es, this message translates to:
  /// **'{count} min'**
  String summaryMinutes(int count);

  /// No description provided for @methodTabata.
  ///
  /// In es, this message translates to:
  /// **'Tabata'**
  String get methodTabata;

  /// No description provided for @methodHiit.
  ///
  /// In es, this message translates to:
  /// **'Tabata HIIT'**
  String get methodHiit;

  /// No description provided for @methodEmom.
  ///
  /// In es, this message translates to:
  /// **'EMOM'**
  String get methodEmom;

  /// No description provided for @methodEtot.
  ///
  /// In es, this message translates to:
  /// **'ETOT'**
  String get methodEtot;

  /// No description provided for @methodAmrap.
  ///
  /// In es, this message translates to:
  /// **'AMRAP'**
  String get methodAmrap;

  /// No description provided for @methodAfap.
  ///
  /// In es, this message translates to:
  /// **'AFAP / For Time'**
  String get methodAfap;

  /// No description provided for @methodChipper.
  ///
  /// In es, this message translates to:
  /// **'Chipper'**
  String get methodChipper;

  /// No description provided for @methodDeathBy.
  ///
  /// In es, this message translates to:
  /// **'Death By'**
  String get methodDeathBy;

  /// No description provided for @methodCircuit.
  ///
  /// In es, this message translates to:
  /// **'Circuito'**
  String get methodCircuit;

  /// No description provided for @methodTabataHint.
  ///
  /// In es, this message translates to:
  /// **'20 s de trabajo y 10 s de descanso, 8 rondas.'**
  String get methodTabataHint;

  /// No description provided for @methodHiitHint.
  ///
  /// In es, this message translates to:
  /// **'Trabajo y descanso por rondas. Empieza con el Tabata clásico: 20 s de trabajo, 10 s de descanso, 8 rondas; cámbialo a tu medida.'**
  String get methodHiitHint;

  /// No description provided for @methodEmomHint.
  ///
  /// In es, this message translates to:
  /// **'Cada minuto haces el bloque y descansas lo que sobra.'**
  String get methodEmomHint;

  /// No description provided for @methodEtotHint.
  ///
  /// In es, this message translates to:
  /// **'Como EMOM, en ventanas de 30 segundos.'**
  String get methodEtotHint;

  /// No description provided for @methodAmrapHint.
  ///
  /// In es, this message translates to:
  /// **'Tantas rondas como puedas en un tiempo fijo.'**
  String get methodAmrapHint;

  /// No description provided for @methodAfapHint.
  ///
  /// In es, this message translates to:
  /// **'Lo más rápido posible; el cronómetro sube.'**
  String get methodAfapHint;

  /// No description provided for @methodChipperHint.
  ///
  /// In es, this message translates to:
  /// **'Una lista de ejercicios en orden, por tiempo.'**
  String get methodChipperHint;

  /// No description provided for @methodDeathByHint.
  ///
  /// In es, this message translates to:
  /// **'Cada minuto una repetición más, hasta no completar.'**
  String get methodDeathByHint;

  /// No description provided for @methodCircuitHint.
  ///
  /// In es, this message translates to:
  /// **'Estaciones con trabajo y descanso, por vueltas.'**
  String get methodCircuitHint;

  /// No description provided for @timerMethodologies.
  ///
  /// In es, this message translates to:
  /// **'Metodologías'**
  String get timerMethodologies;

  /// No description provided for @timerSaved.
  ///
  /// In es, this message translates to:
  /// **'Guardados'**
  String get timerSaved;

  /// No description provided for @timerSetup.
  ///
  /// In es, this message translates to:
  /// **'Configurar'**
  String get timerSetup;

  /// No description provided for @timerPrepare.
  ///
  /// In es, this message translates to:
  /// **'Preparación'**
  String get timerPrepare;

  /// No description provided for @timerWork.
  ///
  /// In es, this message translates to:
  /// **'Trabajo'**
  String get timerWork;

  /// No description provided for @timerRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso'**
  String get timerRest;

  /// No description provided for @timerRestStations.
  ///
  /// In es, this message translates to:
  /// **'Descanso entre estaciones'**
  String get timerRestStations;

  /// No description provided for @timerRounds.
  ///
  /// In es, this message translates to:
  /// **'Rondas'**
  String get timerRounds;

  /// No description provided for @timerLaps.
  ///
  /// In es, this message translates to:
  /// **'Vueltas'**
  String get timerLaps;

  /// No description provided for @timerCycles.
  ///
  /// In es, this message translates to:
  /// **'Bloques'**
  String get timerCycles;

  /// No description provided for @timerCycleRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso entre bloques'**
  String get timerCycleRest;

  /// No description provided for @timerLapRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso entre vueltas'**
  String get timerLapRest;

  /// No description provided for @timerInterval.
  ///
  /// In es, this message translates to:
  /// **'Trabajo / Ventana'**
  String get timerInterval;

  /// No description provided for @timerMinutes.
  ///
  /// In es, this message translates to:
  /// **'Minutos'**
  String get timerMinutes;

  /// No description provided for @timerMaxMinutes.
  ///
  /// In es, this message translates to:
  /// **'Máximo de minutos'**
  String get timerMaxMinutes;

  /// No description provided for @timerStartReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones del primer minuto'**
  String get timerStartReps;

  /// No description provided for @timerRepsIncrement.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones que se suman cada minuto'**
  String get timerRepsIncrement;

  /// No description provided for @timerDurationMin.
  ///
  /// In es, this message translates to:
  /// **'Duración'**
  String get timerDurationMin;

  /// No description provided for @timerCapMin.
  ///
  /// In es, this message translates to:
  /// **'Límite de tiempo (vacío = sin límite)'**
  String get timerCapMin;

  /// No description provided for @timerTotal.
  ///
  /// In es, this message translates to:
  /// **'Duración total: {time}'**
  String timerTotal(String time);

  /// No description provided for @timerOpenEnded.
  ///
  /// In es, this message translates to:
  /// **'Termina cuando lo marques'**
  String get timerOpenEnded;

  /// No description provided for @timerExercises.
  ///
  /// In es, this message translates to:
  /// **'Ejercicios (opcional)'**
  String get timerExercises;

  /// No description provided for @timerExercisesHint.
  ///
  /// In es, this message translates to:
  /// **'Se registran como series al guardar el entrenamiento.'**
  String get timerExercisesHint;

  /// No description provided for @timerAddExercise.
  ///
  /// In es, this message translates to:
  /// **'Agregar ejercicio'**
  String get timerAddExercise;

  /// No description provided for @timerExerciseReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones'**
  String get timerExerciseReps;

  /// No description provided for @timerExerciseWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso o lastre ({unit})'**
  String timerExerciseWeight(String unit);

  /// No description provided for @timerStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get timerStart;

  /// No description provided for @timerSavePreset.
  ///
  /// In es, this message translates to:
  /// **'Guardar configuración'**
  String get timerSavePreset;

  /// No description provided for @timerPresetName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get timerPresetName;

  /// No description provided for @timerPresetSaved.
  ///
  /// In es, this message translates to:
  /// **'Configuración guardada'**
  String get timerPresetSaved;

  /// No description provided for @timerPresetDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar la configuración «{name}»?'**
  String timerPresetDeleteConfirm(String name);

  /// No description provided for @phasePrepare.
  ///
  /// In es, this message translates to:
  /// **'Preparación'**
  String get phasePrepare;

  /// No description provided for @phaseWork.
  ///
  /// In es, this message translates to:
  /// **'Trabajo'**
  String get phaseWork;

  /// No description provided for @phaseRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso'**
  String get phaseRest;

  /// No description provided for @phaseCycleRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso largo'**
  String get phaseCycleRest;

  /// No description provided for @phaseDone.
  ///
  /// In es, this message translates to:
  /// **'¡Terminado!'**
  String get phaseDone;

  /// No description provided for @phasePaused.
  ///
  /// In es, this message translates to:
  /// **'En pausa'**
  String get phasePaused;

  /// No description provided for @timerRoundOf.
  ///
  /// In es, this message translates to:
  /// **'Ronda {round} / {total}'**
  String timerRoundOf(int round, int total);

  /// No description provided for @timerMinuteOf.
  ///
  /// In es, this message translates to:
  /// **'Minuto {round} / {total}'**
  String timerMinuteOf(int round, int total);

  /// No description provided for @timerBlockOf.
  ///
  /// In es, this message translates to:
  /// **'Bloque {cycle} / {total}'**
  String timerBlockOf(int cycle, int total);

  /// No description provided for @timerNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente: {what}'**
  String timerNext(String what);

  /// No description provided for @timerRepsCount.
  ///
  /// In es, this message translates to:
  /// **'{count} reps'**
  String timerRepsCount(int count);

  /// No description provided for @timerPause.
  ///
  /// In es, this message translates to:
  /// **'Pausar'**
  String get timerPause;

  /// No description provided for @timerResume.
  ///
  /// In es, this message translates to:
  /// **'Seguir'**
  String get timerResume;

  /// No description provided for @timerSkip.
  ///
  /// In es, this message translates to:
  /// **'Saltar fase'**
  String get timerSkip;

  /// No description provided for @timerStop.
  ///
  /// In es, this message translates to:
  /// **'Detener'**
  String get timerStop;

  /// No description provided for @timerStopConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Detener el temporizador? Lo hecho hasta ahora se puede guardar.'**
  String get timerStopConfirm;

  /// No description provided for @timerAddRound.
  ///
  /// In es, this message translates to:
  /// **'+1 ronda'**
  String get timerAddRound;

  /// No description provided for @timerRoundsDone.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 ronda} other{{count} rondas}}'**
  String timerRoundsDone(int count);

  /// No description provided for @timerFinished.
  ///
  /// In es, this message translates to:
  /// **'Terminé'**
  String get timerFinished;

  /// No description provided for @timerNextExercise.
  ///
  /// In es, this message translates to:
  /// **'Siguiente ejercicio'**
  String get timerNextExercise;

  /// No description provided for @timerFailed.
  ///
  /// In es, this message translates to:
  /// **'No completé'**
  String get timerFailed;

  /// No description provided for @timerResultTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo: {time}'**
  String timerResultTime(String time);

  /// No description provided for @timerResultMinutes.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 minuto completado} other{{count} minutos completados}}'**
  String timerResultMinutes(int count);

  /// No description provided for @timerSaveSession.
  ///
  /// In es, this message translates to:
  /// **'Guardar entrenamiento'**
  String get timerSaveSession;

  /// No description provided for @timerDiscard.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get timerDiscard;

  /// No description provided for @progressTabExercises.
  ///
  /// In es, this message translates to:
  /// **'Ejercicios'**
  String get progressTabExercises;

  /// No description provided for @progressTabSessions.
  ///
  /// In es, this message translates to:
  /// **'Sesiones'**
  String get progressTabSessions;

  /// No description provided for @progressTabBody.
  ///
  /// In es, this message translates to:
  /// **'Cuerpo'**
  String get progressTabBody;

  /// No description provided for @progressEmpty.
  ///
  /// In es, this message translates to:
  /// **'Cuando termines entrenamientos, aquí verás tu progreso.'**
  String get progressEmpty;

  /// No description provided for @progressSessionsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 sesión} other{{count} sesiones}} · última: {date}'**
  String progressSessionsCount(int count, String date);

  /// No description provided for @progressPickExercise.
  ///
  /// In es, this message translates to:
  /// **'Elige un ejercicio para ver su progreso.'**
  String get progressPickExercise;

  /// No description provided for @metricWeight.
  ///
  /// In es, this message translates to:
  /// **'Carga'**
  String get metricWeight;

  /// No description provided for @metricExtraWeight.
  ///
  /// In es, this message translates to:
  /// **'Lastre'**
  String get metricExtraWeight;

  /// No description provided for @metricReps.
  ///
  /// In es, this message translates to:
  /// **'Reps'**
  String get metricReps;

  /// No description provided for @metricVolume.
  ///
  /// In es, this message translates to:
  /// **'Volumen'**
  String get metricVolume;

  /// No description provided for @metricOneRm.
  ///
  /// In es, this message translates to:
  /// **'1RM'**
  String get metricOneRm;

  /// No description provided for @metricHold.
  ///
  /// In es, this message translates to:
  /// **'Tiempo'**
  String get metricHold;

  /// No description provided for @metricDistance.
  ///
  /// In es, this message translates to:
  /// **'Distancia'**
  String get metricDistance;

  /// No description provided for @metricPace.
  ///
  /// In es, this message translates to:
  /// **'Ritmo'**
  String get metricPace;

  /// No description provided for @metricDuration.
  ///
  /// In es, this message translates to:
  /// **'Duración'**
  String get metricDuration;

  /// No description provided for @metricSets.
  ///
  /// In es, this message translates to:
  /// **'Series'**
  String get metricSets;

  /// No description provided for @metricBodyWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get metricBodyWeight;

  /// No description provided for @range1m.
  ///
  /// In es, this message translates to:
  /// **'1 mes'**
  String get range1m;

  /// No description provided for @range3m.
  ///
  /// In es, this message translates to:
  /// **'3 meses'**
  String get range3m;

  /// No description provided for @range6m.
  ///
  /// In es, this message translates to:
  /// **'6 meses'**
  String get range6m;

  /// No description provided for @range1y.
  ///
  /// In es, this message translates to:
  /// **'1 año'**
  String get range1y;

  /// No description provided for @rangeAll.
  ///
  /// In es, this message translates to:
  /// **'Todo'**
  String get rangeAll;

  /// No description provided for @chartNoData.
  ///
  /// In es, this message translates to:
  /// **'Sin datos en este período.'**
  String get chartNoData;

  /// No description provided for @compareTitle.
  ///
  /// In es, this message translates to:
  /// **'Comparación con tu última sesión'**
  String get compareTitle;

  /// No description provided for @compareTitleBody.
  ///
  /// In es, this message translates to:
  /// **'Comparación con tu último registro'**
  String get compareTitleBody;

  /// No description provided for @compareLatest.
  ///
  /// In es, this message translates to:
  /// **'Última: {date}'**
  String compareLatest(String date);

  /// No description provided for @compareWeek.
  ///
  /// In es, this message translates to:
  /// **'vs 1 semana'**
  String get compareWeek;

  /// No description provided for @compareFortnight.
  ///
  /// In es, this message translates to:
  /// **'vs 15 días'**
  String get compareFortnight;

  /// No description provided for @compareMonth.
  ///
  /// In es, this message translates to:
  /// **'vs 1 mes'**
  String get compareMonth;

  /// No description provided for @compareQuarter.
  ///
  /// In es, this message translates to:
  /// **'vs 3 meses'**
  String get compareQuarter;

  /// No description provided for @compareHalf.
  ///
  /// In es, this message translates to:
  /// **'vs 6 meses'**
  String get compareHalf;

  /// No description provided for @compareYear.
  ///
  /// In es, this message translates to:
  /// **'vs 1 año'**
  String get compareYear;

  /// No description provided for @compareNone.
  ///
  /// In es, this message translates to:
  /// **'Sin sesión'**
  String get compareNone;

  /// No description provided for @compareNeedTwo.
  ///
  /// In es, this message translates to:
  /// **'Necesitas al menos dos sesiones para comparar.'**
  String get compareNeedTwo;

  /// No description provided for @recordsTitle.
  ///
  /// In es, this message translates to:
  /// **'Récords'**
  String get recordsTitle;

  /// No description provided for @recordHint.
  ///
  /// In es, this message translates to:
  /// **'El 1RM es estimado con la fórmula de Epley.'**
  String get recordHint;

  /// No description provided for @progressRecentSessions.
  ///
  /// In es, this message translates to:
  /// **'Sesiones'**
  String get progressRecentSessions;

  /// No description provided for @progressAllRoutines.
  ///
  /// In es, this message translates to:
  /// **'Todas las sesiones'**
  String get progressAllRoutines;

  /// No description provided for @progressFreeOnly.
  ///
  /// In es, this message translates to:
  /// **'Entrenamientos libres'**
  String get progressFreeOnly;

  /// No description provided for @bodyAdd.
  ///
  /// In es, this message translates to:
  /// **'Registrar peso'**
  String get bodyAdd;

  /// No description provided for @bodyEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no registras tu peso corporal.'**
  String get bodyEmpty;

  /// No description provided for @bodyLatest.
  ///
  /// In es, this message translates to:
  /// **'Actual: {value}'**
  String bodyLatest(String value);

  /// No description provided for @backupExport.
  ///
  /// In es, this message translates to:
  /// **'Exportar copia de seguridad'**
  String get backupExport;

  /// No description provided for @backupExportHint.
  ///
  /// In es, this message translates to:
  /// **'Todos tus datos y fotos en un archivo ZIP.'**
  String get backupExportHint;

  /// No description provided for @backupImport.
  ///
  /// In es, this message translates to:
  /// **'Importar copia de seguridad'**
  String get backupImport;

  /// No description provided for @backupImportHint.
  ///
  /// In es, this message translates to:
  /// **'Desde otro equipo o una copia anterior.'**
  String get backupImportHint;

  /// No description provided for @backupSaved.
  ///
  /// In es, this message translates to:
  /// **'Copia de seguridad guardada.'**
  String get backupSaved;

  /// No description provided for @fileSavedAt.
  ///
  /// In es, this message translates to:
  /// **'Guardado en {path}'**
  String fileSavedAt(String path);

  /// No description provided for @backupImportTitle.
  ///
  /// In es, this message translates to:
  /// **'Importar copia de seguridad'**
  String get backupImportTitle;

  /// No description provided for @backupContents.
  ///
  /// In es, this message translates to:
  /// **'Copia del {date}'**
  String backupContents(String date);

  /// No description provided for @backupContentsUnknownDate.
  ///
  /// In es, this message translates to:
  /// **'Copia de seguridad'**
  String get backupContentsUnknownDate;

  /// No description provided for @backupCounts.
  ///
  /// In es, this message translates to:
  /// **'{sessions, plural, =1{1 sesión} other{{sessions} sesiones}} · {routines, plural, =1{1 rutina} other{{routines} rutinas}} · {exercises, plural, =1{1 ejercicio propio} other{{exercises} ejercicios propios}} · {weights, plural, =1{1 registro} other{{weights} registros}} de peso'**
  String backupCounts(int sessions, int routines, int exercises, int weights);

  /// No description provided for @backupHowTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo quieres importarla?'**
  String get backupHowTitle;

  /// No description provided for @backupMerge.
  ///
  /// In es, this message translates to:
  /// **'Combinar'**
  String get backupMerge;

  /// No description provided for @backupMergeHint.
  ///
  /// In es, this message translates to:
  /// **'Agrega lo que no tienes. Si algo está en ambos lados, queda la versión modificada más recientemente.'**
  String get backupMergeHint;

  /// No description provided for @backupReplace.
  ///
  /// In es, this message translates to:
  /// **'Reemplazar'**
  String get backupReplace;

  /// No description provided for @backupReplaceHint.
  ///
  /// In es, this message translates to:
  /// **'Borra los datos de este equipo y deja solo los de la copia.'**
  String get backupReplaceHint;

  /// No description provided for @backupReplaceConfirm.
  ///
  /// In es, this message translates to:
  /// **'Se borrarán todos tus entrenamientos, rutinas, ejercicios propios y registros de peso de este equipo, y se cambiarán por los de la copia. No se puede deshacer. ¿Continuar?'**
  String get backupReplaceConfirm;

  /// No description provided for @backupReplaceTip.
  ///
  /// In es, this message translates to:
  /// **'Si no estás seguro, exporta primero una copia de lo que tienes.'**
  String get backupReplaceTip;

  /// No description provided for @backupImported.
  ///
  /// In es, this message translates to:
  /// **'Copia importada.'**
  String get backupImported;

  /// No description provided for @fileErrorNotJson.
  ///
  /// In es, this message translates to:
  /// **'El archivo no es un JSON válido.'**
  String get fileErrorNotJson;

  /// No description provided for @fileErrorWrongFormatBackup.
  ///
  /// In es, this message translates to:
  /// **'El archivo no es una copia de seguridad de AvanzarFIT.'**
  String get fileErrorWrongFormatBackup;

  /// No description provided for @fileErrorWrongFormatRoutines.
  ///
  /// In es, this message translates to:
  /// **'El archivo no es una rutina compartida de AvanzarFIT.'**
  String get fileErrorWrongFormatRoutines;

  /// No description provided for @fileErrorNewer.
  ///
  /// In es, this message translates to:
  /// **'El archivo viene de una versión más nueva de AvanzarFIT. Actualiza la app para importarlo.'**
  String get fileErrorNewer;

  /// No description provided for @fileErrorCorrupt.
  ///
  /// In es, this message translates to:
  /// **'El archivo está dañado o incompleto. No se cambió nada.'**
  String get fileErrorCorrupt;

  /// No description provided for @fileErrorOpen.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el selector de archivos.'**
  String get fileErrorOpen;

  /// No description provided for @fileErrorSave.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el archivo.'**
  String get fileErrorSave;

  /// No description provided for @share.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get share;

  /// No description provided for @routineShared.
  ///
  /// In es, this message translates to:
  /// **'Rutina lista para compartir.'**
  String get routineShared;

  /// No description provided for @splitShare.
  ///
  /// In es, this message translates to:
  /// **'Compartir división'**
  String get splitShare;

  /// No description provided for @routinesImport.
  ///
  /// In es, this message translates to:
  /// **'Importar rutinas'**
  String get routinesImport;

  /// No description provided for @routinesImportTitle.
  ///
  /// In es, this message translates to:
  /// **'Importar rutinas'**
  String get routinesImportTitle;

  /// No description provided for @routinesImportSplit.
  ///
  /// In es, this message translates to:
  /// **'División: {name} ({type})'**
  String routinesImportSplit(String name, String type);

  /// No description provided for @routinesImportRoutines.
  ///
  /// In es, this message translates to:
  /// **'Rutinas: {names}'**
  String routinesImportRoutines(String names);

  /// No description provided for @routinesImportNewExercises.
  ///
  /// In es, this message translates to:
  /// **'Ejercicios nuevos que se agregarán a tu catálogo: {names}'**
  String routinesImportNewExercises(String names);

  /// No description provided for @routinesImportNote.
  ///
  /// In es, this message translates to:
  /// **'Se crean como copias nuevas; no cambian tus rutinas ni tu programación.'**
  String get routinesImportNote;

  /// No description provided for @routinesImportAction.
  ///
  /// In es, this message translates to:
  /// **'Importar'**
  String get routinesImportAction;

  /// No description provided for @routinesImported.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Se importó 1 rutina.} other{Se importaron {count} rutinas.}}'**
  String routinesImported(int count);

  /// No description provided for @profileSaved.
  ///
  /// In es, this message translates to:
  /// **'Perfil guardado'**
  String get profileSaved;

  /// No description provided for @photoTake.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get photoTake;

  /// No description provided for @photoChoose.
  ///
  /// In es, this message translates to:
  /// **'Elegir imagen'**
  String get photoChoose;

  /// No description provided for @photoRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar foto'**
  String get photoRemove;

  /// No description provided for @photoChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar foto'**
  String get photoChange;

  /// No description provided for @photoSwitchCamera.
  ///
  /// In es, this message translates to:
  /// **'Cambiar de cámara'**
  String get photoSwitchCamera;

  /// No description provided for @photoCapture.
  ///
  /// In es, this message translates to:
  /// **'Capturar'**
  String get photoCapture;

  /// No description provided for @photoCameraError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo usar la cámara de este equipo.'**
  String get photoCameraError;

  /// No description provided for @photoError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la imagen.'**
  String get photoError;

  /// No description provided for @photoProcessing.
  ///
  /// In es, this message translates to:
  /// **'Procesando foto…'**
  String get photoProcessing;

  /// No description provided for @progressPhotosTitle.
  ///
  /// In es, this message translates to:
  /// **'Fotos de progreso'**
  String get progressPhotosTitle;

  /// No description provided for @progressPhotosHint.
  ///
  /// In es, this message translates to:
  /// **'Una foto frontal y una lateral de cuerpo completo, con fecha, para ver tus avances.'**
  String get progressPhotosHint;

  /// No description provided for @progressPhotosAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar'**
  String get progressPhotosAdd;

  /// No description provided for @progressPhotosEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes fotos de progreso.'**
  String get progressPhotosEmpty;

  /// No description provided for @progressPhotosSeeAll.
  ///
  /// In es, this message translates to:
  /// **'Ver todas'**
  String get progressPhotosSeeAll;

  /// No description provided for @progressPhotoNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevas fotos'**
  String get progressPhotoNew;

  /// No description provided for @progressPhotoEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar fotos'**
  String get progressPhotoEdit;

  /// No description provided for @photoFront.
  ///
  /// In es, this message translates to:
  /// **'Frontal'**
  String get photoFront;

  /// No description provided for @photoSide.
  ///
  /// In es, this message translates to:
  /// **'Lateral'**
  String get photoSide;

  /// No description provided for @progressPhotoNeedOne.
  ///
  /// In es, this message translates to:
  /// **'Agrega al menos una foto.'**
  String get progressPhotoNeedOne;

  /// No description provided for @progressPhotoDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar las fotos de este día? No se puede deshacer.'**
  String get progressPhotoDeleteConfirm;

  /// No description provided for @progressPhotosCompare.
  ///
  /// In es, this message translates to:
  /// **'Comparar'**
  String get progressPhotosCompare;

  /// No description provided for @progressPhotosCompareHint.
  ///
  /// In es, this message translates to:
  /// **'Toca dos fechas para compararlas.'**
  String get progressPhotosCompareHint;

  /// No description provided for @progressPhotosCompareTitle.
  ///
  /// In es, this message translates to:
  /// **'Comparar fotos'**
  String get progressPhotosCompareTitle;

  /// No description provided for @progressPhotoTip.
  ///
  /// In es, this message translates to:
  /// **'Consejo: usa el mismo lugar, luz, distancia y postura en cada foto.'**
  String get progressPhotoTip;

  /// No description provided for @progressPhotoNoPhoto.
  ///
  /// In es, this message translates to:
  /// **'Sin foto'**
  String get progressPhotoNoPhoto;

  /// No description provided for @progressPhotoDaysApart.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =0{Mismo día} =1{1 día de diferencia} other{{days} días de diferencia}}'**
  String progressPhotoDaysApart(int days);

  /// No description provided for @backupPhotoCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin fotos} =1{1 foto} other{{count} fotos}}'**
  String backupPhotoCount(int count);

  /// No description provided for @routineSplitTitle.
  ///
  /// In es, this message translates to:
  /// **'División (opcional)'**
  String get routineSplitTitle;

  /// No description provided for @splitVariant.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo la organizas?'**
  String get splitVariant;

  /// No description provided for @splitVariantFree.
  ///
  /// In es, this message translates to:
  /// **'Libre (tú defines las rutinas)'**
  String get splitVariantFree;

  /// No description provided for @routineSplitSlot.
  ///
  /// In es, this message translates to:
  /// **'¿Qué rutina de la división es esta?'**
  String get routineSplitSlot;

  /// No description provided for @routineSplitNewHint.
  ///
  /// In es, this message translates to:
  /// **'La división se crea al guardar. Cuando crees las demás rutinas, te aparecerán aquí como sugerencia.'**
  String get routineSplitNewHint;

  /// No description provided for @exerciseAliases.
  ///
  /// In es, this message translates to:
  /// **'Otros nombres (opcional)'**
  String get exerciseAliases;

  /// No description provided for @exerciseAliasesHint.
  ///
  /// In es, this message translates to:
  /// **'Separados por comas, ej. Dips, Fondos'**
  String get exerciseAliasesHint;

  /// No description provided for @exerciseAlsoKnownAs.
  ///
  /// In es, this message translates to:
  /// **'También conocido como: {names}'**
  String exerciseAlsoKnownAs(String names);

  /// No description provided for @timerFinalRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso final'**
  String get timerFinalRest;

  /// No description provided for @timerFinalRestHint.
  ///
  /// In es, this message translates to:
  /// **'Se hace al terminar, antes de la siguiente parte.'**
  String get timerFinalRestHint;

  /// No description provided for @phaseFinalRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso final'**
  String get phaseFinalRest;

  /// No description provided for @timerPartOf.
  ///
  /// In es, this message translates to:
  /// **'Parte {n} / {total}'**
  String timerPartOf(int n, int total);

  /// No description provided for @timerChainTitle.
  ///
  /// In es, this message translates to:
  /// **'Encadenar'**
  String get timerChainTitle;

  /// No description provided for @timerChainHint.
  ///
  /// In es, this message translates to:
  /// **'Al terminar esta parte y su descanso final, sigue la siguiente sola. Cada parte tiene su metodología, sus ejercicios o rutina y su descanso final.'**
  String get timerChainHint;

  /// No description provided for @timerChainAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar otra parte'**
  String get timerChainAdd;

  /// No description provided for @timerChainChoose.
  ///
  /// In es, this message translates to:
  /// **'¿Qué metodología sigue?'**
  String get timerChainChoose;

  /// No description provided for @timerPartDone.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get timerPartDone;

  /// No description provided for @timerUseRoutine.
  ///
  /// In es, this message translates to:
  /// **'Usar una rutina'**
  String get timerUseRoutine;

  /// No description provided for @timerRoutineLoaded.
  ///
  /// In es, this message translates to:
  /// **'Rutina: {name}'**
  String timerRoutineLoaded(String name);

  /// No description provided for @timerNoRoutines.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes rutinas.'**
  String get timerNoRoutines;

  /// No description provided for @timerReviewTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto hiciste?'**
  String get timerReviewTitle;

  /// No description provided for @timerReviewHint.
  ///
  /// In es, this message translates to:
  /// **'Revisa las repeticiones y el peso de cada ejercicio antes de guardar.'**
  String get timerReviewHint;

  /// No description provided for @timerChainSummary.
  ///
  /// In es, this message translates to:
  /// **'Cadena: {names}'**
  String timerChainSummary(String names);

  /// No description provided for @timerNewConfig.
  ///
  /// In es, this message translates to:
  /// **'Nueva configuración'**
  String get timerNewConfig;

  /// No description provided for @settingsAbout.
  ///
  /// In es, this message translates to:
  /// **'Acerca de'**
  String get settingsAbout;

  /// No description provided for @aboutDeveloper.
  ///
  /// In es, this message translates to:
  /// **'Desarrollador'**
  String get aboutDeveloper;

  /// No description provided for @aboutEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get aboutEmail;

  /// No description provided for @aboutLocation.
  ///
  /// In es, this message translates to:
  /// **'Ubicación'**
  String get aboutLocation;

  /// No description provided for @aboutVersion.
  ///
  /// In es, this message translates to:
  /// **'Versión'**
  String get aboutVersion;

  /// No description provided for @aboutVersionDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha de versión'**
  String get aboutVersionDate;

  /// No description provided for @aboutCopy.
  ///
  /// In es, this message translates to:
  /// **'Copiar'**
  String get aboutCopy;

  /// No description provided for @aboutPrivacy.
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get aboutPrivacy;

  /// No description provided for @aboutLicenses.
  ///
  /// In es, this message translates to:
  /// **'Licencias de código abierto'**
  String get aboutLicenses;

  /// No description provided for @aboutCopied.
  ///
  /// In es, this message translates to:
  /// **'Copiado: {text}'**
  String aboutCopied(String text);

  /// No description provided for @aboutVersionLine.
  ///
  /// In es, this message translates to:
  /// **'Versión {version} · {date}'**
  String aboutVersionLine(String version, String date);

  /// No description provided for @restPickTitle.
  ///
  /// In es, this message translates to:
  /// **'Descanso entre series'**
  String get restPickTitle;

  /// No description provided for @restCustom.
  ///
  /// In es, this message translates to:
  /// **'Otro tiempo'**
  String get restCustom;

  /// No description provided for @unitSeconds.
  ///
  /// In es, this message translates to:
  /// **'seg'**
  String get unitSeconds;

  /// No description provided for @unitMinutes.
  ///
  /// In es, this message translates to:
  /// **'min'**
  String get unitMinutes;

  /// No description provided for @restNone.
  ///
  /// In es, this message translates to:
  /// **'Sin descanso'**
  String get restNone;

  /// No description provided for @ok.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get ok;

  /// No description provided for @restConfigure.
  ///
  /// In es, this message translates to:
  /// **'Configurar descanso'**
  String get restConfigure;

  /// No description provided for @restOf.
  ///
  /// In es, this message translates to:
  /// **'Descanso: {time}'**
  String restOf(String time);

  /// No description provided for @workoutRestNow.
  ///
  /// In es, this message translates to:
  /// **'Descansar'**
  String get workoutRestNow;

  /// No description provided for @workoutRestStart.
  ///
  /// In es, this message translates to:
  /// **'Descansar {time}'**
  String workoutRestStart(String time);

  /// No description provided for @routineStartQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Quieres comenzar el entrenamiento?'**
  String get routineStartQuestion;

  /// No description provided for @routineStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get routineStart;

  /// No description provided for @workoutLastTime.
  ///
  /// In es, this message translates to:
  /// **'Última vez ({date}): {sets}'**
  String workoutLastTime(String date, String sets);

  /// No description provided for @workoutExerciseHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial del ejercicio'**
  String get workoutExerciseHistory;

  /// No description provided for @workoutFirstTime.
  ///
  /// In es, this message translates to:
  /// **'Primera vez con este ejercicio'**
  String get workoutFirstTime;

  /// No description provided for @timerStopwatch.
  ///
  /// In es, this message translates to:
  /// **'Cronómetro'**
  String get timerStopwatch;

  /// No description provided for @timerStopwatchHint.
  ///
  /// In es, this message translates to:
  /// **'Cuenta hacia arriba, con vueltas.'**
  String get timerStopwatchHint;

  /// No description provided for @timerRestQuick.
  ///
  /// In es, this message translates to:
  /// **'Descanso'**
  String get timerRestQuick;

  /// No description provided for @timerRestQuickHint.
  ///
  /// In es, this message translates to:
  /// **'Cuenta atrás para descansar; suena al terminar.'**
  String get timerRestQuickHint;

  /// No description provided for @swStart.
  ///
  /// In es, this message translates to:
  /// **'Iniciar'**
  String get swStart;

  /// No description provided for @swLap.
  ///
  /// In es, this message translates to:
  /// **'Vuelta'**
  String get swLap;

  /// No description provided for @swReset.
  ///
  /// In es, this message translates to:
  /// **'Reiniciar'**
  String get swReset;

  /// No description provided for @swLapN.
  ///
  /// In es, this message translates to:
  /// **'Vuelta {n}'**
  String swLapN(int n);

  /// No description provided for @restqChoose.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto vas a descansar?'**
  String get restqChoose;

  /// No description provided for @restqStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get restqStart;

  /// No description provided for @restqDone.
  ///
  /// In es, this message translates to:
  /// **'¡A entrenar!'**
  String get restqDone;

  /// No description provided for @restqRepeat.
  ///
  /// In es, this message translates to:
  /// **'Repetir {time}'**
  String restqRepeat(String time);

  /// No description provided for @restqOther.
  ///
  /// In es, this message translates to:
  /// **'Otro tiempo'**
  String get restqOther;

  /// No description provided for @restqAdd30.
  ///
  /// In es, this message translates to:
  /// **'+30 s'**
  String get restqAdd30;

  /// No description provided for @profileSex.
  ///
  /// In es, this message translates to:
  /// **'Sexo'**
  String get profileSex;

  /// No description provided for @profileSexHint.
  ///
  /// In es, this message translates to:
  /// **'Opcional. Lo usa la calculadora de calorías.'**
  String get profileSexHint;

  /// No description provided for @sexMale.
  ///
  /// In es, this message translates to:
  /// **'Hombre'**
  String get sexMale;

  /// No description provided for @sexFemale.
  ///
  /// In es, this message translates to:
  /// **'Mujer'**
  String get sexFemale;

  /// No description provided for @toolsTitle.
  ///
  /// In es, this message translates to:
  /// **'Herramientas'**
  String get toolsTitle;

  /// No description provided for @toolEnergy.
  ///
  /// In es, this message translates to:
  /// **'Calorías y proteína'**
  String get toolEnergy;

  /// No description provided for @toolEnergyHint.
  ///
  /// In es, this message translates to:
  /// **'Cuánto comer según tu objetivo y cuánta proteína necesitas.'**
  String get toolEnergyHint;

  /// No description provided for @energyYourData.
  ///
  /// In es, this message translates to:
  /// **'Tus datos'**
  String get energyYourData;

  /// No description provided for @energyUseProfile.
  ///
  /// In es, this message translates to:
  /// **'Usar datos del perfil'**
  String get energyUseProfile;

  /// No description provided for @energyAge.
  ///
  /// In es, this message translates to:
  /// **'Edad (años)'**
  String get energyAge;

  /// No description provided for @energyHeight.
  ///
  /// In es, this message translates to:
  /// **'Estatura (cm)'**
  String get energyHeight;

  /// No description provided for @energyWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso (kg)'**
  String get energyWeight;

  /// No description provided for @energyFat.
  ///
  /// In es, this message translates to:
  /// **'% de grasa corporal (opcional)'**
  String get energyFat;

  /// No description provided for @energyActivity.
  ///
  /// In es, this message translates to:
  /// **'Actividad'**
  String get energyActivity;

  /// No description provided for @energyFormula.
  ///
  /// In es, this message translates to:
  /// **'Fórmula'**
  String get energyFormula;

  /// No description provided for @energyGoal.
  ///
  /// In es, this message translates to:
  /// **'Objetivo'**
  String get energyGoal;

  /// No description provided for @energyProtein.
  ///
  /// In es, this message translates to:
  /// **'Proteína según la actividad'**
  String get energyProtein;

  /// No description provided for @energyVegetarian.
  ///
  /// In es, this message translates to:
  /// **'Dieta vegetariana'**
  String get energyVegetarian;

  /// No description provided for @energyMeals.
  ///
  /// In es, this message translates to:
  /// **'Comidas al día'**
  String get energyMeals;

  /// No description provided for @energyActivity0.
  ///
  /// In es, this message translates to:
  /// **'Sedentario'**
  String get energyActivity0;

  /// No description provided for @energyActivity1.
  ///
  /// In es, this message translates to:
  /// **'Actividad ligera'**
  String get energyActivity1;

  /// No description provided for @energyActivity2.
  ///
  /// In es, this message translates to:
  /// **'Actividad moderada'**
  String get energyActivity2;

  /// No description provided for @energyActivity3.
  ///
  /// In es, this message translates to:
  /// **'Actividad intensa'**
  String get energyActivity3;

  /// No description provided for @energyActivity4.
  ///
  /// In es, this message translates to:
  /// **'Actividad muy intensa'**
  String get energyActivity4;

  /// No description provided for @energyActivityHint0.
  ///
  /// In es, this message translates to:
  /// **'poco o ningún ejercicio, trabajo sentado'**
  String get energyActivityHint0;

  /// No description provided for @energyActivityHint1.
  ///
  /// In es, this message translates to:
  /// **'ejercicio ligero 1 a 3 días por semana'**
  String get energyActivityHint1;

  /// No description provided for @energyActivityHint2.
  ///
  /// In es, this message translates to:
  /// **'ejercicio moderado 3 a 5 días por semana'**
  String get energyActivityHint2;

  /// No description provided for @energyActivityHint3.
  ///
  /// In es, this message translates to:
  /// **'ejercicio intenso 6 o 7 días por semana'**
  String get energyActivityHint3;

  /// No description provided for @energyActivityHint4.
  ///
  /// In es, this message translates to:
  /// **'ejercicio muy intenso o trabajo físico y entrenamiento diario'**
  String get energyActivityHint4;

  /// No description provided for @energyFormula0.
  ///
  /// In es, this message translates to:
  /// **'Mifflin-St Jeor (1990)'**
  String get energyFormula0;

  /// No description provided for @energyFormula1.
  ///
  /// In es, this message translates to:
  /// **'Harris-Benedict revisada (1984)'**
  String get energyFormula1;

  /// No description provided for @energyFormula2.
  ///
  /// In es, this message translates to:
  /// **'Harris-Benedict original (1918)'**
  String get energyFormula2;

  /// No description provided for @energyFormula3.
  ///
  /// In es, this message translates to:
  /// **'Katch-McArdle (usa el % de grasa)'**
  String get energyFormula3;

  /// No description provided for @energyGoal0.
  ///
  /// In es, this message translates to:
  /// **'Mantener el peso'**
  String get energyGoal0;

  /// No description provided for @energyGoal1.
  ///
  /// In es, this message translates to:
  /// **'Bajar 0,25 kg por semana'**
  String get energyGoal1;

  /// No description provided for @energyGoal2.
  ///
  /// In es, this message translates to:
  /// **'Bajar 0,5 kg por semana'**
  String get energyGoal2;

  /// No description provided for @energyGoal3.
  ///
  /// In es, this message translates to:
  /// **'Bajar 1 kg por semana'**
  String get energyGoal3;

  /// No description provided for @energyGoal4.
  ///
  /// In es, this message translates to:
  /// **'Ganar músculo (superávit de 5 %)'**
  String get energyGoal4;

  /// No description provided for @energyGoal5.
  ///
  /// In es, this message translates to:
  /// **'Ganar músculo (superávit de 10 %)'**
  String get energyGoal5;

  /// No description provided for @energyProtein0.
  ///
  /// In es, this message translates to:
  /// **'Poca actividad física'**
  String get energyProtein0;

  /// No description provided for @energyProtein1.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio aeróbico o de resistencia'**
  String get energyProtein1;

  /// No description provided for @energyProtein2.
  ///
  /// In es, this message translates to:
  /// **'Fuerza, para ganar músculo'**
  String get energyProtein2;

  /// No description provided for @energyProtein3.
  ///
  /// In es, this message translates to:
  /// **'Bajar grasa entrenando fuerza'**
  String get energyProtein3;

  /// No description provided for @energyProtein4.
  ///
  /// In es, this message translates to:
  /// **'Adulto mayor (65 años o más)'**
  String get energyProtein4;

  /// No description provided for @energyErrorAge.
  ///
  /// In es, this message translates to:
  /// **'La edad debe estar entre 15 y 100 años: las fórmulas son para adultos y adolescentes mayores.'**
  String get energyErrorAge;

  /// No description provided for @energyErrorHeight.
  ///
  /// In es, this message translates to:
  /// **'La estatura debe estar entre 120 y 230 cm.'**
  String get energyErrorHeight;

  /// No description provided for @energyErrorWeight.
  ///
  /// In es, this message translates to:
  /// **'El peso debe estar entre 30 y 300 kg.'**
  String get energyErrorWeight;

  /// No description provided for @energyErrorFat.
  ///
  /// In es, this message translates to:
  /// **'La fórmula de Katch-McArdle necesita el % de grasa corporal (entre 3 y 70).'**
  String get energyErrorFat;

  /// No description provided for @energyKcalDay.
  ///
  /// In es, this message translates to:
  /// **'kcal al día'**
  String get energyKcalDay;

  /// No description provided for @energyProteinDay.
  ///
  /// In es, this message translates to:
  /// **'g de proteína al día'**
  String get energyProteinDay;

  /// No description provided for @energyBmr.
  ///
  /// In es, this message translates to:
  /// **'Metabolismo basal: {bmr} kcal/día'**
  String energyBmr(String bmr);

  /// No description provided for @energyTdee.
  ///
  /// In es, this message translates to:
  /// **'Gasto diario: {tdee} kcal/día (× {factor})'**
  String energyTdee(String tdee, String factor);

  /// No description provided for @energyBmi.
  ///
  /// In es, this message translates to:
  /// **'Índice de masa corporal: {bmi} kg/m²'**
  String energyBmi(String bmi);

  /// No description provided for @energyFor.
  ///
  /// In es, this message translates to:
  /// **'Para «{goal}»'**
  String energyFor(String goal);

  /// No description provided for @energyRaised.
  ///
  /// In es, this message translates to:
  /// **'Se usa el mínimo de {kcal} kcal: no conviene comer menos sin supervisión profesional.'**
  String energyRaised(String kcal);

  /// No description provided for @energyProteinLine.
  ///
  /// In es, this message translates to:
  /// **'Proteína: {low} a {high} g al día ({gLow} a {gHigh} g/kg), unos {perMeal} g en cada una de {meals} comidas'**
  String energyProteinLine(
    String low,
    String high,
    String gLow,
    String gHigh,
    String perMeal,
    int meals,
  );

  /// No description provided for @energyReference.
  ///
  /// In es, this message translates to:
  /// **'Con IMC de 30 o más se calcula con el peso de referencia: {kg} kg.'**
  String energyReference(String kg);

  /// No description provided for @energySplit.
  ///
  /// In es, this message translates to:
  /// **'Reparto'**
  String get energySplit;

  /// No description provided for @energyProteinMacro.
  ///
  /// In es, this message translates to:
  /// **'Proteína'**
  String get energyProteinMacro;

  /// No description provided for @energyFatMacro.
  ///
  /// In es, this message translates to:
  /// **'Grasa'**
  String get energyFatMacro;

  /// No description provided for @energyCarbMacro.
  ///
  /// In es, this message translates to:
  /// **'Carbohidratos'**
  String get energyCarbMacro;

  /// No description provided for @energyGoalsTable.
  ///
  /// In es, this message translates to:
  /// **'Todos los objetivos'**
  String get energyGoalsTable;

  /// No description provided for @energyColKcal.
  ///
  /// In es, this message translates to:
  /// **'kcal/día'**
  String get energyColKcal;

  /// No description provided for @energyColDiff.
  ///
  /// In es, this message translates to:
  /// **'Diferencia'**
  String get energyColDiff;

  /// No description provided for @energyColRate.
  ///
  /// In es, this message translates to:
  /// **'kg/semana'**
  String get energyColRate;

  /// No description provided for @energyNoteBelowMin.
  ///
  /// In es, this message translates to:
  /// **'bajo el mínimo'**
  String get energyNoteBelowMin;

  /// No description provided for @energyNoteOver1.
  ///
  /// In es, this message translates to:
  /// **'más del 1 % del peso'**
  String get energyNoteOver1;

  /// No description provided for @energyDisclaimer.
  ///
  /// In es, this message translates to:
  /// **'Son estimaciones para adultos sanos: el gasto real puede diferir un 10 % o más. Revisa tu peso de 2 a 4 semanas y ajusta. No sustituye la indicación de un médico o nutricionista (embarazo, lactancia, diabetes, enfermedad renal...).'**
  String get energyDisclaimer;

  /// No description provided for @timeUnitSwitch.
  ///
  /// In es, this message translates to:
  /// **'Cambiar entre segundos y minutos'**
  String get timeUnitSwitch;

  /// No description provided for @splitVariantCustom.
  ///
  /// In es, this message translates to:
  /// **'Personalizada'**
  String get splitVariantCustom;

  /// No description provided for @splitVariantCustomHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe los nombres de tus rutinas'**
  String get splitVariantCustomHint;

  /// No description provided for @splitVariantCustomNames.
  ///
  /// In es, this message translates to:
  /// **'Nombres de las rutinas, separados por comas'**
  String get splitVariantCustomNames;

  /// No description provided for @splitVariantCustomExample.
  ///
  /// In es, this message translates to:
  /// **'Ej.: Pecho-Espalda, Pierna, Hombro-Brazo'**
  String get splitVariantCustomExample;

  /// No description provided for @splitVariantCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 rutina} other{{count} rutinas}}'**
  String splitVariantCount(int count);

  /// No description provided for @progressTabMuscles.
  ///
  /// In es, this message translates to:
  /// **'Series'**
  String get progressTabMuscles;

  /// No description provided for @musclesThisWeek.
  ///
  /// In es, this message translates to:
  /// **'Esta semana'**
  String get musclesThisWeek;

  /// No description provided for @musclesWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana'**
  String get musclesWeek;

  /// No description provided for @musclesPrevWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana anterior'**
  String get musclesPrevWeek;

  /// No description provided for @musclesNextWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana siguiente'**
  String get musclesNextWeek;

  /// No description provided for @musclesRange.
  ///
  /// In es, this message translates to:
  /// **'Referencia: {min} a {max} series por semana'**
  String musclesRange(int min, int max);

  /// No description provided for @musclesHowCounted.
  ///
  /// In es, this message translates to:
  /// **'Cada serie suma 1 al músculo principal y 0,5 a los secundarios. No cuentan los calentamientos.'**
  String get musclesHowCounted;

  /// No description provided for @musclesEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay series registradas esta semana.'**
  String get musclesEmpty;

  /// No description provided for @musclesSummary.
  ///
  /// In es, this message translates to:
  /// **'{optimal} de {total} grupos en el rango'**
  String musclesSummary(int optimal, int total);

  /// No description provided for @musclesMissing.
  ///
  /// In es, this message translates to:
  /// **'Sin series esta semana'**
  String get musclesMissing;

  /// No description provided for @musclesOptimal.
  ///
  /// In es, this message translates to:
  /// **'Óptimo'**
  String get musclesOptimal;

  /// No description provided for @musclesLow.
  ///
  /// In es, this message translates to:
  /// **'Bajo'**
  String get musclesLow;

  /// No description provided for @musclesHigh.
  ///
  /// In es, this message translates to:
  /// **'Alto'**
  String get musclesHigh;

  /// No description provided for @musclesPrevious.
  ///
  /// In es, this message translates to:
  /// **'Semana anterior: {sets}'**
  String musclesPrevious(String sets);

  /// No description provided for @musclesRangeTitle.
  ///
  /// In es, this message translates to:
  /// **'Rango de referencia'**
  String get musclesRangeTitle;

  /// No description provided for @musclesRangeHint.
  ///
  /// In es, this message translates to:
  /// **'Series por grupo muscular a la semana. 12 a 20 es la referencia más común; si estás empezando, con menos también progresas.'**
  String get musclesRangeHint;

  /// No description provided for @musclesRangeMin.
  ///
  /// In es, this message translates to:
  /// **'Mínimo'**
  String get musclesRangeMin;

  /// No description provided for @musclesRangeMax.
  ///
  /// In es, this message translates to:
  /// **'Máximo'**
  String get musclesRangeMax;

  /// No description provided for @musclesRangeReset.
  ///
  /// In es, this message translates to:
  /// **'12 a 20'**
  String get musclesRangeReset;

  /// No description provided for @musclesRangeError.
  ///
  /// In es, this message translates to:
  /// **'El mínimo debe ser al menos 1 y no mayor que el máximo (hasta 60).'**
  String get musclesRangeError;

  /// No description provided for @range1w.
  ///
  /// In es, this message translates to:
  /// **'1 semana'**
  String get range1w;

  /// No description provided for @range15d.
  ///
  /// In es, this message translates to:
  /// **'15 días'**
  String get range15d;

  /// No description provided for @rangeCustom.
  ///
  /// In es, this message translates to:
  /// **'Personalizado'**
  String get rangeCustom;

  /// No description provided for @toolOneRm.
  ///
  /// In es, this message translates to:
  /// **'Calculadora de 1RM'**
  String get toolOneRm;

  /// No description provided for @toolOneRmHint.
  ///
  /// In es, this message translates to:
  /// **'Estima tu máximo a una repetición con Epley, Brzycki y Lander.'**
  String get toolOneRmHint;

  /// No description provided for @oneRmYourSet.
  ///
  /// In es, this message translates to:
  /// **'Tu serie'**
  String get oneRmYourSet;

  /// No description provided for @oneRmWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso levantado'**
  String get oneRmWeight;

  /// No description provided for @oneRmReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones'**
  String get oneRmReps;

  /// No description provided for @oneRmUseBest.
  ///
  /// In es, this message translates to:
  /// **'Usar mi mejor serie'**
  String get oneRmUseBest;

  /// No description provided for @oneRmFrom.
  ///
  /// In es, this message translates to:
  /// **'Mejor serie de {exercise} ({date})'**
  String oneRmFrom(String exercise, String date);

  /// No description provided for @oneRmNoSets.
  ///
  /// In es, this message translates to:
  /// **'No hay series con peso de 1 a 12 repeticiones registradas en {exercise}.'**
  String oneRmNoSets(String exercise);

  /// No description provided for @oneRmErrorWeight.
  ///
  /// In es, this message translates to:
  /// **'Escribe el peso que levantaste.'**
  String get oneRmErrorWeight;

  /// No description provided for @oneRmErrorReps.
  ///
  /// In es, this message translates to:
  /// **'Las repeticiones deben estar entre 1 y {max}: con más, la estimación no es confiable.'**
  String oneRmErrorReps(int max);

  /// No description provided for @oneRmEstimated.
  ///
  /// In es, this message translates to:
  /// **'1RM estimado'**
  String get oneRmEstimated;

  /// No description provided for @oneRmAverageHint.
  ///
  /// In es, this message translates to:
  /// **'Promedio de las tres fórmulas'**
  String get oneRmAverageHint;

  /// No description provided for @oneRmLessPrecise.
  ///
  /// In es, this message translates to:
  /// **'Con más de {reps} repeticiones la estimación es menos precisa.'**
  String oneRmLessPrecise(int reps);

  /// No description provided for @oneRmTable.
  ///
  /// In es, this message translates to:
  /// **'Porcentajes de tu 1RM'**
  String get oneRmTable;

  /// No description provided for @oneRmTableHint.
  ///
  /// In es, this message translates to:
  /// **'Peso redondeado a {step} {unit} y repeticiones aproximadas.'**
  String oneRmTableHint(String step, String unit);

  /// No description provided for @oneRmColWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get oneRmColWeight;

  /// No description provided for @oneRmColReps.
  ///
  /// In es, this message translates to:
  /// **'Reps'**
  String get oneRmColReps;

  /// No description provided for @oneRmDisclaimer.
  ///
  /// In es, this message translates to:
  /// **'Es una estimación: las fórmulas pierden precisión con muchas repeticiones y varían según la persona y el ejercicio. Para probar un 1RM real, calienta bien y entrena con un compañero o con los seguros puestos.'**
  String get oneRmDisclaimer;

  /// No description provided for @introTagline.
  ///
  /// In es, this message translates to:
  /// **'Entrena · Registra · Avanza'**
  String get introTagline;

  /// No description provided for @introCopyright.
  ///
  /// In es, this message translates to:
  /// **'© 2027 Jose Luis Montero · Todos los derechos reservados.'**
  String get introCopyright;

  /// No description provided for @toolBilbo.
  ///
  /// In es, this message translates to:
  /// **'Método Bilbo'**
  String get toolBilbo;

  /// No description provided for @toolBilboHint.
  ///
  /// In es, this message translates to:
  /// **'Creado por Jesús María Varela: una serie explosiva por sesión que sube de peso. Lleva tus ciclos y tu progresión.'**
  String get toolBilboHint;

  /// No description provided for @bilboWhatIs.
  ///
  /// In es, this message translates to:
  /// **'¿Qué es el método Bilbo?'**
  String get bilboWhatIs;

  /// No description provided for @bilboWhatIsHint.
  ///
  /// In es, this message translates to:
  /// **'Creado por Jesús María Varela · Cómo funciona, cómo progresar y precauciones.'**
  String get bilboWhatIsHint;

  /// No description provided for @bilboPlans.
  ///
  /// In es, this message translates to:
  /// **'Tus planes'**
  String get bilboPlans;

  /// No description provided for @bilboNoPlans.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes planes. Crea uno para el ejercicio que quieras progresar, por ejemplo el press de banca.'**
  String get bilboNoPlans;

  /// No description provided for @bilboNewPlan.
  ///
  /// In es, this message translates to:
  /// **'Nuevo plan'**
  String get bilboNewPlan;

  /// No description provided for @bilboCycleN.
  ///
  /// In es, this message translates to:
  /// **'Ciclo {n}'**
  String bilboCycleN(int n);

  /// No description provided for @bilboNext.
  ///
  /// In es, this message translates to:
  /// **'Próxima serie: {weight}'**
  String bilboNext(String weight);

  /// No description provided for @bilboCycleEnded.
  ///
  /// In es, this message translates to:
  /// **'Ciclo terminado'**
  String get bilboCycleEnded;

  /// No description provided for @bilboExercise.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio'**
  String get bilboExercise;

  /// No description provided for @bilboChooseExercise.
  ///
  /// In es, this message translates to:
  /// **'Elegir ejercicio'**
  String get bilboChooseExercise;

  /// No description provided for @bilboStartWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso inicial'**
  String get bilboStartWeight;

  /// No description provided for @bilboIncrement.
  ///
  /// In es, this message translates to:
  /// **'Aumento por sesión'**
  String get bilboIncrement;

  /// No description provided for @bilboMinReps.
  ///
  /// In es, this message translates to:
  /// **'Mínimo de repeticiones'**
  String get bilboMinReps;

  /// No description provided for @bilboSuggested.
  ///
  /// In es, this message translates to:
  /// **'Sugerido: {weight} (50 % de tu 1RM estimado de {oneRm})'**
  String bilboSuggested(String weight, String oneRm);

  /// No description provided for @bilboNoOneRm.
  ///
  /// In es, this message translates to:
  /// **'Sin series registradas de este ejercicio: escribe un peso con el que logres unas 25 a 35 repeticiones rápidas.'**
  String get bilboNoOneRm;

  /// No description provided for @bilboCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear plan'**
  String get bilboCreate;

  /// No description provided for @bilboErrorExercise.
  ///
  /// In es, this message translates to:
  /// **'Elige un ejercicio.'**
  String get bilboErrorExercise;

  /// No description provided for @bilboErrorWeight.
  ///
  /// In es, this message translates to:
  /// **'Escribe un peso mayor que 0.'**
  String get bilboErrorWeight;

  /// No description provided for @bilboErrorReps.
  ///
  /// In es, this message translates to:
  /// **'El mínimo debe estar entre 5 y 50.'**
  String get bilboErrorReps;

  /// No description provided for @bilboToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy toca'**
  String get bilboToday;

  /// No description provided for @bilboTodayHint.
  ///
  /// In es, this message translates to:
  /// **'Una sola serie, lo más rápido posible. No llegues al fallo: deja de 1 a 3 repeticiones en reserva.'**
  String get bilboTodayHint;

  /// No description provided for @bilboRegister.
  ///
  /// In es, this message translates to:
  /// **'Registrar serie'**
  String get bilboRegister;

  /// No description provided for @bilboRepsDone.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones logradas'**
  String get bilboRepsDone;

  /// No description provided for @bilboWeightUsed.
  ///
  /// In es, this message translates to:
  /// **'Peso usado'**
  String get bilboWeightUsed;

  /// No description provided for @bilboTooSoon.
  ///
  /// In es, this message translates to:
  /// **'Entrenaste este ejercicio hace {hours} h. El método pide al menos 48 h de descanso para el mismo músculo.'**
  String bilboTooSoon(int hours);

  /// No description provided for @bilboEndedTitle.
  ///
  /// In es, this message translates to:
  /// **'Terminó el ciclo {n}'**
  String bilboEndedTitle(int n);

  /// No description provided for @bilboEndedBody.
  ///
  /// In es, this message translates to:
  /// **'Lograste {reps, plural, =1{1 repetición} other{{reps} repeticiones}}, menos del mínimo de {min}. En este ciclo hiciste {sessions, plural, =1{1 sesión} other{{sessions} sesiones}} y llegaste a {best} con el mínimo.'**
  String bilboEndedBody(int reps, int min, int sessions, String best);

  /// No description provided for @bilboEndedNoBest.
  ///
  /// In es, this message translates to:
  /// **'Lograste {reps, plural, =1{1 repetición} other{{reps} repeticiones}}, menos del mínimo de {min}.'**
  String bilboEndedNoBest(int reps, int min);

  /// No description provided for @bilboStartNext.
  ///
  /// In es, this message translates to:
  /// **'Empezar el ciclo {n}'**
  String bilboStartNext(int n);

  /// No description provided for @bilboStartNextHint.
  ///
  /// In es, this message translates to:
  /// **'Jesús María Varela propone empezar el ciclo siguiente con el mismo peso inicial. Puedes cambiarlo.'**
  String get bilboStartNextHint;

  /// No description provided for @bilboChart.
  ///
  /// In es, this message translates to:
  /// **'Peso de cada serie'**
  String get bilboChart;

  /// No description provided for @bilboChartHint.
  ///
  /// In es, this message translates to:
  /// **'Cada ciclo va en un color.'**
  String get bilboChartHint;

  /// No description provided for @bilboCycles.
  ///
  /// In es, this message translates to:
  /// **'Ciclos'**
  String get bilboCycles;

  /// No description provided for @bilboCycleSummary.
  ///
  /// In es, this message translates to:
  /// **'{sessions, plural, =1{1 sesión} other{{sessions} sesiones}} · de {start} a {last} · empezó con {reps} reps'**
  String bilboCycleSummary(int sessions, String start, String last, int reps);

  /// No description provided for @bilboCycleBest.
  ///
  /// In es, this message translates to:
  /// **'Mejor peso con el mínimo: {weight}'**
  String bilboCycleBest(String weight);

  /// No description provided for @bilboSets.
  ///
  /// In es, this message translates to:
  /// **'Series registradas'**
  String get bilboSets;

  /// No description provided for @bilboSetLine.
  ///
  /// In es, this message translates to:
  /// **'{weight} × {reps} reps'**
  String bilboSetLine(String weight, int reps);

  /// No description provided for @bilboDeleteSet.
  ///
  /// In es, this message translates to:
  /// **'Borrar serie'**
  String get bilboDeleteSet;

  /// No description provided for @bilboDeleteSetConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar esta serie? El plan se recalcula sin ella.'**
  String get bilboDeleteSetConfirm;

  /// No description provided for @bilboSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes del plan'**
  String get bilboSettings;

  /// No description provided for @bilboArchive.
  ///
  /// In es, this message translates to:
  /// **'Archivar plan'**
  String get bilboArchive;

  /// No description provided for @bilboArchiveConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Archivar este plan? Ya no aparecerá en la lista. Puedes recuperarlo en Ajustes → Archivados.'**
  String get bilboArchiveConfirm;

  /// No description provided for @bilboSuggestedRoutine.
  ///
  /// In es, this message translates to:
  /// **'Crear rutina sugerida'**
  String get bilboSuggestedRoutine;

  /// No description provided for @bilboRoutineName.
  ///
  /// In es, this message translates to:
  /// **'Bilbo · {exercise}'**
  String bilboRoutineName(String exercise);

  /// No description provided for @bilboRoutineBilboNote.
  ///
  /// In es, this message translates to:
  /// **'Serie Bilbo: una sola, explosiva, sin llegar al fallo (1 a 3 en reserva). El peso lo indica Herramientas → Método Bilbo.'**
  String get bilboRoutineBilboNote;

  /// No description provided for @bilboRoutineWorkNote.
  ///
  /// In es, this message translates to:
  /// **'Trabajo de hipertrofia después de la serie Bilbo: 8 a 12 repeticiones con tu peso habitual.'**
  String get bilboRoutineWorkNote;

  /// No description provided for @bilboRoutineCreated.
  ///
  /// In es, this message translates to:
  /// **'Rutina creada en Rutinas.'**
  String get bilboRoutineCreated;

  /// No description provided for @bilboInfo1Title.
  ///
  /// In es, this message translates to:
  /// **'En qué consiste'**
  String get bilboInfo1Title;

  /// No description provided for @bilboInfo1Body.
  ///
  /// In es, this message translates to:
  /// **'El método Bilbo fue creado por Jesús María Varela, campeón de press de banca. Al empezar el ejercicio haces una sola serie con un peso liviano, cerca del 50 % de tu máximo (1RM), y la haces lo más rápido posible: entre 15 y 50 repeticiones, en unos 30 a 45 segundos. En cada sesión subes un poco el peso. Con el tiempo esa misma serie te da fuerza y músculo con menos carga en las articulaciones.'**
  String get bilboInfo1Body;

  /// No description provided for @bilboInfo2Title.
  ///
  /// In es, this message translates to:
  /// **'Cómo progresar'**
  String get bilboInfo2Title;

  /// No description provided for @bilboInfo2Body.
  ///
  /// In es, this message translates to:
  /// **'1. Empieza con cerca del 50 % de tu 1RM: casi siempre salen de 25 a 35 repeticiones.\n2. En cada sesión sube el peso (2,5 kg es lo habitual) y repite la serie explosiva.\n3. Las repeticiones irán bajando. Mientras logres 15 o más, sigue subiendo.\n4. Cuando no llegues a 15, termina el ciclo.'**
  String get bilboInfo2Body;

  /// No description provided for @bilboInfo3Title.
  ///
  /// In es, this message translates to:
  /// **'Ciclos'**
  String get bilboInfo3Title;

  /// No description provided for @bilboInfo3Body.
  ///
  /// In es, this message translates to:
  /// **'Al terminar un ciclo empieza otro. Jesús María Varela propone volver al mismo peso inicial del primer ciclo: como ya eres más fuerte, harás más repeticiones y llegarás más lejos. Después de un par de ciclos puedes hacer una fase de fuerza o intentar tu 1RM.'**
  String get bilboInfo3Body;

  /// No description provided for @bilboInfo4Title.
  ///
  /// In es, this message translates to:
  /// **'El resto de la sesión'**
  String get bilboInfo4Title;

  /// No description provided for @bilboInfo4Body.
  ///
  /// In es, this message translates to:
  /// **'Después de la serie Bilbo sigue tu entrenamiento normal: de 5 a 10 series por músculo de 8 a 12 repeticiones. Haz la serie Bilbo unas 2 veces por semana y deja al menos 48 horas antes de volver a entrenar el mismo músculo. Funciona mejor si comes un poco por encima de tu gasto.'**
  String get bilboInfo4Body;

  /// No description provided for @bilboInfo5Title.
  ///
  /// In es, this message translates to:
  /// **'Ejercicios'**
  String get bilboInfo5Title;

  /// No description provided for @bilboInfo5Body.
  ///
  /// In es, this message translates to:
  /// **'Nació en el press de banca, pero sirve en ejercicios que puedas hacer de forma explosiva y segura: sentadilla, press militar, fondos, dominadas y máquinas.'**
  String get bilboInfo5Body;

  /// No description provided for @bilboInfo6Title.
  ///
  /// In es, this message translates to:
  /// **'Precauciones'**
  String get bilboInfo6Title;

  /// No description provided for @bilboInfo6Body.
  ///
  /// In es, this message translates to:
  /// **'• Calienta bien antes de la serie.\n• No llegues al fallo: deja de 1 a 3 repeticiones en reserva.\n• La técnica va antes que la velocidad.\n• Si tienes una lesión o dolor, consulta a un profesional.'**
  String get bilboInfo6Body;

  /// No description provided for @bilboInfo7Title.
  ///
  /// In es, this message translates to:
  /// **'Qué dice la ciencia'**
  String get bilboInfo7Title;

  /// No description provided for @bilboInfo7Body.
  ///
  /// In es, this message translates to:
  /// **'Un estudio de 2025 en la revista Applied Sciences (MDPI) comparó en powerlifters series iniciales livianas de muchas repeticiones con el entrenamiento pesado tradicional en press de banca y encontró mejoras parecidas de fuerza y tamaño muscular. No prueba exactamente el protocolo Bilbo, pero respalda la idea.'**
  String get bilboInfo7Body;

  /// No description provided for @bilboInfoApp.
  ///
  /// In es, this message translates to:
  /// **'Cómo usarlo en AvanzarFIT'**
  String get bilboInfoApp;

  /// No description provided for @bilboInfoAppBody.
  ///
  /// In es, this message translates to:
  /// **'Crea un plan para un ejercicio: la app te sugiere el peso inicial con tu 1RM estimado. Cada vez que entrenes, registra las repeticiones de tu serie Bilbo y la app te dice el peso de la próxima. Cuando termine el ciclo verás su resumen y podrás empezar el siguiente. Con \"Crear rutina sugerida\" armas una rutina con la serie Bilbo y el trabajo de 8 a 12 repeticiones.'**
  String get bilboInfoAppBody;

  /// No description provided for @bilboSources.
  ///
  /// In es, this message translates to:
  /// **'Método creado por Jesús María Varela. Fuentes: BilboTeam (web oficial de Jesús María Varela), entrevista en Mundo Entrenamiento y el estudio de MDPI Applied Sciences (2025).'**
  String get bilboSources;

  /// No description provided for @progressGroupByMuscle.
  ///
  /// In es, this message translates to:
  /// **'Grupo muscular'**
  String get progressGroupByMuscle;

  /// No description provided for @progressGroupByRoutine.
  ///
  /// In es, this message translates to:
  /// **'Rutina'**
  String get progressGroupByRoutine;

  /// No description provided for @progressGroupOther.
  ///
  /// In es, this message translates to:
  /// **'Otros'**
  String get progressGroupOther;

  /// No description provided for @progressGroupNoRoutine.
  ///
  /// In es, this message translates to:
  /// **'Sin rutina'**
  String get progressGroupNoRoutine;

  /// No description provided for @progressInRoutines.
  ///
  /// In es, this message translates to:
  /// **'Rutinas: {names}'**
  String progressInRoutines(String names);

  /// No description provided for @workoutDuration.
  ///
  /// In es, this message translates to:
  /// **'Duración {time}'**
  String workoutDuration(String time);

  /// No description provided for @toolReport.
  ///
  /// In es, this message translates to:
  /// **'Informe de progreso'**
  String get toolReport;

  /// No description provided for @toolReportHint.
  ///
  /// In es, this message translates to:
  /// **'Tu resumen por semana, mes, año o fechas a tu gusto. Expórtalo como imagen o Excel.'**
  String get toolReportHint;

  /// No description provided for @reportFull.
  ///
  /// In es, this message translates to:
  /// **'Informe'**
  String get reportFull;

  /// No description provided for @reportCard.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta'**
  String get reportCard;

  /// No description provided for @reportExportImage.
  ///
  /// In es, this message translates to:
  /// **'Exportar imagen'**
  String get reportExportImage;

  /// No description provided for @reportExportExcel.
  ///
  /// In es, this message translates to:
  /// **'Exportar Excel'**
  String get reportExportExcel;

  /// No description provided for @reportSaved.
  ///
  /// In es, this message translates to:
  /// **'Informe guardado.'**
  String get reportSaved;

  /// No description provided for @reportEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay entrenamientos terminados en este período.'**
  String get reportEmpty;

  /// No description provided for @reportOf.
  ///
  /// In es, this message translates to:
  /// **'Informe · {period}'**
  String reportOf(String period);

  /// No description provided for @reportAge.
  ///
  /// In es, this message translates to:
  /// **'{years} años'**
  String reportAge(int years);

  /// No description provided for @reportGoal.
  ///
  /// In es, this message translates to:
  /// **'Objetivo: {goal}'**
  String reportGoal(String goal);

  /// No description provided for @reportSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get reportSummary;

  /// No description provided for @reportSessions.
  ///
  /// In es, this message translates to:
  /// **'sesiones'**
  String get reportSessions;

  /// No description provided for @reportDuration.
  ///
  /// In es, this message translates to:
  /// **'duración total'**
  String get reportDuration;

  /// No description provided for @reportSets.
  ///
  /// In es, this message translates to:
  /// **'series'**
  String get reportSets;

  /// No description provided for @reportVolume.
  ///
  /// In es, this message translates to:
  /// **'volumen ({unit})'**
  String reportVolume(String unit);

  /// No description provided for @reportTraining.
  ///
  /// In es, this message translates to:
  /// **'entrenando'**
  String get reportTraining;

  /// No description provided for @reportVsPrevious.
  ///
  /// In es, this message translates to:
  /// **'{change} vs período anterior'**
  String reportVsPrevious(String change);

  /// No description provided for @reportMuscles.
  ///
  /// In es, this message translates to:
  /// **'Series por grupo muscular (promedio semanal · meta {min}–{max})'**
  String reportMuscles(int min, int max);

  /// No description provided for @reportNoMuscles.
  ///
  /// In es, this message translates to:
  /// **'Sin series registradas por grupo muscular.'**
  String get reportNoMuscles;

  /// No description provided for @reportImproved.
  ///
  /// In es, this message translates to:
  /// **'Mejoraste'**
  String get reportImproved;

  /// No description provided for @reportWorsened.
  ///
  /// In es, this message translates to:
  /// **'Bajaste'**
  String get reportWorsened;

  /// No description provided for @reportStable.
  ///
  /// In es, this message translates to:
  /// **'Sin cambios'**
  String get reportStable;

  /// No description provided for @reportExercise.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio'**
  String get reportExercise;

  /// No description provided for @reportBefore.
  ///
  /// In es, this message translates to:
  /// **'Antes'**
  String get reportBefore;

  /// No description provided for @reportNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora'**
  String get reportNow;

  /// No description provided for @reportChange.
  ///
  /// In es, this message translates to:
  /// **'Cambio'**
  String get reportChange;

  /// No description provided for @reportNoChanges.
  ///
  /// In es, this message translates to:
  /// **'Sin ejercicios para comparar con el período anterior.'**
  String get reportNoChanges;

  /// No description provided for @reportCompareHint.
  ///
  /// In es, this message translates to:
  /// **'Mejor marca de cada ejercicio frente al período anterior de igual duración (1RM estimado, repeticiones, tiempo o ritmo).'**
  String get reportCompareHint;

  /// No description provided for @reportGenerated.
  ///
  /// In es, this message translates to:
  /// **'Generado el {date}'**
  String reportGenerated(String date);

  /// No description provided for @reportTopGains.
  ///
  /// In es, this message translates to:
  /// **'Top avances'**
  String get reportTopGains;

  /// No description provided for @reportMuscleGroups.
  ///
  /// In es, this message translates to:
  /// **'Grupos musculares'**
  String get reportMuscleGroups;

  /// No description provided for @reportMuscleCount.
  ///
  /// In es, this message translates to:
  /// **'{ok} en la meta · {low} bajo · {high} alto'**
  String reportMuscleCount(int ok, int low, int high);

  /// No description provided for @xlsSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get xlsSummary;

  /// No description provided for @xlsMuscles.
  ///
  /// In es, this message translates to:
  /// **'Series por grupo'**
  String get xlsMuscles;

  /// No description provided for @xlsExercises.
  ///
  /// In es, this message translates to:
  /// **'Ejercicios'**
  String get xlsExercises;

  /// No description provided for @xlsSessions.
  ///
  /// In es, this message translates to:
  /// **'Sesiones'**
  String get xlsSessions;

  /// No description provided for @xlsBodyWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso corporal'**
  String get xlsBodyWeight;

  /// No description provided for @xlsField.
  ///
  /// In es, this message translates to:
  /// **'Dato'**
  String get xlsField;

  /// No description provided for @xlsValue.
  ///
  /// In es, this message translates to:
  /// **'Valor'**
  String get xlsValue;

  /// No description provided for @xlsName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get xlsName;

  /// No description provided for @xlsAge.
  ///
  /// In es, this message translates to:
  /// **'Edad'**
  String get xlsAge;

  /// No description provided for @xlsHeight.
  ///
  /// In es, this message translates to:
  /// **'Estatura (cm)'**
  String get xlsHeight;

  /// No description provided for @xlsGoal.
  ///
  /// In es, this message translates to:
  /// **'Objetivo'**
  String get xlsGoal;

  /// No description provided for @xlsFrom.
  ///
  /// In es, this message translates to:
  /// **'Desde'**
  String get xlsFrom;

  /// No description provided for @xlsTo.
  ///
  /// In es, this message translates to:
  /// **'Hasta'**
  String get xlsTo;

  /// No description provided for @xlsGenerated.
  ///
  /// In es, this message translates to:
  /// **'Generado'**
  String get xlsGenerated;

  /// No description provided for @xlsPeriod.
  ///
  /// In es, this message translates to:
  /// **'Período'**
  String get xlsPeriod;

  /// No description provided for @xlsDurationMin.
  ///
  /// In es, this message translates to:
  /// **'Duración total (min)'**
  String get xlsDurationMin;

  /// No description provided for @xlsVolume.
  ///
  /// In es, this message translates to:
  /// **'Volumen total ({unit})'**
  String xlsVolume(String unit);

  /// No description provided for @xlsPrevVolume.
  ///
  /// In es, this message translates to:
  /// **'Volumen período anterior ({unit})'**
  String xlsPrevVolume(String unit);

  /// No description provided for @xlsPrevSessions.
  ///
  /// In es, this message translates to:
  /// **'Sesiones período anterior'**
  String get xlsPrevSessions;

  /// No description provided for @xlsMuscle.
  ///
  /// In es, this message translates to:
  /// **'Grupo muscular'**
  String get xlsMuscle;

  /// No description provided for @xlsWeeklySets.
  ///
  /// In es, this message translates to:
  /// **'Series por semana'**
  String get xlsWeeklySets;

  /// No description provided for @xlsStatus.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get xlsStatus;

  /// No description provided for @xlsMetric.
  ///
  /// In es, this message translates to:
  /// **'Medida'**
  String get xlsMetric;

  /// No description provided for @xlsChangePct.
  ///
  /// In es, this message translates to:
  /// **'Cambio %'**
  String get xlsChangePct;

  /// No description provided for @xlsResult.
  ///
  /// In es, this message translates to:
  /// **'Resultado'**
  String get xlsResult;

  /// No description provided for @xlsDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get xlsDate;

  /// No description provided for @xlsRoutine.
  ///
  /// In es, this message translates to:
  /// **'Rutina'**
  String get xlsRoutine;

  /// No description provided for @xlsMinutes.
  ///
  /// In es, this message translates to:
  /// **'Minutos'**
  String get xlsMinutes;

  /// No description provided for @xlsExerciseCount.
  ///
  /// In es, this message translates to:
  /// **'Ejercicios'**
  String get xlsExerciseCount;

  /// No description provided for @xlsSets.
  ///
  /// In es, this message translates to:
  /// **'Series'**
  String get xlsSets;

  /// No description provided for @xlsWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso ({unit})'**
  String xlsWeight(String unit);

  /// No description provided for @workoutFailure.
  ///
  /// In es, this message translates to:
  /// **'Serie al fallo'**
  String get workoutFailure;

  /// No description provided for @workoutFailureShort.
  ///
  /// In es, this message translates to:
  /// **'F'**
  String get workoutFailureShort;

  /// No description provided for @workoutTotals.
  ///
  /// In es, this message translates to:
  /// **'{sets, plural, =1{1 serie} other{{sets} series}} · {volume}'**
  String workoutTotals(int sets, String volume);

  /// No description provided for @presetsTitle.
  ///
  /// In es, this message translates to:
  /// **'Rutinas preestablecidas'**
  String get presetsTitle;

  /// No description provided for @presetsMenuHint.
  ///
  /// In es, this message translates to:
  /// **'20 programas listos: gimnasio, calistenia, bandas, running, ciclismo y natación.'**
  String get presetsMenuHint;

  /// No description provided for @presetsHint.
  ///
  /// In es, this message translates to:
  /// **'Incluyen los ejercicios con sus series o tiempos base. Las repeticiones, el peso y el descanso los ajustas tú en cada rutina.'**
  String get presetsHint;

  /// No description provided for @presetsSets.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 serie} other{{count} series}}'**
  String presetsSets(int count);

  /// No description provided for @presetsAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar a mis rutinas'**
  String get presetsAdd;

  /// No description provided for @presetsAdded.
  ///
  /// In es, this message translates to:
  /// **'«{name}» quedó en tus rutinas.'**
  String presetsAdded(String name);

  /// No description provided for @presetsEmptyButton.
  ///
  /// In es, this message translates to:
  /// **'Ver rutinas preestablecidas'**
  String get presetsEmptyButton;

  /// No description provided for @areaBack.
  ///
  /// In es, this message translates to:
  /// **'Espalda'**
  String get areaBack;

  /// No description provided for @areaChest.
  ///
  /// In es, this message translates to:
  /// **'Pecho'**
  String get areaChest;

  /// No description provided for @areaCore.
  ///
  /// In es, this message translates to:
  /// **'Core'**
  String get areaCore;

  /// No description provided for @areaShoulders.
  ///
  /// In es, this message translates to:
  /// **'Hombros'**
  String get areaShoulders;

  /// No description provided for @areaArms.
  ///
  /// In es, this message translates to:
  /// **'Brazos'**
  String get areaArms;

  /// No description provided for @areaLegs.
  ///
  /// In es, this message translates to:
  /// **'Piernas'**
  String get areaLegs;

  /// No description provided for @periodLastWeek.
  ///
  /// In es, this message translates to:
  /// **'Última semana'**
  String get periodLastWeek;

  /// No description provided for @periodLast15.
  ///
  /// In es, this message translates to:
  /// **'Últimos 15 días'**
  String get periodLast15;

  /// No description provided for @periodLastMonth.
  ///
  /// In es, this message translates to:
  /// **'Último mes'**
  String get periodLastMonth;

  /// No description provided for @periodLast3m.
  ///
  /// In es, this message translates to:
  /// **'Últimos 3 meses'**
  String get periodLast3m;

  /// No description provided for @periodLast6m.
  ///
  /// In es, this message translates to:
  /// **'Últimos 6 meses'**
  String get periodLast6m;

  /// No description provided for @periodLastYear.
  ///
  /// In es, this message translates to:
  /// **'Último año'**
  String get periodLastYear;

  /// No description provided for @periodCurrent.
  ///
  /// In es, this message translates to:
  /// **'Actual'**
  String get periodCurrent;

  /// No description provided for @periodPrevious.
  ///
  /// In es, this message translates to:
  /// **'Anterior'**
  String get periodPrevious;

  /// No description provided for @periodWorkouts.
  ///
  /// In es, this message translates to:
  /// **'Entrenamientos'**
  String get periodWorkouts;

  /// No description provided for @periodDuration.
  ///
  /// In es, this message translates to:
  /// **'Duración'**
  String get periodDuration;

  /// No description provided for @periodSets.
  ///
  /// In es, this message translates to:
  /// **'Series'**
  String get periodSets;

  /// No description provided for @periodBest.
  ///
  /// In es, this message translates to:
  /// **'Mejor {metric}'**
  String periodBest(String metric);

  /// No description provided for @periodTitle.
  ///
  /// In es, this message translates to:
  /// **'Este período frente al anterior'**
  String get periodTitle;

  /// No description provided for @workoutInProgress.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento en curso'**
  String get workoutInProgress;

  /// No description provided for @workoutOpen.
  ///
  /// In es, this message translates to:
  /// **'Abrir'**
  String get workoutOpen;

  /// No description provided for @workoutClear.
  ///
  /// In es, this message translates to:
  /// **'Limpiar'**
  String get workoutClear;

  /// No description provided for @workoutCleared.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones borradas'**
  String get workoutCleared;

  /// No description provided for @undo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get undo;

  /// No description provided for @routineEmptyCannotStart.
  ///
  /// In es, this message translates to:
  /// **'Esta rutina no tiene ejercicios. Agrega al menos uno para poder empezarla.'**
  String get routineEmptyCannotStart;

  /// No description provided for @routineAddExercises.
  ///
  /// In es, this message translates to:
  /// **'Agregar ejercicios'**
  String get routineAddExercises;

  /// No description provided for @homeTipTitle.
  ///
  /// In es, this message translates to:
  /// **'Consejo'**
  String get homeTipTitle;

  /// No description provided for @homeTipNext.
  ///
  /// In es, this message translates to:
  /// **'Otro consejo'**
  String get homeTipNext;

  /// No description provided for @disciplineSwimming.
  ///
  /// In es, this message translates to:
  /// **'Natación'**
  String get disciplineSwimming;

  /// No description provided for @measureSwim.
  ///
  /// In es, this message translates to:
  /// **'Natación (repeticiones × distancia)'**
  String get measureSwim;

  /// No description provided for @swimBlockWarmup.
  ///
  /// In es, this message translates to:
  /// **'Calentamiento'**
  String get swimBlockWarmup;

  /// No description provided for @swimBlockDrill.
  ///
  /// In es, this message translates to:
  /// **'Técnica'**
  String get swimBlockDrill;

  /// No description provided for @swimBlockKick.
  ///
  /// In es, this message translates to:
  /// **'Patada'**
  String get swimBlockKick;

  /// No description provided for @swimBlockPull.
  ///
  /// In es, this message translates to:
  /// **'Tracción'**
  String get swimBlockPull;

  /// No description provided for @swimBlockMain.
  ///
  /// In es, this message translates to:
  /// **'Principal'**
  String get swimBlockMain;

  /// No description provided for @swimBlockCooldown.
  ///
  /// In es, this message translates to:
  /// **'Vuelta a la calma'**
  String get swimBlockCooldown;

  /// No description provided for @swimBlock.
  ///
  /// In es, this message translates to:
  /// **'Bloque'**
  String get swimBlock;

  /// No description provided for @swimReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones'**
  String get swimReps;

  /// No description provided for @swimDistance.
  ///
  /// In es, this message translates to:
  /// **'Distancia de cada una'**
  String get swimDistance;

  /// No description provided for @swimSendOff.
  ///
  /// In es, this message translates to:
  /// **'Salida cada'**
  String get swimSendOff;

  /// No description provided for @swimRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso'**
  String get swimRest;

  /// No description provided for @swimTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo promedio por repetición'**
  String get swimTime;

  /// No description provided for @swimTimeHint.
  ///
  /// In es, this message translates to:
  /// **'m:ss'**
  String get swimTimeHint;

  /// No description provided for @swimSetTitle.
  ///
  /// In es, this message translates to:
  /// **'{reps} × {distance}'**
  String swimSetTitle(int reps, String distance);

  /// No description provided for @swimSendOffShort.
  ///
  /// In es, this message translates to:
  /// **'Salida {time}'**
  String swimSendOffShort(String time);

  /// No description provided for @swimRestShort.
  ///
  /// In es, this message translates to:
  /// **'Descanso {time}'**
  String swimRestShort(String time);

  /// No description provided for @swimTimeShort.
  ///
  /// In es, this message translates to:
  /// **'Tiempo {time}'**
  String swimTimeShort(String time);

  /// No description provided for @swimTotals.
  ///
  /// In es, this message translates to:
  /// **'Total {distance} · {lengths} largos'**
  String swimTotals(String distance, String lengths);

  /// No description provided for @swimPaceAvg.
  ///
  /// In es, this message translates to:
  /// **'Ritmo medio {pace}'**
  String swimPaceAvg(String pace);

  /// No description provided for @swimEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Serie de natación'**
  String get swimEditTitle;

  /// No description provided for @swimAddSet.
  ///
  /// In es, this message translates to:
  /// **'Agregar serie'**
  String get swimAddSet;

  /// No description provided for @swimSendOffOrRest.
  ///
  /// In es, this message translates to:
  /// **'Usa salida cada (intervalo fijo) o descanso entre repeticiones.'**
  String get swimSendOffOrRest;

  /// No description provided for @settingsPool.
  ///
  /// In es, this message translates to:
  /// **'Piscina'**
  String get settingsPool;

  /// No description provided for @settingsPoolHint.
  ///
  /// In es, this message translates to:
  /// **'Para natación: distancias y ritmo por 100.'**
  String get settingsPoolHint;

  /// No description provided for @poolUnitM.
  ///
  /// In es, this message translates to:
  /// **'Metros'**
  String get poolUnitM;

  /// No description provided for @poolUnitYd.
  ///
  /// In es, this message translates to:
  /// **'Yardas'**
  String get poolUnitYd;

  /// No description provided for @poolLength.
  ///
  /// In es, this message translates to:
  /// **'Largo de la piscina'**
  String get poolLength;

  /// No description provided for @metricSwimDistance.
  ///
  /// In es, this message translates to:
  /// **'Distancia'**
  String get metricSwimDistance;

  /// No description provided for @metricSwimPace.
  ///
  /// In es, this message translates to:
  /// **'Ritmo /100'**
  String get metricSwimPace;

  /// No description provided for @cssTitle.
  ///
  /// In es, this message translates to:
  /// **'Velocidad crítica de nado (CSS)'**
  String get cssTitle;

  /// No description provided for @cssSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tu ritmo umbral por 100 a partir de un test de 400 y 200'**
  String get cssSubtitle;

  /// No description provided for @cssIntro.
  ///
  /// In es, this message translates to:
  /// **'Calienta bien y nada 400 al máximo; descansa de 5 a 10 minutos y nada 200 al máximo. Escribe los dos tiempos.'**
  String get cssIntro;

  /// No description provided for @css400.
  ///
  /// In es, this message translates to:
  /// **'Tiempo en 400'**
  String get css400;

  /// No description provided for @css200.
  ///
  /// In es, this message translates to:
  /// **'Tiempo en 200'**
  String get css200;

  /// No description provided for @cssResult.
  ///
  /// In es, this message translates to:
  /// **'Tu CSS'**
  String get cssResult;

  /// No description provided for @cssZones.
  ///
  /// In es, this message translates to:
  /// **'Ritmos de entrenamiento por 100'**
  String get cssZones;

  /// No description provided for @cssZoneEasy.
  ///
  /// In es, this message translates to:
  /// **'Suave / técnica'**
  String get cssZoneEasy;

  /// No description provided for @cssZoneEndurance.
  ///
  /// In es, this message translates to:
  /// **'Resistencia'**
  String get cssZoneEndurance;

  /// No description provided for @cssZoneThreshold.
  ///
  /// In es, this message translates to:
  /// **'Umbral (CSS)'**
  String get cssZoneThreshold;

  /// No description provided for @cssZoneVo2.
  ///
  /// In es, this message translates to:
  /// **'VO₂ máx / velocidad'**
  String get cssZoneVo2;

  /// No description provided for @cssSendOff.
  ///
  /// In es, this message translates to:
  /// **'Salida sugerida para 100 a ritmo CSS: {time}'**
  String cssSendOff(String time);

  /// No description provided for @cssInvalid.
  ///
  /// In es, this message translates to:
  /// **'El tiempo de 400 debe ser mayor que el de 200.'**
  String get cssInvalid;

  /// No description provided for @cssShortTitle.
  ///
  /// In es, this message translates to:
  /// **'Natación · CSS'**
  String get cssShortTitle;

  /// No description provided for @workoutCountMenu.
  ///
  /// In es, this message translates to:
  /// **'Opciones de repeticiones'**
  String get workoutCountMenu;

  /// No description provided for @workoutResetCounts.
  ///
  /// In es, this message translates to:
  /// **'Restablecer'**
  String get workoutResetCounts;

  /// No description provided for @workoutCountsReset.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones restablecidas'**
  String get workoutCountsReset;

  /// No description provided for @routineDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{name}»?'**
  String routineDeleteTitle(String name);

  /// No description provided for @routineDeleteWarning.
  ///
  /// In es, this message translates to:
  /// **'La rutina se borra para siempre, con sus ejercicios y su día en el plan semanal. No se puede deshacer.'**
  String get routineDeleteWarning;

  /// No description provided for @routineDeleteHistory.
  ///
  /// In es, this message translates to:
  /// **'Tiene {count, plural, =1{1 entrenamiento} other{{count} entrenamientos}} en el historial. Si no los borras, quedan como entrenamiento libre.'**
  String routineDeleteHistory(int count);

  /// No description provided for @routineDeleteHistoryToo.
  ///
  /// In es, this message translates to:
  /// **'Borrar también {count, plural, =1{ese entrenamiento} other{esos {count} entrenamientos}} (se pierde ese historial)'**
  String routineDeleteHistoryToo(int count);

  /// No description provided for @routineDeleteArchiveHint.
  ///
  /// In es, this message translates to:
  /// **'Si solo quieres quitarla de la lista sin perder nada, usa Archivar.'**
  String get routineDeleteArchiveHint;

  /// No description provided for @bodyCompositionTitle.
  ///
  /// In es, this message translates to:
  /// **'Composición corporal (opcional)'**
  String get bodyCompositionTitle;

  /// No description provided for @bodyCompositionHint.
  ///
  /// In es, this message translates to:
  /// **'El peso solo no dice si subiste músculo o grasa. Si tu báscula o tu examen te dan estos datos, regístralos con el mismo pesaje.'**
  String get bodyCompositionHint;

  /// No description provided for @bodyMuscleField.
  ///
  /// In es, this message translates to:
  /// **'Masa muscular ({unit})'**
  String bodyMuscleField(String unit);

  /// No description provided for @bodyFatField.
  ///
  /// In es, this message translates to:
  /// **'Grasa corporal (%)'**
  String get bodyFatField;

  /// No description provided for @bodySkeletalField.
  ///
  /// In es, this message translates to:
  /// **'Masa esquelética ({unit})'**
  String bodySkeletalField(String unit);

  /// No description provided for @bodyMassTooHigh.
  ///
  /// In es, this message translates to:
  /// **'No puede ser mayor que el peso total'**
  String get bodyMassTooHigh;

  /// No description provided for @bodyMuscle.
  ///
  /// In es, this message translates to:
  /// **'Masa muscular'**
  String get bodyMuscle;

  /// No description provided for @bodyFat.
  ///
  /// In es, this message translates to:
  /// **'Grasa corporal'**
  String get bodyFat;

  /// No description provided for @bodySkeletal.
  ///
  /// In es, this message translates to:
  /// **'Masa esquelética'**
  String get bodySkeletal;

  /// No description provided for @weightUnitMenu.
  ///
  /// In es, this message translates to:
  /// **'Unidad de peso de este ejercicio'**
  String get weightUnitMenu;

  /// No description provided for @weightUnitUse.
  ///
  /// In es, this message translates to:
  /// **'Anotar en {unit}'**
  String weightUnitUse(String unit);

  /// No description provided for @weightUnitFix.
  ///
  /// In es, this message translates to:
  /// **'Lo escrito estaba en {unit}'**
  String weightUnitFix(String unit);

  /// No description provided for @weightUnitFixed.
  ///
  /// In es, this message translates to:
  /// **'Pesos corregidos: ahora en {unit}'**
  String weightUnitFixed(String unit);

  /// No description provided for @restStartButton.
  ///
  /// In es, this message translates to:
  /// **'Empezar descanso'**
  String get restStartButton;

  /// No description provided for @bodyAssessmentTitle.
  ///
  /// In es, this message translates to:
  /// **'Evaluación'**
  String get bodyAssessmentTitle;

  /// No description provided for @bodyBmi.
  ///
  /// In es, this message translates to:
  /// **'Índice de masa corporal (IMC)'**
  String get bodyBmi;

  /// No description provided for @bodyFfmi.
  ///
  /// In es, this message translates to:
  /// **'Índice de masa libre de grasa'**
  String get bodyFfmi;

  /// No description provided for @bodyBmiLevel.
  ///
  /// In es, this message translates to:
  /// **'{level, select, low{Bajo} normal{Normal} high{Sobrepeso} other{Obesidad}}'**
  String bodyBmiLevel(String level);

  /// No description provided for @bodyLevel.
  ///
  /// In es, this message translates to:
  /// **'{level, select, low{Bajo} normal{Normal} high{Alto} veryHigh{Muy alto} other{Excelente}}'**
  String bodyLevel(String level);

  /// No description provided for @bodyChangeSince.
  ///
  /// In es, this message translates to:
  /// **'Desde el {date}: masa sin grasa {lean} · grasa {fat}'**
  String bodyChangeSince(String date, String lean, String fat);

  /// No description provided for @bodyAssessmentNeedsFat.
  ///
  /// In es, this message translates to:
  /// **'Registra la grasa corporal para saber si lo que cambia es músculo o grasa.'**
  String get bodyAssessmentNeedsFat;

  /// No description provided for @bodyAssessmentNeedsProfile.
  ///
  /// In es, this message translates to:
  /// **'Completa tu fecha de nacimiento, sexo y estatura en el perfil para ver la evaluación completa.'**
  String get bodyAssessmentNeedsProfile;

  /// No description provided for @bodyAssessmentOpenProfile.
  ///
  /// In es, this message translates to:
  /// **'Abrir perfil'**
  String get bodyAssessmentOpenProfile;

  /// No description provided for @bodyAssessmentNote.
  ///
  /// In es, this message translates to:
  /// **'El IMC no distingue músculo de grasa. El índice de masa libre de grasa (peso sin grasa ÷ estatura²) muestra cuánto músculo tienes para tu estatura. Rangos: IMC de la OMS, grasa por sexo y edad (Gallagher, 2000) y masa libre de grasa normal según Kyle y Schutz (2003). Es una guía, no un diagnóstico.'**
  String get bodyAssessmentNote;

  /// No description provided for @nutriTitle.
  ///
  /// In es, this message translates to:
  /// **'Calculadora nutricional'**
  String get nutriTitle;

  /// No description provided for @nutriHint.
  ///
  /// In es, this message translates to:
  /// **'592 alimentos: porciones, plato, vitaminas y plato saludable'**
  String get nutriHint;

  /// No description provided for @nutriSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar alimento'**
  String get nutriSearch;

  /// No description provided for @nutriGroup.
  ///
  /// In es, this message translates to:
  /// **'Grupo'**
  String get nutriGroup;

  /// No description provided for @nutriAllGroups.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get nutriAllGroups;

  /// No description provided for @nutriResults.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 alimento} other{{count} alimentos}}'**
  String nutriResults(int count);

  /// No description provided for @nutriNoResults.
  ///
  /// In es, this message translates to:
  /// **'Ningún alimento coincide con la búsqueda.'**
  String get nutriNoResults;

  /// No description provided for @nutriPer100.
  ///
  /// In es, this message translates to:
  /// **'{kcal} kcal/100 g'**
  String nutriPer100(String kcal);

  /// No description provided for @nutriChoose.
  ///
  /// In es, this message translates to:
  /// **'Elige un alimento de la lista.'**
  String get nutriChoose;

  /// No description provided for @nutriQty.
  ///
  /// In es, this message translates to:
  /// **'Cantidad'**
  String get nutriQty;

  /// No description provided for @nutriMeasure.
  ///
  /// In es, this message translates to:
  /// **'Medida'**
  String get nutriMeasure;

  /// No description provided for @nutriTypeNumber.
  ///
  /// In es, this message translates to:
  /// **'Escribe un número.'**
  String get nutriTypeNumber;

  /// No description provided for @nutriGramsMl.
  ///
  /// In es, this message translates to:
  /// **'= {grams} g · {ml} ml'**
  String nutriGramsMl(String grams, String ml);

  /// No description provided for @nutriGrams.
  ///
  /// In es, this message translates to:
  /// **'= {grams} g'**
  String nutriGrams(String grams);

  /// No description provided for @nutriMacros.
  ///
  /// In es, this message translates to:
  /// **'{kcal} kcal · Proteína {protein} g · Grasa {fat} g · Carbohidratos {carbs} g · Fibra {fiber} g'**
  String nutriMacros(
    String kcal,
    String protein,
    String fat,
    String carbs,
    String fiber,
  );

  /// No description provided for @nutriTotal.
  ///
  /// In es, this message translates to:
  /// **'Total: {line}'**
  String nutriTotal(String line);

  /// No description provided for @nutriSplit.
  ///
  /// In es, this message translates to:
  /// **'Calorías de: proteína {protein} % · grasa {fat} % · carbohidratos {carbs} %'**
  String nutriSplit(String protein, String fat, String carbs);

  /// No description provided for @nutriAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar al plato'**
  String get nutriAdd;

  /// No description provided for @nutriAdded.
  ///
  /// In es, this message translates to:
  /// **'{food}: agregado al plato'**
  String nutriAdded(String food);

  /// No description provided for @nutriSource.
  ///
  /// In es, this message translates to:
  /// **'Fuente: USDA FoodData Central'**
  String get nutriSource;

  /// No description provided for @nutriSourceRecord.
  ///
  /// In es, this message translates to:
  /// **'USDA FoodData Central · registro {id}'**
  String nutriSourceRecord(int id);

  /// No description provided for @nutriSourceCopied.
  ///
  /// In es, this message translates to:
  /// **'Enlace al registro del USDA copiado'**
  String get nutriSourceCopied;

  /// No description provided for @nutriPlate.
  ///
  /// In es, this message translates to:
  /// **'Plato'**
  String get nutriPlate;

  /// No description provided for @nutriClear.
  ///
  /// In es, this message translates to:
  /// **'Vaciar'**
  String get nutriClear;

  /// No description provided for @nutriEmpty.
  ///
  /// In es, this message translates to:
  /// **'El plato está vacío: elige un alimento y pulsa Agregar al plato.'**
  String get nutriEmpty;

  /// No description provided for @nutriItem.
  ///
  /// In es, this message translates to:
  /// **'{qty} × {measure} · {grams} g · {kcal} kcal'**
  String nutriItem(String qty, String measure, String grams, String kcal);

  /// No description provided for @nutriGoal.
  ///
  /// In es, this message translates to:
  /// **'Este plato cubre el {kcalPct} % de tu meta de {kcal} kcal y el {proteinPct} % de tus {protein} g de proteína.'**
  String nutriGoal(
    String kcalPct,
    String kcal,
    String proteinPct,
    String protein,
  );

  /// No description provided for @nutriGoalMissing.
  ///
  /// In es, this message translates to:
  /// **'Completa Calorías y proteína para ver cuánto de tu meta del día cubre este plato.'**
  String get nutriGoalMissing;

  /// No description provided for @nutriMicros.
  ///
  /// In es, this message translates to:
  /// **'Vitaminas y minerales'**
  String get nutriMicros;

  /// No description provided for @nutriMinerals.
  ///
  /// In es, this message translates to:
  /// **'Minerales'**
  String get nutriMinerals;

  /// No description provided for @nutriVitamins.
  ///
  /// In es, this message translates to:
  /// **'Vitaminas'**
  String get nutriVitamins;

  /// No description provided for @nutriAmount.
  ///
  /// In es, this message translates to:
  /// **'Cantidad'**
  String get nutriAmount;

  /// No description provided for @nutriDaily.
  ///
  /// In es, this message translates to:
  /// **'% del día'**
  String get nutriDaily;

  /// No description provided for @nutriMicroNote.
  ///
  /// In es, this message translates to:
  /// **'«—»: el USDA no tiene el dato (no significa cero). «≥»: a algún alimento del plato le falta el dato, así que la suma es un mínimo. % del día: valor diario de las etiquetas de la FDA para adultos; el del sodio es un límite que no conviene pasar. Fuente: USDA FoodData Central. No sustituye la indicación de un médico o nutricionista.'**
  String get nutriMicroNote;

  /// No description provided for @nutriHealthyPlate.
  ///
  /// In es, this message translates to:
  /// **'Plato saludable'**
  String get nutriHealthyPlate;

  /// No description provided for @nutriModelMinsa.
  ///
  /// In es, this message translates to:
  /// **'Minsa (Perú)'**
  String get nutriModelMinsa;

  /// No description provided for @nutriModelHarvard.
  ///
  /// In es, this message translates to:
  /// **'Harvard y Canadá'**
  String get nutriModelHarvard;

  /// No description provided for @nutriModelMinsaHint.
  ///
  /// In es, this message translates to:
  /// **'La mitad de verduras, un cuarto de proteínas y un cuarto de carbohidratos. La fruta y los frutos secos van fuera del plato; las legumbres cuentan como carbohidrato.'**
  String get nutriModelMinsaHint;

  /// No description provided for @nutriModelHarvardHint.
  ///
  /// In es, this message translates to:
  /// **'La mitad de verduras, un cuarto de proteínas y un cuarto de carbohidratos. La fruta va con las verduras; las legumbres y los frutos secos, con las proteínas.'**
  String get nutriModelHarvardHint;

  /// No description provided for @nutriPlateCheckEmpty.
  ///
  /// In es, this message translates to:
  /// **'Agrega alimentos al plato para compararlo con el plato saludable: la mitad de verduras, un cuarto de proteínas y un cuarto de carbohidratos.'**
  String get nutriPlateCheckEmpty;

  /// No description provided for @nutriPartVegetables.
  ///
  /// In es, this message translates to:
  /// **'Verduras'**
  String get nutriPartVegetables;

  /// No description provided for @nutriPartProteins.
  ///
  /// In es, this message translates to:
  /// **'Proteínas'**
  String get nutriPartProteins;

  /// No description provided for @nutriPartCarbs.
  ///
  /// In es, this message translates to:
  /// **'Carbohidratos'**
  String get nutriPartCarbs;

  /// No description provided for @nutriChartHint.
  ///
  /// In es, this message translates to:
  /// **'Anillo: la meta · Centro: tu plato'**
  String get nutriChartHint;

  /// No description provided for @unitM.
  ///
  /// In es, this message translates to:
  /// **'Metros'**
  String get unitM;

  /// No description provided for @restAfterSet.
  ///
  /// In es, this message translates to:
  /// **'Comenzar al finalizar la serie'**
  String get restAfterSet;

  /// No description provided for @restAfterSetHint.
  ///
  /// In es, this message translates to:
  /// **'El descanso empieza solo cada vez que marcas una serie como hecha, en este entrenamiento.'**
  String get restAfterSetHint;

  /// No description provided for @restApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get restApply;

  /// No description provided for @restAutoSet.
  ///
  /// In es, this message translates to:
  /// **'Descanso automático: {time} al marcar cada serie'**
  String restAutoSet(String time);

  /// No description provided for @summaryTitle.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get summaryTitle;

  /// No description provided for @summaryDone.
  ///
  /// In es, this message translates to:
  /// **'¡Entrenamiento terminado!'**
  String get summaryDone;

  /// No description provided for @summaryDuration.
  ///
  /// In es, this message translates to:
  /// **'Tiempo total'**
  String get summaryDuration;

  /// No description provided for @summarySetsLabel.
  ///
  /// In es, this message translates to:
  /// **'Series'**
  String get summarySetsLabel;

  /// No description provided for @summaryVolumeLabel.
  ///
  /// In es, this message translates to:
  /// **'Volumen total'**
  String get summaryVolumeLabel;

  /// No description provided for @summaryImprovements.
  ///
  /// In es, this message translates to:
  /// **'Mejoras frente a la vez anterior'**
  String get summaryImprovements;

  /// No description provided for @summaryNoImprovements.
  ///
  /// In es, this message translates to:
  /// **'Esta vez no superaste tu marca anterior en ningún ejercicio. ¡La constancia también cuenta!'**
  String get summaryNoImprovements;

  /// No description provided for @summaryImprovementLine.
  ///
  /// In es, this message translates to:
  /// **'{metric}: {before} → {after}'**
  String summaryImprovementLine(String metric, String before, String after);

  /// No description provided for @summaryRecord.
  ///
  /// In es, this message translates to:
  /// **'Récord'**
  String get summaryRecord;

  /// No description provided for @summaryClose.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get summaryClose;

  /// No description provided for @scheduleRestDay.
  ///
  /// In es, this message translates to:
  /// **'Descanso'**
  String get scheduleRestDay;

  /// No description provided for @homeRestDay.
  ///
  /// In es, this message translates to:
  /// **'Hoy es día de descanso'**
  String get homeRestDay;

  /// No description provided for @calendarTitle.
  ///
  /// In es, this message translates to:
  /// **'Calendario de entrenamientos'**
  String get calendarTitle;

  /// No description provided for @calendarPrev.
  ///
  /// In es, this message translates to:
  /// **'Mes anterior'**
  String get calendarPrev;

  /// No description provided for @calendarNext.
  ///
  /// In es, this message translates to:
  /// **'Mes siguiente'**
  String get calendarNext;

  /// No description provided for @calendarMonthCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin entrenamientos este mes} =1{1 entrenamiento este mes} other{{count} entrenamientos este mes}}'**
  String calendarMonthCount(int count);

  /// No description provided for @calendarMonthList.
  ///
  /// In es, this message translates to:
  /// **'Entrenamientos del mes'**
  String get calendarMonthList;

  /// No description provided for @calendarNothing.
  ///
  /// In es, this message translates to:
  /// **'No hay entrenamientos.'**
  String get calendarNothing;

  /// No description provided for @calendarRestDay.
  ///
  /// In es, this message translates to:
  /// **'Día de descanso.'**
  String get calendarRestDay;

  /// No description provided for @workoutNoTime.
  ///
  /// In es, this message translates to:
  /// **'Sin tiempo'**
  String get workoutNoTime;

  /// No description provided for @workoutTimeOptional.
  ///
  /// In es, this message translates to:
  /// **'Tiempo (mm:ss, opcional)'**
  String get workoutTimeOptional;

  /// No description provided for @workoutTimeOptionalHint.
  ///
  /// In es, this message translates to:
  /// **'Si no lo sabes, déjalo vacío: al terminar lo confirmas.'**
  String get workoutTimeOptionalHint;

  /// No description provided for @routeConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'Confirma tu recorrido'**
  String get routeConfirmTitle;

  /// No description provided for @routeConfirmHint.
  ///
  /// In es, this message translates to:
  /// **'Ajusta el tiempo real si terminaste antes de pulsar Terminar.'**
  String get routeConfirmHint;

  /// No description provided for @summaryCardioTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo del recorrido'**
  String get summaryCardioTime;

  /// No description provided for @summaryDistance.
  ///
  /// In es, this message translates to:
  /// **'Distancia'**
  String get summaryDistance;

  /// No description provided for @summarySpeed.
  ///
  /// In es, this message translates to:
  /// **'Velocidad promedio'**
  String get summarySpeed;

  /// No description provided for @summarySwimTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo nadando'**
  String get summarySwimTime;

  /// No description provided for @reportByMuscle.
  ///
  /// In es, this message translates to:
  /// **'Ejercicios por grupo muscular'**
  String get reportByMuscle;

  /// No description provided for @reportTotalReps.
  ///
  /// In es, this message translates to:
  /// **'Reps totales'**
  String get reportTotalReps;

  /// No description provided for @reportMaxWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso máx.'**
  String get reportMaxWeight;

  /// No description provided for @reportMaxReps.
  ///
  /// In es, this message translates to:
  /// **'Rep. máx.'**
  String get reportMaxReps;

  /// No description provided for @reportOtherMuscles.
  ///
  /// In es, this message translates to:
  /// **'Otros'**
  String get reportOtherMuscles;

  /// No description provided for @reportDistances.
  ///
  /// In es, this message translates to:
  /// **'Recorridos'**
  String get reportDistances;

  /// No description provided for @reportDetailTitle.
  ///
  /// In es, this message translates to:
  /// **'Detalle del entrenamiento'**
  String get reportDetailTitle;

  /// No description provided for @reportSet.
  ///
  /// In es, this message translates to:
  /// **'Serie'**
  String get reportSet;

  /// No description provided for @reportWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get reportWeight;

  /// No description provided for @reportRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso'**
  String get reportRest;

  /// No description provided for @reportWarmup.
  ///
  /// In es, this message translates to:
  /// **'calent.'**
  String get reportWarmup;

  /// No description provided for @reportFailure.
  ///
  /// In es, this message translates to:
  /// **'fallo'**
  String get reportFailure;

  /// No description provided for @reportSegment.
  ///
  /// In es, this message translates to:
  /// **'Tramo'**
  String get reportSegment;

  /// No description provided for @reportDetail.
  ///
  /// In es, this message translates to:
  /// **'Detalle'**
  String get reportDetail;

  /// No description provided for @reportRoutine.
  ///
  /// In es, this message translates to:
  /// **'Rutina'**
  String get reportRoutine;

  /// No description provided for @reportAllRoutines.
  ///
  /// In es, this message translates to:
  /// **'Todas las rutinas'**
  String get reportAllRoutines;

  /// No description provided for @reportCustomize.
  ///
  /// In es, this message translates to:
  /// **'Personalizar informe'**
  String get reportCustomize;

  /// No description provided for @reportCustomizeTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Qué incluir en el informe?'**
  String get reportCustomizeTitle;

  /// No description provided for @reportOptByMuscle.
  ///
  /// In es, this message translates to:
  /// **'Ejercicios por grupo muscular'**
  String get reportOptByMuscle;

  /// No description provided for @reportOptTotalReps.
  ///
  /// In es, this message translates to:
  /// **'Total de repeticiones por ejercicio'**
  String get reportOptTotalReps;

  /// No description provided for @reportOptMaxWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso máximo por ejercicio'**
  String get reportOptMaxWeight;

  /// No description provided for @reportOptMaxReps.
  ///
  /// In es, this message translates to:
  /// **'Repetición máxima por ejercicio'**
  String get reportOptMaxReps;

  /// No description provided for @reportOptDistances.
  ///
  /// In es, this message translates to:
  /// **'Recorridos (running, ciclismo, natación)'**
  String get reportOptDistances;

  /// No description provided for @reportOptRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso real entre series (en el detalle)'**
  String get reportOptRest;

  /// No description provided for @reportOptRestHint.
  ///
  /// In es, this message translates to:
  /// **'Tiempo entre una serie marcada y la siguiente.'**
  String get reportOptRestHint;

  /// No description provided for @reportDay.
  ///
  /// In es, this message translates to:
  /// **'Elegir día'**
  String get reportDay;

  /// No description provided for @reportCycle.
  ///
  /// In es, this message translates to:
  /// **'Ciclo de división'**
  String get reportCycle;

  /// No description provided for @reportCycleOf.
  ///
  /// In es, this message translates to:
  /// **'Ciclo {split}'**
  String reportCycleOf(String split);

  /// No description provided for @reportCycleNone.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay entrenamientos de esa división.'**
  String get reportCycleNone;

  /// No description provided for @reportCycleChoose.
  ///
  /// In es, this message translates to:
  /// **'Elige una división'**
  String get reportCycleChoose;

  /// No description provided for @nutriSaveTitle.
  ///
  /// In es, this message translates to:
  /// **'Guardar plato'**
  String get nutriSaveTitle;

  /// No description provided for @nutriSaveName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del plato'**
  String get nutriSaveName;

  /// No description provided for @nutriSaveNameMissing.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre.'**
  String get nutriSaveNameMissing;

  /// No description provided for @nutriMealTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo de comida'**
  String get nutriMealTime;

  /// No description provided for @nutriSaved.
  ///
  /// In es, this message translates to:
  /// **'Plato «{name}» guardado'**
  String nutriSaved(String name);

  /// No description provided for @nutriMyPlates.
  ///
  /// In es, this message translates to:
  /// **'Mis platos'**
  String get nutriMyPlates;

  /// No description provided for @nutriNoSaved.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes platos guardados. Arma un plato y toca Guardar plato.'**
  String get nutriNoSaved;

  /// No description provided for @nutriProteinShort.
  ///
  /// In es, this message translates to:
  /// **'proteína'**
  String get nutriProteinShort;

  /// No description provided for @mealBreakfast.
  ///
  /// In es, this message translates to:
  /// **'Desayuno'**
  String get mealBreakfast;

  /// No description provided for @mealMidMorning.
  ///
  /// In es, this message translates to:
  /// **'Media mañana'**
  String get mealMidMorning;

  /// No description provided for @mealBrunch.
  ///
  /// In es, this message translates to:
  /// **'Brunch'**
  String get mealBrunch;

  /// No description provided for @mealLunch.
  ///
  /// In es, this message translates to:
  /// **'Almuerzo'**
  String get mealLunch;

  /// No description provided for @mealAfternoon.
  ///
  /// In es, this message translates to:
  /// **'Media tarde'**
  String get mealAfternoon;

  /// No description provided for @mealDinner.
  ///
  /// In es, this message translates to:
  /// **'Cena'**
  String get mealDinner;

  /// No description provided for @reportDayName.
  ///
  /// In es, this message translates to:
  /// **'Día'**
  String get reportDayName;

  /// No description provided for @reportPeriod.
  ///
  /// In es, this message translates to:
  /// **'Período'**
  String get reportPeriod;

  /// No description provided for @reportDetailedOf.
  ///
  /// In es, this message translates to:
  /// **'Informe detallado · {period}'**
  String reportDetailedOf(String period);

  /// No description provided for @reportNoRoute.
  ///
  /// In es, this message translates to:
  /// **'Sin recorrido registrado'**
  String get reportNoRoute;

  /// No description provided for @reportSwimDistance.
  ///
  /// In es, this message translates to:
  /// **'Distancia nadada'**
  String get reportSwimDistance;

  /// No description provided for @reportSplit.
  ///
  /// In es, this message translates to:
  /// **'División: {split}'**
  String reportSplit(String split);

  /// No description provided for @rangeToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get rangeToday;

  /// No description provided for @reportOptGeneralSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen inicial general'**
  String get reportOptGeneralSummary;

  /// No description provided for @reportOptGeneralSummaryHint.
  ///
  /// In es, this message translates to:
  /// **'Sesiones, tiempo, volumen y series de todas las disciplinas'**
  String get reportOptGeneralSummaryHint;

  /// No description provided for @reportOptDistanceSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen inicial de recorridos'**
  String get reportOptDistanceSummary;

  /// No description provided for @reportOptDistanceSummaryHint.
  ///
  /// In es, this message translates to:
  /// **'Distancia, tiempo y velocidad promedio de running, ciclismo y natación'**
  String get reportOptDistanceSummaryHint;

  /// No description provided for @archivedTitle.
  ///
  /// In es, this message translates to:
  /// **'Archivados'**
  String get archivedTitle;

  /// No description provided for @archivedRestore.
  ///
  /// In es, this message translates to:
  /// **'Restaurar'**
  String get archivedRestore;

  /// No description provided for @archivedRestored.
  ///
  /// In es, this message translates to:
  /// **'«{name}» volvió a su lista.'**
  String archivedRestored(String name);

  /// No description provided for @archivedEmpty.
  ///
  /// In es, this message translates to:
  /// **'No tienes nada archivado.'**
  String get archivedEmpty;

  /// No description provided for @archivedSplits.
  ///
  /// In es, this message translates to:
  /// **'Divisiones'**
  String get archivedSplits;

  /// No description provided for @archivedSplitHint.
  ///
  /// In es, this message translates to:
  /// **'Vuelve sin rutinas: agrégalas al editarla.'**
  String get archivedSplitHint;

  /// No description provided for @welcomeSkip.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get welcomeSkip;

  /// No description provided for @welcomeNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get welcomeNext;

  /// No description provided for @welcomeDone.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get welcomeDone;

  /// No description provided for @settingsGuide.
  ///
  /// In es, this message translates to:
  /// **'Ver la guía de inicio'**
  String get settingsGuide;

  /// No description provided for @manualTitle.
  ///
  /// In es, this message translates to:
  /// **'Manual de uso'**
  String get manualTitle;

  /// No description provided for @manualSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar en el manual'**
  String get manualSearch;

  /// No description provided for @manualNoResults.
  ///
  /// In es, this message translates to:
  /// **'Nada coincide con la búsqueda.'**
  String get manualNoResults;

  /// No description provided for @manualZoom.
  ///
  /// In es, this message translates to:
  /// **'Ampliar'**
  String get manualZoom;

  /// No description provided for @welcomeLogTitle.
  ///
  /// In es, this message translates to:
  /// **'Registra'**
  String get welcomeLogTitle;

  /// No description provided for @welcomeLogBody.
  ///
  /// In es, this message translates to:
  /// **'Anota cada serie en segundos.'**
  String get welcomeLogBody;

  /// No description provided for @welcomeLogArt.
  ///
  /// In es, this message translates to:
  /// **'Una persona levanta una barra y su serie queda marcada.'**
  String get welcomeLogArt;

  /// No description provided for @welcomeImproveTitle.
  ///
  /// In es, this message translates to:
  /// **'Supérate'**
  String get welcomeImproveTitle;

  /// No description provided for @welcomeImproveBody.
  ///
  /// In es, this message translates to:
  /// **'Ves lo que hiciste la última vez y vas por más.'**
  String get welcomeImproveBody;

  /// No description provided for @welcomeImproveArt.
  ///
  /// In es, this message translates to:
  /// **'La misma persona levantó 40 kg la última vez y 42,5 kg hoy.'**
  String get welcomeImproveArt;

  /// No description provided for @welcomeDisciplinesTitle.
  ///
  /// In es, this message translates to:
  /// **'A tu manera'**
  String get welcomeDisciplinesTitle;

  /// No description provided for @welcomeDisciplinesBody.
  ///
  /// In es, this message translates to:
  /// **'Cada disciplina mide tu progreso a su modo.'**
  String get welcomeDisciplinesBody;

  /// No description provided for @welcomeDisciplinesArt.
  ///
  /// In es, this message translates to:
  /// **'Gimnasio, calistenia, running, ciclismo y natación, cada una con su medida.'**
  String get welcomeDisciplinesArt;

  /// No description provided for @welcomeProgressTitle.
  ///
  /// In es, this message translates to:
  /// **'Mira tu avance'**
  String get welcomeProgressTitle;

  /// No description provided for @welcomeProgressBody.
  ///
  /// In es, this message translates to:
  /// **'Récords, gráficas e informes de tu esfuerzo.'**
  String get welcomeProgressBody;

  /// No description provided for @welcomeProgressArt.
  ///
  /// In es, this message translates to:
  /// **'Una gráfica sube hasta un récord y una persona levanta un trofeo.'**
  String get welcomeProgressArt;

  /// No description provided for @welcomeLastTime.
  ///
  /// In es, this message translates to:
  /// **'Última vez'**
  String get welcomeLastTime;

  /// No description provided for @welcomeToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get welcomeToday;

  /// No description provided for @welcomeRecord.
  ///
  /// In es, this message translates to:
  /// **'Récord'**
  String get welcomeRecord;

  /// No description provided for @welcomeMeasureWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get welcomeMeasureWeight;

  /// No description provided for @welcomeMeasureReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones'**
  String get welcomeMeasureReps;

  /// No description provided for @welcomeMeasurePace.
  ///
  /// In es, this message translates to:
  /// **'Ritmo'**
  String get welcomeMeasurePace;

  /// No description provided for @welcomeMeasureDistance.
  ///
  /// In es, this message translates to:
  /// **'Distancia'**
  String get welcomeMeasureDistance;

  /// No description provided for @welcomeMeasureTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo'**
  String get welcomeMeasureTime;

  /// No description provided for @welcomeStartTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo quieres empezar?'**
  String get welcomeStartTitle;

  /// No description provided for @welcomeStartBody.
  ///
  /// In es, this message translates to:
  /// **'Puedes cambiarlo todo después en Ajustes.'**
  String get welcomeStartBody;

  /// No description provided for @welcomeStartProfile.
  ///
  /// In es, this message translates to:
  /// **'Crear mi perfil'**
  String get welcomeStartProfile;

  /// No description provided for @welcomeStartSkip.
  ///
  /// In es, this message translates to:
  /// **'Empezar sin perfil'**
  String get welcomeStartSkip;

  /// No description provided for @welcomeStartImport.
  ///
  /// In es, this message translates to:
  /// **'Ya tengo una copia de seguridad'**
  String get welcomeStartImport;

  /// No description provided for @welcomeProfileTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu perfil'**
  String get welcomeProfileTitle;

  /// No description provided for @welcomeProfileBody.
  ///
  /// In es, this message translates to:
  /// **'Lo justo para empezar. El resto lo completas cuando quieras.'**
  String get welcomeProfileBody;

  /// No description provided for @welcomeProfileDisciplines.
  ///
  /// In es, this message translates to:
  /// **'¿Qué entrenas?'**
  String get welcomeProfileDisciplines;

  /// No description provided for @welcomeProfileWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso corporal ({unit}, opcional)'**
  String welcomeProfileWeight(String unit);

  /// No description provided for @welcomeProfileSave.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get welcomeProfileSave;

  /// No description provided for @settingsTraining.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento'**
  String get settingsTraining;

  /// No description provided for @settingsProgression.
  ///
  /// In es, this message translates to:
  /// **'Sugerir progresión'**
  String get settingsProgression;

  /// No description provided for @settingsProgressionHint.
  ///
  /// In es, this message translates to:
  /// **'En cada ejercicio, qué intentar hoy según tus últimas veces. Tú decides si lo aplicas.'**
  String get settingsProgressionHint;

  /// No description provided for @settingsRir.
  ///
  /// In es, this message translates to:
  /// **'Anotar el esfuerzo (RIR)'**
  String get settingsRir;

  /// No description provided for @settingsRirHint.
  ///
  /// In es, this message translates to:
  /// **'Al marcar una serie, te pregunta cuántas repeticiones más habrías podido hacer.'**
  String get settingsRirHint;

  /// No description provided for @rirQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Cuántas más podías hacer?'**
  String get rirQuestion;

  /// No description provided for @rirValue.
  ///
  /// In es, this message translates to:
  /// **'RIR {n}'**
  String rirValue(String n);

  /// No description provided for @rirMenu.
  ///
  /// In es, this message translates to:
  /// **'Esfuerzo (RIR)'**
  String get rirMenu;

  /// No description provided for @hintApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get hintApply;

  /// No description provided for @hintApplied.
  ///
  /// In es, this message translates to:
  /// **'Sugerencia aplicada a las series sin marcar.'**
  String get hintApplied;

  /// No description provided for @hintGoal.
  ///
  /// In es, this message translates to:
  /// **'Hoy: {goal}'**
  String hintGoal(String goal);

  /// No description provided for @hintUp.
  ///
  /// In es, this message translates to:
  /// **'Hoy: sube a {goal}'**
  String hintUp(String goal);

  /// No description provided for @hintUpBand.
  ///
  /// In es, this message translates to:
  /// **'Hoy: banda más fuerte × {reps}'**
  String hintUpBand(int reps);

  /// No description provided for @hintUpEach.
  ///
  /// In es, this message translates to:
  /// **'Hoy: sube {weight} en cada serie'**
  String hintUpEach(String weight);

  /// No description provided for @hintDown.
  ///
  /// In es, this message translates to:
  /// **'Hoy: baja a {goal}'**
  String hintDown(String goal);

  /// No description provided for @hintDownEach.
  ///
  /// In es, this message translates to:
  /// **'Hoy: baja un 10 % en cada serie'**
  String get hintDownEach;

  /// No description provided for @hintRepEach.
  ///
  /// In es, this message translates to:
  /// **'Hoy: busca 1 repetición más por serie'**
  String get hintRepEach;

  /// No description provided for @hintHoldEach.
  ///
  /// In es, this message translates to:
  /// **'Hoy: busca 5 s más por serie'**
  String get hintHoldEach;

  /// No description provided for @hintCompleteSets.
  ///
  /// In es, this message translates to:
  /// **'Hoy: completa las {n} series'**
  String hintCompleteSets(int n);

  /// No description provided for @hintRepeat.
  ///
  /// In es, this message translates to:
  /// **'Hoy: repite lo de la última vez'**
  String get hintRepeat;

  /// No description provided for @hintTime.
  ///
  /// In es, this message translates to:
  /// **'{distance} en {time} o menos'**
  String hintTime(String distance, String time);

  /// No description provided for @hintWhyTop.
  ///
  /// In es, this message translates to:
  /// **'Llegaste a {n} repeticiones en todas las series.'**
  String hintWhyTop(int n);

  /// No description provided for @hintWhyTopBody.
  ///
  /// In es, this message translates to:
  /// **'Ya dominas {n} repeticiones: agrega lastre o pasa a una variante más difícil.'**
  String hintWhyTopBody(int n);

  /// No description provided for @hintWhyTopBand.
  ///
  /// In es, this message translates to:
  /// **'Ya dominas {n} repeticiones: pasa a una banda con más resistencia.'**
  String hintWhyTopBand(int n);

  /// No description provided for @toolConcepts.
  ///
  /// In es, this message translates to:
  /// **'Conceptos de entrenamiento'**
  String get toolConcepts;

  /// No description provided for @toolConceptsHint.
  ///
  /// In es, this message translates to:
  /// **'RIR, fallo, 1RM, sobrecarga, descarga y más, explicados claro'**
  String get toolConceptsHint;

  /// No description provided for @conceptsSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar concepto, sigla o tema (ej. RIR, deload, creatina)'**
  String get conceptsSearch;

  /// No description provided for @conceptsEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay conceptos que coincidan con tu búsqueda.'**
  String get conceptsEmpty;

  /// No description provided for @conceptsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 concepto} other{{count} conceptos}}'**
  String conceptsCount(int count);

  /// No description provided for @conceptsTopicAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get conceptsTopicAll;

  /// No description provided for @conceptsTopicStrength.
  ///
  /// In es, this message translates to:
  /// **'Fuerza y series'**
  String get conceptsTopicStrength;

  /// No description provided for @conceptsTopicProgression.
  ///
  /// In es, this message translates to:
  /// **'Progresión y descanso'**
  String get conceptsTopicProgression;

  /// No description provided for @conceptsTopicTimer.
  ///
  /// In es, this message translates to:
  /// **'Timer y cardio'**
  String get conceptsTopicTimer;

  /// No description provided for @conceptsTopicNutrition.
  ///
  /// In es, this message translates to:
  /// **'Cuerpo y nutrición'**
  String get conceptsTopicNutrition;

  /// No description provided for @conceptSummaryTitle.
  ///
  /// In es, this message translates to:
  /// **'En pocas palabras'**
  String get conceptSummaryTitle;

  /// No description provided for @conceptDetailTitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo funciona y puntos clave'**
  String get conceptDetailTitle;

  /// No description provided for @conceptExampleTitle.
  ///
  /// In es, this message translates to:
  /// **'Ejemplo práctico'**
  String get conceptExampleTitle;

  /// No description provided for @conceptInAppTitle.
  ///
  /// In es, this message translates to:
  /// **'En AvanzarFIT'**
  String get conceptInAppTitle;

  /// No description provided for @conceptRelatedTitle.
  ///
  /// In es, this message translates to:
  /// **'Conceptos relacionados'**
  String get conceptRelatedTitle;

  /// No description provided for @conceptDisclaimer.
  ///
  /// In es, this message translates to:
  /// **'Guía educativa general: no reemplaza la valoración individual de un entrenador, nutricionista, fisioterapeuta o médico.'**
  String get conceptDisclaimer;

  /// No description provided for @conceptOpenTool.
  ///
  /// In es, this message translates to:
  /// **'{target, select, oneRm{Abrir calculadora 1RM} creatine{Abrir calculadora de creatina} energy{Abrir calorías y proteína} nutrition{Abrir calculadora nutricional} bilbo{Abrir método Bilbo} css{Abrir ritmos de natación (CSS)} timer{Ir al Timer} body{Ir a Progreso → Cuerpo} measurements{Ir a Medidas corporales} goals{Ir a Metas} routines{Ir a Rutinas} other{Ir a Ajustes}}'**
  String conceptOpenTool(String target);

  /// No description provided for @hintWhyReserve.
  ///
  /// In es, this message translates to:
  /// **'Te sobraron 3 o más repeticiones en cada serie.'**
  String get hintWhyReserve;

  /// No description provided for @hintWhyBelow.
  ///
  /// In es, this message translates to:
  /// **'Cuando llegues a {n} en todas, subes de peso.'**
  String hintWhyBelow(int n);

  /// No description provided for @hintWhyBelowBody.
  ///
  /// In es, this message translates to:
  /// **'Tu próxima meta es {n} en todas las series.'**
  String hintWhyBelowBody(int n);

  /// No description provided for @hintRepBelow.
  ///
  /// In es, this message translates to:
  /// **'Hoy: 1 repetición más en las series por debajo de {n}'**
  String hintRepBelow(int n);

  /// No description provided for @hintRange.
  ///
  /// In es, this message translates to:
  /// **'Rango: {min} a {max}.'**
  String hintRange(int min, int max);

  /// No description provided for @hintWhyStalled.
  ///
  /// In es, this message translates to:
  /// **'Llevas 3 sesiones sin mejorar: baja un poco y vuelve a subir.'**
  String get hintWhyStalled;

  /// No description provided for @hintWhyFailure.
  ///
  /// In es, this message translates to:
  /// **'La última vez llegaste al fallo: afianza este peso antes de subir.'**
  String get hintWhyFailure;

  /// No description provided for @hintWhyLayoff.
  ///
  /// In es, this message translates to:
  /// **'Llevas {n} días sin hacerlo: retoma con calma.'**
  String hintWhyLayoff(int n);

  /// No description provided for @hintWhyMissing.
  ///
  /// In es, this message translates to:
  /// **'La última vez te faltaron series.'**
  String get hintWhyMissing;

  /// No description provided for @hintWhyHold.
  ///
  /// In es, this message translates to:
  /// **'Un poco más que la última vez.'**
  String get hintWhyHold;

  /// No description provided for @hintWhyDistance.
  ///
  /// In es, this message translates to:
  /// **'Un poco más lejos que la última vez.'**
  String get hintWhyDistance;

  /// No description provided for @hintWhyPace.
  ///
  /// In es, this message translates to:
  /// **'Ya cubres la distancia de tu rutina: ahora mejora el tiempo.'**
  String get hintWhyPace;

  /// No description provided for @hintWhyWeekly.
  ///
  /// In es, this message translates to:
  /// **'Ya subiste esta semana: deja que el cuerpo se adapte.'**
  String get hintWhyWeekly;

  /// No description provided for @hintWhySwimPace.
  ///
  /// In es, this message translates to:
  /// **'Un poco más rápido en cada repetición.'**
  String get hintWhySwimPace;

  /// No description provided for @hintWhySwimReps.
  ///
  /// In es, this message translates to:
  /// **'Una repetición más que la última vez.'**
  String get hintWhySwimReps;

  /// No description provided for @stepMenu.
  ///
  /// In es, this message translates to:
  /// **'Sugerencia de progresión…'**
  String get stepMenu;

  /// No description provided for @stepEnabled.
  ///
  /// In es, this message translates to:
  /// **'Sugerir en este ejercicio'**
  String get stepEnabled;

  /// No description provided for @stepField.
  ///
  /// In es, this message translates to:
  /// **'Subir de a ({unit})'**
  String stepField(String unit);

  /// No description provided for @stepHint.
  ///
  /// In es, this message translates to:
  /// **'Vacío: {step}, el paso normal.'**
  String stepHint(String step);

  /// No description provided for @supersetTitle.
  ///
  /// In es, this message translates to:
  /// **'Superserie {letter}'**
  String supersetTitle(String letter);

  /// No description provided for @supersetRound.
  ///
  /// In es, this message translates to:
  /// **'Ronda {n} de {total}'**
  String supersetRound(int n, int total);

  /// No description provided for @supersetNext.
  ///
  /// In es, this message translates to:
  /// **'sigue {label}'**
  String supersetNext(String label);

  /// No description provided for @supersetDone.
  ///
  /// In es, this message translates to:
  /// **'completa'**
  String get supersetDone;

  /// No description provided for @supersetLink.
  ///
  /// In es, this message translates to:
  /// **'Unir con el siguiente'**
  String get supersetLink;

  /// No description provided for @supersetUnlink.
  ///
  /// In es, this message translates to:
  /// **'Separar del siguiente'**
  String get supersetUnlink;

  /// No description provided for @supersetUnlinkPrevious.
  ///
  /// In es, this message translates to:
  /// **'Separar del anterior'**
  String get supersetUnlinkPrevious;

  /// No description provided for @supersetNoRest.
  ///
  /// In es, this message translates to:
  /// **'Sin descanso: sigue {label}'**
  String supersetNoRest(String label);

  /// No description provided for @supersetRest.
  ///
  /// In es, this message translates to:
  /// **'Tras la ronda: {rest}'**
  String supersetRest(String rest);

  /// No description provided for @measureSite.
  ///
  /// In es, this message translates to:
  /// **'{site, select, neck {Cuello} chest {Pecho} waist {Cintura} hip {Cadera} armLeft {Brazo izquierdo} armRight {Brazo derecho} thighLeft {Muslo izquierdo} thighRight {Muslo derecho} calfLeft {Pantorrilla izquierda} calfRight {Pantorrilla derecha} other {}}'**
  String measureSite(String site);

  /// No description provided for @measureHow.
  ///
  /// In es, this message translates to:
  /// **'{site, select, neck {Debajo de la nuez.} chest {A la altura de los pezones, al soltar el aire.} waist {A la altura del ombligo, sin meter el abdomen.} hip {En la parte más ancha de los glúteos.} armLeft {En la parte más gruesa, siempre igual: relajado o contraído.} armRight {Igual que el izquierdo.} thighLeft {En la parte más gruesa, de pie.} thighRight {Igual que el izquierdo.} calfLeft {En la parte más gruesa, de pie.} calfRight {Igual que la izquierda.} other {}}'**
  String measureHow(String site);

  /// No description provided for @measuresTitle.
  ///
  /// In es, this message translates to:
  /// **'Medidas corporales'**
  String get measuresTitle;

  /// No description provided for @measuresHint.
  ///
  /// In es, this message translates to:
  /// **'Cuello, pecho, cintura, cadera, brazos y piernas.'**
  String get measuresHint;

  /// No description provided for @measuresLast.
  ///
  /// In es, this message translates to:
  /// **'Última: {date}'**
  String measuresLast(String date);

  /// No description provided for @measuresAdd.
  ///
  /// In es, this message translates to:
  /// **'Registrar medidas'**
  String get measuresAdd;

  /// No description provided for @measuresTip.
  ///
  /// In es, this message translates to:
  /// **'Mide solo lo que quieras, sin apretar la cinta y a la misma hora del día.'**
  String get measuresTip;

  /// No description provided for @measuresPick.
  ///
  /// In es, this message translates to:
  /// **'Toca una parte del cuerpo para ver su avance.'**
  String get measuresPick;

  /// No description provided for @measuresNone.
  ///
  /// In es, this message translates to:
  /// **'Aún no has registrado esta medida.'**
  String get measuresNone;

  /// No description provided for @measuresNeedOne.
  ///
  /// In es, this message translates to:
  /// **'Escribe al menos una medida.'**
  String get measuresNeedOne;

  /// No description provided for @measuresField.
  ///
  /// In es, this message translates to:
  /// **'{site} ({unit})'**
  String measuresField(String site, String unit);

  /// No description provided for @measuresPrevious.
  ///
  /// In es, this message translates to:
  /// **'Última vez: {value}'**
  String measuresPrevious(String value);

  /// No description provided for @measuresChange.
  ///
  /// In es, this message translates to:
  /// **'{change} desde el {date}'**
  String measuresChange(String change, String date);

  /// No description provided for @measuresNoChange.
  ///
  /// In es, this message translates to:
  /// **'Sin cambio desde el {date}'**
  String measuresNoChange(String date);

  /// No description provided for @measuresSides.
  ///
  /// In es, this message translates to:
  /// **'Diferencia entre lados: {value}'**
  String measuresSides(String value);

  /// No description provided for @measuresHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get measuresHistory;

  /// No description provided for @measuresDeleted.
  ///
  /// In es, this message translates to:
  /// **'Medida borrada.'**
  String get measuresDeleted;

  /// No description provided for @measuresFront.
  ///
  /// In es, this message translates to:
  /// **'Vista de frente: tu lado derecho está a la izquierda del dibujo.'**
  String get measuresFront;

  /// No description provided for @whtrTitle.
  ///
  /// In es, this message translates to:
  /// **'Cintura y estatura'**
  String get whtrTitle;

  /// No description provided for @whtrBelow.
  ///
  /// In es, this message translates to:
  /// **'Tu cintura mide menos de la mitad de tu estatura.'**
  String get whtrBelow;

  /// No description provided for @whtrAbove.
  ///
  /// In es, this message translates to:
  /// **'Tu cintura mide la mitad de tu estatura o más.'**
  String get whtrAbove;

  /// No description provided for @whtrNote.
  ///
  /// In es, this message translates to:
  /// **'Como referencia general para adultos, se sugiere mantenerla por debajo de la mitad (0,5). No es un diagnóstico: consulta a un profesional de la salud si tienes dudas.'**
  String get whtrNote;

  /// No description provided for @whtrNeeds.
  ///
  /// In es, this message translates to:
  /// **'Agrega tu estatura en el perfil para compararla con tu cintura.'**
  String get whtrNeeds;

  /// No description provided for @goalBodyWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso corporal'**
  String get goalBodyWeight;

  /// No description provided for @goalsTitle.
  ///
  /// In es, this message translates to:
  /// **'Metas'**
  String get goalsTitle;

  /// No description provided for @goalsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes metas. Crea una y su avance se calculará solo con lo que registras.'**
  String get goalsEmpty;

  /// No description provided for @goalsNew.
  ///
  /// In es, this message translates to:
  /// **'Nueva meta'**
  String get goalsNew;

  /// No description provided for @goalsEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar meta'**
  String get goalsEdit;

  /// No description provided for @goalsActive.
  ///
  /// In es, this message translates to:
  /// **'En curso'**
  String get goalsActive;

  /// No description provided for @goalsAchieved.
  ///
  /// In es, this message translates to:
  /// **'Logradas'**
  String get goalsAchieved;

  /// No description provided for @goalsAchievedOn.
  ///
  /// In es, this message translates to:
  /// **'Lograda: {date}'**
  String goalsAchievedOn(String date);

  /// No description provided for @goalsDone.
  ///
  /// In es, this message translates to:
  /// **'¡Meta cumplida!'**
  String get goalsDone;

  /// No description provided for @goalsDoneNamed.
  ///
  /// In es, this message translates to:
  /// **'¡Meta cumplida! {name}'**
  String goalsDoneNamed(String name);

  /// No description provided for @goalsDeleted.
  ///
  /// In es, this message translates to:
  /// **'Meta eliminada.'**
  String get goalsDeleted;

  /// No description provided for @goalsSeeAll.
  ///
  /// In es, this message translates to:
  /// **'Ver metas'**
  String get goalsSeeAll;

  /// No description provided for @goalsPin.
  ///
  /// In es, this message translates to:
  /// **'Mostrar en Inicio'**
  String get goalsPin;

  /// No description provided for @goalsUnpin.
  ///
  /// In es, this message translates to:
  /// **'Quitar de Inicio'**
  String get goalsUnpin;

  /// No description provided for @goalsPinFull.
  ///
  /// In es, this message translates to:
  /// **'En Inicio caben dos metas. Quita una para mostrar esta.'**
  String get goalsPinFull;

  /// No description provided for @goalsNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora: {value}'**
  String goalsNow(String value);

  /// No description provided for @goalsNoData.
  ///
  /// In es, this message translates to:
  /// **'Sin registros todavía'**
  String get goalsNoData;

  /// No description provided for @goalsDaysLeft.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =0{Vence hoy} =1{Queda 1 día} other{Quedan {days} días}}'**
  String goalsDaysLeft(int days);

  /// No description provided for @goalsOverdue.
  ///
  /// In es, this message translates to:
  /// **'Venció: {date}'**
  String goalsOverdue(String date);

  /// No description provided for @goalType.
  ///
  /// In es, this message translates to:
  /// **'{type, select, strength{Fuerza} reps{Repeticiones o tiempo} distance{Distancia} body{Cuerpo} other{Constancia}}'**
  String goalType(String type);

  /// No description provided for @goalTypeHint.
  ///
  /// In es, this message translates to:
  /// **'{type, select, strength{Levantar un peso en un ejercicio.} reps{Más repeticiones o más tiempo en una serie.} distance{Correr, pedalear o nadar una distancia en una sesión.} body{Peso, grasa corporal o una medida.} other{Entrenar varios días por semana, varias semanas seguidas.}}'**
  String goalTypeHint(String type);

  /// No description provided for @goalWrongExercise.
  ///
  /// In es, this message translates to:
  /// **'{type, select, strength{Elige un ejercicio con peso.} reps{Elige un ejercicio de repeticiones o de tiempo sostenido.} other{Elige un ejercicio de running, ciclismo o natación.}}'**
  String goalWrongExercise(String type);

  /// No description provided for @goalPickExercise.
  ///
  /// In es, this message translates to:
  /// **'Elige un ejercicio'**
  String get goalPickExercise;

  /// No description provided for @goalWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso ({unit})'**
  String goalWeight(String unit);

  /// No description provided for @goalMinReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones con ese peso'**
  String get goalMinReps;

  /// No description provided for @goalReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones en una serie'**
  String get goalReps;

  /// No description provided for @goalHold.
  ///
  /// In es, this message translates to:
  /// **'Tiempo en una serie'**
  String get goalHold;

  /// No description provided for @goalDistance.
  ///
  /// In es, this message translates to:
  /// **'Distancia ({unit})'**
  String goalDistance(String unit);

  /// No description provided for @goalTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo máximo (opcional)'**
  String get goalTime;

  /// No description provided for @goalTimeHint.
  ///
  /// In es, this message translates to:
  /// **'Ej.: 25:00 o 1:05:00'**
  String get goalTimeHint;

  /// No description provided for @goalWhat.
  ///
  /// In es, this message translates to:
  /// **'Qué quieres cambiar'**
  String get goalWhat;

  /// No description provided for @goalTarget.
  ///
  /// In es, this message translates to:
  /// **'Valor que quieres alcanzar ({unit})'**
  String goalTarget(String unit);

  /// No description provided for @goalDaysPerWeek.
  ///
  /// In es, this message translates to:
  /// **'Días por semana'**
  String get goalDaysPerWeek;

  /// No description provided for @goalWeeks.
  ///
  /// In es, this message translates to:
  /// **'Semanas seguidas'**
  String get goalWeeks;

  /// No description provided for @goalDeadline.
  ///
  /// In es, this message translates to:
  /// **'Fecha límite (opcional)'**
  String get goalDeadline;

  /// No description provided for @goalNoDeadline.
  ///
  /// In es, this message translates to:
  /// **'Sin fecha'**
  String get goalNoDeadline;

  /// No description provided for @goalClearDeadline.
  ///
  /// In es, this message translates to:
  /// **'Quitar fecha'**
  String get goalClearDeadline;

  /// No description provided for @goalBaselineBest.
  ///
  /// In es, this message translates to:
  /// **'Tu mejor registro de los últimos 3 meses: {value}'**
  String goalBaselineBest(String value);

  /// No description provided for @goalBaselineLast.
  ///
  /// In es, this message translates to:
  /// **'Tu último registro: {value}'**
  String goalBaselineLast(String value);

  /// No description provided for @goalAlready.
  ///
  /// In es, this message translates to:
  /// **'Ya lo tienes. Escribe un valor mejor.'**
  String get goalAlready;

  /// No description provided for @goalLowBmi.
  ///
  /// In es, this message translates to:
  /// **'Ese peso queda por debajo del rango de referencia para tu estatura. Consulta a un profesional de la salud antes de buscarlo.'**
  String get goalLowBmi;

  /// No description provided for @goalWeightReps.
  ///
  /// In es, this message translates to:
  /// **'{weight} × {reps}'**
  String goalWeightReps(String weight, int reps);

  /// No description provided for @goalRepsValue.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 repetición} other{{n} repeticiones}}'**
  String goalRepsValue(int n);

  /// No description provided for @goalDistanceIn.
  ///
  /// In es, this message translates to:
  /// **'{distance} en {time}'**
  String goalDistanceIn(String distance, String time);

  /// No description provided for @goalConsistencyName.
  ///
  /// In es, this message translates to:
  /// **'Entrenar con constancia'**
  String get goalConsistencyName;

  /// No description provided for @goalConsistencyTarget.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =1{1 día} other{{days} días}} por semana, {weeks, plural, =1{1 semana} other{{weeks} semanas seguidas}}'**
  String goalConsistencyTarget(int days, int weeks);

  /// No description provided for @goalConsistencyNow.
  ///
  /// In es, this message translates to:
  /// **'Semanas: {done} de {weeks} · Esta semana: {days} de {target}'**
  String goalConsistencyNow(int done, int weeks, int days, int target);

  /// No description provided for @techniqueTitle.
  ///
  /// In es, this message translates to:
  /// **'Técnica'**
  String get techniqueTitle;

  /// No description provided for @techniqueSee.
  ///
  /// In es, this message translates to:
  /// **'Ver técnica'**
  String get techniqueSee;

  /// No description provided for @techniqueMain.
  ///
  /// In es, this message translates to:
  /// **'Trabaja: {muscles}'**
  String techniqueMain(String muscles);

  /// No description provided for @techniqueAlso.
  ///
  /// In es, this message translates to:
  /// **'También: {muscles}'**
  String techniqueAlso(String muscles);

  /// No description provided for @techniqueSteps.
  ///
  /// In es, this message translates to:
  /// **'Cómo se hace'**
  String get techniqueSteps;

  /// No description provided for @techniqueErrors.
  ///
  /// In es, this message translates to:
  /// **'Errores comunes'**
  String get techniqueErrors;

  /// No description provided for @techniqueTip.
  ///
  /// In es, this message translates to:
  /// **'Consejo de seguridad'**
  String get techniqueTip;

  /// No description provided for @techniqueNote.
  ///
  /// In es, this message translates to:
  /// **'Es una guía general y no reemplaza a un entrenador. Si sientes dolor, detente y consulta a un profesional.'**
  String get techniqueNote;

  /// No description provided for @timerRepeat.
  ///
  /// In es, this message translates to:
  /// **'Repetir la secuencia'**
  String get timerRepeat;

  /// No description provided for @timerRepeatTimes.
  ///
  /// In es, this message translates to:
  /// **'Veces'**
  String get timerRepeatTimes;

  /// No description provided for @timerRepeatHint.
  ///
  /// In es, this message translates to:
  /// **'Repite todo en orden: preparación, rondas, descansos y partes encadenadas.'**
  String get timerRepeatHint;

  /// No description provided for @timerRepeatNoRest.
  ///
  /// In es, this message translates to:
  /// **'Sin descanso final, la siguiente repetición empieza enseguida. Agrega uno si quieres descansar.'**
  String get timerRepeatNoRest;

  /// No description provided for @timerRepetitions.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 repetición} other{{count} repeticiones}}'**
  String timerRepetitions(int count);

  /// No description provided for @timerRepetitionOf.
  ///
  /// In es, this message translates to:
  /// **'Repetición {n} / {total}'**
  String timerRepetitionOf(int n, int total);

  /// No description provided for @timerRepetitionResult.
  ///
  /// In es, this message translates to:
  /// **'Repetición {n}: {result}'**
  String timerRepetitionResult(int n, String result);

  /// No description provided for @timerReviewHintRepeat.
  ///
  /// In es, this message translates to:
  /// **'Revisa las repeticiones y el peso antes de guardar. Valen para todas las veces que hiciste la secuencia.'**
  String get timerReviewHintRepeat;

  /// No description provided for @timerTapPause.
  ///
  /// In es, this message translates to:
  /// **'Toca para pausar'**
  String get timerTapPause;

  /// No description provided for @timerTapResume.
  ///
  /// In es, this message translates to:
  /// **'Toca para seguir'**
  String get timerTapResume;

  /// No description provided for @timerLeft.
  ///
  /// In es, this message translates to:
  /// **'Quedan {time} en total'**
  String timerLeft(String time);

  /// No description provided for @timerColorsTitle.
  ///
  /// In es, this message translates to:
  /// **'Colores del Timer'**
  String get timerColorsTitle;

  /// No description provided for @timerColorsHint.
  ///
  /// In es, this message translates to:
  /// **'Se aplican a todos los temporizadores, el cronómetro y el descanso, también al que corre durante el entrenamiento.'**
  String get timerColorsHint;

  /// No description provided for @timerColorsNormal.
  ///
  /// In es, this message translates to:
  /// **'Normales'**
  String get timerColorsNormal;

  /// No description provided for @timerColorsNormalHint.
  ///
  /// In es, this message translates to:
  /// **'Cambian con el modo claro u oscuro.'**
  String get timerColorsNormalHint;

  /// No description provided for @timerColorsHigh.
  ///
  /// In es, this message translates to:
  /// **'Máxima visibilidad'**
  String get timerColorsHigh;

  /// No description provided for @timerColorsHighHint.
  ///
  /// In es, this message translates to:
  /// **'Contraste muy alto, para verlo de lejos o a pleno sol. Se ven igual en modo claro y oscuro.'**
  String get timerColorsHighHint;

  /// No description provided for @timerSchemeClassic.
  ///
  /// In es, this message translates to:
  /// **'AvanzarFIT'**
  String get timerSchemeClassic;

  /// No description provided for @timerSchemeOcean.
  ///
  /// In es, this message translates to:
  /// **'Océano'**
  String get timerSchemeOcean;

  /// No description provided for @timerSchemeSunset.
  ///
  /// In es, this message translates to:
  /// **'Atardecer'**
  String get timerSchemeSunset;

  /// No description provided for @timerSchemeForest.
  ///
  /// In es, this message translates to:
  /// **'Bosque'**
  String get timerSchemeForest;

  /// No description provided for @timerSchemeLavender.
  ///
  /// In es, this message translates to:
  /// **'Lavanda'**
  String get timerSchemeLavender;

  /// No description provided for @timerSchemeTraffic.
  ///
  /// In es, this message translates to:
  /// **'Semáforo'**
  String get timerSchemeTraffic;

  /// No description provided for @timerSchemeNeon.
  ///
  /// In es, this message translates to:
  /// **'Neón sobre negro'**
  String get timerSchemeNeon;

  /// No description provided for @timerSchemeBlackWhite.
  ///
  /// In es, this message translates to:
  /// **'Blanco y negro'**
  String get timerSchemeBlackWhite;

  /// No description provided for @timerSchemeYellowBlack.
  ///
  /// In es, this message translates to:
  /// **'Amarillo y negro'**
  String get timerSchemeYellowBlack;

  /// No description provided for @timerSchemeColorBlind.
  ///
  /// In es, this message translates to:
  /// **'Azul y naranja (daltonismo)'**
  String get timerSchemeColorBlind;

  /// No description provided for @settingsTimerVoice.
  ///
  /// In es, this message translates to:
  /// **'Voz'**
  String get settingsTimerVoice;

  /// No description provided for @settingsTimerVoiceHint.
  ///
  /// In es, this message translates to:
  /// **'Además de los pitidos, una voz avisa los cambios y la cuenta regresiva en el idioma de la app. Desactivada, solo suenan los pitidos.'**
  String get settingsTimerVoiceHint;

  /// No description provided for @creatineTitle.
  ///
  /// In es, this message translates to:
  /// **'Creatina'**
  String get creatineTitle;

  /// No description provided for @creatineHint.
  ///
  /// In es, this message translates to:
  /// **'Cuánta tomar al día según tu peso'**
  String get creatineHint;

  /// No description provided for @creatineIntro.
  ///
  /// In es, this message translates to:
  /// **'Dosis de creatina monohidratada para adultos sanos, según la evidencia científica.'**
  String get creatineIntro;

  /// No description provided for @creatineWeight.
  ///
  /// In es, this message translates to:
  /// **'Tu peso ({unit})'**
  String creatineWeight(String unit);

  /// No description provided for @creatineHow.
  ///
  /// In es, this message translates to:
  /// **'Cómo empezar'**
  String get creatineHow;

  /// No description provided for @creatineNoLoading.
  ///
  /// In es, this message translates to:
  /// **'Sin carga'**
  String get creatineNoLoading;

  /// No description provided for @creatineLoading.
  ///
  /// In es, this message translates to:
  /// **'Con carga'**
  String get creatineLoading;

  /// No description provided for @creatineNoLoadingHint.
  ///
  /// In es, this message translates to:
  /// **'La misma dosis todos los días. Es lo más sencillo y llega al mismo punto, solo que más despacio.'**
  String get creatineNoLoadingHint;

  /// No description provided for @creatineLoadingHint.
  ///
  /// In es, this message translates to:
  /// **'Una dosis alta los primeros días para llegar antes. Puede caer pesada al estómago; por eso se reparte en 4 tomas.'**
  String get creatineLoadingHint;

  /// No description provided for @creatineLarge.
  ///
  /// In es, this message translates to:
  /// **'Soy deportista de mucho peso y entreno intenso'**
  String get creatineLarge;

  /// No description provided for @creatineLargeHint.
  ///
  /// In es, this message translates to:
  /// **'Algunos estudios indican que pueden necesitar de 5 a 10 g al día.'**
  String get creatineLargeHint;

  /// No description provided for @creatineCautions.
  ///
  /// In es, this message translates to:
  /// **'Marca lo que se aplique a ti'**
  String get creatineCautions;

  /// No description provided for @creatineMinor.
  ///
  /// In es, this message translates to:
  /// **'Tengo menos de 18 años'**
  String get creatineMinor;

  /// No description provided for @creatinePregnancy.
  ///
  /// In es, this message translates to:
  /// **'Estoy en embarazo o lactancia'**
  String get creatinePregnancy;

  /// No description provided for @creatineKidney.
  ///
  /// In es, this message translates to:
  /// **'Tengo una enfermedad de los riñones o tomo medicinas que los afectan'**
  String get creatineKidney;

  /// No description provided for @creatineAskFirst.
  ///
  /// In es, this message translates to:
  /// **'Consulta primero con un profesional de la salud'**
  String get creatineAskFirst;

  /// No description provided for @creatineMinorWhy.
  ///
  /// In es, this message translates to:
  /// **'En menores hay menos estudios. La ISSN solo la considera para jóvenes que compiten, con supervisión y buena alimentación.'**
  String get creatineMinorWhy;

  /// No description provided for @creatinePregnancyWhy.
  ///
  /// In es, this message translates to:
  /// **'No hay ensayos clínicos de calidad que confirmen que sea segura en el embarazo.'**
  String get creatinePregnancyWhy;

  /// No description provided for @creatineKidneyWhy.
  ///
  /// In es, this message translates to:
  /// **'Los estudios de seguridad se hicieron sobre todo en personas sanas. Tu médico debe decidirlo.'**
  String get creatineKidneyWhy;

  /// No description provided for @creatineWeightError.
  ///
  /// In es, this message translates to:
  /// **'Escribe un peso entre {min} y {max} {unit}.'**
  String creatineWeightError(String min, String max, String unit);

  /// No description provided for @creatineEveryDay.
  ///
  /// In es, this message translates to:
  /// **'Todos los días'**
  String get creatineEveryDay;

  /// No description provided for @creatineStep1.
  ///
  /// In es, this message translates to:
  /// **'Primero: carga, de 5 a 7 días'**
  String get creatineStep1;

  /// No description provided for @creatineStep2.
  ///
  /// In es, this message translates to:
  /// **'Después: todos los días'**
  String get creatineStep2;

  /// No description provided for @creatinePerDay.
  ///
  /// In es, this message translates to:
  /// **'{amount} al día'**
  String creatinePerDay(String amount);

  /// No description provided for @creatineSplit.
  ///
  /// In es, this message translates to:
  /// **'{count} tomas de {amount}, con las comidas'**
  String creatineSplit(int count, String amount);

  /// No description provided for @creatineRange.
  ///
  /// In es, this message translates to:
  /// **'Rango respaldado: de {min} a {max} g al día'**
  String creatineRange(String min, String max);

  /// No description provided for @creatineReadyDaily.
  ///
  /// In es, this message translates to:
  /// **'Tus músculos se llenan de creatina en unas 4 semanas.'**
  String get creatineReadyDaily;

  /// No description provided for @creatineReadyLoading.
  ///
  /// In es, this message translates to:
  /// **'Tus músculos se llenan de creatina en cerca de una semana.'**
  String get creatineReadyLoading;

  /// No description provided for @creatineMonth.
  ///
  /// In es, this message translates to:
  /// **'Para 30 días a dosis diaria necesitas {amount}.'**
  String creatineMonth(String amount);

  /// No description provided for @creatineTips.
  ///
  /// In es, this message translates to:
  /// **'Lo que conviene saber'**
  String get creatineTips;

  /// No description provided for @creatineTipForm.
  ///
  /// In es, this message translates to:
  /// **'Elige monohidrato: es la forma más estudiada y efectiva.'**
  String get creatineTipForm;

  /// No description provided for @creatineTipTime.
  ///
  /// In es, this message translates to:
  /// **'La hora no importa mucho. Lo importante es tomarla todos los días, también los de descanso.'**
  String get creatineTipTime;

  /// No description provided for @creatineTipTraining.
  ///
  /// In es, this message translates to:
  /// **'Ayuda sobre todo en esfuerzos cortos e intensos y a ganar fuerza y músculo si entrenas.'**
  String get creatineTipTraining;

  /// No description provided for @creatineTipWater.
  ///
  /// In es, this message translates to:
  /// **'Con la carga puedes subir de 1 a 3 kg. Es sobre todo agua, no grasa.'**
  String get creatineTipWater;

  /// No description provided for @creatineTipBlood.
  ///
  /// In es, this message translates to:
  /// **'Puede subir un poco la creatinina en un examen de sangre sin que los riñones estén mal. Avisa a tu médico que la tomas.'**
  String get creatineTipBlood;

  /// No description provided for @creatineSources.
  ///
  /// In es, this message translates to:
  /// **'En qué se basa'**
  String get creatineSources;

  /// No description provided for @creatineSource1.
  ///
  /// In es, this message translates to:
  /// **'Dosis de carga y diaria, deportistas grandes, seguridad y menores de edad.'**
  String get creatineSource1;

  /// No description provided for @creatineSource2.
  ///
  /// In es, this message translates to:
  /// **'Dosis de 0,1 g por kg, carga opcional y aumento de peso.'**
  String get creatineSource2;

  /// No description provided for @creatineSource3.
  ///
  /// In es, this message translates to:
  /// **'3 g al día durante 28 días llenan el músculo casi igual que 20 g durante 6 días.'**
  String get creatineSource3;

  /// No description provided for @creatineSource4.
  ///
  /// In es, this message translates to:
  /// **'Hora de la toma, embarazo y personas vegetarianas.'**
  String get creatineSource4;

  /// No description provided for @creatineSource5.
  ///
  /// In es, this message translates to:
  /// **'Creatinina y función de los riñones: revisión con metaanálisis.'**
  String get creatineSource5;

  /// No description provided for @creatineDisclaimer.
  ///
  /// In es, this message translates to:
  /// **'Información general; no reemplaza el consejo de un profesional de la salud.'**
  String get creatineDisclaimer;

  /// No description provided for @aboutMessageTitle.
  ///
  /// In es, this message translates to:
  /// **'Mensaje del desarrollador'**
  String get aboutMessageTitle;

  /// No description provided for @aboutMessage.
  ///
  /// In es, this message translates to:
  /// **'**AvanzarFIT** nace para quienes amamos el deporte, la disciplina y, seamos honestos, la excusa perfecta para desconectarnos de los pendientes del día. Aquí no hay anuncios molestos ni precios escondidos, y mucho menos te pediré tu correo electrónico (ni yo soporto llenar esos benditos formularios). **Lo único que te va a costar aquí es terminar la última serie.** Ojalá sea una herramienta útil para tu progreso. ¡Excelente día!'**
  String get aboutMessage;

  /// No description provided for @workoutDiscardTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cancelar este entrenamiento?'**
  String get workoutDiscardTitle;

  /// No description provided for @workoutDiscardSets.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Se borran la serie que marcaste} other{Se borran las {count} series que marcaste}} y {time} de entrenamiento.'**
  String workoutDiscardSets(int count, String time);

  /// No description provided for @workoutDiscardNoSets.
  ///
  /// In es, this message translates to:
  /// **'Se borra todo lo registrado en {time} de entrenamiento.'**
  String workoutDiscardNoSets(String time);

  /// No description provided for @workoutDiscardYes.
  ///
  /// In es, this message translates to:
  /// **'Sí, cancelarlo'**
  String get workoutDiscardYes;

  /// No description provided for @workoutDiscardNo.
  ///
  /// In es, this message translates to:
  /// **'No, volver'**
  String get workoutDiscardNo;

  /// No description provided for @finishAllDone.
  ///
  /// In es, this message translates to:
  /// **'¡Completaste todo!'**
  String get finishAllDone;

  /// No description provided for @finishNoneDone.
  ///
  /// In es, this message translates to:
  /// **'No marcaste ninguna serie'**
  String get finishNoneDone;

  /// No description provided for @finishSomeDone.
  ///
  /// In es, this message translates to:
  /// **'Hiciste {done} de {total} series'**
  String finishSomeDone(int done, int total);

  /// No description provided for @finishUnmarked.
  ///
  /// In es, this message translates to:
  /// **'{count} sin marcar'**
  String finishUnmarked(int count);

  /// No description provided for @finishPending.
  ///
  /// In es, this message translates to:
  /// **'Pendientes: {names}'**
  String finishPending(String names);

  /// No description provided for @finishNotes.
  ///
  /// In es, this message translates to:
  /// **'Notas (opcional)'**
  String get finishNotes;

  /// No description provided for @finishSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar entrenamiento'**
  String get finishSave;

  /// No description provided for @finishOnlyDone.
  ///
  /// In es, this message translates to:
  /// **'Guardar solo lo que hice'**
  String get finishOnlyDone;

  /// No description provided for @finishOnlyDoneHint.
  ///
  /// In es, this message translates to:
  /// **'{done, plural, =1{Se guarda 1 serie} other{Se guardan {done} series}}. {pending, plural, =1{La pendiente no cuenta} other{Las {pending} pendientes no cuentan}}.'**
  String finishOnlyDoneHint(int done, int pending);

  /// No description provided for @finishOnlyRouteHint.
  ///
  /// In es, this message translates to:
  /// **'Se guarda el recorrido. {pending, plural, =1{La serie pendiente no cuenta} other{Las {pending} series pendientes no cuentan}}.'**
  String finishOnlyRouteHint(int pending);

  /// No description provided for @finishAllForgot.
  ///
  /// In es, this message translates to:
  /// **'Las hice todas, olvidé marcarlas'**
  String get finishAllForgot;

  /// No description provided for @finishNoneForgot.
  ///
  /// In es, this message translates to:
  /// **'Sí entrené, olvidé marcarlas'**
  String get finishNoneForgot;

  /// No description provided for @finishForgotHint.
  ///
  /// In es, this message translates to:
  /// **'{total, plural, =1{Se guarda la serie con el peso y las repeticiones escritos} other{Se guardan las {total} series con los pesos y repeticiones escritos}}.'**
  String finishForgotHint(int total);

  /// No description provided for @finishContinue.
  ///
  /// In es, this message translates to:
  /// **'Seguir entrenando'**
  String get finishContinue;

  /// No description provided for @finishContinueHint.
  ///
  /// In es, this message translates to:
  /// **'Vuelve al entrenamiento.'**
  String get finishContinueHint;

  /// No description provided for @appColorsTitle.
  ///
  /// In es, this message translates to:
  /// **'Colores de la app'**
  String get appColorsTitle;

  /// No description provided for @appColorGreen.
  ///
  /// In es, this message translates to:
  /// **'Verde Avanzar'**
  String get appColorGreen;

  /// No description provided for @appColorOcean.
  ///
  /// In es, this message translates to:
  /// **'Océano'**
  String get appColorOcean;

  /// No description provided for @appColorTurquoise.
  ///
  /// In es, this message translates to:
  /// **'Turquesa'**
  String get appColorTurquoise;

  /// No description provided for @appColorLavender.
  ///
  /// In es, this message translates to:
  /// **'Lavanda'**
  String get appColorLavender;

  /// No description provided for @appColorRaspberry.
  ///
  /// In es, this message translates to:
  /// **'Frambuesa'**
  String get appColorRaspberry;

  /// No description provided for @appColorRed.
  ///
  /// In es, this message translates to:
  /// **'Rojo fuerza'**
  String get appColorRed;

  /// No description provided for @appColorSunset.
  ///
  /// In es, this message translates to:
  /// **'Atardecer'**
  String get appColorSunset;

  /// No description provided for @appColorAmber.
  ///
  /// In es, this message translates to:
  /// **'Ámbar'**
  String get appColorAmber;

  /// No description provided for @appColorGraphite.
  ///
  /// In es, this message translates to:
  /// **'Grafito'**
  String get appColorGraphite;

  /// No description provided for @achTitle.
  ///
  /// In es, this message translates to:
  /// **'Logros'**
  String get achTitle;

  /// No description provided for @achCount.
  ///
  /// In es, this message translates to:
  /// **'{earned} de {total} medallas'**
  String achCount(int earned, int total);

  /// No description provided for @achGroupConstancy.
  ///
  /// In es, this message translates to:
  /// **'Constancia'**
  String get achGroupConstancy;

  /// No description provided for @achGroupStrength.
  ///
  /// In es, this message translates to:
  /// **'Fuerza'**
  String get achGroupStrength;

  /// No description provided for @achGroupImprovement.
  ///
  /// In es, this message translates to:
  /// **'Superación'**
  String get achGroupImprovement;

  /// No description provided for @achGroupCalisthenics.
  ///
  /// In es, this message translates to:
  /// **'Calistenia'**
  String get achGroupCalisthenics;

  /// No description provided for @achGroupDistance.
  ///
  /// In es, this message translates to:
  /// **'Distancia'**
  String get achGroupDistance;

  /// No description provided for @achFamilyStreak.
  ///
  /// In es, this message translates to:
  /// **'Racha'**
  String get achFamilyStreak;

  /// No description provided for @achFamilyCalendar.
  ///
  /// In es, this message translates to:
  /// **'Calendario cumplido'**
  String get achFamilyCalendar;

  /// No description provided for @achFamilyDays.
  ///
  /// In es, this message translates to:
  /// **'Días entrenados'**
  String get achFamilyDays;

  /// No description provided for @achFamilyBench.
  ///
  /// In es, this message translates to:
  /// **'Press de banca'**
  String get achFamilyBench;

  /// No description provided for @achFamilySquat.
  ///
  /// In es, this message translates to:
  /// **'Sentadilla libre'**
  String get achFamilySquat;

  /// No description provided for @achFamilyDeadlift.
  ///
  /// In es, this message translates to:
  /// **'Peso muerto'**
  String get achFamilyDeadlift;

  /// No description provided for @achFamilyHipThrust.
  ///
  /// In es, this message translates to:
  /// **'Hip thrust'**
  String get achFamilyHipThrust;

  /// No description provided for @achFamilyVolume.
  ///
  /// In es, this message translates to:
  /// **'Volumen total'**
  String get achFamilyVolume;

  /// No description provided for @achFamilyRecords.
  ///
  /// In es, this message translates to:
  /// **'Récords personales'**
  String get achFamilyRecords;

  /// No description provided for @achFamilyGoals.
  ///
  /// In es, this message translates to:
  /// **'Metas cumplidas'**
  String get achFamilyGoals;

  /// No description provided for @achFamilyPullUps.
  ///
  /// In es, this message translates to:
  /// **'Dominadas'**
  String get achFamilyPullUps;

  /// No description provided for @achFamilyPushUps.
  ///
  /// In es, this message translates to:
  /// **'Flexiones'**
  String get achFamilyPushUps;

  /// No description provided for @achFamilyPlank.
  ///
  /// In es, this message translates to:
  /// **'Plancha abdominal'**
  String get achFamilyPlank;

  /// No description provided for @achFamilyMuscleUps.
  ///
  /// In es, this message translates to:
  /// **'Muscle-up'**
  String get achFamilyMuscleUps;

  /// No description provided for @achFamilyOneArmPullUps.
  ///
  /// In es, this message translates to:
  /// **'Dominada a una mano'**
  String get achFamilyOneArmPullUps;

  /// No description provided for @achFamilyHandstand.
  ///
  /// In es, this message translates to:
  /// **'Pino libre'**
  String get achFamilyHandstand;

  /// No description provided for @achFamilyFrontLever.
  ///
  /// In es, this message translates to:
  /// **'Front lever'**
  String get achFamilyFrontLever;

  /// No description provided for @achFamilyPlanche.
  ///
  /// In es, this message translates to:
  /// **'Planche'**
  String get achFamilyPlanche;

  /// No description provided for @achFamilyRun.
  ///
  /// In es, this message translates to:
  /// **'Correr'**
  String get achFamilyRun;

  /// No description provided for @achFamilyRide.
  ///
  /// In es, this message translates to:
  /// **'Ciclismo'**
  String get achFamilyRide;

  /// No description provided for @achFamilySwim.
  ///
  /// In es, this message translates to:
  /// **'Natación'**
  String get achFamilySwim;

  /// No description provided for @achNameStreak.
  ///
  /// In es, this message translates to:
  /// **'{n} semanas seguidas'**
  String achNameStreak(int n);

  /// No description provided for @achNameCalendar.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Semana cumplida} other{{n} semanas cumplidas}}'**
  String achNameCalendar(int n);

  /// No description provided for @achNameDays.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Primer día} other{{n} días entrenados}}'**
  String achNameDays(int n);

  /// No description provided for @achNameVolume.
  ///
  /// In es, this message translates to:
  /// **'{n} toneladas'**
  String achNameVolume(int n);

  /// No description provided for @achNameRecords.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Primer récord} other{{n} récords}}'**
  String achNameRecords(int n);

  /// No description provided for @achNameGoals.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Primera meta} other{{n} metas cumplidas}}'**
  String achNameGoals(int n);

  /// No description provided for @achNamePullUps.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Primera dominada} other{{n} dominadas seguidas}}'**
  String achNamePullUps(int n);

  /// No description provided for @achNamePushUps.
  ///
  /// In es, this message translates to:
  /// **'{n} flexiones seguidas'**
  String achNamePushUps(int n);

  /// No description provided for @achNamePlank.
  ///
  /// In es, this message translates to:
  /// **'Plancha abdominal de {n} min'**
  String achNamePlank(int n);

  /// No description provided for @achNameMuscleUps.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Primer muscle-up} other{{n} muscle-ups seguidos}}'**
  String achNameMuscleUps(int n);

  /// No description provided for @achNameOneArmPullUps.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Primera dominada a una mano} other{{n} dominadas a una mano seguidas}}'**
  String achNameOneArmPullUps(int n);

  /// No description provided for @achNameRun.
  ///
  /// In es, this message translates to:
  /// **'Correr {n} km'**
  String achNameRun(String n);

  /// No description provided for @achNameRide.
  ///
  /// In es, this message translates to:
  /// **'{n} km en bici'**
  String achNameRide(String n);

  /// No description provided for @achNameSwim.
  ///
  /// In es, this message translates to:
  /// **'Nadar {n} m'**
  String achNameSwim(String n);

  /// No description provided for @achHowStreak.
  ///
  /// In es, this message translates to:
  /// **'Entrena {days} días o más por semana durante {n} semanas seguidas.'**
  String achHowStreak(int n, int days);

  /// No description provided for @achHowCalendar.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{En una semana, entrena tantos días como programaste en Rutinas. Puedes cambiar un día por otro} other{Entrena tantos días como programaste, en {n} semanas. No tienen que ser seguidas}}. Cuentan las semanas desde que la app tiene logros.'**
  String achHowCalendar(int n);

  /// No description provided for @achHowDays.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Termina tu primer entrenamiento} other{Entrena {n} días en total, a tu ritmo}}.'**
  String achHowDays(int n);

  /// No description provided for @achHowBench.
  ///
  /// In es, this message translates to:
  /// **'Haz una serie de press de banca con barra con {weight} o más y márcala. El calentamiento no cuenta.'**
  String achHowBench(String weight);

  /// No description provided for @achHowSquat.
  ///
  /// In es, this message translates to:
  /// **'Haz una serie de sentadilla con barra con {weight} o más y márcala. El calentamiento no cuenta.'**
  String achHowSquat(String weight);

  /// No description provided for @achHowDeadlift.
  ///
  /// In es, this message translates to:
  /// **'Haz una serie de peso muerto, convencional o sumo, con {weight} o más y márcala. El calentamiento no cuenta.'**
  String achHowDeadlift(String weight);

  /// No description provided for @achHowHipThrust.
  ///
  /// In es, this message translates to:
  /// **'Haz una serie de hip thrust con barra con {weight} o más y márcala. El calentamiento no cuenta.'**
  String achHowHipThrust(String weight);

  /// No description provided for @achHowVolume.
  ///
  /// In es, this message translates to:
  /// **'Suma {n} toneladas (peso por repeticiones) entre todas tus series.'**
  String achHowVolume(int n);

  /// No description provided for @achHowRecords.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Supera tu mejor marca en un ejercicio} other{Supera tu mejor marca {n} veces}}. Cuentan todos: curl, máquinas, poleas, calistenia y cardio.'**
  String achHowRecords(int n);

  /// No description provided for @achHowGoals.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Cumple una de las metas que creas en Progreso} other{Cumple {n} de las metas que creas en Progreso}}.'**
  String achHowGoals(int n);

  /// No description provided for @achHowPullUps.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Haz una dominada completa} other{Haz {n} dominadas en una serie}}, sin banda ni máquina de ayuda.'**
  String achHowPullUps(int n);

  /// No description provided for @achHowPushUps.
  ///
  /// In es, this message translates to:
  /// **'Haz {n} flexiones completas en una serie, sin apoyar las rodillas.'**
  String achHowPushUps(int n);

  /// No description provided for @achHowPlank.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Aguanta la plancha abdominal 1 minuto} other{Aguanta la plancha abdominal {n} minutos}} en una serie.'**
  String achHowPlank(int n);

  /// No description provided for @achHowMuscleUps.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Haz un muscle-up completo} other{Haz {n} muscle-ups en una serie}}, en barra o en anillas.'**
  String achHowMuscleUps(int n);

  /// No description provided for @achHowOneArmPullUps.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Haz una dominada completa con un solo brazo} other{Haz {n} dominadas con un solo brazo en una serie}}, sin banda ni ayuda.'**
  String achHowOneArmPullUps(int n);

  /// No description provided for @achHowHandstand.
  ///
  /// In es, this message translates to:
  /// **'Aguanta el pino libre, sin apoyarte en la pared, y marca la serie. Vale cualquier tiempo.'**
  String get achHowHandstand;

  /// No description provided for @achHowFrontLever.
  ///
  /// In es, this message translates to:
  /// **'Aguanta el front lever completo, con las piernas estiradas y juntas, y marca la serie. Vale cualquier tiempo.'**
  String get achHowFrontLever;

  /// No description provided for @achHowPlanche.
  ///
  /// In es, this message translates to:
  /// **'Aguanta la planche completa, con las piernas estiradas y juntas, y marca la serie. Vale cualquier tiempo.'**
  String get achHowPlanche;

  /// No description provided for @achHowRunRace.
  ///
  /// In es, this message translates to:
  /// **'Corre {n} km en una competencia o entrenamiento.'**
  String achHowRunRace(String n);

  /// No description provided for @achHowRideRace.
  ///
  /// In es, this message translates to:
  /// **'Recorre {n} km en bicicleta en una competencia o entrenamiento.'**
  String achHowRideRace(String n);

  /// No description provided for @achHowRun.
  ///
  /// In es, this message translates to:
  /// **'Corre {n} km en un entrenamiento.'**
  String achHowRun(String n);

  /// No description provided for @achHowRide.
  ///
  /// In es, this message translates to:
  /// **'Recorre {n} km en bicicleta en un entrenamiento.'**
  String achHowRide(String n);

  /// No description provided for @achHowSwim.
  ///
  /// In es, this message translates to:
  /// **'Nada {n} m en un entrenamiento.'**
  String achHowSwim(String n);

  /// No description provided for @achDoneStreak.
  ///
  /// In es, this message translates to:
  /// **'La constancia es lo que más resultados da. ¡Sigue así!'**
  String get achDoneStreak;

  /// No description provided for @achDoneCalendar.
  ///
  /// In es, this message translates to:
  /// **'Hiciste lo que te propusiste. ¡Bien hecho!'**
  String get achDoneCalendar;

  /// No description provided for @achDoneFirstDay.
  ///
  /// In es, this message translates to:
  /// **'El primer paso es el más difícil, y ya lo diste.'**
  String get achDoneFirstDay;

  /// No description provided for @achDoneDays.
  ///
  /// In es, this message translates to:
  /// **'Cada día suma. ¡Mira todo lo que has avanzado!'**
  String get achDoneDays;

  /// No description provided for @achDoneLift.
  ///
  /// In es, this message translates to:
  /// **'Un peso que no se levanta por casualidad. ¡Felicitaciones!'**
  String get achDoneLift;

  /// No description provided for @achDoneVolume.
  ///
  /// In es, this message translates to:
  /// **'Todo ese peso lo moviste tú, serie a serie.'**
  String get achDoneVolume;

  /// No description provided for @achDoneRecords.
  ///
  /// In es, this message translates to:
  /// **'Hoy eres más fuerte que ayer. ¡Felicitaciones!'**
  String get achDoneRecords;

  /// No description provided for @achDoneGoals.
  ///
  /// In es, this message translates to:
  /// **'Te pusiste una meta y la cumpliste. ¡A por la siguiente!'**
  String get achDoneGoals;

  /// No description provided for @achDoneCalisthenics.
  ///
  /// In es, this message translates to:
  /// **'Dominar tu propio peso es un gran logro.'**
  String get achDoneCalisthenics;

  /// No description provided for @achDoneDistance.
  ///
  /// In es, this message translates to:
  /// **'¡Qué gran distancia! Disfruta el descanso.'**
  String get achDoneDistance;

  /// No description provided for @achProgress.
  ///
  /// In es, this message translates to:
  /// **'Llevas {current} de {target}'**
  String achProgress(String current, String target);

  /// No description provided for @achPending.
  ///
  /// In es, this message translates to:
  /// **'Por conseguir'**
  String get achPending;

  /// No description provided for @achEarned.
  ///
  /// In es, this message translates to:
  /// **'Conseguida'**
  String get achEarned;

  /// No description provided for @achEarnedOn.
  ///
  /// In es, this message translates to:
  /// **'Conseguida: {date}'**
  String achEarnedOn(String date);

  /// No description provided for @achNewTitle.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{¡Nuevo logro!} other{¡{count} logros nuevos!}}'**
  String achNewTitle(int count);

  /// No description provided for @achOlderTitle.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{¡Ya ganaste 1 logro!} other{¡Ya ganaste {count} logros!}}'**
  String achOlderTitle(int count);

  /// No description provided for @achOlderHint.
  ///
  /// In es, this message translates to:
  /// **'Los conseguiste con los entrenamientos que ya tenías guardados.'**
  String get achOlderHint;

  /// No description provided for @achAlso.
  ///
  /// In es, this message translates to:
  /// **'También ganaste'**
  String get achAlso;

  /// No description provided for @achKeepGoing.
  ///
  /// In es, this message translates to:
  /// **'¡Vamos por más!'**
  String get achKeepGoing;

  /// No description provided for @achSeeMine.
  ///
  /// In es, this message translates to:
  /// **'Ver mis logros'**
  String get achSeeMine;

  /// No description provided for @achMedals.
  ///
  /// In es, this message translates to:
  /// **'Medallas'**
  String get achMedals;

  /// No description provided for @achLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel {n}'**
  String achLevel(int n);

  /// No description provided for @achLevels.
  ///
  /// In es, this message translates to:
  /// **'Niveles'**
  String get achLevels;

  /// No description provided for @achLevel1.
  ///
  /// In es, this message translates to:
  /// **'{sex, select, male{Novato} female{Novata} other{Promesa}} de los hierros'**
  String achLevel1(String sex);

  /// No description provided for @achLevel2.
  ///
  /// In es, this message translates to:
  /// **'{sex, select, male{Aficionado al sudor} female{Aficionada al sudor} other{Fan del sudor}}'**
  String achLevel2(String sex);

  /// No description provided for @achLevel3.
  ///
  /// In es, this message translates to:
  /// **'Gymrat de corazón'**
  String get achLevel3;

  /// No description provided for @achLevel4.
  ///
  /// In es, this message translates to:
  /// **'{sex, select, male{Domador de barras} female{Domadora de barras} other{Alma de acero}}'**
  String achLevel4(String sex);

  /// No description provided for @achLevel5.
  ///
  /// In es, this message translates to:
  /// **'Titán de la fuerza'**
  String get achLevel5;

  /// No description provided for @achLevel6.
  ///
  /// In es, this message translates to:
  /// **'{sex, select, male{Guerrero Legendario} female{Guerrera Legendaria} other{Leyenda de los hierros}}'**
  String achLevel6(String sex);

  /// No description provided for @achLevelHint1.
  ///
  /// In es, this message translates to:
  /// **'Ya sabes dónde se guardan las mancuernas. ¡Vas muy bien!'**
  String get achLevelHint1;

  /// No description provided for @achLevelHint2.
  ///
  /// In es, this message translates to:
  /// **'El sofá empieza a extrañarte.'**
  String get achLevelHint2;

  /// No description provided for @achLevelHint3.
  ///
  /// In es, this message translates to:
  /// **'Ya tienes una máquina favorita, y todos lo saben.'**
  String get achLevelHint3;

  /// No description provided for @achLevelHint4.
  ///
  /// In es, this message translates to:
  /// **'Las barras te saludan por tu nombre.'**
  String get achLevelHint4;

  /// No description provided for @achLevelHint5.
  ///
  /// In es, this message translates to:
  /// **'Tus amigos ya te llaman para todas las mudanzas.'**
  String get achLevelHint5;

  /// No description provided for @achLevelHint6.
  ///
  /// In es, this message translates to:
  /// **'Las conseguiste todas. Los hierros cuentan tu historia.'**
  String get achLevelHint6;

  /// No description provided for @achLevelMissing.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Te falta 1 medalla} other{Te faltan {n} medallas}} para «{name}»'**
  String achLevelMissing(int n, String name);

  /// No description provided for @achLevelNeeds.
  ///
  /// In es, this message translates to:
  /// **'Con {n} medallas'**
  String achLevelNeeds(int n);

  /// No description provided for @achLevelStart.
  ///
  /// In es, this message translates to:
  /// **'Donde todos empezamos'**
  String get achLevelStart;

  /// No description provided for @achLevelYours.
  ///
  /// In es, this message translates to:
  /// **'Tu nivel actual'**
  String get achLevelYours;

  /// No description provided for @achLevelUp.
  ///
  /// In es, this message translates to:
  /// **'¡Subiste al nivel {n}!\n{name}'**
  String achLevelUp(int n, String name);

  /// No description provided for @achExtras.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 extra} other{{n} extras}}'**
  String achExtras(int n);

  /// No description provided for @achExtraHint.
  ///
  /// In es, this message translates to:
  /// **'Las medallas extra (muscle-up, dominada a una mano, pino, front lever, planche y maratón) no hacen falta para subir de nivel.'**
  String get achExtraHint;

  /// No description provided for @achLiftSafety.
  ///
  /// In es, this message translates to:
  /// **'Sube el peso poco a poco y con buena técnica. No tienes que llegar a todas: tu cuerpo marca el ritmo.'**
  String get achLiftSafety;

  /// No description provided for @achNoSexHint.
  ///
  /// In es, this message translates to:
  /// **'Elige tu sexo en el perfil para ver los pesos y nombres que te corresponden.'**
  String get achNoSexHint;

  /// No description provided for @achHistoryEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aquí verás tus medallas en el orden en que las ganes.'**
  String get achHistoryEmpty;

  /// No description provided for @achCrownBench.
  ///
  /// In es, this message translates to:
  /// **'{sex, select, male{Conquistador del press de banca} female{Reina del press de banca} other{Leyenda del press de banca}}'**
  String achCrownBench(String sex);

  /// No description provided for @achCrownSquat.
  ///
  /// In es, this message translates to:
  /// **'{sex, select, male{Rey de la sentadilla} female{Reina de la sentadilla} other{Leyenda de la sentadilla}}'**
  String achCrownSquat(String sex);

  /// No description provided for @achCrownDeadlift.
  ///
  /// In es, this message translates to:
  /// **'{sex, select, male{Rey del peso muerto} female{Reina del peso muerto} other{Leyenda del peso muerto}}'**
  String achCrownDeadlift(String sex);

  /// No description provided for @achCrownHipThrust.
  ///
  /// In es, this message translates to:
  /// **'{sex, select, male{Rey del hip thrust} female{Reina del hip thrust} other{Leyenda del hip thrust}}'**
  String achCrownHipThrust(String sex);

  /// No description provided for @achNext.
  ///
  /// In es, this message translates to:
  /// **'Próximo logro: {name}'**
  String achNext(String name);

  /// No description provided for @achStreakNow.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Racha: 1 semana.} other{Racha: {n} semanas seguidas.}}'**
  String achStreakNow(int n);

  /// No description provided for @achWeekPlan.
  ///
  /// In es, this message translates to:
  /// **'Esta semana: {done} de {planned, plural, =1{1 día} other{{planned} días}}'**
  String achWeekPlan(int done, int planned);

  /// No description provided for @achWeekDays.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Esta semana: 1 día} other{Esta semana: {n} días}}'**
  String achWeekDays(int n);

  /// No description provided for @achWeekDone.
  ///
  /// In es, this message translates to:
  /// **'¡Semana cumplida!'**
  String get achWeekDone;

  /// No description provided for @settingsCelebrations.
  ///
  /// In es, this message translates to:
  /// **'Celebrar los logros'**
  String get settingsCelebrations;

  /// No description provided for @settingsCelebrationsHint.
  ///
  /// In es, this message translates to:
  /// **'Una ventana con tu medalla al ganar un logro. Desactivada, solo quedan en la lista.'**
  String get settingsCelebrationsHint;

  /// No description provided for @settingsProfileHint.
  ///
  /// In es, this message translates to:
  /// **'Tus datos, foto y disciplinas'**
  String get settingsProfileHint;

  /// No description provided for @settingsTrainingTile.
  ///
  /// In es, this message translates to:
  /// **'Sugerencias, logros y RIR'**
  String get settingsTrainingTile;

  /// No description provided for @settingsTimerTile.
  ///
  /// In es, this message translates to:
  /// **'Timer'**
  String get settingsTimerTile;

  /// No description provided for @settingsVoiceOn.
  ///
  /// In es, this message translates to:
  /// **'Voz activada'**
  String get settingsVoiceOn;

  /// No description provided for @settingsVoiceOff.
  ///
  /// In es, this message translates to:
  /// **'Sin voz'**
  String get settingsVoiceOff;

  /// No description provided for @settingsBackupTile.
  ///
  /// In es, this message translates to:
  /// **'Copia de seguridad'**
  String get settingsBackupTile;

  /// No description provided for @settingsBackupTileHint.
  ///
  /// In es, this message translates to:
  /// **'Exportar o importar'**
  String get settingsBackupTileHint;

  /// No description provided for @settingsArchivedTileHint.
  ///
  /// In es, this message translates to:
  /// **'Rutinas, ejercicios y más'**
  String get settingsArchivedTileHint;

  /// No description provided for @settingsManualTileHint.
  ///
  /// In es, this message translates to:
  /// **'Con buscador y sin internet'**
  String get settingsManualTileHint;

  /// No description provided for @settingsAboutTileHint.
  ///
  /// In es, this message translates to:
  /// **'Versión, contacto y privacidad'**
  String get settingsAboutTileHint;

  /// No description provided for @restAlertTitle.
  ///
  /// In es, this message translates to:
  /// **'Descanso terminado'**
  String get restAlertTitle;

  /// No description provided for @restAlertChannel.
  ///
  /// In es, this message translates to:
  /// **'Fin del descanso'**
  String get restAlertChannel;

  /// No description provided for @restAlertHint.
  ///
  /// In es, this message translates to:
  /// **'¿Avisarte con la pantalla apagada?'**
  String get restAlertHint;

  /// No description provided for @restAlertAllow.
  ///
  /// In es, this message translates to:
  /// **'Permitir'**
  String get restAlertAllow;

  /// No description provided for @settingsRestAlert.
  ///
  /// In es, this message translates to:
  /// **'Aviso con la pantalla apagada'**
  String get settingsRestAlert;

  /// No description provided for @settingsRestAlertReady.
  ///
  /// In es, this message translates to:
  /// **'Activo: tu teléfono te avisará al terminar el descanso.'**
  String get settingsRestAlertReady;

  /// No description provided for @settingsRestAlertBlocked.
  ///
  /// In es, this message translates to:
  /// **'Falta permitir las notificaciones o las alarmas; sin eso, el aviso puede llegar tarde o no llegar.'**
  String get settingsRestAlertBlocked;

  /// No description provided for @settingsHelpTile.
  ///
  /// In es, this message translates to:
  /// **'Manual y primeros pasos'**
  String get settingsHelpTile;

  /// No description provided for @settingsHelpTileHint.
  ///
  /// In es, this message translates to:
  /// **'Todo, paso a paso'**
  String get settingsHelpTileHint;

  /// No description provided for @musclesWeekly.
  ///
  /// In es, this message translates to:
  /// **'Series por semana'**
  String get musclesWeekly;

  /// No description provided for @musclesWeeklyMuscle.
  ///
  /// In es, this message translates to:
  /// **'Músculo'**
  String get musclesWeeklyMuscle;

  /// No description provided for @musclesWeeklySummary.
  ///
  /// In es, this message translates to:
  /// **'{count} de {total} semanas en tu rango de {min} a {max} series.'**
  String musclesWeeklySummary(int count, int total, int min, int max);

  /// No description provided for @foodTitle.
  ///
  /// In es, this message translates to:
  /// **'Registro de comida'**
  String get foodTitle;

  /// No description provided for @foodHint.
  ///
  /// In es, this message translates to:
  /// **'Anota lo que comes y compártelo con tu entrenador o nutricionista'**
  String get foodHint;

  /// No description provided for @foodViewDetail.
  ///
  /// In es, this message translates to:
  /// **'Detalle'**
  String get foodViewDetail;

  /// No description provided for @foodViewSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get foodViewSummary;

  /// No description provided for @foodToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy · {date}'**
  String foodToday(String date);

  /// No description provided for @foodYesterday.
  ///
  /// In es, this message translates to:
  /// **'Ayer · {date}'**
  String foodYesterday(String date);

  /// No description provided for @foodPrevDay.
  ///
  /// In es, this message translates to:
  /// **'Día anterior'**
  String get foodPrevDay;

  /// No description provided for @foodNextDay.
  ///
  /// In es, this message translates to:
  /// **'Día siguiente'**
  String get foodNextDay;

  /// No description provided for @foodOf.
  ///
  /// In es, this message translates to:
  /// **'de {goal}'**
  String foodOf(String goal);

  /// No description provided for @foodLeft.
  ///
  /// In es, this message translates to:
  /// **'Faltan {kcal}'**
  String foodLeft(String kcal);

  /// No description provided for @foodOver.
  ///
  /// In es, this message translates to:
  /// **'{kcal} de más'**
  String foodOver(String kcal);

  /// No description provided for @foodRingLeft.
  ///
  /// In es, this message translates to:
  /// **'Faltan'**
  String get foodRingLeft;

  /// No description provided for @foodRingOver.
  ///
  /// In es, this message translates to:
  /// **'De más'**
  String get foodRingOver;

  /// No description provided for @foodRingEaten.
  ///
  /// In es, this message translates to:
  /// **'Llevas'**
  String get foodRingEaten;

  /// No description provided for @foodProtein.
  ///
  /// In es, this message translates to:
  /// **'Proteína'**
  String get foodProtein;

  /// No description provided for @foodCarbs.
  ///
  /// In es, this message translates to:
  /// **'Carbohidratos'**
  String get foodCarbs;

  /// No description provided for @foodFat.
  ///
  /// In es, this message translates to:
  /// **'Grasa'**
  String get foodFat;

  /// No description provided for @foodGramsOf.
  ///
  /// In es, this message translates to:
  /// **'{value} de {goal} g'**
  String foodGramsOf(String value, String goal);

  /// No description provided for @foodMealLine.
  ///
  /// In es, this message translates to:
  /// **'{kcal} kcal · {protein} g prot.'**
  String foodMealLine(String kcal, String protein);

  /// No description provided for @foodProteinShort.
  ///
  /// In es, this message translates to:
  /// **'{protein} g prot.'**
  String foodProteinShort(String protein);

  /// No description provided for @foodAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar'**
  String get foodAdd;

  /// No description provided for @foodAddTo.
  ///
  /// In es, this message translates to:
  /// **'Agregar · {meal}'**
  String foodAddTo(String meal);

  /// No description provided for @foodAddToMeal.
  ///
  /// In es, this message translates to:
  /// **'Agregar en {meal}'**
  String foodAddToMeal(String meal);

  /// No description provided for @foodOtherMeal.
  ///
  /// In es, this message translates to:
  /// **'Otra comida'**
  String get foodOtherMeal;

  /// No description provided for @foodNothing.
  ///
  /// In es, this message translates to:
  /// **'Sin anotar'**
  String get foodNothing;

  /// No description provided for @foodGoalMissing.
  ///
  /// In es, this message translates to:
  /// **'Calcula tu meta para ver cuánto te falta cada día.'**
  String get foodGoalMissing;

  /// No description provided for @foodGoalButton.
  ///
  /// In es, this message translates to:
  /// **'Calcular mi meta'**
  String get foodGoalButton;

  /// No description provided for @foodQuick.
  ///
  /// In es, this message translates to:
  /// **'Agregar con un toque'**
  String get foodQuick;

  /// No description provided for @foodAdded.
  ///
  /// In es, this message translates to:
  /// **'{meal}: {food}'**
  String foodAdded(String meal, String food);

  /// No description provided for @foodDeleted.
  ///
  /// In es, this message translates to:
  /// **'Eliminado: {food}'**
  String foodDeleted(String food);

  /// No description provided for @foodWeek.
  ///
  /// In es, this message translates to:
  /// **'Tu semana'**
  String get foodWeek;

  /// No description provided for @foodOnHome.
  ///
  /// In es, this message translates to:
  /// **'Mostrar en Inicio'**
  String get foodOnHome;

  /// No description provided for @foodOnHomeHint.
  ///
  /// In es, this message translates to:
  /// **'Muestra lo que llevas hoy y un botón para anotar.'**
  String get foodOnHomeHint;

  /// No description provided for @foodHomeTitle.
  ///
  /// In es, this message translates to:
  /// **'Comida de hoy'**
  String get foodHomeTitle;

  /// No description provided for @foodHomeEmpty.
  ///
  /// In es, this message translates to:
  /// **'Anota lo que comes hoy'**
  String get foodHomeEmpty;

  /// No description provided for @foodHomeLine.
  ///
  /// In es, this message translates to:
  /// **'{kcal} de {goal} kcal\n{protein} de {proteinGoal} g de proteína'**
  String foodHomeLine(
    String kcal,
    String goal,
    String protein,
    String proteinGoal,
  );

  /// No description provided for @foodSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar alimento'**
  String get foodSearch;

  /// No description provided for @foodRecent.
  ///
  /// In es, this message translates to:
  /// **'Recientes'**
  String get foodRecent;

  /// No description provided for @foodPlates.
  ///
  /// In es, this message translates to:
  /// **'Mis platos'**
  String get foodPlates;

  /// No description provided for @foodOwn.
  ///
  /// In es, this message translates to:
  /// **'Propios'**
  String get foodOwn;

  /// No description provided for @foodNoRecent.
  ///
  /// In es, this message translates to:
  /// **'Aquí aparecerá lo que anotes, para repetirlo con un toque. Empieza por el buscador.'**
  String get foodNoRecent;

  /// No description provided for @foodNoPlates.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes platos guardados. Ármalos en la calculadora nutricional.'**
  String get foodNoPlates;

  /// No description provided for @foodNoOwn.
  ///
  /// In es, this message translates to:
  /// **'Crea los alimentos que no encuentres: marcas locales o recetas tuyas.'**
  String get foodNoOwn;

  /// No description provided for @foodNoMatch.
  ///
  /// In es, this message translates to:
  /// **'Ningún alimento coincide. Puedes crearlo con los datos de la etiqueta.'**
  String get foodNoMatch;

  /// No description provided for @foodRepeatYesterday.
  ///
  /// In es, this message translates to:
  /// **'Repetir lo de ayer'**
  String get foodRepeatYesterday;

  /// No description provided for @foodRepeatPrevious.
  ///
  /// In es, this message translates to:
  /// **'Repetir lo del día anterior'**
  String get foodRepeatPrevious;

  /// No description provided for @foodDone.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get foodDone;

  /// No description provided for @foodPer100.
  ///
  /// In es, this message translates to:
  /// **'{kcal} kcal y {protein} g de proteína en 100 g'**
  String foodPer100(String kcal, String protein);

  /// No description provided for @foodMeal.
  ///
  /// In es, this message translates to:
  /// **'Comida'**
  String get foodMeal;

  /// No description provided for @foodCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear alimento'**
  String get foodCreate;

  /// No description provided for @foodOwnNew.
  ///
  /// In es, this message translates to:
  /// **'Alimento propio'**
  String get foodOwnNew;

  /// No description provided for @foodOwnIntro.
  ///
  /// In es, this message translates to:
  /// **'Copia los datos de la etiqueta una sola vez.'**
  String get foodOwnIntro;

  /// No description provided for @foodOwnName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get foodOwnName;

  /// No description provided for @foodOwnPortion.
  ///
  /// In es, this message translates to:
  /// **'Porción (ej. 1 unidad)'**
  String get foodOwnPortion;

  /// No description provided for @foodOwnPortionDefault.
  ///
  /// In es, this message translates to:
  /// **'1 porción'**
  String get foodOwnPortionDefault;

  /// No description provided for @foodOwnWeight.
  ///
  /// In es, this message translates to:
  /// **'Pesa (g)'**
  String get foodOwnWeight;

  /// No description provided for @foodOwnKcal.
  ///
  /// In es, this message translates to:
  /// **'Calorías (kcal)'**
  String get foodOwnKcal;

  /// No description provided for @foodOwnProtein.
  ///
  /// In es, this message translates to:
  /// **'Proteína (g)'**
  String get foodOwnProtein;

  /// No description provided for @foodOwnCarbs.
  ///
  /// In es, this message translates to:
  /// **'Carbohidratos (g)'**
  String get foodOwnCarbs;

  /// No description provided for @foodOwnFat.
  ///
  /// In es, this message translates to:
  /// **'Grasa (g)'**
  String get foodOwnFat;

  /// No description provided for @foodOwnPositive.
  ///
  /// In es, this message translates to:
  /// **'Debe ser mayor que 0.'**
  String get foodOwnPositive;

  /// No description provided for @foodOwnMatch.
  ///
  /// In es, this message translates to:
  /// **'Las calorías cuadran con los nutrientes.'**
  String get foodOwnMatch;

  /// No description provided for @foodOwnMismatch.
  ///
  /// In es, this message translates to:
  /// **'Con esos nutrientes serían unas {kcal} kcal. Revisa la etiqueta; igual puedes guardarlo.'**
  String foodOwnMismatch(String kcal);

  /// No description provided for @foodOwnTooHeavy.
  ///
  /// In es, this message translates to:
  /// **'Los nutrientes pesan más que la porción. Revisa el peso.'**
  String get foodOwnTooHeavy;

  /// No description provided for @foodOwnDeleteHint.
  ///
  /// In es, this message translates to:
  /// **'Lo que ya anotaste con este alimento no se borra.'**
  String get foodOwnDeleteHint;

  /// No description provided for @foodWeekMean.
  ///
  /// In es, this message translates to:
  /// **'{kcal} kcal al día'**
  String foodWeekMean(String kcal);

  /// No description provided for @foodWeekGoal.
  ///
  /// In es, this message translates to:
  /// **'Meta: {kcal} kcal'**
  String foodWeekGoal(String kcal);

  /// No description provided for @foodWeekEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay días completos anotados en esta semana.'**
  String get foodWeekEmpty;

  /// No description provided for @foodRealTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Funciona tu meta?'**
  String get foodRealTitle;

  /// No description provided for @foodRealIntro.
  ///
  /// In es, this message translates to:
  /// **'Con 4 semanas de comida y peso se puede estimar cuánto gastas de verdad.'**
  String get foodRealIntro;

  /// No description provided for @foodRealMissing.
  ///
  /// In es, this message translates to:
  /// **'En las últimas 4 semanas llevas {days} de {needDays} días anotados y {weights} de {needWeights} pesajes, repartidos en al menos 3 semanas.'**
  String foodRealMissing(
    String days,
    String needDays,
    String weights,
    String needWeights,
  );

  /// No description provided for @foodRealValue.
  ///
  /// In es, this message translates to:
  /// **'Gastas unas {kcal} kcal al día'**
  String foodRealValue(String kcal);

  /// No description provided for @foodRealDown.
  ///
  /// In es, this message translates to:
  /// **'Comiste {kcal} kcal al día en promedio y tu peso bajó {weight} en 4 semanas.'**
  String foodRealDown(String kcal, String weight);

  /// No description provided for @foodRealUp.
  ///
  /// In es, this message translates to:
  /// **'Comiste {kcal} kcal al día en promedio y tu peso subió {weight} en 4 semanas.'**
  String foodRealUp(String kcal, String weight);

  /// No description provided for @foodRealSame.
  ///
  /// In es, this message translates to:
  /// **'Comiste {kcal} kcal al día en promedio y tu peso se mantuvo.'**
  String foodRealSame(String kcal);

  /// No description provided for @foodRealFormula.
  ///
  /// In es, this message translates to:
  /// **'Con la fórmula de Calorías y proteína habíamos calculado {kcal}.'**
  String foodRealFormula(String kcal);

  /// No description provided for @foodRealNote.
  ///
  /// In es, this message translates to:
  /// **'Cuenta solo lo que anotas: si olvidas comidas, el resultado sale más bajo que tu gasto real.'**
  String get foodRealNote;

  /// No description provided for @foodAddWeight.
  ///
  /// In es, this message translates to:
  /// **'Registrar peso'**
  String get foodAddWeight;

  /// No description provided for @foodShareTitle.
  ///
  /// In es, this message translates to:
  /// **'Compartir registro'**
  String get foodShareTitle;

  /// No description provided for @foodShareDay.
  ///
  /// In es, this message translates to:
  /// **'Este día'**
  String get foodShareDay;

  /// No description provided for @foodShareWeek.
  ///
  /// In es, this message translates to:
  /// **'7 días'**
  String get foodShareWeek;

  /// No description provided for @foodShareMonth.
  ///
  /// In es, this message translates to:
  /// **'30 días'**
  String get foodShareMonth;

  /// No description provided for @foodShareImage.
  ///
  /// In es, this message translates to:
  /// **'Imagen'**
  String get foodShareImage;

  /// No description provided for @foodShareExcel.
  ///
  /// In es, this message translates to:
  /// **'Excel'**
  String get foodShareExcel;

  /// No description provided for @foodShareEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay comida anotada en estos días.'**
  String get foodShareEmpty;

  /// No description provided for @foodShareMonthNote.
  ///
  /// In es, this message translates to:
  /// **'La imagen de 30 días lleva los totales. Cada alimento va en el Excel.'**
  String get foodShareMonthNote;

  /// No description provided for @foodSharePrivacy.
  ///
  /// In es, this message translates to:
  /// **'Lleva tu nombre y lo que anotaste. Solo se envía a quien tú elijas.'**
  String get foodSharePrivacy;

  /// No description provided for @foodDayGoal.
  ///
  /// In es, this message translates to:
  /// **'Meta al día: {kcal} kcal · {protein} g de proteína'**
  String foodDayGoal(String kcal, String protein);

  /// No description provided for @foodDayGoalShort.
  ///
  /// In es, this message translates to:
  /// **'Meta'**
  String get foodDayGoalShort;

  /// No description provided for @foodDayMean.
  ///
  /// In es, this message translates to:
  /// **'Promedio al día'**
  String get foodDayMean;

  /// No description provided for @foodDayMeanNoToday.
  ///
  /// In es, this message translates to:
  /// **'Promedio, sin contar hoy'**
  String get foodDayMeanNoToday;

  /// No description provided for @foodScreenTitle.
  ///
  /// In es, this message translates to:
  /// **'Comida'**
  String get foodScreenTitle;

  /// No description provided for @foodColDay.
  ///
  /// In es, this message translates to:
  /// **'Día'**
  String get foodColDay;

  /// No description provided for @foodColFood.
  ///
  /// In es, this message translates to:
  /// **'Alimento'**
  String get foodColFood;

  /// No description provided for @foodColQty.
  ///
  /// In es, this message translates to:
  /// **'Cantidad'**
  String get foodColQty;

  /// No description provided for @foodColGrams.
  ///
  /// In es, this message translates to:
  /// **'Gramos'**
  String get foodColGrams;

  /// No description provided for @foodColTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get foodColTotal;

  /// No description provided for @foodSheetSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get foodSheetSummary;

  /// No description provided for @foodSheetDetail.
  ///
  /// In es, this message translates to:
  /// **'Detalle'**
  String get foodSheetDetail;

  /// No description provided for @ffmiTitle.
  ///
  /// In es, this message translates to:
  /// **'Índice de masa magra'**
  String get ffmiTitle;

  /// No description provided for @ffmiHint.
  ///
  /// In es, this message translates to:
  /// **'Cuánta masa magra tienes para tu estatura (FFMI)'**
  String get ffmiHint;

  /// No description provided for @ffmiData.
  ///
  /// In es, this message translates to:
  /// **'Tus datos'**
  String get ffmiData;

  /// No description provided for @ffmiChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get ffmiChange;

  /// No description provided for @ffmiWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso ({unit})'**
  String ffmiWeight(String unit);

  /// No description provided for @ffmiHeight.
  ///
  /// In es, this message translates to:
  /// **'Estatura ({unit})'**
  String ffmiHeight(String unit);

  /// No description provided for @ffmiFat.
  ///
  /// In es, this message translates to:
  /// **'Grasa corporal (%)'**
  String get ffmiFat;

  /// No description provided for @ffmiDataLine.
  ///
  /// In es, this message translates to:
  /// **'{sex} · {weight} · {height} · {fat} % de grasa'**
  String ffmiDataLine(String sex, String weight, String height, String fat);

  /// No description provided for @ffmiMissing.
  ///
  /// In es, this message translates to:
  /// **'Completa tus datos para ver el resultado.'**
  String get ffmiMissing;

  /// No description provided for @ffmiOutOfRange.
  ///
  /// In es, this message translates to:
  /// **'Revisa los datos: alguno está fuera de lo posible.'**
  String get ffmiOutOfRange;

  /// No description provided for @ffmiPopulation.
  ///
  /// In es, this message translates to:
  /// **'Población'**
  String get ffmiPopulation;

  /// No description provided for @ffmiRange.
  ///
  /// In es, this message translates to:
  /// **'{low} a {high}'**
  String ffmiRange(String low, String high);

  /// No description provided for @ffmiReference.
  ///
  /// In es, this message translates to:
  /// **'Referencia'**
  String get ffmiReference;

  /// No description provided for @ffmiMargin.
  ///
  /// In es, this message translates to:
  /// **'La franja alrededor del punto es el margen: entre {low} y {high}, porque el % de grasa es aproximado.'**
  String ffmiMargin(String low, String high);

  /// No description provided for @ffmiLean.
  ///
  /// In es, this message translates to:
  /// **'Masa magra'**
  String get ffmiLean;

  /// No description provided for @ffmiToReference.
  ///
  /// In es, this message translates to:
  /// **'Hasta la referencia alta'**
  String get ffmiToReference;

  /// No description provided for @ffmiAbove.
  ///
  /// In es, this message translates to:
  /// **'Por encima de la referencia alta'**
  String get ffmiAbove;

  /// No description provided for @ffmiNote.
  ///
  /// In es, this message translates to:
  /// **'Es una referencia de grupos estudiados, no tu límite. Tampoco dice si alguien usa esteroides.'**
  String get ffmiNote;

  /// No description provided for @ffmiMinor.
  ///
  /// In es, this message translates to:
  /// **'Las referencias son de adultos: antes de los 18 años el cuerpo sigue creciendo.'**
  String get ffmiMinor;

  /// No description provided for @ffmiEvolution.
  ///
  /// In es, this message translates to:
  /// **'Tu evolución'**
  String get ffmiEvolution;

  /// No description provided for @ffmiChangeSince.
  ///
  /// In es, this message translates to:
  /// **'{change} desde {date}'**
  String ffmiChangeSince(String change, String date);

  /// No description provided for @ffmiEvolutionEmpty.
  ///
  /// In es, this message translates to:
  /// **'Guarda al menos dos pesos con su % de grasa para ver tu evolución.'**
  String get ffmiEvolutionEmpty;

  /// No description provided for @ffmiLog.
  ///
  /// In es, this message translates to:
  /// **'Registrar peso y grasa'**
  String get ffmiLog;

  /// No description provided for @ffmiSources.
  ///
  /// In es, this message translates to:
  /// **'En qué se basa'**
  String get ffmiSources;

  /// No description provided for @ffmiSource1.
  ///
  /// In es, this message translates to:
  /// **'Rango de la población: 5.635 adultos sanos.'**
  String get ffmiSource1;

  /// No description provided for @ffmiSource2.
  ///
  /// In es, this message translates to:
  /// **'Hombres: referencia de 25 y ajuste a 1,80 m de estatura, con 157 atletas.'**
  String get ffmiSource2;

  /// No description provided for @ffmiSource3.
  ///
  /// In es, this message translates to:
  /// **'Hombres: en 235 jugadores de fútbol americano hubo valores mayores.'**
  String get ffmiSource3;

  /// No description provided for @ffmiSource4.
  ///
  /// In es, this message translates to:
  /// **'Mujeres: 23,9, lo que solo supera el 2,5 % de 372 deportistas.'**
  String get ffmiSource4;

  /// No description provided for @foodWeekMeanHint.
  ///
  /// In es, this message translates to:
  /// **'Promedio de {days, plural, =1{1 día anotado} other{{days} días anotados}}, sin contar hoy.\nProteína: {protein} g'**
  String foodWeekMeanHint(int days, String protein);

  /// No description provided for @backupAuto.
  ///
  /// In es, this message translates to:
  /// **'Copia automática'**
  String get backupAuto;

  /// No description provided for @backupAutoHint.
  ///
  /// In es, this message translates to:
  /// **'La app guarda tus datos y fotos sin que tengas que acordarte.'**
  String get backupAutoHint;

  /// No description provided for @backupWhere.
  ///
  /// In es, this message translates to:
  /// **'Dónde se guarda'**
  String get backupWhere;

  /// No description provided for @backupChosenPlace.
  ///
  /// In es, this message translates to:
  /// **'En el lugar que elegiste'**
  String get backupChosenPlace;

  /// No description provided for @backupHowOften.
  ///
  /// In es, this message translates to:
  /// **'Cada cuánto'**
  String get backupHowOften;

  /// No description provided for @backupDaily.
  ///
  /// In es, this message translates to:
  /// **'Día'**
  String get backupDaily;

  /// No description provided for @backupWeekly.
  ///
  /// In es, this message translates to:
  /// **'Semana'**
  String get backupWeekly;

  /// No description provided for @backupMonthly.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get backupMonthly;

  /// No description provided for @backupNow.
  ///
  /// In es, this message translates to:
  /// **'Copiar ahora'**
  String get backupNow;

  /// No description provided for @backupSaving.
  ///
  /// In es, this message translates to:
  /// **'Guardando la copia…'**
  String get backupSaving;

  /// No description provided for @backupNone.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes copias'**
  String get backupNone;

  /// No description provided for @backupLast.
  ///
  /// In es, this message translates to:
  /// **'Última copia: {when}'**
  String backupLast(String when);

  /// No description provided for @backupToday.
  ///
  /// In es, this message translates to:
  /// **'hoy, {time}'**
  String backupToday(String time);

  /// No description provided for @backupYesterday.
  ///
  /// In es, this message translates to:
  /// **'ayer, {time}'**
  String backupYesterday(String time);

  /// No description provided for @backupOnDay.
  ///
  /// In es, this message translates to:
  /// **'{day}, {time}'**
  String backupOnDay(String day, String time);

  /// No description provided for @backupOffNote.
  ///
  /// In es, this message translates to:
  /// **'Tus datos solo están en este equipo.'**
  String get backupOffNote;

  /// No description provided for @backupCloudNote.
  ///
  /// In es, this message translates to:
  /// **'Se actualiza siempre el mismo archivo.'**
  String get backupCloudNote;

  /// No description provided for @backupFolderNote.
  ///
  /// In es, this message translates to:
  /// **'Se conservan las últimas {count} copias.'**
  String backupFolderNote(int count);

  /// No description provided for @backupWhereTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Dónde quieres guardarla?'**
  String get backupWhereTitle;

  /// No description provided for @backupToCloud.
  ///
  /// In es, this message translates to:
  /// **'Google Drive u otra nube'**
  String get backupToCloud;

  /// No description provided for @backupToCloudHint.
  ///
  /// In es, this message translates to:
  /// **'Recomendado: te sirve aunque pierdas el celular. En la pantalla que sigue, abre el menú de arriba a la izquierda, elige Drive y toca Guardar.'**
  String get backupToCloudHint;

  /// No description provided for @backupToFolder.
  ///
  /// In es, this message translates to:
  /// **'Una carpeta de este celular'**
  String get backupToFolder;

  /// No description provided for @backupToFolderHint.
  ///
  /// In es, this message translates to:
  /// **'Guarda las últimas {count} copias. Te sirve si borras la app, pero no si pierdes el celular.'**
  String backupToFolderHint(int count);

  /// No description provided for @backupPickFolder.
  ///
  /// In es, this message translates to:
  /// **'Carpeta para las copias'**
  String get backupPickFolder;

  /// No description provided for @backupPickError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo usar ese lugar. Prueba con otro.'**
  String get backupPickError;

  /// No description provided for @backupNothingYet.
  ///
  /// In es, this message translates to:
  /// **'Listo. La primera copia se hará cuando tengas datos.'**
  String get backupNothingYet;

  /// No description provided for @backupFailTitle.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar la copia'**
  String get backupFailTitle;

  /// No description provided for @backupFailPermission.
  ///
  /// In es, this message translates to:
  /// **'La app ya no tiene permiso para guardar ahí. Vuelve a elegir el lugar.'**
  String get backupFailPermission;

  /// No description provided for @backupFailMissing.
  ///
  /// In es, this message translates to:
  /// **'No se encuentra la carpeta o el archivo. Vuelve a elegir el lugar.'**
  String get backupFailMissing;

  /// No description provided for @backupFailIo.
  ///
  /// In es, this message translates to:
  /// **'Revisa que haya espacio y que el lugar esté disponible. La app lo intentará de nuevo.'**
  String get backupFailIo;

  /// No description provided for @backupFailAction.
  ///
  /// In es, this message translates to:
  /// **'Revisar'**
  String get backupFailAction;

  /// No description provided for @backupRemindTitle.
  ///
  /// In es, this message translates to:
  /// **'Protege tu progreso'**
  String get backupRemindTitle;

  /// No description provided for @backupRemindNever.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes una copia de seguridad. Si pierdes este equipo, pierdes tus datos.'**
  String get backupRemindNever;

  /// No description provided for @backupRemindOld.
  ///
  /// In es, this message translates to:
  /// **'Tu última copia de seguridad es de hace {days} días.'**
  String backupRemindOld(int days);

  /// No description provided for @backupRemindAction.
  ///
  /// In es, this message translates to:
  /// **'Activar copia automática'**
  String get backupRemindAction;

  /// No description provided for @backupRemindLater.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get backupRemindLater;

  /// No description provided for @settingsBackupTileOn.
  ///
  /// In es, this message translates to:
  /// **'Automática activada'**
  String get settingsBackupTileOn;

  /// No description provided for @settingsBackupTileFail.
  ///
  /// In es, this message translates to:
  /// **'Revisar: no se guardó'**
  String get settingsBackupTileFail;

  /// No description provided for @backupFolderNoteDesktop.
  ///
  /// In es, this message translates to:
  /// **'Se conservan las últimas {count} copias. Si la carpeta es de OneDrive o Google Drive, también quedan en la nube.'**
  String backupFolderNoteDesktop(int count);

  /// No description provided for @reminderSetting.
  ///
  /// In es, this message translates to:
  /// **'Recordatorio para entrenar'**
  String get reminderSetting;

  /// No description provided for @reminderHint.
  ///
  /// In es, this message translates to:
  /// **'Una notificación los días que elijas. No llega si ya entrenaste ese día.'**
  String get reminderHint;

  /// No description provided for @reminderTime.
  ///
  /// In es, this message translates to:
  /// **'Hora'**
  String get reminderTime;

  /// No description provided for @reminderUseMine.
  ///
  /// In es, this message translates to:
  /// **'Usar los días de mi programación'**
  String get reminderUseMine;

  /// No description provided for @reminderBlocked.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones apagadas'**
  String get reminderBlocked;

  /// No description provided for @reminderBlockedHint.
  ///
  /// In es, this message translates to:
  /// **'Si el botón no hace nada, actívalas en los ajustes del teléfono.'**
  String get reminderBlockedHint;

  /// No description provided for @reminderTitle.
  ///
  /// In es, this message translates to:
  /// **'Hoy es día de entrenar'**
  String get reminderTitle;

  /// No description provided for @reminderTitleRoutine.
  ///
  /// In es, this message translates to:
  /// **'Hoy toca {routine}'**
  String reminderTitleRoutine(String routine);

  /// No description provided for @reminderBody.
  ///
  /// In es, this message translates to:
  /// **'Cuando estés listo, toca aquí para empezar.'**
  String get reminderBody;

  /// No description provided for @reminderLate.
  ///
  /// In es, this message translates to:
  /// **'Puede llegar hasta una hora después si no permites las alarmas.'**
  String get reminderLate;

  /// No description provided for @poolLengthM.
  ///
  /// In es, this message translates to:
  /// **'{n} metros'**
  String poolLengthM(int n);

  /// No description provided for @poolLengthYd.
  ///
  /// In es, this message translates to:
  /// **'{n} yardas'**
  String poolLengthYd(int n);

  /// No description provided for @settingsHomeTile.
  ///
  /// In es, this message translates to:
  /// **'Pantalla de Inicio'**
  String get settingsHomeTile;

  /// No description provided for @settingsHomeTileHint.
  ///
  /// In es, this message translates to:
  /// **'Qué se muestra'**
  String get settingsHomeTileHint;

  /// No description provided for @homeCustomize.
  ///
  /// In es, this message translates to:
  /// **'Personalizar Inicio'**
  String get homeCustomize;

  /// No description provided for @homePartsHint.
  ///
  /// In es, this message translates to:
  /// **'Tu rutina de hoy y los accesos rápidos siempre se ven. Elige qué más quieres ver.'**
  String get homePartsHint;

  /// No description provided for @homePartWeek.
  ///
  /// In es, this message translates to:
  /// **'Tu semana y racha'**
  String get homePartWeek;

  /// No description provided for @homePartWeekHint.
  ///
  /// In es, this message translates to:
  /// **'Los días que entrenaste y tus semanas seguidas.'**
  String get homePartWeekHint;

  /// No description provided for @homePartNext.
  ///
  /// In es, this message translates to:
  /// **'Próximo logro'**
  String get homePartNext;

  /// No description provided for @homePartNextHint.
  ///
  /// In es, this message translates to:
  /// **'La medalla que tienes más cerca.'**
  String get homePartNextHint;

  /// No description provided for @homePartGoalsHint.
  ///
  /// In es, this message translates to:
  /// **'El avance de hasta dos metas.'**
  String get homePartGoalsHint;

  /// No description provided for @homePartFood.
  ///
  /// In es, this message translates to:
  /// **'Comida de hoy'**
  String get homePartFood;

  /// No description provided for @homePartLastHint.
  ///
  /// In es, this message translates to:
  /// **'Un resumen de tu última sesión.'**
  String get homePartLastHint;

  /// No description provided for @homePartTip.
  ///
  /// In es, this message translates to:
  /// **'Consejo'**
  String get homePartTip;

  /// No description provided for @homePartTipHint.
  ///
  /// In es, this message translates to:
  /// **'Una idea corta para entrenar mejor.'**
  String get homePartTipHint;

  /// No description provided for @appColorsHint.
  ///
  /// In es, this message translates to:
  /// **'Se aplican a toda la app y siguen el modo claro u oscuro. Los colores del Timer se eligen aparte.'**
  String get appColorsHint;

  /// No description provided for @balanceTitle.
  ///
  /// In es, this message translates to:
  /// **'Equilibrio semanal'**
  String get balanceTitle;

  /// No description provided for @balanceHint.
  ///
  /// In es, this message translates to:
  /// **'Las series por músculo que suman tus rutinas'**
  String get balanceHint;

  /// No description provided for @balanceTimes.
  ///
  /// In es, this message translates to:
  /// **'Veces por semana'**
  String get balanceTimes;

  /// No description provided for @balanceFromSchedule.
  ///
  /// In es, this message translates to:
  /// **'Tomadas de tu Programación. Lo que cambies aquí es una simulación: no la modifica.'**
  String get balanceFromSchedule;

  /// No description provided for @balanceNoSchedule.
  ///
  /// In es, this message translates to:
  /// **'No tienes días programados. Indica cuántas veces por semana haces cada rutina.'**
  String get balanceNoSchedule;

  /// No description provided for @balanceResetSchedule.
  ///
  /// In es, this message translates to:
  /// **'Volver a mi Programación'**
  String get balanceResetSchedule;

  /// No description provided for @balanceResetZero.
  ///
  /// In es, this message translates to:
  /// **'Volver a cero'**
  String get balanceResetZero;

  /// No description provided for @balanceLess.
  ///
  /// In es, this message translates to:
  /// **'Una vez menos: {name}'**
  String balanceLess(String name);

  /// No description provided for @balanceMore.
  ///
  /// In es, this message translates to:
  /// **'Una vez más: {name}'**
  String balanceMore(String name);

  /// No description provided for @balanceEmpty.
  ///
  /// In es, this message translates to:
  /// **'Crea primero una rutina con ejercicios de fuerza. Aquí verás cuántas series suma cada músculo en la semana.'**
  String get balanceEmpty;

  /// No description provided for @balanceNothing.
  ///
  /// In es, this message translates to:
  /// **'Agrega al menos una rutina para ver las series de cada músculo.'**
  String get balanceNothing;

  /// No description provided for @balanceSummary.
  ///
  /// In es, this message translates to:
  /// **'{count} de {total} músculos llegan a {min} series'**
  String balanceSummary(int count, int total, int min);

  /// No description provided for @balanceWorkouts.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 entrenamiento a la semana} other{{count} entrenamientos a la semana}}'**
  String balanceWorkouts(int count);

  /// No description provided for @balanceHowCounted.
  ///
  /// In es, this message translates to:
  /// **'Cada serie suma 1 al músculo principal y 0,5 a los secundarios. La natación y el cardio no cuentan.'**
  String get balanceHowCounted;

  /// No description provided for @balanceInRange.
  ///
  /// In es, this message translates to:
  /// **'En tu rango'**
  String get balanceInRange;

  /// No description provided for @balanceAbove.
  ///
  /// In es, this message translates to:
  /// **'+{sets} sobre tu rango'**
  String balanceAbove(String sets);

  /// No description provided for @balanceBelow.
  ///
  /// In es, this message translates to:
  /// **'{sets} por debajo de tu rango'**
  String balanceBelow(String sets);

  /// No description provided for @balanceMissing.
  ///
  /// In es, this message translates to:
  /// **'Sin series en este plan'**
  String get balanceMissing;

  /// No description provided for @balanceUncounted.
  ///
  /// In es, this message translates to:
  /// **'Sin contar, porque no tienen músculo asignado: {names}'**
  String balanceUncounted(String names);

  /// No description provided for @balanceNote.
  ///
  /// In es, this message translates to:
  /// **'El rango es una referencia. Puedes pasarlo si quieres priorizar un músculo y te recuperas bien. Son series planeadas: que sean efectivas depende de tu esfuerzo al hacerlas.'**
  String get balanceNote;

  /// No description provided for @balanceTimesAWeek.
  ///
  /// In es, this message translates to:
  /// **'{count} veces a la semana'**
  String balanceTimesAWeek(int count);

  /// No description provided for @balanceSecondary.
  ///
  /// In es, this message translates to:
  /// **'secundario, cuenta la mitad'**
  String get balanceSecondary;

  /// No description provided for @balanceShow.
  ///
  /// In es, this message translates to:
  /// **'Ver ejercicios'**
  String get balanceShow;

  /// No description provided for @balanceHide.
  ///
  /// In es, this message translates to:
  /// **'Ocultar ejercicios'**
  String get balanceHide;

  /// No description provided for @exerciseDeleteWarning.
  ///
  /// In es, this message translates to:
  /// **'Se borra para siempre. No está en ninguna rutina ni en tu historial.'**
  String get exerciseDeleteWarning;

  /// No description provided for @exerciseDeleted.
  ///
  /// In es, this message translates to:
  /// **'«{name}» eliminado.'**
  String exerciseDeleted(String name);

  /// No description provided for @exerciseUsageRoutines.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 rutina} other{{count} rutinas}}'**
  String exerciseUsageRoutines(int count);

  /// No description provided for @exerciseUsageWorkouts.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 entrenamiento del historial} other{{count} entrenamientos del historial}}'**
  String exerciseUsageWorkouts(int count);

  /// No description provided for @exerciseUsageOthers.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 meta, plan Bilbo o temporizador} other{{count} metas, planes Bilbo o temporizadores}}'**
  String exerciseUsageOthers(int count);

  /// No description provided for @exerciseReplaceTitle.
  ///
  /// In es, this message translates to:
  /// **'Reemplazar y eliminar «{name}»'**
  String exerciseReplaceTitle(String name);

  /// No description provided for @exerciseReplaceText.
  ///
  /// In es, this message translates to:
  /// **'Lo estás usando. Para no perder nada, elige otro ejercicio que se mida igual y ocupará su lugar en:'**
  String get exerciseReplaceText;

  /// No description provided for @exerciseReplaceChoose.
  ///
  /// In es, this message translates to:
  /// **'Elegir ejercicio'**
  String get exerciseReplaceChoose;

  /// No description provided for @exerciseReplacePick.
  ///
  /// In es, this message translates to:
  /// **'Reemplazar por…'**
  String get exerciseReplacePick;

  /// No description provided for @exerciseReplaceConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Reemplazar por «{name}»?'**
  String exerciseReplaceConfirm(String name);

  /// No description provided for @exerciseReplaceResult.
  ///
  /// In es, this message translates to:
  /// **'«{from}» se elimina y «{to}» queda en su lugar, con sus pesos y repeticiones. No se puede deshacer. Cambia en:'**
  String exerciseReplaceResult(String from, String to);

  /// No description provided for @exerciseReplaceAction.
  ///
  /// In es, this message translates to:
  /// **'Reemplazar'**
  String get exerciseReplaceAction;

  /// No description provided for @exerciseReplaced.
  ///
  /// In es, this message translates to:
  /// **'«{from}» se reemplazó por «{to}».'**
  String exerciseReplaced(String from, String to);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
