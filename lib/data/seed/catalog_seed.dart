import 'dart:convert';

import 'package:drift/drift.dart';

import '../db/database.dart';

/// Nombre en cada idioma ('es', 'en').
typedef LocalizedName = Map<String, String>;

class SeedMuscleGroup {
  const SeedMuscleGroup(this.key, this.names);
  final String key;
  final LocalizedName names;
}

class SeedExercise {
  const SeedExercise({
    required this.key,
    required this.names,
    required this.discipline,
    required this.measure,
    required this.usesBodyweight,
    required this.groups,
    this.aliases = const [],
  });

  final String key;
  final LocalizedName names;
  final Discipline discipline;
  final MeasureType measure;
  final bool usesBodyweight;

  /// Claves de grupos musculares; el primero es el principal.
  final List<String> groups;

  /// Otros nombres con que se conoce (ej. "Dips"), para la búsqueda.
  final List<String> aliases;
}

/// Catálogo inicial que viene con la app (assets/seed/catalog.json).
class SeedCatalog {
  const SeedCatalog({
    required this.version,
    required this.muscleGroups,
    required this.exercises,
  });

  final int version;
  final List<SeedMuscleGroup> muscleGroups;
  final List<SeedExercise> exercises;

  static const assetPath = 'assets/seed/catalog.json';

  factory SeedCatalog.parse(String jsonText) {
    final data = jsonDecode(jsonText) as Map<String, dynamic>;
    LocalizedName names(Map<String, dynamic> m) =>
        {'es': m['es'] as String, 'en': m['en'] as String};

    final groups = [
      for (final g in data['muscleGroups'] as List)
        SeedMuscleGroup(g['key'] as String, names(g as Map<String, dynamic>)),
    ];
    final exercises = [
      for (final e in (data['exercises'] as List).cast<Map<String, dynamic>>())
        () {
          final measure = MeasureType.values.byName(e['measure'] as String);
          return SeedExercise(
            key: e['key'] as String,
            names: names(e),
            discipline: Discipline.values.byName(e['discipline'] as String),
            measure: measure,
            // En calistenia con repeticiones el peso corporal cuenta para el
            // volumen, salvo que el archivo diga lo contrario.
            usesBodyweight: e['bodyweight'] as bool? ??
                measure == MeasureType.bodyweightReps,
            groups: (e['groups'] as List).cast<String>(),
            aliases: (e['aliases'] as List? ?? const []).cast<String>(),
          );
        }(),
    ];
    return SeedCatalog(
      version: data['version'] as int,
      muscleGroups: groups,
      exercises: exercises,
    );
  }

  CatalogNames get names => CatalogNames(
        {
          for (final g in muscleGroups) g.key: g.names,
          for (final e in exercises) e.key: e.names,
        },
        {for (final e in exercises) e.key: e.aliases},
      );
}

/// Traducciones de los nombres del catálogo base, por `builtinKey`.
class CatalogNames {
  const CatalogNames(this._byKey, [this._aliases = const {}]);
  static const empty = CatalogNames({});

  final Map<String, LocalizedName> _byKey;
  final Map<String, List<String>> _aliases;

  /// Todos los nombres por los que se puede buscar un ejercicio: los de
  /// cada idioma y los alternativos (del catálogo o los que puso la persona).
  List<String> searchNames(Exercise e) {
    final key = e.builtinKey;
    return [
      e.name,
      if (key != null) ...?_byKey[key]?.values,
      if (key != null) ...?_aliases[key],
      ...splitAliases(e.aliases),
    ];
  }

  String? lookup(String key, String languageCode) {
    final n = _byKey[key];
    if (n == null) return null;
    return n[languageCode] ?? n['es'];
  }

  String exercise(Exercise e, String languageCode) =>
      (e.builtinKey == null ? null : lookup(e.builtinKey!, languageCode)) ??
      e.name;

  String muscleGroup(MuscleGroup g, String languageCode) =>
      (g.builtinKey == null ? null : lookup(g.builtinKey!, languageCode)) ??
      g.name ??
      '';
}

/// Nombres alternativos guardados como texto separado por comas.
List<String> splitAliases(String text) =>
    [for (final a in text.split(',')) if (a.trim().isNotEmpty) a.trim()];

/// Inserta los grupos y ejercicios base que falten. Es idempotente: no toca
/// lo que ya existe (ni lo que la persona archivó), así que una versión nueva
/// de la app puede agregar ejercicios sin duplicar.
Future<void> applySeed(AppDatabase db, SeedCatalog seed) async {
  await db.transaction(() async {
    final existingGroups = {
      for (final g in await (db.select(db.muscleGroups)
            ..where((t) => t.builtinKey.isNotNull()))
          .get())
        g.builtinKey!: g.id,
    };
    for (final g in seed.muscleGroups) {
      if (existingGroups.containsKey(g.key)) continue;
      final row = await db.into(db.muscleGroups).insertReturning(
            MuscleGroupsCompanion.insert(
              builtinKey: Value(g.key),
              name: Value(g.names['es']),
            ),
          );
      existingGroups[g.key] = row.id;
    }

    final existingExercises = {
      for (final e in await (db.select(db.exercises)
            ..where((t) => t.builtinKey.isNotNull()))
          .get())
        e.builtinKey!: e.name,
    };
    for (final e in seed.exercises) {
      final currentName = existingExercises[e.key];
      if (currentName != null) {
        if (currentName != e.names['es']) {
          await (db.update(db.exercises)..where((t) => t.builtinKey.equals(e.key)))
              .write(ExercisesCompanion(name: Value(e.names['es']!)));
        }
        continue;
      }
      final row = await db.into(db.exercises).insertReturning(
            ExercisesCompanion.insert(
              builtinKey: Value(e.key),
              name: e.names['es']!,
              discipline: e.discipline,
              measureType: e.measure,
              usesBodyweight: Value(e.usesBodyweight),
            ),
          );
      for (var i = 0; i < e.groups.length; i++) {
        final groupId = existingGroups[e.groups[i]];
        if (groupId == null) continue;
        await db.into(db.exerciseMuscleGroups).insert(
              ExerciseMuscleGroupsCompanion.insert(
                exerciseId: row.id,
                muscleGroupId: groupId,
                isPrimary: Value(i == 0),
              ),
            );
      }
    }
  });
}
