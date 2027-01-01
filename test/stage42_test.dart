import 'package:avanzarfit/data/db/enums.dart';
import 'package:avanzarfit/features/catalog/presentation/exercise_list.dart';
import 'package:avanzarfit/features/catalog/presentation/muscle_figure.dart';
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

  testWidgets('bandas: categoría en Ejercicios agrupada por músculo y mostrando qué trabaja', (tester) async {
    await pumpApp(tester, phone);
    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(Tab, 'Ejercicios'));
    await tester.pumpAndSettle();

    final scrollables = find.descendant(of: find.byType(ExerciseList), matching: find.byType(Scrollable));
    // El chip Bandas tiene su ícono propio.
    final chip = find.byKey(const Key('catalog.discipline.bands'));
    await tester.scrollUntilVisible(chip, 80, scrollable: scrollables.at(1));
    await tester.pumpAndSettle();
    expect(find.descendant(of: chip, matching: find.byKey(const Key('discipline.bands'))), findsOneWidget);
    await tester.tap(chip);
    await tester.pumpAndSettle();

    // Se agrupa por grupo muscular y cada fila muestra su figura y músculos secundarios.
    final press = find.byKey(const Key('exercise.band_chest_press'));
    await tester.scrollUntilVisible(press, 300, scrollable: scrollables.last);
    await tester.pumpAndSettle();
    expect(find.text('Press de pecho con banda'), findsOneWidget);
    expect(
      find.descendant(of: press, matching: find.textContaining('También: tríceps, hombros')),
      findsOneWidget,
    );
    final fig = tester.widget<MuscleFigure>(find.descendant(of: press, matching: find.byType(MuscleFigure)));
    expect(fig.groupKey, 'chest');
    expect(fig.also.toSet(), {'triceps', 'shoulders'});

    // Al abrir el ejercicio muestra las 3 vistas musculares y su ficha de técnica.
    await tester.tap(press);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('exercise.muscles')), findsOneWidget);
    expect(find.text('Trabaja: pecho'), findsOneWidget);
    expect(find.text('También: tríceps, hombros'), findsOneWidget);
    await tapKey(tester, 'exercise.technique');
    expect(find.byKey(const Key('technique.tip')), findsOneWidget);
  });

  testWidgets('bandas es exclusiva de ejercicios/rutinas: no sale en Perfil ni en la guía de inicio',
      (tester) async {
    expect(profileDisciplines.contains(Discipline.bands), isFalse);

    await pumpApp(tester, phone, welcome: true);
    for (var i = 0; i < 4; i++) {
      await tapKey(tester, 'welcome.next');
    }
    await tapKey(tester, 'welcome.profile');
    expect(find.byKey(const Key('welcome.discipline.gym')), findsOneWidget);
    expect(find.byKey(const Key('welcome.discipline.bands')), findsNothing);
  });

  testWidgets('bandas cabe en 320 px con letra grande sin desbordes', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpApp(tester, const Size(320, 568));
    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(Tab, 'Ejercicios'));
    await tester.pumpAndSettle();
    final scrollables = find.descendant(of: find.byType(ExerciseList), matching: find.byType(Scrollable));
    final chip = find.byKey(const Key('catalog.discipline.bands'));
    await tester.scrollUntilVisible(chip, 80, scrollable: scrollables.at(1));
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
