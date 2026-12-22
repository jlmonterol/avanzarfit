import 'dart:convert';
import 'dart:io';

import 'package:avanzarfit/features/catalog/data/catalog_repository.dart';
import 'package:avanzarfit/features/catalog/presentation/muscle_figure.dart';
import 'package:avanzarfit/features/catalog/presentation/muscle_figure_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 860);

void main() {
  final seed = (jsonDecode(File('assets/seed/catalog.json').readAsStringSync()) as Map).cast<String, Object?>();

  test('cada grupo del catálogo tiene su músculo dibujado y dentro del cuerpo', () {
    final views = [figureFront, figureBack, figureSide];
    for (final g in seed['muscleGroups']! as List) {
      final key = (g as Map)['key'] as String;
      if (key == 'full_body') continue;
      // De frente o de espalda, que son las vistas de la lista.
      expect(views.take(2).any((v) => v.muscles.containsKey(key)), isTrue, reason: key);
    }
    for (final v in views) {
      final body = parseFigurePath(v.body).getBounds().inflate(14);
      for (final MapEntry(:key, :value) in v.muscles.entries) {
        final r = parseFigurePath(value).getBounds();
        expect(r.isEmpty, isFalse, reason: key);
        expect(body.contains(r.topLeft) && body.contains(r.bottomRight), isTrue, reason: key);
      }
    }
  });

  test('las líneas son las de los SVG originales', () {
    for (final (name, v) in [('frontal', figureFront), ('espalda', figureBack), ('lateral', figureSide)]) {
      final svg = File('assets/images/figura_$name.svg').readAsStringSync();
      final paths = [
        for (final m in RegExp(r'<path\b[^>]*?\bd="([^"]*)"').allMatches(svg)) m[1]!.replaceAll(RegExp(r'\s+'), ' ').trim(),
      ];
      expect(paths.first, v.joints, reason: name);
      expect(paths.skip(1).join(' '), v.lines, reason: name);
    }
  });

  testWidgets('el catálogo da el músculo principal y los demás', (tester) async {
    await pumpApp(tester, phone);
    final c = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
    // Con alguien escuchando: sin eso los datos no llegan.
    c.listen(exerciseByIdProvider, (_, _) {});
    c.listen(muscleGroupsProvider, (_, _) {});
    final list = (await inApp(tester, () => c.read(exerciseByIdProvider.future))).values;
    final groups = await inApp(tester, () => c.read(muscleGroupsProvider.future));
    final keys = {for (final g in groups) g.id: g.builtinKey};
    final expected = {
      for (final e in seed['exercises']! as List)
        (e as Map)['key'] as String: [for (final g in (e['groups'] as List?) ?? const []) g as String],
    };
    expect(list.length, expected.length);
    expect({for (final e in list) e.id}.length, list.length);
    for (final e in list) {
      final want = expected[e.exercise.builtinKey]!;
      expect(keys[e.primaryGroupId], want.firstOrNull);
      expect({for (final g in e.otherGroupIds) keys[g]}, want.skip(1).toSet());
    }
  });

  for (final width in [320.0, 1280.0]) {
    testWidgets('el detalle muestra la figura y qué trabaja (${width.toInt()})', (tester) async {
      await pumpApp(tester, Size(width, 860));
      await tester.tap(find.text('Rutinas').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ejercicios'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'press de banca con barra');
      await tester.pumpAndSettle();
      final tile = find.byKey(const Key('exercise.gym_bench_press'));
      final figure =
          tester.widget<MuscleFigure>(find.descendant(of: tile, matching: find.byType(MuscleFigure)));
      expect(figure.groupKey, 'chest');
      expect(figure.also.toSet(), {'triceps', 'shoulders'});
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('exercise.muscles')), findsOneWidget);
      expect(find.text('Trabaja: pecho'), findsOneWidget);
      expect(find.text('También: tríceps, hombros'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
