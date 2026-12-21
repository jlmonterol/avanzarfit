import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/backup/backup_service.dart' show BackupError, BackupFormatException;
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../data/db/tables.dart' show nowUtc;

/// Lo que trae un archivo de rutinas, para mostrarlo antes de importarlo.
class SharedRoutinesPreview {
  const SharedRoutinesPreview(this.splitName, this.splitType, this.routineNames, this.newExercises);
  final String? splitName;
  final SplitType? splitType;
  final List<String> routineNames;

  /// Ejercicios propios que no existen aquí y se crearán.
  final List<String> newExercises;
}

/// Compartir rutinas o una división completa con otra persona.
///
/// El archivo lleva las rutinas con sus objetivos y los ejercicios propios
/// que usan. Los del catálogo base viajan por su clave. No lleva historial,
/// ni programación, ni datos personales.
class RoutineShareService {
  RoutineShareService(this._db);
  final AppDatabase _db;

  static const format = 'avanzarfit-routines';
  static const formatVersion = 1;

  Future<String> exportRoutine(String routineId) => _export(null, [routineId]);

  Future<String> exportSplit(String splitId) async {
    final routines = await (_db.select(_db.routines)
          ..where((t) => t.splitId.equals(splitId) & t.archived.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.splitPosition)]))
        .get();
    return _export(splitId, [for (final r in routines) r.id]);
  }

  Future<String> _export(String? splitId, List<String> routineIds) async {
    final split = splitId == null
        ? null
        : await (_db.select(_db.splits)..where((t) => t.id.equals(splitId))).getSingle();
    final routines = <Map<String, Object?>>[];
    final usedExercises = <String>{};
    for (final id in routineIds) {
      final r = await (_db.select(_db.routines)..where((t) => t.id.equals(id))).getSingle();
      final items = await (_db.select(_db.routineItems)
            ..where((t) => t.routineId.equals(id))
            ..orderBy([(t) => OrderingTerm.asc(t.position)]))
          .get();
      usedExercises.addAll(items.map((i) => i.exerciseId));
      routines.add({
        'name': r.name,
        'notes': r.notes,
        'items': [
          for (final i in items)
            {
              'exercise': i.exerciseId,
              'targetSets': i.targetSets,
              'targetRepsMin': i.targetRepsMin,
              'targetRepsMax': i.targetRepsMax,
              'targetWeightKg': i.targetWeightKg,
              'targetHoldS': i.targetHoldS,
              'targetDistanceM': i.targetDistanceM,
              'targetDurationS': i.targetDurationS,
              'restS': i.restS,
              'supersetGroup': i.supersetGroup,
              'notes': i.notes,
              'swimBlock': i.swimBlock?.name,
            }..removeWhere((_, v) => v == null),
        ],
      });
    }

    // Ejercicios: los base por clave; los propios completos, con sus grupos.
    final exercises = await (_db.select(_db.exercises)..where((t) => t.id.isIn(usedExercises))).get();
    final groups = {for (final g in await _db.select(_db.muscleGroups).get()) g.id: g};
    final links = await (_db.select(_db.exerciseMuscleGroups)
          ..where((t) => t.exerciseId.isIn(usedExercises)))
        .get();
    final refOf = <String, String>{};
    final custom = <Map<String, Object?>>[];
    for (final e in exercises) {
      if (e.builtinKey != null) {
        refOf[e.id] = 'builtin:${e.builtinKey}';
        continue;
      }
      final ref = 'custom:${custom.length}';
      refOf[e.id] = ref;
      custom.add({
        'ref': ref,
        'name': e.name,
        'discipline': e.discipline.name,
        'measureType': e.measureType.name,
        'usesBodyweight': e.usesBodyweight,
        'notes': e.notes,
        if (e.aliases.isNotEmpty) 'aliases': e.aliases,
        'muscleGroups': [
          for (final l in links.where((l) => l.exerciseId == e.id))
            if (groups[l.muscleGroupId] case final g?)
              {
                if (g.builtinKey != null) 'key': g.builtinKey else 'name': g.name,
                'primary': l.isPrimary,
              },
        ],
      }..removeWhere((_, v) => v == null));
    }
    for (final r in routines) {
      for (final i in r['items'] as List<Map<String, Object?>>) {
        i['exercise'] = refOf[i['exercise']];
      }
    }

    return const JsonEncoder.withIndent(' ').convert({
      'format': format,
      'formatVersion': formatVersion,
      if (split != null)
        'split': {
          'name': split.name,
          'type': split.type.name,
          'variant': split.variant,
          'notes': split.notes,
        }
          ..removeWhere((_, v) => v == null),
      'routines': routines,
      'exercises': custom,
    });
  }

  Map<String, Object?> _parse(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      throw const BackupFormatException(BackupError.notJson);
    }
    if (json is! Map<String, Object?> || json['format'] != format) {
      throw const BackupFormatException(BackupError.wrongFormat);
    }
    final v = json['formatVersion'];
    if (v is! int) throw const BackupFormatException(BackupError.corrupt);
    if (v > formatVersion) throw const BackupFormatException(BackupError.newerVersion);
    if (json['routines'] is! List || (json['exercises'] ?? const []) is! List) {
      throw const BackupFormatException(BackupError.corrupt);
    }
    return json;
  }

  /// Valida el archivo y dice qué se va a crear, sin tocar la base de datos.
  Future<SharedRoutinesPreview> preview(String text) async {
    final json = _parse(text);
    try {
      final split = json['split'] as Map<String, Object?>?;
      final matches = await _matchCustomExercises(json);
      return SharedRoutinesPreview(
        split?['name'] as String?,
        split == null ? null : SplitType.values.byName(split['type'] as String),
        [for (final r in json['routines'] as List) (r as Map)['name'] as String],
        [
          for (final e in (json['exercises'] as List? ?? const []).cast<Map<String, Object?>>())
            if (matches[e['ref']] == null) e['name'] as String,
        ],
      );
    } on BackupFormatException {
      rethrow;
    } catch (_) {
      throw const BackupFormatException(BackupError.corrupt);
    }
  }

  /// Ejercicios propios del archivo que ya existen aquí (mismo nombre y tipo
  /// de medida). ref → id local.
  Future<Map<String, String>> _matchCustomExercises(Map<String, Object?> json) async {
    final local = await (_db.select(_db.exercises)
          ..where((t) => t.builtinKey.isNull() & t.archived.equals(false)))
        .get();
    return {
      for (final e in (json['exercises'] as List? ?? const []).cast<Map<String, Object?>>())
        for (final l in local)
          if (l.name.trim().toLowerCase() == (e['name'] as String).trim().toLowerCase() &&
              l.measureType.name == e['measureType'])
            e['ref'] as String: l.id,
    };
  }

  /// Crea las rutinas (y la división, si viene) como copias nuevas. Devuelve
  /// el número de rutinas creadas.
  Future<int> import(String text) async {
    final json = _parse(text);
    try {
      return await _db.transaction(() async {
        final refs = await _matchCustomExercises(json);
        final builtinIds = {
          for (final e in await (_db.select(_db.exercises)..where((t) => t.builtinKey.isNotNull())).get())
            'builtin:${e.builtinKey}': e.id,
        };
        refs.addAll(builtinIds);
        final groups = await _db.select(_db.muscleGroups).get();

        for (final e in (json['exercises'] as List? ?? const []).cast<Map<String, Object?>>()) {
          final ref = e['ref'] as String;
          if (refs.containsKey(ref)) continue;
          final created = await _db.into(_db.exercises).insertReturning(ExercisesCompanion.insert(
                name: (e['name'] as String).trim(),
                discipline: Discipline.values.byName(e['discipline'] as String),
                measureType: MeasureType.values.byName(e['measureType'] as String),
                usesBodyweight: Value(e['usesBodyweight'] == true),
                notes: Value(e['notes'] as String?),
                aliases: Value(e['aliases'] is String ? e['aliases'] as String : ''),
              ));
          refs[ref] = created.id;
          for (final g in (e['muscleGroups'] as List? ?? const []).cast<Map<String, Object?>>()) {
            var group = groups
                .where((x) => g['key'] != null
                    ? x.builtinKey == g['key']
                    : x.builtinKey == null &&
                        x.name?.trim().toLowerCase() == (g['name'] as String?)?.trim().toLowerCase())
                .firstOrNull;
            if (group == null && g['name'] is String) {
              group = await _db
                  .into(_db.muscleGroups)
                  .insertReturning(MuscleGroupsCompanion.insert(name: Value(g['name'] as String)));
              groups.add(group);
            }
            if (group == null) continue;
            await _db.into(_db.exerciseMuscleGroups).insert(
                  ExerciseMuscleGroupsCompanion.insert(
                    exerciseId: created.id,
                    muscleGroupId: group.id,
                    isPrimary: Value(g['primary'] != false),
                  ),
                  mode: InsertMode.insertOrIgnore,
                );
          }
        }

        String? splitId;
        if (json['split'] case final Map<String, Object?> s) {
          splitId = (await _db.into(_db.splits).insertReturning(SplitsCompanion.insert(
                    name: (s['name'] as String).trim(),
                    type: SplitType.values.byName(s['type'] as String),
                    variant: Value(s['variant'] as String?),
                    notes: Value(s['notes'] as String?),
                  )))
              .id;
        }

        final routines = (json['routines'] as List).cast<Map<String, Object?>>();
        for (var ri = 0; ri < routines.length; ri++) {
          final r = routines[ri];
          final routineId = (await _db.into(_db.routines).insertReturning(RoutinesCompanion.insert(
                    name: (r['name'] as String).trim(),
                    notes: Value(r['notes'] as String?),
                    splitId: Value(splitId),
                    splitPosition: Value(splitId == null ? null : ri),
                  )))
              .id;
          final items = (r['items'] as List).cast<Map<String, Object?>>();
          var position = 0;
          for (final i in items) {
            final exerciseId = refs[i['exercise']];
            if (exerciseId == null) continue; // ejercicio desconocido
            int? n(String k) => (i[k] as num?)?.toInt();
            double? d(String k) => (i[k] as num?)?.toDouble();
            await _db.into(_db.routineItems).insert(RoutineItemsCompanion.insert(
                  routineId: routineId,
                  position: position++,
                  exerciseId: exerciseId,
                  targetSets: Value(n('targetSets')),
                  targetRepsMin: Value(n('targetRepsMin')),
                  targetRepsMax: Value(n('targetRepsMax')),
                  targetWeightKg: Value(d('targetWeightKg')),
                  targetHoldS: Value(n('targetHoldS')),
                  targetDistanceM: Value(d('targetDistanceM')),
                  targetDurationS: Value(n('targetDurationS')),
                  restS: Value(n('restS')),
                  supersetGroup: Value(n('supersetGroup')),
                  notes: Value(i['notes'] as String?),
                  swimBlock: Value(SwimBlock.values.asNameMap()[i['swimBlock']]),
                  updatedAt: Value(nowUtc()),
                ));
          }
        }
        return routines.length;
      });
    } on BackupFormatException {
      rethrow;
    } catch (_) {
      throw const BackupFormatException(BackupError.corrupt);
    }
  }
}

final routineShareServiceProvider =
    Provider((ref) => RoutineShareService(ref.watch(databaseProvider)));

/// Nombre de archivo a partir del nombre de la rutina: "Torso A" →
/// torso-a.avanzarfit.json.
String routineFileName(String name) {
  const accents = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u', 'ñ': 'n'};
  var s = name.toLowerCase();
  accents.forEach((a, b) => s = s.replaceAll(a, b));
  s = s.replaceAll(RegExp('[^a-z0-9]+'), '-').replaceAll(RegExp('^-+|-+\$'), '');
  return '${s.isEmpty ? 'rutina' : s}.avanzarfit.json';
}
