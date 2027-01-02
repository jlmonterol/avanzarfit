import 'dart:io';

import 'package:avanzarfit/features/manual/manual.dart';
import 'package:avanzarfit/features/tools/domain/concepts.dart';
import 'package:avanzarfit/features/tools/presentation/concept_art.dart';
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

  Future<void> openManual(WidgetTester tester) async {
    final entry = find.byKey(const Key('settings.group.help'));
    await tester.scrollUntilVisible(entry, 200, scrollable: find.byType(Scrollable).last);
    await tapKey(tester, 'settings.group.help');
    await tapKey(tester, 'settings.manual');
  }

  Manual manual(String lang) => Manual.parse(File('assets/manual/$lang.json').readAsStringSync());

  test('el manual tiene todas sus capturas y enlaces en los dos idiomas', () {
    for (final lang in ['es', 'en', 'es_ios', 'en_ios']) {
      final m = manual(lang);
      expect(m.sections, hasLength(15));
      final used = <String>{};
      for (final s in m.sections) {
        for (final b in s.blocks) {
          if (b['t'] == 'shots') {
            for (final item in b['items'] as List) {
              used.add('${(item as List)[0]}.webp');
              expect(item[1], isNotEmpty);
            }
          }
          for (final link in RegExp(r'href="#([^"]+)"').allMatches('$b')) {
            expect(m.sectionOf(link[1]!), isNotNull, reason: link[1]);
          }
        }
      }
      final files = {for (final f in Directory('assets/manual/${lang.substring(0, 2)}').listSync()) f.uri.pathSegments.last};
      // En iPhone sobran las de la copia automática y la del computador.
      final unused = lang.endsWith('_ios') ? {'copia_donde.webp', 'copia_activa.webp', 'escritorio_inicio.webp'} : <String>{};
      expect(files.difference(used), unused, reason: lang);
      expect(files, containsAll(used), reason: lang);
    }
  });

  test('el buscador del manual no distingue tildes ni plurales y prefiere los títulos', () {
    final es = manual('es');
    expect(es.search('creatina').first.anchor, 'creatina');
    expect(es.search('MEDALLAS').map((h) => h.section.id), contains('logros'));
    expect(es.search('division').first.title, 'Crear una división');
    expect(es.search('internet').first.section.id, 'preguntas');
    expect(es.search('zzz'), isEmpty);
    expect(es.search('  '), isEmpty);
    expect(manual('en').search('backup').first.section.id, 'ajustes');
    for (final h in es.search('serie')) {
      expect(h.snippet, isNot(contains('<')));
    }
  });

  test('cada concepto ilustrado tiene su dibujo en los dos idiomas', () {
    for (final art in ConceptArtId.values) {
      final labels = [
        for (final lang in ['es', 'en'])
          ArtDrawing.parse(File('assets/concepts/$lang/${art.file}.svg').readAsStringSync()).label,
      ];
      expect(labels.every((l) => l.isNotEmpty), isTrue, reason: art.file);
      expect(labels[0], isNot(labels[1]), reason: art.file);
      expect(conceptByKey[art.file]?.art, art);
    }
    expect(Directory('assets/concepts/es').listSync(), hasLength(ConceptArtId.values.length));
  });

  testWidgets('el manual se abre desde Ajustes, se busca, sigue enlaces y amplía capturas', (tester) async {
    await pumpApp(tester, const Size(400, 800));
    await tester.tap(find.text('Ajustes').last);
    await tester.pumpAndSettle();
    await openManual(tester);
    expect(find.text('Primeros pasos'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('manual.search')), 'creatina');
    await tester.pumpAndSettle();
    await tapKey(tester, 'manual.hit.herramientas.creatina');
    final title = find.text('Creatina', findRichText: true).first;
    expect(tester.getTopLeft(title).dy, inInclusiveRange(50, 200), reason: 'se abre en el subtítulo');

    await tapKey(tester, 'manual.shot.assets/manual/es/creatina.webp');
    expect(find.byKey(const Key('manual.zoom')), findsOneWidget);
    await tapKey(tester, 'manual.zoom.close');
    expect(find.byKey(const Key('manual.zoom')), findsNothing);

    await tapKey(tester, 'manual.next');
    expect(find.text('Ajustes y copias de seguridad'), findsWidgets);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('manual.search')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Nada coincide con la búsqueda.'), findsOneWidget);
    await tapKey(tester, 'manual.search.clear');
    await tapKey(tester, 'manual.section.inicio-rapido');
    await tester.ensureVisible(find.textContaining('tus logros', findRichText: true));
    await tester.pumpAndSettle();
    await tester.tapOnText(find.textRange.ofSubstring('logros'));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Logros')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final size in const [Size(320, 568), Size(1280, 800)]) {
    testWidgets('todo el manual cabe en ${size.width.round()} px con letra grande y en inglés', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final db = await pumpApp(tester, size);
      await inApp(
        tester,
        () => db.customUpdate("UPDATE app_settings SET language = 'en'", updates: {db.appSettings}),
      );
      await tester.pumpAndSettle();
      await tester.tap(size.width < 600 ? find.byIcon(Icons.settings_outlined).last : find.text('Settings').last);
      await tester.pumpAndSettle();
      await openManual(tester);
      await tapKey(tester, 'manual.section.inicio-rapido');
      var pages = 1;
      while (find.byKey(const Key('manual.next')).evaluate().isNotEmpty) {
        expect(tester.takeException(), isNull);
        await tapKey(tester, 'manual.next');
        pages++;
      }
      expect(pages, 15);
      expect(tester.takeException(), isNull);
    });
  }
}
