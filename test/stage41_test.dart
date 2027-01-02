import 'dart:io';

import 'package:avanzarfit/app/router.dart';
import 'package:avanzarfit/core/app_info.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/settings/domain/privacy_policy.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  for (final (ios, page) in [(false, 'privacidad'), (true, 'privacidad-iphone')]) {
    test('la política de la app es la misma de la página web: $page', () {
      String words(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();
      final html = File('docs/$page.html').readAsStringSync();
      for (final lang in ['es', 'en']) {
        final section = RegExp('<section id="$lang".*?</section>', dotAll: true).firstMatch(html)![0]!;
        final web = section
            .replaceFirst(RegExp('<h1>.*?</h1>'), '')
            .replaceAll(RegExp('</?(strong|a|code)[^>]*>'), '')
            .replaceAll(RegExp('<[^>]+>'), ' ');
        final app = privacyPolicy(lang, ios: ios).replaceAll('**', '').replaceAll(RegExp(r'^(## |> |- )', multiLine: true), '');
        expect(words(app), words(web), reason: lang);
        expect(app, contains(AppInfo.developer));
        expect(app, contains(AppInfo.email));
      }
    });
  }

  testWidgets('Acerca de abre la política en el idioma de la app', (tester) async {
    final db = await pumpApp(tester, const Size(320, 640));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    GoRouter.of(tester.element(find.byType(Scaffold).last)).push(Routes.about);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('about.privacy')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('about.privacy')));
    await tester.pumpAndSettle();
    expect(find.text('Política de privacidad'), findsWidgets);
    expect(find.text('Quién es el responsable'), findsOneWidget);
    expect(find.textContaining('**'), findsNothing);

    await inApp(tester, () => db.updateSettings(const AppSettingsCompanion(language: Value('en'))));
    await tester.pumpAndSettle();
    expect(find.text('Who is responsible'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
