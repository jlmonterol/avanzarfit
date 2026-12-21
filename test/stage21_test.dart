import 'dart:math';

import 'package:avanzarfit/core/widgets/number_field.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/home/domain/tips.dart';
import 'package:avanzarfit/features/home/presentation/tip_card.dart';
import 'package:avanzarfit/features/progress/data/progress_repository.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/tools/domain/css.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 860);

void main() {
  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key)).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

  Future<String> exId(AppDatabase db, String key) async =>
      (await (db.select(db.exercises)..where((t) => t.builtinKey.equals(key))).getSingle()).id;

  Future<String> routine(WidgetTester tester, AppDatabase db, String name, List<RoutineItemDraft> Function() items,
          {bool today = true}) =>
      inApp(tester, () async {
        final repo = RoutineRepository(db);
        final id = await repo.saveRoutine(name: name, items: items());
        if (today) await repo.setScheduledRoutine(DateTime.now().weekday, id);
        return id;
      });

  testWidgets('Terminar flota abajo a la derecha y Limpiar borra las repeticiones (con deshacer)',
      (tester) async {
    final db = await pumpApp(tester, phone);
    final bench = await inApp(tester, () => exId(db, 'gym_bench_press'));
    await routine(tester, db, 'Torso A', () => [
          RoutineItemDraft(exerciseId: bench, targetSets: 2, targetRepsMin: 8, targetWeightKg: 60),
        ]);
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');

    // Terminar ya no está en la barra superior: es un botón flotante.
    final finish = find.byKey(const Key('workout.finish'));
    expect(tester.widget(finish), isA<FloatingActionButton>());
    expect(find.descendant(of: find.byType(AppBar), matching: finish), findsNothing);
    final fab = tester.getRect(finish);
    expect(fab.right, greaterThan(phone.width - 40));
    expect(fab.bottom, greaterThan(phone.height - 200));

    // Marcar una serie y limpiar: repeticiones vacías, sin marcar; el peso queda.
    var sets = await inApp(tester, () => db.select(db.workoutSets).get());
    await tester.tap(find.byKey(Key('set.done.${sets.first.id}')));
    await tester.pump();
    if (find.text('Saltar').evaluate().isNotEmpty) {
      await tester.tap(find.text('Saltar'));
      await tester.pump();
    }
    // "Reps ▾" abre el menú con Restablecer y Limpiar (no hay botón suelto).
    expect(find.byKey(const Key('log.clearButton.gym_bench_press')), findsNothing);
    await tapKey(tester, 'log.countMenu.gym_bench_press');
    expect(find.byKey(const Key('log.reset.gym_bench_press')), findsOneWidget);
    await tapKey(tester, 'log.clear.gym_bench_press');
    sets = await inApp(tester, () => db.select(db.workoutSets).get());
    expect(sets.map((s) => (s.reps, s.completed, s.weightKg)), List.filled(2, (null, false, 60.0)));
    expect(find.text('Repeticiones borradas'), findsOneWidget);

    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    sets = await inApp(tester, () =>
        (db.select(db.workoutSets)..orderBy([(t) => OrderingTerm.asc(t.position)])).get());
    expect(sets.map((s) => (s.reps, s.completed)), [(8, true), (8, false)]);

    // Restablecer: vuelven las repeticiones de la rutina.
    await inApp(tester, () => (db.update(db.workoutSets)).write(const WorkoutSetsCompanion(reps: Value(5))));
    await tester.pumpAndSettle();
    await tapKey(tester, 'log.countMenu.gym_bench_press');
    await tapKey(tester, 'log.reset.gym_bench_press');
    sets = await inApp(tester, () => db.select(db.workoutSets).get());
    expect(sets.map((s) => s.reps), [8, 8]);
    expect(find.text('Repeticiones restablecidas'), findsOneWidget);
    // El aviso se va solo a los 5 segundos aunque tenga "Deshacer".
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('Repeticiones restablecidas'), findsNothing);
  });

  testWidgets('una rutina sin ejercicios no se puede empezar', (tester) async {
    final db = await pumpApp(tester, phone);
    await routine(tester, db, 'Vacía', () => []);
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');
    expect(find.byKey(const Key('routineEmpty.dialog')), findsOneWidget);
    expect(find.text('Esta rutina no tiene ejercicios. Agrega al menos uno para poder empezarla.'), findsOneWidget);
    expect(await inApp(tester, () => db.select(db.sessions).get()), isEmpty);

    // "Agregar ejercicios" abre el editor de la rutina.
    await tapKey(tester, 'routineEmpty.edit');
    expect(find.text('Vacía'), findsWidgets);
    expect(await inApp(tester, () => db.select(db.sessions).get()), isEmpty);
  });

  testWidgets('desde Rutinas, el botón Empezar queda desactivado si no hay ejercicios', (tester) async {
    final db = await pumpApp(tester, phone);
    await routine(tester, db, 'Vacía', () => [], today: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vacía'));
    await tester.pumpAndSettle();
    final start = tester.widget<ButtonStyleButton>(find.byKey(const Key('routineStart.start')));
    expect(start.onPressed, isNull);
  });

  testWidgets('preestablecidas: Empuje-Jalón-Pierna y Torso-Pierna B, sin nombres repetidos', (tester) async {
    final db = await pumpApp(tester, phone);
    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'routines.presets');
    await tapKey(tester, 'preset.push_pull_legs');
    await tapKey(tester, 'preset.add.push_pull_legs');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tapKey(tester, 'routines.fab');
    await tapKey(tester, 'create.presets');
    await tapKey(tester, 'preset.upper_lower_b');
    await tapKey(tester, 'preset.add.upper_lower_b');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    final routines = await inApp(tester, () => db.select(db.routines).get());
    expect(routines.map((r) => r.name).toSet(),
        {'Empuje (Tipo B)', 'Jalón (Tipo B)', 'Pierna (Tipo B)', 'Torso (Tipo B)', 'Pierna (Tipo B) (2)'});
    final splits = await inApp(tester, () => db.select(db.splits).get());
    expect(splits.map((s) => s.name).toSet(), {'Empuje-Jalón-Pierna (Tipo B)', 'Torso-Pierna (Tipo B)'});

    // Los ejercicios nuevos del catálogo están en las rutinas.
    Future<List<String>> keysOf(String name) => inApp(tester, () async {
          final r = routines.firstWhere((x) => x.name == name);
          final items = await (db.select(db.routineItems)
                ..where((t) => t.routineId.equals(r.id))
                ..orderBy([(t) => OrderingTerm.asc(t.position)]))
              .get();
          return [
            for (final i in items)
              (await (db.select(db.exercises)..where((t) => t.id.equals(i.exerciseId))).getSingle()).builtinKey!,
          ];
        });
    expect(await keysOf('Jalón (Tipo B)'), [
      'gym_lat_pulldown', 'gym_t_bar_row', 'cal_pull_up', 'gym_db_curl', 'gym_machine_preacher_curl',
      'gym_cable_wrist_extension',
    ]);
    expect(await keysOf('Torso (Tipo B)'), [
      'gym_bench_press', 'gym_machine_row', 'gym_lateral_raise', 'gym_triceps_pushdown',
      'gym_machine_preacher_curl', 'gym_cable_wrist_curl',
    ]);
    expect(await keysOf('Pierna (Tipo B) (2)'), hasLength(6));
    expect(await keysOf('Pierna (Tipo B)'), hasLength(7));
  });

  testWidgets('natación: series con bloque, salida y tiempo; total, ritmo y progreso', (tester) async {
    final db = await pumpApp(tester, phone);
    final free = await inApp(tester, () => exId(db, 'swim_freestyle'));
    final kick = await inApp(tester, () => exId(db, 'swim_kick_board'));
    await routine(tester, db, 'Piscina', () => [
          RoutineItemDraft(
              exerciseId: kick, targetSets: 4, targetDistanceM: 50, restS: 15, swimBlock: SwimBlock.kick),
          RoutineItemDraft(
              exerciseId: free, targetSets: 8, targetDistanceM: 100, targetDurationS: 120, swimBlock: SwimBlock.main),
        ]);
    await tester.pumpAndSettle();
    await tapKey(tester, 'home.start');

    expect(find.textContaining('Patada · 4 × 50 m · Descanso 15 s'), findsOneWidget);
    expect(find.text('8 × 100 m'), findsOneWidget);
    expect(find.text('PRINCIPAL'), findsOneWidget);
    expect(find.text('Salida 2:00'), findsOneWidget);

    final swims = await inApp(tester, () => db.select(db.swimSets).get());
    final main = swims.firstWhere((s) => s.distanceM == 100);
    // Anotar el tiempo promedio: 1:40 por 100.
    await tapKey(tester, 'swim.title.${main.id}');
    await tester.enterText(find.byKey(const Key('swim.time')), '1:40');
    await tapKey(tester, 'swim.save');
    expect(find.text('Salida 2:00 · Tiempo 1:40 · 1:40 /100 m'), findsOneWidget);

    await tapKey(tester, 'swim.done.${main.id}');
    expect(tester.widget<Text>(find.byKey(const Key('swim.totals.swim_freestyle'))).data,
        'Total 800 m · 32 largos · Ritmo medio 1:40 /100 m');
    expect(tester.widget<Text>(find.byKey(const Key('workout.totals'))).data, ' · 1 series · 800 m');

    // Terminar guardando solo lo marcado: la patada sin marcar se borra.
    await tapKey(tester, 'workout.finish');
    await tapKey(tester, 'finish.drop');
    final left = await inApp(tester, () => db.select(db.swimSets).get());
    expect(left.map((s) => s.id), [main.id]);

    final history = await inApp(tester, () => ProgressRepository(db).exerciseHistory(free));
    expect(history.single.swimDistanceM, 800);
    expect(history.single.swimPacePer100m, 100);

    // En yardas, la misma serie se ve en yardas.
    await inApp(tester, () => db.updateSettings(const AppSettingsCompanion(poolUnit: Value(PoolUnit.yd))));
    await tester.pumpAndSettle();
    expect(find.textContaining('875 yd'), findsWidgets);
  });

  test('CSS: (T400 − T200) / 2 y ritmos por zona', () {
    // 400 en 6:00 y 200 en 2:50 → CSS 1:35 por 100.
    expect(cssPer100(360, 170), 95);
    expect(cssPer100(170, 360), isNull);
    final z = cssZones(95);
    expect((z.threshold.fromS, z.threshold.toS), (93, 97));
    expect((z.easy.fromS, z.vo2.toS), (105, 92));
    expect(cssSendOff(95), 105);
  });

  testWidgets('herramienta CSS', (tester) async {
    await pumpApp(tester, phone);
    await tester.tap(find.text('Inicio').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('home.tools')), 200,
        scrollable: find.byType(Scrollable).first);
    await tapKey(tester, 'home.tools');
    await tapKey(tester, 'tools.css');
    await tester.enterText(find.byKey(const Key('css.t400')), '6:00');
    await tester.enterText(find.byKey(const Key('css.t200')), '2:50');
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('css.result'))).data, '1:35 /100 m');
    expect(find.textContaining('1:45'), findsWidgets);
  });

  test('los consejos están completos en los dos idiomas', () {
    expect(tips, hasLength(80));
    expect(tips.every((t) => t.es.trim().isNotEmpty && t.en.trim().isNotEmpty), isTrue);
    expect(tips.map((t) => t.es).toSet(), hasLength(80));
    expect(tips.any((t) => t.es.contains('extran') || t.es.contains('aproximicación')), isFalse);
  });

  testWidgets('Inicio muestra un consejo al azar y "Otro consejo" lo cambia', (tester) async {
    await pumpApp(tester, phone, overrides: [tipRandomProvider.overrideWithValue(Random(7))]);
    final c = container(tester);
    final first = c.read(tipIndexProvider);
    await tester.scrollUntilVisible(find.byKey(const Key('home.tip')), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.byKey(const Key('home.tip')));
    await tester.pumpAndSettle();
    final head = tips[first].es.substring(0, tips[first].es.indexOf('.') + 1);
    expect(find.textContaining(head, findRichText: true), findsOneWidget);
    await tapKey(tester, 'home.tip.next');
    expect(c.read(tipIndexProvider), isNot(first));
  });

  test('tiempos m:ss de natación', () {
    expect(parseMinSec('1:40'), 100);
    expect(parseMinSec('95'), 95);
    expect(parseMinSec('1:02:05'), 3725);
    expect(parseMinSec('1:x'), isNull);
    expect(parseMinSec(''), isNull);
    expect(clockText(125), '2:05');
    expect(clockText(null), '');
  });
}
