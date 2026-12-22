import 'dart:io';

import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/data/seed/catalog_seed.dart';
import 'package:avanzarfit/features/catalog/data/technique_repository.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/routines/data/routine_presets.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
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

  /// Entrenamiento en curso con un ejercicio con ficha y otro sin ella.
  Future<void> startWorkout(WidgetTester tester, AppDatabase db) async {
    await inApp(tester, () async {
      final repo = SessionRepository(db, ProfileRepository(db));
      final s = await repo.startSession();
      for (final key in ['gym_bench_press', 'gym_svend_press']) {
        final e = await (db.select(db.exercises)..where((t) => t.builtinKey.equals(key))).getSingle();
        await repo.addExercise(s, e.id);
      }
    });
    await tester.pumpAndSettle();
    await tapKey(tester, 'activeWorkout.open');
  }

  test('las fichas están completas en los dos idiomas y cubren las rutinas preestablecidas', () {
    final t = TechniqueCatalog.parse(File(TechniqueCatalog.assetPath).readAsStringSync());
    final catalog = SeedCatalog.parse(File(SeedCatalog.assetPath).readAsStringSync());
    expect(t.keys.toSet().difference({for (final e in catalog.exercises) e.key}), isEmpty);
    for (final k in t.keys) {
      final es = t.of(k, 'es')!, en = t.of(k, 'en')!;
      expect(es.steps.length, inInclusiveRange(3, 4), reason: k);
      expect(es.errors.length, inInclusiveRange(2, 3), reason: k);
      expect((en.steps.length, en.errors.length), (es.steps.length, es.errors.length), reason: k);
      expect(es.tip, isNot(en.tip), reason: k);
      for (final x in [...es.steps, ...es.errors, es.tip, ...en.steps, ...en.errors, en.tip]) {
        expect(x.trim(), endsWith('.'), reason: '$k: $x');
      }
    }
    final presets = {
      for (final p in routinePresets)
        for (final r in p.routines)
          for (final i in r.items) i.exerciseKey,
    };
    expect(presets.where((k) => !t.has(k)), isEmpty);
    expect((t.has(null), t.has('gym_svend_press')), (false, false));
  });

  testWidgets('desde el catálogo: solo si hay ficha', (tester) async {
    await pumpApp(tester, phone);
    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(Tab, 'Ejercicios'));
    await tester.pumpAndSettle();
    Future<void> open(String name) async {
      await tester.enterText(find.byType(TextField).first, name);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, name).first);
      await tester.pumpAndSettle();
    }

    await open('Press Svend');
    expect(find.byKey(const Key('exercise.technique')), findsNothing);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await open('Dominadas pronas');
    await tapKey(tester, 'exercise.technique');
    expect(find.text('Trabaja: dorsal'), findsOneWidget);
    expect(find.text('Cómo se hace'), findsOneWidget);
    expect(find.text('Errores comunes'), findsOneWidget);
  });

  testWidgets('durante el entrenamiento: desde el nombre y el menú', (tester) async {
    final db = await pumpApp(tester, const Size(400, 1600));
    await startWorkout(tester, db);
    final svend = tester.widget<InkWell>(find.byKey(const Key('log.technique.gym_svend_press')));
    expect(svend.onTap, isNull);
    await tapKey(tester, 'log.technique.gym_bench_press');
    expect(find.byKey(const Key('technique.tip')), findsOneWidget);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    // De vuelta, el entrenamiento sigue igual.
    final card = find.byKey(const Key('log.gym_bench_press'));
    await tester.tap(find.descendant(of: card, matching: find.byIcon(Icons.more_vert)).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver técnica').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('technique.tip')), findsOneWidget);
  });

  for (final size in const [Size(320, 568), Size(1280, 800)]) {
    testWidgets('cabe con letra grande en ${size.width.round()} px, en inglés', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final db = await pumpApp(tester, size);
      await inApp(tester, () => db.customUpdate("UPDATE app_settings SET language = 'en'", updates: {db.appSettings}));
      await tester.pumpAndSettle();
      await startWorkout(tester, db);
      await tapKey(tester, 'log.technique.gym_bench_press');
      expect(find.text('How to do it'), findsOneWidget);
      await tester.drag(find.byType(ListView).last, const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('technique.tip')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
