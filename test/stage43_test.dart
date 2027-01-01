import 'package:avanzarfit/features/tools/domain/concepts.dart';
import 'package:avanzarfit/features/tools/presentation/concept_art.dart';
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

  test('los 60 conceptos están completos en los dos idiomas, con enlaces e infografías válidos', () {
    expect(trainingConcepts, hasLength(60));
    expect(conceptByKey.length, 60, reason: 'claves duplicadas');

    final esTitles = <String>{};
    final enTitles = <String>{};
    final usedArt = <ConceptArtId>{};

    for (final c in trainingConcepts) {
      expect(esTitles.add(c.es.title.toLowerCase()), isTrue, reason: 'título repetido ES: ${c.es.title}');
      expect(enTitles.add(c.en.title.toLowerCase()), isTrue, reason: 'título repetido EN: ${c.en.title}');
      if (c.art != null) usedArt.add(c.art!);
      expect(c.related, isNotEmpty, reason: c.key);
      for (final rel in c.related) {
        expect(rel, isNot(c.key), reason: c.key);
        expect(conceptByKey.containsKey(rel), isTrue, reason: '${c.key} apunta a $rel inexistente');
      }
      for (final t in [c.es, c.en]) {
        expect(t.summary.trim().length, greaterThan(40), reason: c.key);
        expect(t.body.length, greaterThanOrEqualTo(3), reason: c.key);
        expect(t.example.trim().length, greaterThan(40), reason: c.key);
        expect(t.inApp.trim().length, greaterThan(40), reason: c.key);
      }
      expect(c.es.summary, isNot(c.en.summary), reason: c.key);
    }
    // Cada concepto ilustrado tiene su dibujo, y todos están en uso.
    expect(usedArt, ConceptArtId.values.toSet());

    // El orden alfabético cambia según el idioma (ej. Descarga en D vs Sobrecarga en S; Progressive en P).
    for (final lang in ['es', 'en']) {
      final sorted = sortedConcepts(lang);
      final keys = [for (final c in sorted) conceptSortKey(c, lang)];
      final expected = [...keys]..sort();
      expect(keys, expected, reason: 'orden A-Z en $lang');
    }
  });

  testWidgets('Herramientas: Conceptos va entre Informe y Método Bilbo, busca y salta por letra A-Z',
      (tester) async {
    await pumpApp(tester, phone);
    await tapKey(tester, 'home.tools');

    final reportY = tester.getTopLeft(find.byKey(const Key('tools.report'))).dy;
    final conceptsY = tester.getTopLeft(find.byKey(const Key('tools.concepts'))).dy;
    final bilboY = tester.getTopLeft(find.byKey(const Key('tools.bilbo'))).dy;
    expect(conceptsY, greaterThan(reportY));
    expect(conceptsY, lessThan(bilboY));

    await tapKey(tester, 'tools.concepts');
    expect(find.text('60 conceptos'), findsOneWidget);

    // Salto en el índice alfabético hasta la letra R.
    final indexR = find.byKey(const Key('concepts.index.R'));
    await tester.ensureVisible(indexR);
    await tester.tap(indexR);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('concept.tile.rir')), findsOneWidget);

    // Búsqueda por sinónimo sin tildes ("whey" → Proteína en polvo; "agujetas" → DOMS).
    await tester.enterText(find.byKey(const Key('concepts.search')), 'whey');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('concept.tile.protein_powder')), findsOneWidget);

    await tapKey(tester, 'concepts.search.clear');
    await tester.enterText(find.byKey(const Key('concepts.search')), 'rir');
    await tester.pumpAndSettle();
    await tapKey(tester, 'concept.tile.rir');

    // La ficha muestra resumen, infografía vectorial, ejemplo, uso en la app y relacionados.
    expect(find.byKey(const Key('concept.art.rir')), findsOneWidget);
    expect(find.text('En pocas palabras'), findsOneWidget);
    expect(find.text('Ejemplo práctico'), findsOneWidget);
    expect(find.byKey(const Key('concept.inApp')), findsOneWidget);

    // Navegar a un concepto relacionado y abrir su calculadora asociada.
    await tapKey(tester, 'concept.related.technical_failure');
    expect(find.text('Fallo técnico'), findsWidgets);
  });

  testWidgets('los dibujos se ven en claro, oscuro, español e inglés sin errores', (tester) async {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      for (final locale in const [Locale('es'), Locale('en')]) {
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            theme: ThemeData(brightness: brightness, useMaterial3: true),
            home: Scaffold(
              body: ListView(
                children: [
                  for (final art in ConceptArtId.values) ConceptArtCard(art: art),
                ],
              ),
            ),
          ),
        );
        // Desplazar para pintar todos.
        for (var i = 0; i < 6; i++) {
          await tester.drag(find.byType(ListView), const Offset(0, -500));
          await tester.pump();
        }
        expect(tester.takeException(), isNull);
      }
    }
  });

  for (final size in const [Size(320, 568), Size(1280, 800)]) {
    testWidgets('Conceptos cabe en ${size.width.round()} px con letra grande y en inglés', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final db = await pumpApp(tester, size);
      await inApp(
        tester,
        () => db.customUpdate("UPDATE app_settings SET language = 'en'", updates: {db.appSettings}),
      );
      await tester.pumpAndSettle();
      await tapKey(tester, 'home.tools');
      await tapKey(tester, 'tools.concepts');
      expect(find.text('60 concepts'), findsOneWidget);
      if (size.width < 900) {
        await tapKey(tester, 'concept.tile.one_rm');
      }
      expect(find.byKey(const Key('concept.art.oneRm')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
