import 'package:avanzarfit/core/units.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/catalog/data/catalog_repository.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/routines/data/split_repository.dart';
import 'package:avanzarfit/features/tools/data/bilbo_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key)).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  test('restaurar una rutina: vuelve al final de su división, o suelta si ya no existe', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final routines = RoutineRepository(db);
    final splits = SplitRepository(db);
    final a = await routines.saveRoutine(name: 'A', items: const []);
    final b = await routines.saveRoutine(name: 'B', items: const []);
    final split =
        await splits.saveSplit(name: 'AB', type: SplitType.upperLower, routineIds: [a, b]);
    Future<Routine> row(String id) =>
        (db.select(db.routines)..where((t) => t.id.equals(id))).getSingle();

    await routines.archiveRoutine(a);
    expect((await routines.watchArchived().first).map((r) => r.id), [a]);
    await routines.restoreRoutine(a);
    expect(await routines.watchArchived().first, isEmpty);
    final back = await row(a);
    expect((back.archived, back.splitId, back.splitPosition), (false, split, 2));

    await routines.archiveRoutine(a);
    await splits.archiveSplit(split);
    await routines.restoreRoutine(a);
    expect((await row(a)).splitId, isNull);
    await splits.restoreSplit(split);
    expect((await splits.watchSplits().first).single.id, split);
    expect(await splits.watchArchived().first, isEmpty);
  });

  testWidgets('Ajustes → Archivados: lista cada tipo y lo restaura', (tester) async {
    final db = await pumpApp(tester, const Size(420, 1400));
    final (routine, split, exercise, plan) = await inApp(tester, () async {
      final routine = await RoutineRepository(db).saveRoutine(name: 'Torso viejo', items: const []);
      final split = await SplitRepository(db)
          .saveSplit(name: 'División vieja', type: SplitType.upperLower, routineIds: const []);
      final exercise =
          (await (db.select(db.exercises)..where((t) => t.builtinKey.equals('gym_bench_press'))).getSingle()).id;
      final bilbo = BilboRepository(db);
      final plan = await bilbo.createPlan(exerciseId: exercise, startWeightKg: 25, incrementKg: 2.5, minReps: 15);
      await RoutineRepository(db).archiveRoutine(routine);
      await SplitRepository(db).archiveSplit(split);
      await CatalogRepository(db).setArchived(exercise, true);
      await bilbo.archivePlan(plan);
      return (routine, split, exercise, plan);
    });

    await tester.tap(find.text('Ajustes').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('settings.archived')), 200,
        scrollable: find.byType(Scrollable).first);
    await tapKey(tester, 'settings.archived');
    expect(find.text('Torso viejo'), findsOneWidget);
    expect(find.text('Press de banca con barra'), findsNWidgets(2)); // ejercicio y plan
    for (final id in [routine, split, exercise, plan]) {
      await tapKey(tester, 'archived.restore.$id');
      expect(find.byKey(Key('archived.$id')), findsNothing);
    }
    expect(find.text('No tienes nada archivado.'), findsOneWidget);
    expect(await inApp(tester, () => BilboRepository(db).watchPlans().first), hasLength(1));
  });

  testWidgets('decimales según el idioma y año en la fecha de nacimiento', (tester) async {
    final db = await pumpApp(tester, const Size(420, 1400));
    expect((Units.format(62.5), Units.fixed(25, 1), Units.parse('62,5')), ('62,5', '25,0', 62.5));

    await inApp(
        tester,
        () => db.into(db.profiles).insertOnConflictUpdate(
            ProfilesCompanion.insert(firstName: const Value('Ana'), birthDate: Value(DateTime.utc(1995, 4, 12)))));
    await tester.tap(find.text('Ajustes').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('settings.profile')), 200,
        scrollable: find.byType(Scrollable).first);
    await tapKey(tester, 'settings.profile');
    expect(find.textContaining('12 abr 1995 · '), findsOneWidget);

    await inApp(tester, () => db.updateSettings(const AppSettingsCompanion(language: Value('en'))));
    await tester.pumpAndSettle();
    expect(Units.format(62.5), '62.5');
  });
}
