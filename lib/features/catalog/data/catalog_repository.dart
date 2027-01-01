import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../data/db/tables.dart' show nowUtc;
import '../../../data/seed/catalog_seed.dart';

/// Ejercicio con sus grupos musculares: el principal (si tiene) y los demás.
class CatalogExercise {
  const CatalogExercise(this.exercise, this.primaryGroupId, [this.otherGroupIds = const []]);
  final Exercise exercise;
  final String? primaryGroupId;
  final List<String> otherGroupIds;

  String get id => exercise.id;
  bool get isBuiltin => exercise.builtinKey != null;
}

/// Cuántas rutinas, entrenamientos y demás (metas, planes Bilbo y
/// temporizadores guardados) usan un ejercicio.
class ExerciseUsage {
  const ExerciseUsage({required this.routines, required this.workouts, required this.others});
  final int routines, workouts, others;

  bool get isEmpty => routines + workouts + others == 0;
}

class CatalogRepository {
  CatalogRepository(this._db);
  final AppDatabase _db;

  Stream<List<MuscleGroup>> watchMuscleGroups() =>
      _db.select(_db.muscleGroups).watch();

  Stream<List<CatalogExercise>> watchExercises({bool includeArchived = false}) {
    final link = _db.exerciseMuscleGroups;
    final query = _db.select(_db.exercises).join([
      leftOuterJoin(link, link.exerciseId.equalsExp(_db.exercises.id)),
    ]);
    if (!includeArchived) {
      query.where(_db.exercises.archived.equals(false));
    }
    // Una fila por grupo: se juntan las de un mismo ejercicio.
    return query.watch().map((rows) {
      final byId = <String, (Exercise, List<ExerciseMuscleGroup>)>{};
      for (final r in rows) {
        final e = r.readTable(_db.exercises);
        final g = r.readTableOrNull(link);
        final (_, links) = byId.putIfAbsent(e.id, () => (e, []));
        if (g != null) links.add(g);
      }
      return [
        for (final (e, links) in byId.values)
          CatalogExercise(
            e,
            links.where((g) => g.isPrimary).firstOrNull?.muscleGroupId,
            [for (final g in links) if (!g.isPrimary) g.muscleGroupId],
          ),
      ];
    });
  }

  Future<CatalogExercise?> getExercise(String id) async {
    final e = await (_db.select(_db.exercises)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (e == null) return null;
    final primary = await (_db.select(_db.exerciseMuscleGroups)
          ..where((t) => t.exerciseId.equals(id) & t.isPrimary.equals(true)))
        .getSingleOrNull();
    return CatalogExercise(e, primary?.muscleGroupId);
  }

  /// Crea o actualiza un ejercicio propio. Devuelve su id.
  Future<String> saveExercise({
    String? id,
    required String name,
    required Discipline discipline,
    required MeasureType measureType,
    required bool usesBodyweight,
    String? primaryGroupId,
    String? notes,
    List<String> aliases = const [],
  }) {
    return _db.transaction(() async {
      final companion = ExercisesCompanion(
        name: Value(name.trim()),
        discipline: Value(discipline),
        measureType: Value(measureType),
        usesBodyweight: Value(usesBodyweight),
        notes: Value(notes == null || notes.trim().isEmpty ? null : notes.trim()),
        aliases: Value(aliases.map((a) => a.replaceAll(',', ' ').trim()).where((a) => a.isNotEmpty).join(', ')),
        updatedAt: Value(nowUtc()),
      );
      final String exerciseId;
      if (id == null) {
        exerciseId =
            (await _db.into(_db.exercises).insertReturning(companion)).id;
      } else {
        exerciseId = id;
        await (_db.update(_db.exercises)..where((t) => t.id.equals(id)))
            .write(companion);
      }
      await (_db.delete(_db.exerciseMuscleGroups)
            ..where((t) =>
                t.exerciseId.equals(exerciseId) & t.isPrimary.equals(true)))
          .go();
      if (primaryGroupId != null) {
        await _db.into(_db.exerciseMuscleGroups).insertOnConflictUpdate(
              ExerciseMuscleGroupsCompanion.insert(
                exerciseId: exerciseId,
                muscleGroupId: primaryGroupId,
                isPrimary: const Value(true),
              ),
            );
      }
      return exerciseId;
    });
  }

  /// Unidad en la que se anota el peso de un ejercicio (null = la de Ajustes).
  Future<void> setWeightUnit(String id, WeightUnit? unit) =>
      (_db.update(_db.exercises)..where((t) => t.id.equals(id))).write(
        ExercisesCompanion(weightUnit: Value(unit), updatedAt: Value(nowUtc())),
      );

  /// Paso de la sugerencia de progresión (null = por defecto, 0 = apagada).
  Future<void> setProgressionStep(String id, double? kg) =>
      (_db.update(_db.exercises)..where((t) => t.id.equals(id))).write(
        ExercisesCompanion(progressionStepKg: Value(kg), updatedAt: Value(nowUtc())),
      );

  /// Dónde se usa un ejercicio, también en lo archivado.
  Future<ExerciseUsage> exerciseUsage(String id) async {
    Future<int> count(String sql, String value) async =>
        (await _db.customSelect(sql, variables: [Variable.withString(value)]).getSingle()).read<int>('n');
    return ExerciseUsage(
      routines: await count('SELECT COUNT(DISTINCT routine_id) AS n FROM routine_items WHERE exercise_id = ?', id),
      workouts: await count('SELECT COUNT(DISTINCT session_id) AS n FROM session_exercises WHERE exercise_id = ?', id),
      others: await count('SELECT COUNT(*) AS n FROM user_goals WHERE exercise_id = ?', id) +
          await count('SELECT COUNT(*) AS n FROM bilbo_plans WHERE exercise_id = ?', id) +
          await count("SELECT COUNT(*) AS n FROM timer_presets WHERE config_json LIKE '%' || ? || '%'", id),
    );
  }

  /// Borra para siempre un ejercicio propio que no se usa en ninguna parte.
  Future<void> deleteExercise(String id) => _db.transaction(() async {
        if (!(await exerciseUsage(id)).isEmpty) throw StateError('El ejercicio $id está en uso');
        await _deleteOwn(id);
      });

  /// Pasa a [toId] todo lo del ejercicio propio [fromId] (rutinas, historial,
  /// metas, planes Bilbo y temporizadores) y lo borra. Los dos se miden igual.
  Future<void> replaceExercise(String fromId, String toId) => _db.transaction(() async {
        final from = await (_db.select(_db.exercises)..where((t) => t.id.equals(fromId))).getSingle();
        final to = await (_db.select(_db.exercises)..where((t) => t.id.equals(toId))).getSingle();
        if (fromId == toId || from.measureType != to.measureType) {
          throw ArgumentError('No se puede reemplazar $fromId por $toId');
        }
        // La fecha de cambio se actualiza para que, al combinar una copia
        // anterior, gane lo reemplazado.
        final now = Value(nowUtc()), id = Value(toId);
        await (_db.update(_db.routineItems)..where((t) => t.exerciseId.equals(fromId)))
            .write(RoutineItemsCompanion(exerciseId: id, updatedAt: now));
        await (_db.update(_db.sessionExercises)..where((t) => t.exerciseId.equals(fromId)))
            .write(SessionExercisesCompanion(exerciseId: id, updatedAt: now));
        await (_db.update(_db.userGoals)..where((t) => t.exerciseId.equals(fromId)))
            .write(UserGoalsCompanion(exerciseId: id, updatedAt: now));
        await (_db.update(_db.bilboPlans)..where((t) => t.exerciseId.equals(fromId)))
            .write(BilboPlansCompanion(exerciseId: id, updatedAt: now));
        for (final p in await (_db.select(_db.timerPresets)..where((t) => t.configJson.contains(fromId))).get()) {
          await (_db.update(_db.timerPresets)..where((t) => t.id.equals(p.id))).write(
              TimerPresetsCompanion(configJson: Value(p.configJson.replaceAll(fromId, toId)), updatedAt: now));
        }
        for (final s in await (_db.select(_db.sessions)..where((t) => t.timerConfigJson.contains(fromId))).get()) {
          await (_db.update(_db.sessions)..where((t) => t.id.equals(s.id))).write(SessionsCompanion(
              timerConfigJson: Value(s.timerConfigJson!.replaceAll(fromId, toId)), updatedAt: now));
        }
        await _deleteOwn(fromId);
      });

  /// Los del catálogo base nunca se borran: volverían al abrir la app.
  Future<void> _deleteOwn(String id) async {
    final n = await (_db.delete(_db.exercises)..where((t) => t.id.equals(id) & t.builtinKey.isNull())).go();
    if (n != 1) throw StateError('El ejercicio $id no es propio');
  }

  /// Archivar lo saca de las listas sin tocar rutinas ni historial.
  Future<void> setArchived(String id, bool archived) =>
      (_db.update(_db.exercises)..where((t) => t.id.equals(id))).write(
        ExercisesCompanion(archived: Value(archived), updatedAt: Value(nowUtc())),
      );

  Future<String> addMuscleGroup(String name) async => (await _db
          .into(_db.muscleGroups)
          .insertReturning(MuscleGroupsCompanion.insert(name: Value(name.trim()))))
      .id;
}

final catalogRepositoryProvider =
    Provider((ref) => CatalogRepository(ref.watch(databaseProvider)));

/// Carga el catálogo inicial y agrega a la base lo que falte. Se resuelve una
/// vez al abrir la app.
final seedCatalogProvider = FutureProvider<SeedCatalog>((ref) async {
  final seed = SeedCatalog.parse(await rootBundle.loadString(SeedCatalog.assetPath));
  await applySeed(ref.watch(databaseProvider), seed);
  return seed;
});

/// Traducciones del catálogo base (vacío mientras carga).
final catalogNamesProvider = Provider<CatalogNames>(
    (ref) => ref.watch(seedCatalogProvider).value?.names ?? CatalogNames.empty);

final muscleGroupsProvider = StreamProvider<List<MuscleGroup>>(
    (ref) => ref.watch(catalogRepositoryProvider).watchMuscleGroups());

final exercisesProvider = StreamProvider<List<CatalogExercise>>(
    (ref) => ref.watch(catalogRepositoryProvider).watchExercises());

/// Todos los ejercicios por id, incluidos los archivados: para mostrar los
/// nombres en rutinas e historial aunque el ejercicio ya no esté en la lista.
final exerciseByIdProvider = StreamProvider<Map<String, CatalogExercise>>((ref) => ref
    .watch(catalogRepositoryProvider)
    .watchExercises(includeArchived: true)
    .map((list) => {for (final e in list) e.id: e}));
