import 'package:drift/drift.dart' show OrderingTerm;
import 'package:avanzarfit/features/catalog/presentation/muscle_figure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  const phone = Size(400, 860);

  Future<void> openRoutines(WidgetTester tester) async {
    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();
  }

  Future<void> newRoutine(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('routines.fab')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('create.routine')));
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('crear una rutina eligiendo una división nueva, su variante y su lugar',
      (tester) async {
    final db = await pumpApp(tester, phone);
    await openRoutines(tester);
    await newRoutine(tester);

    // Al elegir "Nueva división" se ve el tipo, sus variantes y los lugares.
    await tapKey(tester, 'routine.split.new');
    // La estándar va primero y viene elegida.
    expect(find.byKey(const Key('split.variant.ul4')), findsOneWidget);
    expect(find.byKey(const Key('split.variant.ul2')), findsOneWidget);
    expect(find.byKey(const Key('routine.slot.Torso')), findsOneWidget);

    await tapKey(tester, 'split.variant.ul4');
    expect(find.byKey(const Key('routine.slot.Torso A')), findsOneWidget);
    await tapKey(tester, 'split.variant.ul2');
    expect(find.byKey(const Key('routine.slot.Torso A')), findsNothing);
    await tapKey(tester, 'routine.slot.Pierna');
    expect(tester.widget<TextFormField>(find.byKey(const Key('routine.name'))).controller!.text,
        'Pierna');
    await tester.tap(find.byKey(const Key('routine.save')));
    await tester.pumpAndSettle();

    final split = await inApp(tester, () => db.select(db.splits).getSingle());
    expect(split.name, 'Torso-Pierna');
    expect(split.variant, 'ul2');

    // La siguiente rutina de esa división solo sugiere el lugar libre, y queda
    // primera en la rotación porque así va en la plantilla.
    await newRoutine(tester);
    await tapKey(tester, 'routine.split.${split.id}');
    expect(find.byKey(const Key('routine.slot.Pierna')), findsNothing);
    await tapKey(tester, 'routine.slot.Torso');
    await tester.tap(find.byKey(const Key('routine.save')));
    await tester.pumpAndSettle();

    final routines = await inApp(tester, () => (db.select(db.routines)
          ..orderBy([(t) => OrderingTerm.asc(t.splitPosition)]))
        .get());
    expect([for (final r in routines) r.name], ['Torso', 'Pierna']);
    expect(routines.every((r) => r.splitId == split.id), isTrue);
  });

  testWidgets('la división sigue siendo opcional', (tester) async {
    final db = await pumpApp(tester, phone);
    await openRoutines(tester);
    await newRoutine(tester);
    expect(
        tester.widget<ChoiceChip>(find.byKey(const Key('routine.split.none'))).selected, isTrue);
    await tester.enterText(find.byKey(const Key('routine.name')), 'Movilidad');
    await tester.tap(find.byKey(const Key('routine.save')));
    await tester.pumpAndSettle();
    final routine = await inApp(tester, () => db.select(db.routines).getSingle());
    expect(routine.splitId, isNull);
    expect(await inApp(tester, () => db.select(db.splits).get()), isEmpty);
  });

  testWidgets('buscar por otros nombres y ver la silueta del grupo muscular', (tester) async {
    await pumpApp(tester, phone);
    await openRoutines(tester);
    await tester.tap(find.text('Ejercicios'));
    await tester.pumpAndSettle();

    // Sin buscar, cada grupo muscular tiene su silueta.
    expect(find.byType(MuscleFigure), findsWidgets);

    await tester.enterText(find.byType(TextField).first, 'dips');
    await tester.pumpAndSettle();
    expect(find.text('Fondos en paralelas'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Press de Banca inclinado');
    await tester.pumpAndSettle();
    expect(find.text('Press inclinado con barra'), findsOneWidget);
    expect(find.text('Press inclinado en máquina Smith'), findsOneWidget);
    // En los resultados, cada ejercicio muestra su silueta.
    expect(
        find.descendant(
            of: find.byKey(const Key('exercise.gym_incline_bench_press')),
            matching: find.byType(MuscleFigure)),
        findsOneWidget);

    // El detalle de uno del catálogo muestra sus otros nombres.
    await tester.enterText(find.byType(TextField).first, 'fondos en paralelas');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fondos en paralelas'));
    await tester.pumpAndSettle();
    expect(find.textContaining('También conocido como:'), findsOneWidget);
    expect(find.textContaining('dips'), findsOneWidget);
  });

  testWidgets('un ejercicio propio se encuentra por sus otros nombres', (tester) async {
    await pumpApp(tester, phone);
    await openRoutines(tester);
    await tester.tap(find.text('Ejercicios'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exercises.fab')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('exercise.name')), 'Remo con toalla en puerta');
    await tester.enterText(find.byKey(const Key('exercise.aliases')), 'Door row, remo puerta');
    await tapKey(tester, 'exercise.save');
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'door row');
    await tester.pumpAndSettle();
    expect(find.text('Remo con toalla en puerta'), findsOneWidget);
  });

  testWidgets('la silueta se dibuja para todos los grupos', (tester) async {
    const keys = [
      'chest', 'lats', 'upper_back', 'lower_back', 'shoulders', 'biceps', 'triceps', 'forearms', //
      'abs', 'obliques', 'quads', 'hamstrings', 'glutes', 'adductors', 'abductors', 'calves',
      'full_body', null,
    ];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Wrap(children: [for (final k in keys) MuscleFigure(groupKey: k)]),
      ),
    ));
    expect(tester.takeException(), isNull);
    expect(find.byType(MuscleFigure), findsNWidgets(keys.length));
    expect(find.byIcon(Icons.fitness_center), findsOneWidget);
  });
}
