import 'dart:io';

import 'package:avanzarfit/core/units.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/data/seed/catalog_seed.dart';
import 'package:avanzarfit/features/catalog/data/catalog_repository.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/routines/data/split_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late SeedCatalog seed;

  setUpAll(() {
    seed = SeedCatalog.parse(File(SeedCatalog.assetPath).readAsStringSync());
  });
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  group('catálogo inicial', () {
    test('las claves son únicas y los grupos referenciados existen', () {
      final groupKeys = seed.muscleGroups.map((g) => g.key).toSet();
      final exKeys = seed.exercises.map((e) => e.key).toList();
      expect(exKeys.toSet().length, exKeys.length, reason: 'claves duplicadas');
      for (final e in seed.exercises) {
        for (final g in e.groups) {
          expect(groupKeys, contains(g), reason: '${e.key} usa grupo $g');
        }
        if (e.discipline == Discipline.gym ||
            e.discipline == Discipline.calisthenics ||
            e.discipline == Discipline.bands) {
          expect(e.groups, isNotEmpty, reason: '${e.key} sin grupo muscular');
        }
      }
    });

    test('cubre todas las disciplinas y bandas abarca los 17 grupos musculares', () {
      final ds = seed.exercises.map((e) => e.discipline).toSet();
      expect(ds, Discipline.values.toSet());
      final bandPrimaryGroups = {
        for (final e in seed.exercises)
          if (e.discipline == Discipline.bands) e.groups.first,
      };
      expect(bandPrimaryGroups, seed.muscleGroups.map((g) => g.key).toSet());
    });

    test('aplicarlo dos veces no duplica y respeta lo archivado', () async {
      await applySeed(db, seed);
      final count = (await db.select(db.exercises).get()).length;
      expect(count, seed.exercises.length);

      final repo = CatalogRepository(db);
      final pushUp = (await db.select(db.exercises).get())
          .firstWhere((e) => e.builtinKey == 'cal_push_up');
      await repo.setArchived(pushUp.id, true);

      await applySeed(db, seed);
      expect((await db.select(db.exercises).get()).length, count);
      final again = await repo.getExercise(pushUp.id);
      expect(again!.exercise.archived, isTrue);
      expect(again.primaryGroupId, isNotNull);
    });

    test('los nombres se traducen según el idioma', () async {
      await applySeed(db, seed);
      final pushUp = (await db.select(db.exercises).get())
          .firstWhere((e) => e.builtinKey == 'cal_push_up');
      expect(seed.names.exercise(pushUp, 'es'), 'Flexiones');
      expect(seed.names.exercise(pushUp, 'en'), 'Push-up');
    });
  });

  group('ejercicios propios', () {
    test('se crean con grupo nuevo, se editan y se ocultan al archivar',
        () async {
      final repo = CatalogRepository(db);
      final groupId = await repo.addMuscleGroup('Agarre');
      final id = await repo.saveExercise(
        name: 'Pinza con disco',
        discipline: Discipline.gym,
        measureType: MeasureType.holdTime,
        usesBodyweight: false,
        primaryGroupId: groupId,
      );
      var list = await repo.watchExercises().first;
      expect(list.single.primaryGroupId, groupId);

      await repo.saveExercise(
        id: id,
        name: 'Pinza con discos',
        discipline: Discipline.gym,
        measureType: MeasureType.holdTime,
        usesBodyweight: false,
      );
      list = await repo.watchExercises().first;
      expect(list.single.exercise.name, 'Pinza con discos');
      expect(list.single.primaryGroupId, isNull);

      await repo.setArchived(id, true);
      expect(await repo.watchExercises().first, isEmpty);
      expect(await repo.watchExercises(includeArchived: true).first, hasLength(1));
    });
  });

  group('perfil y peso corporal', () {
    test('el perfil se crea y luego se actualiza en la misma fila', () async {
      final repo = ProfileRepository(db);
      await repo.saveProfile(
        firstName: ' José ',
        lastName: 'Pérez',
        birthDate: DateTime(1990, 5, 20),
        heightCm: 175,
        goal: Goal.muscleGain,
        disciplines: {Discipline.gym},
      );
      await repo.saveProfile(
        firstName: 'José',
        lastName: 'Pérez',
        goal: Goal.definition,
        disciplines: {Discipline.gym, Discipline.running},
      );
      final rows = await db.select(db.profiles).get();
      expect(rows, hasLength(1));
      expect(rows.single.firstName, 'José');
      expect(rows.single.goal, Goal.definition);
      expect(rows.single.disciplines, {Discipline.gym, Discipline.running});
    });

    test('el peso vigente es el último registrado en esa fecha o antes',
        () async {
      final repo = ProfileRepository(db);
      await repo.addBodyWeight(DateTime(2026, 1, 10), 80);
      await repo.addBodyWeight(DateTime(2026, 3, 1), 78);
      expect(await repo.bodyWeightAt(DateTime(2026, 1, 9)), isNull);
      expect(await repo.bodyWeightAt(DateTime(2026, 2, 15)), 80);
      expect(await repo.bodyWeightAt(DateTime(2026, 3, 1)), 78);
      expect((await repo.watchBodyWeights().first).first.weightKg, 78);
    });
  });

  Future<List<String>> exerciseIds(int n) async {
    await applySeed(db, seed);
    return (await db.select(db.exercises).get()).take(n).map((e) => e.id).toList();
  }

  group('rutinas', () {
    test('se guardan con ejercicios en orden y se editan', () async {
      final repo = RoutineRepository(db);
      final ex = await exerciseIds(3);
      final id = await repo.saveRoutine(
        name: 'Empuje A',
        items: [
          RoutineItemDraft(exerciseId: ex[0], targetSets: 4, targetRepsMin: 8, targetRepsMax: 10, targetWeightKg: 60),
          RoutineItemDraft(exerciseId: ex[1], targetSets: 3),
        ],
      );
      var list = await repo.watchRoutines().first;
      expect(list.single.itemCount, 2);

      final detail = await repo.getRoutine(id);
      final drafts = detail!.items.map(RoutineItemDraft.fromRow).toList();
      drafts.insert(0, RoutineItemDraft(exerciseId: ex[2]));
      await repo.saveRoutine(id: id, name: 'Empuje A', items: drafts);

      final edited = await repo.getRoutine(id);
      expect(edited!.items.map((i) => i.exerciseId), [ex[2], ex[0], ex[1]]);
      expect(edited.items[1].targetWeightKg, 60);
    });

    test('copiar duplica los ejercicios, queda en la misma división y sin días', () async {
      final repo = RoutineRepository(db);
      final splits = SplitRepository(db);
      final ex = await exerciseIds(2);
      final splitId = await splits.saveSplit(name: 'TP', type: SplitType.upperLower, routineIds: []);
      final id = await repo.saveRoutine(
        name: 'Torso A',
        splitId: splitId,
        items: [for (final e in ex) RoutineItemDraft(exerciseId: e, targetSets: 3)],
      );
      await repo.setScheduledRoutine(1, id);
      final copyId = await repo.copyRoutine(id, 'Torso B');
      final copy = await repo.getRoutine(copyId);
      expect(copy!.items, hasLength(2));
      expect(copy.routine.splitId, splitId);
      expect(copy.routine.splitPosition, 1);
      expect((await repo.watchSchedule().first).values, [id]);
      final original = await repo.getRoutine(id);
      expect(copy.items.first.id, isNot(original!.items.first.id));
    });

    test('archivar la quita de la lista y de la programación', () async {
      final repo = RoutineRepository(db);
      final id = await repo.saveRoutine(name: 'Vieja', items: []);
      await repo.setScheduledRoutine(3, id);
      await repo.archiveRoutine(id);
      expect(await repo.watchRoutines().first, isEmpty);
      expect(await repo.watchSchedule().first, isEmpty);
    });

    test('la programación admite una rutina por día', () async {
      final repo = RoutineRepository(db);
      final a = await repo.saveRoutine(name: 'A', items: []);
      final b = await repo.saveRoutine(name: 'B', items: []);
      await repo.setScheduledRoutine(1, a);
      await repo.setScheduledRoutine(1, b);
      await repo.setScheduledRoutine(4, a);
      expect(await repo.watchSchedule().first, {1: b, 4: a});
      await repo.setScheduledRoutine(1, null);
      expect(await repo.watchSchedule().first, {4: a});
    });
  });

  group('divisiones', () {
    test('fijan el orden de rotación y liberan las rutinas que salen', () async {
      final routines = RoutineRepository(db);
      final splits = SplitRepository(db);
      final a = await routines.saveRoutine(name: 'Torso A', items: []);
      final b = await routines.saveRoutine(name: 'Pierna A', items: []);
      final c = await routines.saveRoutine(name: 'Torso B', items: []);
      final id = await splits.saveSplit(name: 'TP', type: SplitType.upperLower, routineIds: [b, a, c]);

      var g = groupBySplit(await splits.watchSplits().first, await routines.watchRoutines().first);
      expect(g.splits.single.routines.map((r) => r.id), [b, a, c]);
      expect(g.ungrouped, isEmpty);

      await splits.saveSplit(id: id, name: 'TP', type: SplitType.upperLower, routineIds: [a, b]);
      g = groupBySplit(await splits.watchSplits().first, await routines.watchRoutines().first);
      expect(g.splits.single.routines.map((r) => r.id), [a, b]);
      expect(g.ungrouped.single.id, c);
    });

    test('una rutina nueva en una división va al final', () async {
      final routines = RoutineRepository(db);
      final splits = SplitRepository(db);
      final id = await splits.saveSplit(name: 'PPL', type: SplitType.ppl, routineIds: []);
      for (final n in ['Empuje', 'Jalón', 'Pierna']) {
        await routines.saveRoutine(name: n, splitId: id, items: []);
      }
      final g = groupBySplit(await splits.watchSplits().first, await routines.watchRoutines().first);
      expect(g.splits.single.routines.map((r) => r.routine.name), ['Empuje', 'Jalón', 'Pierna']);
    });

    test('solo una división activa; archivar libera sus rutinas', () async {
      final routines = RoutineRepository(db);
      final splits = SplitRepository(db);
      final x = await splits.saveSplit(name: 'X', type: SplitType.ppl, routineIds: []);
      final y = await splits.saveSplit(name: 'Y', type: SplitType.fullBody, routineIds: []);
      await routines.saveRoutine(name: 'R', splitId: y, items: []);
      await splits.setActive(x);
      await splits.setActive(y);
      final rows = await splits.watchSplits().first;
      expect(rows.where((s) => s.isActive).map((s) => s.id), [y]);

      await splits.archiveSplit(y);
      expect((await splits.watchSplits().first).map((s) => s.id), [x]);
      expect((await routines.watchRoutines().first).single.routine.splitId, isNull);
    });

    test('las plantillas proponen rutinas según el tipo', () {
      expect(splitTemplate(SplitType.upperLower, 'es'), ['Torso', 'Pierna']);
      expect(splitTemplate(SplitType.fullBody, 'es'), ['Full Body']);
      expect(splitTemplate(SplitType.ppl, 'en'), ['Push', 'Pull', 'Legs']);
      expect(splitTemplate(SplitType.hybrid, 'es'), isEmpty);
    });
  });

  group('sugerencia de hoy', () {
    RoutineSummary r(String id) => RoutineSummary(
          Routine(id: id, name: id, archived: false,
              createdAt: DateTime.utc(2026), updatedAt: DateTime.utc(2026)),
          const {},
          0,
        );
    Split split({bool active = false}) => Split(
        id: 'tp', name: 'Torso-Pierna', type: SplitType.upperLower, isActive: active,
        archived: false, createdAt: DateTime.utc(2026), updatedAt: DateTime.utc(2026));

    final monday = DateTime(2026, 12, 21); // lunes
    final ta = r('TorsoA'), pa = r('PiernaA'), tb = r('TorsoB'), pb = r('PiernaB');
    final all = [ta, pa, tb, pb];
    final tp = SplitWithRoutines(split(), all);

    test('lo programado para hoy tiene prioridad', () {
      final s = suggestFor(now: monday, routines: all, schedule: {1: tb.id}, activeSplit: tp, lastTrainedId: ta.id);
      expect(s!.routine.id, tb.id);
      expect(s.reason, SuggestionReason.scheduled);
    });

    test('sin programación sigue la rotación tras la última entrenada', () {
      expect(suggestFor(now: monday, routines: all, schedule: {}, activeSplit: tp, lastTrainedId: ta.id)!.routine.id, pa.id);
      expect(suggestFor(now: monday, routines: all, schedule: {}, activeSplit: tp, lastTrainedId: pb.id)!.routine.id, ta.id);
      final first = suggestFor(now: monday, routines: all, schedule: {}, activeSplit: tp);
      expect(first!.routine.id, ta.id);
      expect(first.reason, SuggestionReason.rotation);
    });

    test('sin programación ni división activa no sugiere nada', () {
      expect(suggestFor(now: monday, routines: all, schedule: {2: ta.id}), isNull);
    });

    test('la división activa es la marcada, o la única con rutinas', () {
      final other = SplitWithRoutines(split(), const []);
      expect(activeSplitOf([tp, other]), tp);
      final marked = SplitWithRoutines(split(active: true), [ta]);
      expect(activeSplitOf([tp, marked]), marked);
      expect(activeSplitOf([tp, SplitWithRoutines(split(), [pa])]), isNull);
    });
  });

  group('unidades', () {
    test('conversiones de ida y vuelta', () {
      expect(Units.displayToKg(Units.kgToDisplay(62.5, WeightUnit.lb), WeightUnit.lb),
          closeTo(62.5, 1e-9));
      expect(Units.kgToDisplay(100, WeightUnit.lb), closeTo(220.462, 0.001));
      expect(Units.metersToDisplay(5000, DistanceUnit.km), 5);
      expect(Units.metersToDisplay(1609.344, DistanceUnit.mi), 1);
    });

    test('formato y lectura de números', () {
      expect(Units.format(60), '60');
      expect(Units.format(62.5), '62.5');
      expect(Units.format(62.256), '62.26');
      expect(Units.parse('62,5'), 62.5);
      expect(Units.parse(' '), isNull);
      expect(Units.parse('abc'), isNull);
    });

    test('edad cumplida', () {
      final birth = DateTime(1990, 12, 20);
      expect(ageAt(birth, DateTime(2026, 12, 19)), 35);
      expect(ageAt(birth, DateTime(2026, 12, 20)), 36);
    });
  });
}
