import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'converters.dart';
import 'enums.dart';
import 'tables.dart';

export 'enums.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    AppSettings,
    Profiles,
    BodyWeightEntries,
    BodyMeasurements,
    MuscleGroups,
    Exercises,
    ExerciseMuscleGroups,
    Splits,
    Routines,
    RoutineWeekdays,
    RoutineItems,
    Sessions,
    SessionExercises,
    WorkoutSets,
    CardioSegments,
    SavedPlates,
    SwimSets,
    TimerPresets,
    ProgressPhotos,
    BilboPlans,
    BilboEntries,
    UserGoals,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  /// Subir este número cada vez que cambie el esquema y agregar el paso
  /// correspondiente en [migration].
  @override
  int get schemaVersion => 21;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await into(appSettings).insert(const AppSettingsCompanion());
        },
        onUpgrade: (m, from, to) async {
          // v2: divisiones; las rutinas pasan a ser plantillas sin días.
          if (from < 2) {
            await m.createTable(splits);
            await m.addColumn(routines, routines.splitId);
            await m.addColumn(routines, routines.splitPosition);
          }
          // v3: foto de perfil y fotos de progreso.
          if (from < 3) {
            await m.addColumn(profiles, profiles.photo);
            await m.createTable(progressPhotos);
          }
          // v4: nombres alternativos de ejercicios y variante de división.
          if (from < 4) {
            await m.addColumn(exercises, exercises.aliases);
            // Si se viene de v1, la tabla se acaba de crear completa (v2).
            if (from >= 2) await m.addColumn(splits, splits.variant);
          }
          if (from < 5) {
            await m.addColumn(profiles, profiles.sex);
            await m.addColumn(appSettings, appSettings.energyJson);
          }
          if (from < 6) {
            await m.addColumn(appSettings, appSettings.weeklySetsMin);
            await m.addColumn(appSettings, appSettings.weeklySetsMax);
          }
          if (from < 7) {
            await m.createTable(bilboPlans);
            await m.createTable(bilboEntries);
          }
          if (from < 8) {
            await m.addColumn(workoutSets, workoutSets.isFailure);
          }
          if (from < 9) {
            // Natación.
            await m.createTable(swimSets);
            await m.createIndex(idxSwimSessionExercise);
            await m.addColumn(routineItems, routineItems.swimBlock);
            await m.addColumn(appSettings, appSettings.poolUnit);
            await m.addColumn(appSettings, appSettings.poolLength);
          }
          if (from < 10) {
            // Composición corporal junto al peso.
            await m.addColumn(bodyWeightEntries, bodyWeightEntries.muscleMassKg);
            await m.addColumn(bodyWeightEntries, bodyWeightEntries.bodyFatPct);
            await m.addColumn(bodyWeightEntries, bodyWeightEntries.skeletalMassKg);
          }
          if (from < 11) {
            // Unidad de peso por ejercicio (kg o lb).
            await m.addColumn(exercises, exercises.weightUnit);
          }
          if (from < 12) {
            // Plato de la calculadora nutricional.
            await m.addColumn(appSettings, appSettings.nutritionJson);
          }
          if (from < 13) {
            // Descanso automático elegido en el entrenamiento; días de descanso.
            await m.addColumn(sessionExercises, sessionExercises.restS);
            await m.addColumn(appSettings, appSettings.restWeekdays);
          }
          if (from < 14) {
            // Tramos sin tiempo, hora de cada serie, platos guardados y
            // opciones del informe.
            await m.alterTable(TableMigration(cardioSegments));
            await m.addColumn(workoutSets, workoutSets.completedAt);
            await m.createTable(savedPlates);
            await m.addColumn(appSettings, appSettings.reportOptionsJson);
          }
          if (from < 15) {
            // Guía de la primera vez: quien ya usaba la app no la ve.
            await m.addColumn(appSettings, appSettings.welcomeDone);
            await update(appSettings).write(const AppSettingsCompanion(welcomeDone: Value(true)));
          }
          if (from < 16) {
            // Esfuerzo por serie (RIR) y sugerencia de progresión.
            await m.addColumn(workoutSets, workoutSets.rir);
            await m.addColumn(exercises, exercises.progressionStepKg);
            await m.addColumn(appSettings, appSettings.rirEnabled);
            await m.addColumn(appSettings, appSettings.progressionHints);
          }
          if (from < 17) {
            // Superseries en el entrenamiento.
            await m.addColumn(sessionExercises, sessionExercises.supersetGroup);
          }
          if (from < 18) {
            // Medidas corporales.
            await m.createTable(bodyMeasurements);
            await m.createIndex(idxBodyMeasurementsSiteDate);
          }
          if (from < 19) {
            // Metas.
            await m.createTable(userGoals);
          }
          if (from < 20) {
            // Colores de los temporizadores.
            await m.addColumn(appSettings, appSettings.timerColors);
          }
          if (from < 21) {
            // Voz en los temporizadores.
            await m.addColumn(appSettings, appSettings.timerVoice);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  static QueryExecutor _openConnection() {
    // Carpeta de datos de la app (no la de Documentos, que es visible y
    // sincronizable en Windows).
    return driftDatabase(
      name: 'avanzarfit',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Ajustes
  // -------------------------------------------------------------------------

  Stream<AppSetting> watchSettings() =>
      (select(appSettings)..where((s) => s.id.equals(1))).watchSingle();

  Future<void> updateSettings(AppSettingsCompanion changes) =>
      (update(appSettings)..where((s) => s.id.equals(1))).write(changes);
}
