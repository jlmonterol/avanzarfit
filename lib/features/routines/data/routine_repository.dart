import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supersets.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../data/db/tables.dart' show nowUtc;

/// Rutina para listas: con sus días del plan y su número de ejercicios.
class RoutineSummary {
  const RoutineSummary(this.routine, this.weekdays, this.itemCount, {this.discipline = Discipline.gym});

  /// Disciplina de la rutina (la de la mayoría de sus ejercicios).
  final Discipline discipline;
  final Routine routine;

  /// 1 = lunes … 7 = domingo.
  final Set<int> weekdays;
  final int itemCount;

  String get id => routine.id;
}

/// Ejercicio dentro de una rutina, en edición. Los objetivos se guardan en
/// unidades internas (kg, metros, segundos).
class RoutineItemDraft {
  RoutineItemDraft({
    this.id,
    required this.exerciseId,
    this.targetSets,
    this.targetRepsMin,
    this.targetRepsMax,
    this.targetWeightKg,
    this.targetHoldS,
    this.targetDistanceM,
    this.targetDurationS,
    this.restS,
    this.notes,
    this.swimBlock,
    this.supersetGroup,
  });

  factory RoutineItemDraft.fromRow(RoutineItem i) => RoutineItemDraft(
        id: i.id,
        exerciseId: i.exerciseId,
        targetSets: i.targetSets,
        targetRepsMin: i.targetRepsMin,
        targetRepsMax: i.targetRepsMax,
        targetWeightKg: i.targetWeightKg,
        targetHoldS: i.targetHoldS,
        targetDistanceM: i.targetDistanceM,
        targetDurationS: i.targetDurationS,
        restS: i.restS,
        notes: i.notes,
        swimBlock: i.swimBlock,
        supersetGroup: i.supersetGroup,
      );

  String? id;
  String exerciseId;
  int? targetSets;
  int? targetRepsMin;
  int? targetRepsMax;
  double? targetWeightKg;
  int? targetHoldS;
  double? targetDistanceM;
  int? targetDurationS;
  int? restS;
  String? notes;

  /// Natación: bloque de la sesión (calentamiento, principal…).
  SwimBlock? swimBlock;

  /// Superserie: ejercicios seguidos con el mismo número.
  int? supersetGroup;

  RoutineItemDraft copyWith({bool keepId = true}) => RoutineItemDraft(
        id: keepId ? id : null,
        exerciseId: exerciseId,
        targetSets: targetSets,
        targetRepsMin: targetRepsMin,
        targetRepsMax: targetRepsMax,
        targetWeightKg: targetWeightKg,
        targetHoldS: targetHoldS,
        targetDistanceM: targetDistanceM,
        targetDurationS: targetDurationS,
        restS: restS,
        notes: notes,
        swimBlock: swimBlock,
        supersetGroup: supersetGroup,
      );
}

class RoutineDetail {
  const RoutineDetail(this.routine, this.weekdays, this.items);
  final Routine routine;
  final Set<int> weekdays;
  final List<RoutineItem> items;
}

class RoutineRepository {
  RoutineRepository(this._db);
  final AppDatabase _db;

  static Set<int> _parseDays(String? csv) => csv == null || csv.isEmpty
      ? {}
      : csv.split(',').map(int.parse).toSet();

  Stream<List<RoutineSummary>> watchRoutines() {
    return _db
        .customSelect(
          'SELECT r.*, '
          '(SELECT COUNT(*) FROM routine_items i WHERE i.routine_id = r.id) AS item_count, '
          '(SELECT group_concat(w.weekday) FROM routine_weekdays w WHERE w.routine_id = r.id) AS days, '
          '(SELECT group_concat(d) FROM (SELECT e.discipline AS d FROM routine_items i '
          'JOIN exercises e ON e.id = i.exercise_id WHERE i.routine_id = r.id ORDER BY i.position)) AS disciplines '
          'FROM routines r WHERE r.archived = 0 '
          'ORDER BY r.name COLLATE NOCASE',
          readsFrom: {_db.routines, _db.routineItems, _db.routineWeekdays, _db.exercises},
        )
        .watch()
        .asyncMap((rows) async => [
              for (final row in rows)
                RoutineSummary(
                  await _db.routines.mapFromRow(row),
                  _parseDays(row.readNullable<String>('days')),
                  row.read<int>('item_count'),
                  discipline: dominantDiscipline([
                    for (final d in (row.readNullable<String>('disciplines') ?? '').split(','))
                      if (d.isNotEmpty) Discipline.values.byName(d),
                  ]),
                ),
            ]);
  }

  /// Rutinas activas en las que está cada ejercicio (id → rutinas por nombre).
  Stream<Map<String, List<Routine>>> watchExerciseRoutines() {
    return _db
        .customSelect(
          'SELECT DISTINCT i.exercise_id AS exercise_id, r.* FROM routine_items i '
          'JOIN routines r ON r.id = i.routine_id WHERE r.archived = 0 '
          'ORDER BY r.name COLLATE NOCASE',
          readsFrom: {_db.routines, _db.routineItems},
        )
        .watch()
        .asyncMap((rows) async {
      final out = <String, List<Routine>>{};
      for (final row in rows) {
        (out[row.read<String>('exercise_id')] ??= []).add(await _db.routines.mapFromRow(row));
      }
      return out;
    });
  }

  Future<RoutineDetail?> getRoutine(String id) async {
    final r = await (_db.select(_db.routines)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (r == null) return null;
    final days = await (_db.select(_db.routineWeekdays)
          ..where((t) => t.routineId.equals(id)))
        .get();
    final items = await (_db.select(_db.routineItems)
          ..where((t) => t.routineId.equals(id))
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .get();
    return RoutineDetail(r, {for (final d in days) d.weekday}, items);
  }

  /// Guarda la rutina completa (datos, días y ejercicios en orden) en una sola
  /// transacción. Devuelve su id.
  Future<String> saveRoutine({
    String? id,
    required String name,
    String? notes,
    String? splitId,
    required List<RoutineItemDraft> items,
  }) {
    return _db.transaction(() async {
      final existing = id == null
          ? null
          : await (_db.select(_db.routines)..where((t) => t.id.equals(id)))
              .getSingleOrNull();
      // Al entrar a una división, la rutina va al final de su rotación.
      final position = splitId == null
          ? null
          : existing?.splitId == splitId
              ? existing!.splitPosition
              : await _nextPositionIn(splitId);
      final companion = RoutinesCompanion(
        name: Value(name.trim()),
        notes: Value(notes == null || notes.trim().isEmpty ? null : notes.trim()),
        splitId: Value(splitId),
        splitPosition: Value(position),
        updatedAt: Value(nowUtc()),
      );
      final String routineId;
      if (id == null) {
        routineId = (await _db.into(_db.routines).insertReturning(companion)).id;
      } else {
        routineId = id;
        await (_db.update(_db.routines)..where((t) => t.id.equals(id)))
            .write(companion);
      }

      await (_db.delete(_db.routineItems)
            ..where((t) => t.routineId.equals(routineId)))
          .go();
      final groups = normalizeSupersets([for (final it in items) it.supersetGroup]);
      for (var i = 0; i < items.length; i++) {
        final it = items[i];
        await _db.into(_db.routineItems).insert(RoutineItemsCompanion(
              id: it.id == null ? const Value.absent() : Value(it.id!),
              routineId: Value(routineId),
              position: Value(i),
              exerciseId: Value(it.exerciseId),
              targetSets: Value(it.targetSets),
              targetRepsMin: Value(it.targetRepsMin),
              targetRepsMax: Value(it.targetRepsMax),
              targetWeightKg: Value(it.targetWeightKg),
              targetHoldS: Value(it.targetHoldS),
              targetDistanceM: Value(it.targetDistanceM),
              targetDurationS: Value(it.targetDurationS),
              restS: Value(it.restS),
              notes: Value(it.notes),
              swimBlock: Value(it.swimBlock),
              supersetGroup: Value(groups[i]),
              updatedAt: Value(nowUtc()),
            ));
      }
      return routineId;
    });
  }

  Future<int> _nextPositionIn(String splitId) async {
    final max = _db.routines.splitPosition.max();
    final row = await (_db.selectOnly(_db.routines)
          ..addColumns([max])
          ..where(_db.routines.splitId.equals(splitId)))
        .getSingle();
    return (row.read(max) ?? -1) + 1;
  }

  /// Copia una rutina con sus ejercicios, en la misma división (al final de
  /// la rotación). No hereda los días programados.
  Future<String> copyRoutine(String id, String newName) async {
    final detail = await getRoutine(id);
    if (detail == null) throw StateError('Rutina $id no existe');
    return saveRoutine(
      name: newName,
      notes: detail.routine.notes,
      splitId: detail.routine.splitId,
      items: [
        for (final i in detail.items)
          RoutineItemDraft.fromRow(i).copyWith(keepId: false),
      ],
    );
  }

  /// Las rutinas se archivan (las sesiones pasadas las referencian) y salen
  /// de la programación.
  // -------------------------------------------------------------------------
  // Programación (opcional): una rutina por día como máximo.
  // -------------------------------------------------------------------------

  /// Día (1 = lunes … 7 = domingo) → id de la rutina programada.
  Stream<Map<int, String>> watchSchedule() {
    final w = _db.routineWeekdays;
    final r = _db.routines;
    final query = _db.select(w).join([innerJoin(r, r.id.equalsExp(w.routineId))])
      ..where(r.archived.equals(false));
    return query.watch().map((rows) => {
          for (final row in rows)
            row.readTable(w).weekday: row.readTable(w).routineId,
        });
  }

  Future<void> setScheduledRoutine(int weekday, String? routineId) =>
      _db.transaction(() async {
        await (_db.delete(_db.routineWeekdays)
              ..where((t) => t.weekday.equals(weekday)))
            .go();
        if (routineId != null) {
          await _db.into(_db.routineWeekdays).insert(
              RoutineWeekdaysCompanion.insert(routineId: routineId, weekday: weekday));
        }
      });

  /// Última rutina entrenada entre [routineIds] (según las sesiones), para
  /// saber cuál sigue en la rotación.
  Stream<String?> watchLastTrained(List<String> routineIds) {
    if (routineIds.isEmpty) return Stream.value(null);
    return (_db.select(_db.sessions)
          ..where((t) => t.routineId.isIn(routineIds))
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
          ..limit(1))
        .watchSingleOrNull()
        .map((s) => s?.routineId);
  }

  /// Entrenamientos del historial hechos con la rutina.
  Future<int> sessionCount(String routineId) async {
    final count = _db.sessions.id.count();
    final row = await (_db.selectOnly(_db.sessions)
          ..addColumns([count])
          ..where(_db.sessions.routineId.equals(routineId)))
        .getSingle();
    return row.read(count) ?? 0;
  }

  /// Elimina la rutina para siempre (con sus ejercicios y su día del plan).
  /// Sus entrenamientos del historial se borran con [deleteSessions]; si no,
  /// quedan como entrenamiento libre.
  Future<void> deleteRoutine(String id, {required bool deleteSessions}) => _db.transaction(() async {
        if (deleteSessions) {
          await (_db.delete(_db.sessions)..where((t) => t.routineId.equals(id))).go();
        } else {
          await (_db.update(_db.sessions)..where((t) => t.routineId.equals(id)))
              .write(const SessionsCompanion(routineId: Value(null)));
        }
        await (_db.delete(_db.routineWeekdays)..where((t) => t.routineId.equals(id))).go();
        await (_db.delete(_db.routineItems)..where((t) => t.routineId.equals(id))).go();
        await (_db.delete(_db.routines)..where((t) => t.id.equals(id))).go();
      });

  Future<void> archiveRoutine(String id) => _db.transaction(() async {
        await (_db.update(_db.routines)..where((t) => t.id.equals(id))).write(
            RoutinesCompanion(archived: const Value(true), updatedAt: Value(nowUtc())));
        await (_db.delete(_db.routineWeekdays)
              ..where((t) => t.routineId.equals(id)))
            .go();
      });

  Stream<List<Routine>> watchArchived() => (_db.select(_db.routines)
        ..where((t) => t.archived.equals(true))
        ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
      .watch();

  /// Devuelve la rutina a la lista. Vuelve al final de su división si esta
  /// sigue activa; si no, queda sin división. Los días no se recuperan.
  Future<void> restoreRoutine(String id) => _db.transaction(() async {
        final routine = await (_db.select(_db.routines)..where((t) => t.id.equals(id))).getSingle();
        final splitId = routine.splitId;
        final split = splitId == null
            ? null
            : await (_db.select(_db.splits)
                  ..where((t) => t.id.equals(splitId) & t.archived.equals(false)))
                .getSingleOrNull();
        int? position;
        if (split != null) {
          final siblings = await (_db.select(_db.routines)
                ..where((t) => t.splitId.equals(split.id) & t.archived.equals(false)))
              .get();
          position = siblings.fold<int>(-1, (m, r) => (r.splitPosition ?? -1) > m ? r.splitPosition! : m) + 1;
        }
        await (_db.update(_db.routines)..where((t) => t.id.equals(id))).write(RoutinesCompanion(
          archived: const Value(false),
          splitId: Value(split?.id),
          splitPosition: Value(position),
          updatedAt: Value(nowUtc()),
        ));
      });
}

final routineRepositoryProvider =
    Provider((ref) => RoutineRepository(ref.watch(databaseProvider)));

final archivedRoutinesProvider = StreamProvider<List<Routine>>(
    (ref) => ref.watch(routineRepositoryProvider).watchArchived());

final routinesProvider = StreamProvider<List<RoutineSummary>>(
    (ref) => ref.watch(routineRepositoryProvider).watchRoutines());

final exerciseRoutinesProvider = StreamProvider<Map<String, List<Routine>>>(
    (ref) => ref.watch(routineRepositoryProvider).watchExerciseRoutines());
