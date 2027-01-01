import 'package:avanzarfit/core/photos/photo_store.dart';
import 'package:avanzarfit/data/backup/backup_service.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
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

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'progress.body');
    await tapKey(tester, 'body.measurements');
  }

  Future<void> seed(WidgetTester tester, AppDatabase db) => inApp(tester, () async {
        final repo = ProfileRepository(db);
        await repo.saveProfile(firstName: 'Camila', lastName: '', heightCm: 168, disciplines: {});
        await repo.saveMeasurements(DateTime(2026, 10, 3), {
          BodySite.waist: 82, BodySite.armLeft: 28, BodySite.armRight: 28.5, BodySite.hip: 100, //
        });
        await repo.saveMeasurements(DateTime(2026, 11, 4), {BodySite.waist: 80.5, BodySite.armRight: 29});
        await repo.saveMeasurements(DateTime(2026, 12, 5), {BodySite.waist: 79, BodySite.armRight: 29.5});
      });

  test('una medida por contorno y día; viaja en la copia de seguridad', () async {
    final a = AppDatabase(NativeDatabase.memory()), b = AppDatabase(NativeDatabase.memory());
    addTearDown(a.close);
    addTearDown(b.close);
    final repo = ProfileRepository(a);
    await repo.saveMeasurements(DateTime(2026, 12, 5, 8), {BodySite.waist: 80, BodySite.neck: 38});
    await repo.saveMeasurements(DateTime(2026, 12, 5, 20), {BodySite.waist: 79.5});
    final rows = await a.select(a.bodyMeasurements).get();
    expect({for (final m in rows) m.site: m.valueCm}, {BodySite.waist: 79.5, BodySite.neck: 38});

    final from = BackupService(a, MemoryPhotoStore()), to = BackupService(b, MemoryPhotoStore());
    final parsed = to.parse(await from.exportJson());
    await to.import(parsed, ImportMode.merge);
    await to.import(parsed, ImportMode.merge);
    expect(await b.select(b.bodyMeasurements).get(), hasLength(2));
  });

  testWidgets('registrar desde Cuerpo: solo lo que se midió, con validación', (tester) async {
    final db = await pumpApp(tester, phone);
    await open(tester);
    expect(find.byKey(const Key('measures.none')), findsOneWidget);
    await tapKey(tester, 'measures.add');
    await tapKey(tester, 'measures.save');
    expect(find.byKey(const Key('measures.needOne')), findsOneWidget);

    Future<void> enter(String site, String v) async {
      final f = find.byKey(Key('measures.field.$site'));
      await tester.ensureVisible(f);
      await tester.enterText(f, v);
    }

    await enter('neck', '380');
    await tapKey(tester, 'measures.save');
    expect(find.byKey(const Key('measures.dialog')), findsOneWidget);
    await enter('neck', '38,5');
    await tapKey(tester, 'measures.save');

    // Se muestra lo recién medido.
    expect(find.byKey(const Key('measures.dialog')), findsNothing);
    expect(tester.widget<Text>(find.byKey(const Key('measures.latest'))).data, '38,5 cm');
    final m = await inApp(tester, () => db.select(db.bodyMeasurements).getSingle());
    expect((m.site, m.valueCm), (BodySite.neck, 38.5));
  });

  testWidgets('cambio, lados, relación con la estatura, borrar y deshacer', (tester) async {
    final db = await pumpApp(tester, phone);
    await seed(tester, db);
    await open(tester);
    String text(String key) => tester.widget<Text>(find.byKey(Key(key))).data!;
    Future<void> reveal(String key) async {
      await tester.scrollUntilVisible(find.byKey(Key(key)), 150, scrollable: find.byType(Scrollable).last);
      await tester.pumpAndSettle();
    }

    await reveal('measures.change');
    expect(text('measures.latest'), '79 cm');
    expect(text('measures.change'), startsWith('−3 cm desde el '));
    expect(find.byKey(const Key('measures.sides')), findsNothing);
    await reveal('measures.whtr');
    expect(text('measures.whtr'), '0,47');
    expect(find.text('Tu cintura mide menos de la mitad de tu estatura.'), findsOneWidget);

    await tester.drag(find.byKey(const Key('measures.list')), const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tapKey(tester, 'measures.site.armRight');
    await reveal('measures.sides');
    expect(text('measures.sides'), 'Diferencia entre lados: 1,5 cm');

    final last = (await inApp(tester, () => db.select(db.bodyMeasurements).get()))
        .firstWhere((m) => m.site == BodySite.armRight && m.valueCm == 29.5);
    await reveal('measures.delete.${last.id}');
    await tapKey(tester, 'measures.delete.${last.id}');
    expect(await inApp(tester, () => db.select(db.bodyMeasurements).get()), hasLength(7));
    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    expect(await inApp(tester, () => db.select(db.bodyMeasurements).get()), hasLength(8));
  });

  testWidgets('en libras se muestra en pulgadas y se guarda en cm', (tester) async {
    final db = await pumpApp(tester, phone);
    await inApp(tester, () => db.updateSettings(const AppSettingsCompanion(weightUnit: Value(WeightUnit.lb))));
    await open(tester);
    await tapKey(tester, 'measures.add');
    final f = find.byKey(const Key('measures.field.waist'));
    await tester.ensureVisible(f);
    await tester.enterText(f, '30');
    await tapKey(tester, 'measures.save');
    expect(tester.widget<Text>(find.byKey(const Key('measures.latest'))).data, '30 in');
    expect((await inApp(tester, () => db.select(db.bodyMeasurements).getSingle())).valueCm, closeTo(76.2, 0.001));
  });

  for (final size in const [Size(320, 568), Size(1280, 800)]) {
    testWidgets('cabe con letra grande en ${size.width.round()} px', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final db = await pumpApp(tester, size);
      await seed(tester, db);
      await open(tester);
      await tapKey(tester, 'measures.site.calfLeft');
      await tapKey(tester, 'measures.add');
      expect(find.byKey(const Key('measures.dialog')), findsOneWidget);
      await tapKey(tester, 'measures.save');
      expect(tester.takeException(), isNull);
    });
  }
}
