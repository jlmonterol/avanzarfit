import 'package:avanzarfit/core/supersets.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/routines/data/routine_share.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:avanzarfit/features/workout/presentation/rest_timer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 860);
const keys = ['gym_bench_press', 'gym_machine_row', 'gym_lateral_raise', 'run_outdoor'];

void main() {
  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key)).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  /// Press + remo en superserie (2 series; descanso [rests]), laterales y
  /// trote sueltos.
  Future<String> seed(WidgetTester tester, AppDatabase db, {List<int?> rests = const [null, 60]}) =>
      inApp(tester, () async {
        final all = {for (final e in await db.select(db.exercises).get()) e.builtinKey: e.id};
        final routines = RoutineRepository(db);
        final id = await routines.saveRoutine(name: 'Torso A', items: [
          for (final (i, k) in keys.indexed)
            RoutineItemDraft(
                exerciseId: all[k]!,
                targetSets: k == 'run_outdoor' ? null : 2,
                targetRepsMin: k == 'run_outdoor' ? null : 10,
                restS: i < 2 ? rests[i] : null,
                supersetGroup: i < 2 ? 5 : null),
        ]);
        await routines.setScheduledRoutine(DateTime.now().weekday, id);
        return id;
      });

  Future<List<SessionExerciseDetail>> today(WidgetTester tester, AppDatabase db) => inApp(tester, () async {
        final repo = SessionRepository(db, ProfileRepository(db));
        return (await repo.getSession((await repo.getActiveSession())!.id))!.exercises;
      });

  test('grupos: unir, separar, arrastrar y etiquetas', () {
    List<String?> labels(List<int?> g) => [for (final s in supersetSlots(g)) s == null ? null : supersetLabel(s)];
    var g = linkNext([null, null, null, null], 0, linked: true);
    expect(labels(g), ['A1', 'A2', null, null]);
    g = linkNext(g, 2, linked: true);
    expect(labels(g), ['A1', 'A2', 'B1', 'B2']);
    g = linkNext(g, 1, linked: true);
    expect(labels(g), ['A1', 'A2', 'A3', 'A4']);
    g = linkNext(g, 1, linked: false);
    expect(labels(g), ['A1', 'A2', 'B1', 'B2']);
    expect(labels(linkNext(g, 0, linked: false)), [null, null, 'A1', 'A2']);
    expect(linkNext(g, 3, linked: true), g);

    // Un número suelto no es superserie; en medio de una, se une si puede.
    expect(normalizeSupersets([7, null, 7, 3, 3]), [null, null, null, 1, 1]);
    expect(supersetsAfterDrop([1, null, 1], 1, canJoin: true), [1, 1, 1]);
    expect(supersetsAfterDrop([1, null, 1], 1, canJoin: false), [null, null, null]);

    expect(roundRest([90, null]), 90);
    expect(roundRest([90, 60]), 60);
    expect(roundRest([90, 0]), 0);
    expect(roundRest([null, null]), isNull);
  });

  testWidgets('rutina: unir y separar en el editor, se guarda y viaja al compartir', (tester) async {
    final db = await pumpApp(tester, phone);
    final id = await seed(tester, db, rests: const [90, null]);
    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Torso A'), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Torso A').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'routineStart.edit');

    final list = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.byKey(const Key('routine.item.link.1')), 200, scrollable: list);
    expect(find.text('A1 · Press de banca con barra'), findsOneWidget);
    expect(find.text('Sin descanso: sigue A2'), findsOneWidget);
    expect(find.text('Tras la ronda: 1:30 min'), findsOneWidget);
    // Con el trote no se puede unir.
    await tester.scrollUntilVisible(find.byKey(const Key('routine.item.rest.2')), 100, scrollable: list);
    expect(find.byKey(const Key('routine.item.link.2')), findsNothing);

    await tapKey(tester, 'routine.item.link.1');
    expect(find.textContaining('A3 · '), findsOneWidget);
    await tapKey(tester, 'routine.item.link.0');
    expect(find.textContaining('A3 · '), findsNothing);
    await tapKey(tester, 'routine.save');
    final saved = await inApp(tester, () => RoutineRepository(db).getRoutine(id));
    expect([for (final i in saved!.items) i.supersetGroup], [null, 1, 1, null]);
    expect(saved.items[2].restS, 90, reason: 'el último toma el descanso de la ronda');

    final share = RoutineShareService(db);
    await inApp(tester, () async => share.import(await share.exportRoutine(id)));
    final copies = await inApp(tester, () => db.select(db.routines).get());
    final copy = await inApp(
        tester, () => RoutineRepository(db).getRoutine(copies.firstWhere((r) => r.id != id).id));
    expect([for (final i in copy!.items) i.supersetGroup], [null, 1, 1, null]);
  });

  testWidgets('entrenar: descansa al completar la ronda y dice qué sigue', (tester) async {
    final db = await pumpApp(tester, const Size(400, 1600));
    await seed(tester, db);
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');
    final container = ProviderScope.containerOf(tester.element(find.byKey(const Key('superset.A'))));
    int? resting() => container.read(restTimerProvider)?.totalS;
    String title() => tester.widget<Text>(find.byKey(const Key('superset.A'), skipOffstage: false)).data!;

    expect(find.text('A1 · Press de banca con barra'), findsOneWidget);
    expect(title(), 'Superserie A · Ronda 1 de 2 · sigue A1');
    final e = await today(tester, db);

    Future<void> mark(int exercise, int set) async {
      final f = find.byKey(Key('set.done.${e[exercise].sets[set].id}'));
      await tester.ensureVisible(f);
      await tester.pump();
      await tester.tap(f);
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await mark(0, 0);
    expect(resting(), isNull);
    expect(title(), 'Superserie A · Ronda 1 de 2 · sigue A2');
    await mark(1, 0);
    expect(resting(), 60);
    expect(title(), 'Superserie A · Ronda 2 de 2 · sigue A1');
    container.read(restTimerProvider.notifier).stop();

    // En otro orden también cuenta la ronda.
    await mark(1, 1);
    expect(resting(), isNull);
    await mark(0, 1);
    expect(resting(), 60);
    expect(title(), 'Superserie A · completa');
    container.read(restTimerProvider.notifier).stop();
    await tester.pumpAndSettle();
  });

  testWidgets('entrenar: separar y volver a unir no cambia la rutina', (tester) async {
    final db = await pumpApp(tester, phone);
    final id = await seed(tester, db);
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');
    Future<void> menu(String text) async {
      final card = find.byKey(const Key('log.gym_bench_press'));
      await tester.ensureVisible(card);
      await tester.tap(find.descendant(of: card, matching: find.byIcon(Icons.adaptive.more)).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    await menu('Separar del siguiente');
    expect(find.byKey(const Key('superset.A')), findsNothing);
    await menu('Unir con el siguiente');
    expect(find.byKey(const Key('superset.A')), findsOneWidget);
    await menu('Separar del siguiente');
    final routine = await inApp(tester, () => RoutineRepository(db).getRoutine(id));
    expect([for (final i in routine!.items) i.supersetGroup], [1, 1, null, null]);
  });

  testWidgets('mover: dentro se intercambian; en el borde va la superserie completa', (tester) async {
    final db = await pumpApp(tester, phone);
    await seed(tester, db);
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');
    final repo = SessionRepository(db, ProfileRepository(db));
    final e = await today(tester, db);
    final sid = e.first.entry.sessionId;
    Future<List<int>> move(int i, int delta) async {
      await inApp(tester, () => repo.moveExercise(sid, e[i].id, delta));
      final now = await today(tester, db);
      return [for (final x in now) e.indexWhere((y) => y.id == x.id)];
    }

    expect(await move(0, 1), [1, 0, 2, 3]);
    expect(await move(0, 1), [2, 1, 0, 3]);
    // Un ejercicio suelto salta la superserie completa.
    expect(await move(3, -1), [2, 3, 1, 0]);
    expect(await move(1, -1), [2, 1, 0, 3]);
    expect([for (final x in await today(tester, db)) x.entry.supersetGroup], [null, 1, 1, null]);
    await tester.pumpAndSettle();
  });

  testWidgets('con letra grande en un teléfono pequeño cabe todo', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final db = await pumpApp(tester, const Size(360, 640));
    final id = await seed(tester, db);
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');
    expect(find.byKey(const Key('superset.A')), findsOneWidget);
    expect(id, isNotEmpty);
    expect(tester.takeException(), isNull);
  });
}
