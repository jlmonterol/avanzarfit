import 'dart:convert';

import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 860);

void main() {
  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key)).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> openCalculator(WidgetTester tester) async {
    await tapKey(tester, 'home.tools');
    await tapKey(tester, 'tools.energy');
  }

  String text(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(Key(key))).data!;

  testWidgets('el perfil guarda el sexo', (tester) async {
    final db = await pumpApp(tester, phone);
    await tester.tap(find.text('Ajustes').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('settings.profile')), 200,
        scrollable: find.byType(Scrollable).last);
    await tapKey(tester, 'settings.profile');
    await tester.enterText(find.byKey(const Key('profile.firstName')), 'Ana');
    await tapKey(tester, 'profile.sex.female');
    await tapKey(tester, 'profile.save');
    final profile = await inApp(tester, () => db.select(db.profiles).getSingle());
    expect(profile.sex, Sex.female);
  });

  testWidgets('la calculadora llega con los datos del perfil y calcula al instante', (tester) async {
    final db = await pumpApp(tester, phone);
    final c = container(tester);
    // Ejemplo B del documento: hombre, 40 años, 180 cm, 80 kg.
    await inApp(tester, () async {
      await c.read(profileRepositoryProvider).saveProfile(
            firstName: 'Luis',
            lastName: '',
            birthDate: DateTime(DateTime.now().year - 40),
            heightCm: 180,
            sex: Sex.male,
            disciplines: const {},
          );
      await c.read(profileRepositoryProvider).addBodyWeight(DateTime(2026, 12, 1), 80);
    });
    await openCalculator(tester);

    expect(tester.widget<TextField>(find.byKey(const Key('energy.age'))).controller!.text, '40');
    expect(tester.widget<TextField>(find.byKey(const Key('energy.height'))).controller!.text, '180');
    expect(tester.widget<TextField>(find.byKey(const Key('energy.weight'))).controller!.text, '80');
    // Sedentario, mantener: 1730 × 1,2 = 2076 kcal.
    expect(text(tester, 'energy.kcal'), '2.076');

    // Actividad moderada, fuerza para ganar músculo, superávit de 5 %.
    await tapKey(tester, 'energy.activity');
    await tester.tap(find.text('Actividad moderada').last);
    await tester.pumpAndSettle();
    expect(find.text('ejercicio moderado 3 a 5 días por semana'), findsOneWidget);
    await tapKey(tester, 'energy.protein');
    await tester.tap(find.text('Fuerza, para ganar músculo').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'energy.goalRow.gain5');

    expect(text(tester, 'energy.kcal'), '2.816');
    expect(text(tester, 'energy.proteinG'), '152');
    expect(text(tester, 'energy.proteinLine'),
        'Proteína: 128 a 176 g al día (1,6 a 2,2 g/kg), unos 38 g en cada una de 4 comidas');
    expect(find.text('94 g'), findsOneWidget); // grasa
    expect(find.text('341 g'), findsOneWidget); // carbohidratos
    expect(find.text('Gasto diario: 2.682 kcal/día (× 1,55)'), findsOneWidget);

    // Los datos se recuerdan al volver.
    final saved = await inApp(tester, () => db.select(db.appSettings).getSingle());
    final json = jsonDecode(saved.energyJson!) as Map;
    expect(json['goal'], 'gain5');
    expect(json['activity'], 2);
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'tools.energy');
    expect(text(tester, 'energy.kcal'), '2.816');
  });

  testWidgets('datos fuera de rango muestran el error y el mínimo se respeta', (tester) async {
    await pumpApp(tester, phone);
    await openCalculator(tester);
    // Sin perfil: los valores iniciales del documento (mujer, 30, 165, 65).
    expect(text(tester, 'energy.kcal'), '1.644');

    await tester.enterText(find.byKey(const Key('energy.age')), '12');
    await tester.pump();
    expect(text(tester, 'energy.error'), startsWith('La edad debe estar entre 15 y 100'));
    expect(find.byKey(const Key('energy.kcal')), findsNothing);
    await tester.enterText(find.byKey(const Key('energy.age')), '30');
    await tester.pump();

    // Katch-McArdle sin % de grasa.
    await tapKey(tester, 'energy.formula');
    await tester.tap(find.text('Katch-McArdle (usa el % de grasa)').last);
    await tester.pumpAndSettle();
    expect(text(tester, 'energy.error'), startsWith('La fórmula de Katch-McArdle'));
    await tester.enterText(find.byKey(const Key('energy.fat')), '25');
    await tester.pump();
    expect(find.byKey(const Key('energy.error')), findsNothing);

    // Bajar 1 kg por semana queda bajo el mínimo: se usa 1200 kcal.
    await tapKey(tester, 'energy.goalRow.lose1');
    expect(text(tester, 'energy.kcal'), '1.200');
    expect(find.byKey(const Key('energy.raised')), findsOneWidget);
    expect(find.text('bajo el mínimo'), findsWidgets);
    expect(find.textContaining('No sustituye la indicación de un médico'), findsOneWidget);
  });

  testWidgets('"Usar datos del perfil" vuelve a llenar los campos', (tester) async {
    await pumpApp(tester, phone);
    final c = container(tester);
    await openCalculator(tester);
    await tester.enterText(find.byKey(const Key('energy.height')), '150');
    await tester.pump();
    await inApp(
        tester,
        () => c.read(profileRepositoryProvider).saveProfile(
            firstName: 'Ana', lastName: '', heightCm: 172, sex: Sex.female, disciplines: const {}));
    await tapKey(tester, 'energy.useProfile');
    expect(tester.widget<TextField>(find.byKey(const Key('energy.height'))).controller!.text, '172');
  });
}
