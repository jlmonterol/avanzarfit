import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/catalog/presentation/exercise_picker_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 860);

void main() {
  testWidgets('el catálogo inicial se carga al abrir la app', (tester) async {
    final db = await pumpApp(tester, phone);
    final count = await tester.runAsync(() async => (await db.select(db.exercises).get()).length);
    expect(count, greaterThan(100));

    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ejercicios'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'dominadas pro');
    await tester.pumpAndSettle();
    expect(find.text('Dominadas pronas'), findsOneWidget);
  });

  Future<void> openRoutines(WidgetTester tester) async {
    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();
  }

  testWidgets('crear una rutina sin días y elegirla desde Inicio', (tester) async {
    await pumpApp(tester, phone);
    await openRoutines(tester);
    await tester.tap(find.byKey(const Key('routines.fab')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('create.routine')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('routine.name')), 'Empuje A');
    expect(find.text('L'), findsNothing); // ya no hay días en el editor

    // Agregar un ejercicio desde el selector.
    await tester.tap(find.byKey(const Key('routine.addExercise')));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.descendant(of: find.byType(ExercisePickerScreen), matching: find.byType(TextField)),
        'flexiones diamante');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flexiones diamante'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Series'), '3');
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('3 ×'), findsOneWidget);

    await tester.tap(find.byKey(const Key('routine.save')));
    await tester.pumpAndSettle();
    expect(find.text('Empuje A'), findsOneWidget);
    expect(find.text('1 ejercicio'), findsOneWidget);

    // Sin programación ni división, Inicio ofrece elegir.
    await tester.tap(find.text('Inicio').last);
    await tester.pumpAndSettle();
    expect(find.text('Empezar entrenamiento'), findsNothing);
    await tester.tap(find.byKey(const Key('home.choose')));
    await tester.pumpAndSettle();
    expect(find.text('Empuje A'), findsOneWidget);
  });

  testWidgets('división Torso-Pierna desde plantilla: rotación y programación', (tester) async {
    await pumpApp(tester, phone);
    await openRoutines(tester);
    await tester.tap(find.byKey(const Key('routines.fab')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('create.split')));
    await tester.pumpAndSettle();

    // Torso-Pierna viene elegido por defecto; elegir la versión de 4 rutinas
    // y crear sus rutinas sugeridas.
    await tester.tap(find.byKey(const Key('split.variant.ul4')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('split.applyTemplate')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('split.applyTemplate')));
    await tester.pumpAndSettle();
    for (final n in ['Torso A', 'Pierna A', 'Torso B', 'Pierna B']) {
      expect(find.text(n), findsOneWidget);
    }
    await tester.tap(find.byKey(const Key('split.save')));
    await tester.pumpAndSettle();
    expect(find.text('Torso-Pierna'), findsWidgets);
    expect(find.text('Pierna B'), findsOneWidget);

    // Única división con rutinas → Inicio sugiere la primera de la rotación.
    await tester.tap(find.text('Inicio').last);
    await tester.pumpAndSettle();
    expect(find.text('Sugerida: siguiente de Torso-Pierna'), findsOneWidget);
    expect(find.text('Torso A'), findsOneWidget);
    expect(find.text('Empezar entrenamiento'), findsOneWidget);

    // Programar hoy Pierna B: tiene prioridad sobre la rotación.
    await openRoutines(tester);
    await tester.tap(find.text('Programación'));
    await tester.pumpAndSettle();
    final today = DateTime.now().weekday;
    final dropdown = find.byKey(Key('schedule.day.$today'));
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pierna B').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inicio').last);
    await tester.pumpAndSettle();
    expect(find.text('Programada para hoy'), findsOneWidget);
    expect(find.text('Pierna B'), findsOneWidget);
  });

  testWidgets('el nombre del perfil aparece en el saludo', (tester) async {
    final db = await pumpApp(tester, phone);
    expect(find.text('Completa tu perfil'), findsOneWidget);

    await tester.tap(find.text('Completa tu perfil'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('profile.firstName')), 'Ana');
    await tester.ensureVisible(find.text('Calistenia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calistenia'));
    await tester.scrollUntilVisible(find.byKey(const Key('profile.save')), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile.save')));
    await tester.pumpAndSettle();

    final profile = await tester.runAsync(() => db.select(db.profiles).getSingle());
    expect(profile!.firstName, 'Ana');
    expect(profile.disciplines, {Discipline.calisthenics});

    // Al guardar vuelve al inicio.
    expect(find.text('Hola, Ana'), findsOneWidget);
  });

  testWidgets('crear un ejercicio propio lo agrega al catálogo', (tester) async {
    await pumpApp(tester, phone);
    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ejercicios'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exercises.fab')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('exercise.name')), 'Remo en máquina Hammer');
    await tester.tap(find.byKey(const Key('exercise.save')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'hammer');
    await tester.pumpAndSettle();
    expect(find.text('Remo en máquina Hammer'), findsOneWidget);
    expect(find.text('Propio'), findsOneWidget);
  });
}
