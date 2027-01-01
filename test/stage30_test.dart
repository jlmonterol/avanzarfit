import 'package:avanzarfit/app/intro.dart';
import 'package:avanzarfit/core/photos/photo_store.dart';
import 'package:avanzarfit/data/backup/backup_service.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/welcome/welcome_art.dart';
import 'package:avanzarfit/features/welcome/welcome_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 800);

void main() {
  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key)).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  final guide = find.byKey(const Key('welcome'));
  final home = find.byKey(const Key('home.tools'));

  Future<bool> done(WidgetTester tester, AppDatabase db) async =>
      (await inApp(tester, () => db.select(db.appSettings).getSingle())).welcomeDone;

  testWidgets('la primera vez: cuatro láminas, y crear el perfil corto lleva a Inicio', (tester) async {
    final db = await pumpApp(tester, phone, welcome: true);
    expect(guide, findsOneWidget);
    for (final title in ['Registra', 'Supérate', 'A tu manera', 'Mira tu avance']) {
      expect(find.text(title), findsOneWidget);
      await tapKey(tester, 'welcome.next');
    }
    expect(find.text('¿Cómo quieres empezar?'), findsOneWidget);
    expect(find.byKey(const Key('welcome.next')), findsNothing);
    expect(await done(tester, db), isFalse);

    await tapKey(tester, 'welcome.profile');
    // El nombre es lo único obligatorio.
    await tapKey(tester, 'welcome.save');
    expect(guide, findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('welcome.name')));
    await tester.enterText(find.byKey(const Key('welcome.name')), 'Camila');
    await tapKey(tester, 'welcome.discipline.gym');
    await tapKey(tester, 'welcome.goal.muscleGain');
    await tester.tap(find.text('Libras'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('welcome.weight')));
    await tester.enterText(find.byKey(const Key('welcome.weight')), '100');
    await tapKey(tester, 'welcome.save');

    expect(guide, findsNothing);
    expect(home, findsOneWidget);
    final profile = (await inApp(tester, () => ProfileRepository(db).getProfile()))!;
    expect(profile.firstName, 'Camila');
    expect(profile.disciplines, {Discipline.gym});
    expect(profile.goal, Goal.muscleGain);
    final weight = await inApp(tester, () => db.select(db.bodyWeightEntries).getSingle());
    expect(weight.weightKg, closeTo(45.36, 0.01));
    final settings = await inApp(tester, () => db.select(db.appSettings).getSingle());
    expect((settings.weightUnit, settings.distanceUnit, settings.welcomeDone),
        (WeightUnit.lb, DistanceUnit.km, true));
  });

  testWidgets('saltar y empezar sin perfil no guarda ningún perfil', (tester) async {
    final db = await pumpApp(tester, phone, welcome: true);
    await tapKey(tester, 'welcome.skip');
    await tapKey(tester, 'welcome.noProfile');
    expect(home, findsOneWidget);
    expect(await inApp(tester, () => ProfileRepository(db).getProfile()), isNull);
    expect(await done(tester, db), isTrue);
  });

  testWidgets('atrás vuelve a la lámina anterior y del perfil a cómo empezar', (tester) async {
    await pumpApp(tester, phone, welcome: true);
    await tapKey(tester, 'welcome.next');
    expect(find.text('Supérate'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Registra'), findsOneWidget);

    await tapKey(tester, 'welcome.skip');
    await tapKey(tester, 'welcome.profile');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('¿Cómo quieres empezar?'), findsOneWidget);
    expect(find.byKey(const Key('welcome.next')), findsNothing);
  });

  testWidgets('con una copia: la importa sin preguntar cómo; un archivo malo no cierra la guía', (tester) async {
    final other = AppDatabase(NativeDatabase.memory());
    late final String json;
    await tester.runAsync(() async {
      await ProfileRepository(other).saveProfile(firstName: 'Luis', lastName: '', disciplines: {});
      json = await BackupService(other, MemoryPhotoStore()).exportJson();
      await other.close();
    });
    final files = FakeFileIo()..toOpen = 'esto no es una copia';
    final db = await pumpApp(tester, phone, welcome: true, files: files);
    await tapKey(tester, 'welcome.skip');
    await tapKey(tester, 'welcome.import');
    expect(guide, findsOneWidget);
    expect(await done(tester, db), isFalse);

    files.toOpen = json;
    await tapKey(tester, 'welcome.import');
    expect(home, findsOneWidget);
    expect((await inApp(tester, () => ProfileRepository(db).getProfile()))!.firstName, 'Luis');
    expect(await done(tester, db), isTrue);
  });

  testWidgets('desde Ajustes se repasan las láminas y se vuelve', (tester) async {
    await pumpApp(tester, phone);
    expect(guide, findsNothing);
    await tester.tap(find.text('Ajustes').last);
    await tester.pumpAndSettle();
    await tapKeyIn(tester, 'settings.group.help');
    await tester.scrollUntilVisible(find.byKey(const Key('settings.guide')), 200,
        scrollable: find.byType(Scrollable).last);
    await tapKey(tester, 'settings.guide');
    for (var i = 0; i < 4; i++) {
      expect(guide, findsOneWidget);
      await tapKey(tester, 'welcome.next');
    }
    expect(guide, findsNothing);
    expect(find.byKey(const Key('settings.guide')), findsOneWidget);
  });

  testWidgets('el dibujo espera a que se quite el logo', (tester) async {
    await pumpApp(tester, phone, welcome: true, intro: true);
    double progress() => (tester
            .widgetList<CustomPaint>(find.byType(CustomPaint, skipOffstage: false))
            .map((w) => w.painter)
            .whereType<WelcomeArt>()
            .where((a) => a is! DisciplineArt)
            .first)
        .progress
        .value;
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(progress(), 0);
    await tester.pump(introDuration);
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('intro')), findsNothing);
    expect(progress(), 1);
  });

  for (final (name, size) in [
    ('teléfono pequeño', const Size(320, 568)),
    ('teléfono acostado', const Size(740, 340)),
    ('computador', const Size(1280, 800)),
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets('cabe en $name, ${brightness.name}, con letra grande', (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        tester.platformDispatcher.textScaleFactorTestValue = 1.5;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await pumpApp(tester, size, welcome: true);
        final palette = brightness == Brightness.dark ? WelcomePalette.dark : WelcomePalette.light;
        expect(Theme.of(tester.element(find.text('Registra'))).scaffoldBackgroundColor, palette.background);
        for (var i = 0; i < WelcomeScene.values.length; i++) {
          await tapKey(tester, 'welcome.next');
        }
        await tapKey(tester, 'welcome.profile');
        expect(tester.takeException(), isNull);
        expect(find.byType(WelcomeScreen), findsOneWidget);
      });
    }
  }
}
