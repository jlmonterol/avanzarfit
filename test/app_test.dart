import 'package:avanzarfit/app/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  testWidgets('en el celular se usa la barra inferior con 5 secciones',
      (tester) async {
    await pumpApp(tester, const Size(400, 800));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    for (final label in ['Inicio', 'Rutinas', 'Timer', 'Progreso', 'Ajustes']) {
      expect(find.text(label), findsWidgets);
    }
  });

  testWidgets('en pantalla ancha se usa la barra lateral', (tester) async {
    await pumpApp(tester, const Size(1300, 800));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('se navega entre secciones y a un entrenamiento libre', (tester) async {
    await pumpApp(tester, const Size(400, 800));

    await tester.tap(find.text('Progreso'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('progress.body')), findsOneWidget);

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home.free')));
    await tester.pumpAndSettle();
    expect(find.text('Terminar'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('cambiar el idioma en Ajustes traduce la app y queda guardado',
      (tester) async {
    final db = await pumpApp(tester, const Size(400, 800));

    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Home'), findsOneWidget);
    final settings = await tester.runAsync(() => db.watchSettings().first);
    expect(settings!.language, 'en');
  });

  test('idioma del sistema no soportado se resuelve a español', () {
    const supported = [Locale('es'), Locale('en')];
    expect(resolveLocale(const Locale('fr'), supported), const Locale('es'));
    expect(resolveLocale(const Locale('en', 'US'), supported), const Locale('en'));
    expect(resolveLocale(null, supported), const Locale('es'));
  });
}
