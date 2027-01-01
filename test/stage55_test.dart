import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:avanzarfit/core/photos/photo_store.dart';
import 'package:avanzarfit/data/backup/backup_service.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/backup/data/auto_backup.dart';
import 'package:avanzarfit/features/backup/data/backup_targets.dart';
import 'package:avanzarfit/features/backup/domain/backup_plan.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'helpers.dart';

/// Destino simulado: guarda en memoria o falla cuando se le pide.
class FakeTargets extends BackupTargets {
  FakeTargets({this.supportsCloud = true});
  @override
  final bool supportsCloud;
  final files = <String, Uint8List>{};
  final released = <String>[];
  BackupFailure? fail;
  bool cancel = false;
  int writes = 0;
  Completer<void>? hold;

  @override
  Future<PickedTarget?> pickFolder(String title) async =>
      cancel ? null : (id: 'carpeta', label: 'Copias');

  @override
  Future<PickedTarget?> pickCloudFile(String fileName) async =>
      cancel ? null : (id: 'nube', label: 'Google Drive');

  @override
  Future<String> write(BackupPlan plan, String fileName, Uint8List bytes) async {
    writes++;
    await hold?.future;
    if (fail != null) throw BackupTargetException(fail!);
    final id = plan.cloud ? plan.target! : '${plan.target}/$fileName';
    files[id] = bytes;
    return id;
  }

  @override
  Future<void> delete(String id) async => files.remove(id);

  @override
  Future<void> release(String target) async => released.add(target);
}

void main() {
  final day = DateTime(2026, 12, 21, 18);

  Future<void> addSession(AppDatabase db, DateTime at) => db.into(db.sessions).insert(
      SessionsCompanion.insert(startedAt: at, endedAt: Value(at.add(const Duration(hours: 1)))));

  group('plan', () {
    const on = BackupPlan(target: 'x');
    test('cuándo toca una copia', () {
      expect(const BackupPlan().due(day), isFalse);
      expect(on.due(day), isTrue);
      final (done, _) = on.succeeded('a', day);
      // Días de calendario: siete días después, aunque sea más temprano.
      expect(done.due(DateTime(2026, 12, 27, 23)), isFalse);
      expect(done.due(DateTime(2026, 12, 28, 6)), isTrue);
      expect(done.withDays(1).due(DateTime(2026, 12, 21, 23, 59)), isFalse);
      expect(done.withDays(1).due(DateTime(2026, 12, 22, 0, 1)), isTrue);
      // Un fallo se reintenta sin esperar otra semana.
      expect(done.failed(BackupFailure.io).due(day), isTrue);
      // Con el reloj atrasado no se queda sin copias.
      expect(done.due(DateTime(2026, 11, 1)), isTrue);
    });

    test('en la carpeta quedan cinco copias, una por día', () {
      var plan = on;
      var deleted = <String>[];
      for (var i = 0; i < 7; i++) {
        final (next, old) = plan.succeeded('c$i', day.add(Duration(days: i)));
        plan = next;
        deleted += [for (final f in old) f.id];
      }
      expect([for (final f in plan.files) f.id], ['c2', 'c3', 'c4', 'c5', 'c6']);
      expect(deleted, ['c0', 'c1']);
      // Copiar varias veces el mismo día no saca las de días anteriores.
      final (again, old) = plan.succeeded('c6b', day.add(const Duration(days: 6, hours: 1)));
      expect([for (final f in again.files) f.id], ['c2', 'c3', 'c4', 'c5', 'c6b']);
      expect(old.single.id, 'c6');
      // Dos en el mismo minuto: el archivo es el mismo y no se borra.
      expect(again.succeeded('c6b', day.add(const Duration(days: 6, hours: 1))).$2, isEmpty);
    });

    test('se guarda y se lee igual; un texto dañado lo deja apagado', () {
      final (plan, _) = on.withTarget('y', 'Copias', cloud: false).withDays(30).succeeded('a', day);
      final read = BackupPlan.decode(plan.failed(BackupFailure.missing).snoozed(day).encode());
      expect((read.target, read.label, read.days, read.failure), ('y', 'Copias', 30, BackupFailure.missing));
      expect(read.last!.isAtSameMomentAs(day), isTrue);
      expect(read.files.single.id, 'a');
      expect(read.snoozedUntil!.isAtSameMomentAs(day), isTrue);
      for (final bad in ['', '{', '[]', '{"target":3}']) {
        expect(BackupPlan.decode(bad).enabled, isFalse, reason: bad);
      }
    });

    test('cuándo se avisa en Inicio', () {
      final old = day.subtract(const Duration(days: 40));
      const off = BackupPlan();
      expect(off.needsAttention(day, null), isFalse, reason: 'sin datos no hay qué proteger');
      expect(off.needsAttention(day, day.subtract(const Duration(days: 10))), isFalse);
      expect(off.needsAttention(day, old), isTrue);
      expect(off.exported(day).needsAttention(day, old), isFalse);
      expect(off.snoozed(day.add(const Duration(days: 30))).needsAttention(day, old), isFalse);
      expect(on.needsAttention(day, old), isFalse);
      expect(on.failed(BackupFailure.permission).needsAttention(day, old), isTrue);
    });
  });

  group('copias', () {
    late AppDatabase db;
    late FakeTargets targets;
    late DateTime now;
    late AutoBackup auto;
    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      targets = FakeTargets();
      now = day;
      auto = AutoBackup(db, BackupService(db, MemoryPhotoStore()), targets, () => now);
    });
    tearDown(() => db.close());

    test('sin destino o sin datos no se hace', () async {
      expect(await auto.run(force: true), AutoBackupResult.skipped);
      await auto.setTarget((id: 'nube', label: ''), cloud: true);
      expect(await auto.run(force: true), AutoBackupResult.empty);
      expect(targets.writes, 0);
    });

    test('el archivo guardado se puede importar (armado en otro hilo)', () async {
      await addSession(db, day);
      await auto.setTarget((id: 'nube', label: 'Google Drive'), cloud: true);
      expect(await auto.run(), AutoBackupResult.done);
      final parsed = BackupService(db, MemoryPhotoStore()).parseBytes(targets.files['nube']!);
      expect(parsed.summary.sessions, 1);
      // Ya no toca hasta la semana siguiente.
      expect(await auto.run(), AutoBackupResult.skipped);
      now = day.add(const Duration(days: 7));
      expect(await auto.run(), AutoBackupResult.done);
      expect(targets.files, hasLength(1));
    });

    test('la copia no lleva el plan de este equipo', () async {
      await addSession(db, day);
      await auto.setTarget((id: 'secreta', label: ''), cloud: true);
      expect(await BackupService(db, MemoryPhotoStore()).exportJson(), isNot(contains('secreta')));
    });

    test('un fallo no borra las copias buenas y queda anotado', () async {
      await addSession(db, day);
      await auto.setTarget((id: 'c', label: ''), cloud: false);
      for (var i = 0; i < 5; i++) {
        now = day.add(Duration(days: 7 * i));
        await auto.run();
      }
      targets.fail = BackupFailure.permission;
      now = day.add(const Duration(days: 35));
      expect(await auto.run(), AutoBackupResult.failed);
      expect(targets.files, hasLength(5));
      var plan = await auto.plan();
      expect(plan.failure, BackupFailure.permission);
      expect(plan.last!.isAtSameMomentAs(day.add(const Duration(days: 28))), isTrue);
      targets.fail = null;
      expect(await auto.run(), AutoBackupResult.done);
      plan = await auto.plan();
      expect(plan.failure, isNull);
      expect(targets.files, hasLength(5));
    });

    test('dos pedidos a la vez hacen una sola copia', () async {
      await addSession(db, day);
      await auto.setTarget((id: 'nube', label: ''), cloud: true);
      targets.hold = Completer();
      final both = Future.wait([auto.run(), auto.run(force: true)]);
      targets.hold!.complete();
      expect(await both, [AutoBackupResult.done, AutoBackupResult.done]);
      expect(targets.writes, 1);
    });

    test('si se cambia de destino mientras guarda, no se mezclan', () async {
      await addSession(db, day);
      await auto.setTarget((id: 'a', label: ''), cloud: false);
      targets.hold = Completer();
      final running = auto.run();
      await pumpEventQueue();
      await auto.setTarget((id: 'b', label: ''), cloud: false);
      targets.hold!.complete();
      await running;
      final plan = await auto.plan();
      expect((plan.target, plan.last, plan.files.length), ('b', null, 0));
      expect(targets.released, ['a']);
    });
  });

  group('carpeta del computador', () {
    late Directory dir;
    const targets = FolderBackupTargets();
    setUp(() => dir = Directory.systemTemp.createTempSync('copias'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('no pisa archivos ajenos ni deja restos', () async {
      final plan = BackupPlan(target: dir.path);
      File(p.join(dir.path, 'copia.zip')).writeAsStringSync('de otro');
      final path = await targets.write(plan, 'copia.zip', Uint8List.fromList([1, 2, 3]));
      expect(p.basename(path), 'copia (2).zip');
      expect(File(path).readAsBytesSync(), [1, 2, 3]);
      expect(File(p.join(dir.path, 'copia.zip')).readAsStringSync(), 'de otro');
      expect(dir.listSync(), hasLength(2));
      await targets.delete(path);
      await targets.delete(path);
      expect(dir.listSync(), hasLength(1));
    });

    test('si la carpeta no está, avisa y no la crea', () async {
      final gone = p.join(dir.path, 'usb');
      await expectLater(
          targets.write(BackupPlan(target: gone), 'a.zip', Uint8List(3)),
          throwsA(isA<BackupTargetException>()
              .having((e) => e.failure, 'motivo', BackupFailure.missing)));
      expect(Directory(gone).existsSync(), isFalse);
    });
  });

  group('pantallas', () {
    testWidgets('activar en Google Drive, cambiar la frecuencia y apagar', (tester) async {
      final targets = FakeTargets();
      final db = await pumpApp(tester, const Size(400, 900),
          clock: FakeClock(), overrides: [backupTargetsProvider.overrideWithValue(targets)]);
      await inApp(tester, () => addSession(db, day));
      Future<BackupPlan> plan() async => BackupPlan.decode(
          (await inApp(tester, () => db.select(db.appSettings).getSingle())).backupJson);

      await tester.tap(find.text('Ajustes').last);
      await tester.pumpAndSettle();
      await tapKeyIn(tester, 'settings.group.backup');
      expect(find.text('Aún no tienes copias'), findsOneWidget);
      // Cancelar en el selector deja todo como estaba.
      targets.cancel = true;
      await tapKeyIn(tester, 'settings.backup.auto');
      await tapKeyIn(tester, 'backup.target.cloud');
      expect((await plan()).enabled, isFalse);
      targets.cancel = false;
      await tapKeyIn(tester, 'settings.backup.auto');
      await tapKeyIn(tester, 'backup.target.cloud');
      expect(targets.files.keys, ['nube']);
      expect(find.textContaining('Última copia: hoy, '), findsOneWidget);
      expect(find.text('Google Drive'), findsOneWidget);
      await tester.tap(find.text('Mes'));
      await tester.pumpAndSettle();
      expect((await plan()).days, 30);
      // Un fallo se explica en la tarjeta.
      targets.fail = BackupFailure.missing;
      await tapKeyIn(tester, 'settings.backup.now');
      expect(find.text('No se pudo guardar la copia'), findsOneWidget);
      expect(find.textContaining('Vuelve a elegir el lugar'), findsOneWidget);
      await tapKeyIn(tester, 'settings.backup.auto');
      expect((await plan()).enabled, isFalse);
      expect(targets.released, ['nube']);
      expect(targets.files, hasLength(1), reason: 'apagarla no borra la copia');
      expect(find.byKey(const Key('settings.backup.now')), findsNothing);
    });

    testWidgets('en computador va directo a la carpeta', (tester) async {
      final targets = FakeTargets(supportsCloud: false);
      final db = await pumpApp(tester, const Size(1200, 900),
          clock: FakeClock(), overrides: [backupTargetsProvider.overrideWithValue(targets)]);
      await inApp(tester, () => addSession(db, day));
      await tester.tap(find.text('Ajustes').last);
      await tester.pumpAndSettle();
      await tapKeyIn(tester, 'settings.group.backup');
      await tapKeyIn(tester, 'settings.backup.auto');
      expect(targets.files.keys.single, 'carpeta/AvanzarFIT_auto_2026-12-21_1800.zip');
      expect(find.textContaining('OneDrive'), findsOneWidget);
    });

    testWidgets('se hace sola al abrir y espera a que termine el entrenamiento', (tester) async {
      final targets = FakeTargets();
      final clock = FakeClock();
      final db = await pumpApp(tester, const Size(400, 900),
          clock: clock, overrides: [backupTargetsProvider.overrideWithValue(targets)]);
      await inApp(tester, () => addSession(db, day.subtract(const Duration(days: 1))));
      final active = await inApp(tester,
          () => db.into(db.sessions).insertReturning(SessionsCompanion.insert(startedAt: day)));
      await inApp(
          tester,
          () => db.updateSettings(AppSettingsCompanion(
              backupJson: Value(const BackupPlan(target: 'nube', cloud: true).encode()))));
      await tester.pump(const Duration(seconds: 10));
      await tester.pump(const Duration(seconds: 1));
      expect(targets.writes, 0);
      await inApp(
          tester,
          () => (db.update(db.sessions)..where((s) => s.id.equals(active.id)))
              .write(SessionsCompanion(endedAt: Value(day.add(const Duration(hours: 1))))));
      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();
      expect(targets.writes, 1);
      // Al volver a la app una semana después, otra; un fallo no insiste.
      targets.fail = BackupFailure.io;
      clock.advance(const Duration(days: 7));
      for (var i = 0; i < 3; i++) {
        for (final s in [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]) {
          tester.binding.handleAppLifecycleStateChanged(s);
        }
        await tester.pump(const Duration(seconds: 7));
        await tester.pumpAndSettle();
      }
      expect(targets.writes, 2);
      await tester.dragUntilVisible(
          find.byKey(const Key('home.backup')), find.byType(ListView).first, const Offset(0, -200));
      expect(find.text('No se pudo guardar la copia'), findsOneWidget);
    });

    testWidgets('un entrenamiento olvidado no detiene las copias', (tester) async {
      final targets = FakeTargets();
      final db = await pumpApp(tester, const Size(400, 900),
          clock: FakeClock(), overrides: [backupTargetsProvider.overrideWithValue(targets)]);
      await inApp(
          tester,
          () => db.into(db.sessions).insert(
              SessionsCompanion.insert(startedAt: day.subtract(const Duration(days: 2)))));
      await inApp(
          tester,
          () => db.updateSettings(AppSettingsCompanion(
              backupJson: Value(const BackupPlan(target: 'nube', cloud: true).encode()))));
      await tester.pump(const Duration(seconds: 7));
      await tester.pump(const Duration(seconds: 1));
      expect(targets.writes, 1);
    });

    testWidgets('Inicio recuerda la copia y «Ahora no» lo calla', (tester) async {
      final db = await pumpApp(tester, const Size(400, 1600),
          clock: FakeClock(), overrides: [backupTargetsProvider.overrideWithValue(FakeTargets())]);
      expect(find.byKey(const Key('home.backup')), findsNothing);
      await inApp(tester, () => addSession(db, day.subtract(const Duration(days: 31))));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home.backup')), findsOneWidget);
      await tapKeyIn(tester, 'home.backup.open');
      expect(find.byKey(const Key('settings.backup.auto')), findsOneWidget);
      // Exportar a mano también cuenta como copia.
      await tapKeyIn(tester, 'settings.backup.export');
      expect(find.textContaining('Última copia: hoy, '), findsOneWidget);
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home.backup')), findsNothing);
      await inApp(tester, () => db.updateSettings(const AppSettingsCompanion(backupJson: Value(null))));
      await tester.pumpAndSettle();
      await tapKeyIn(tester, 'home.backup.later');
      expect(find.byKey(const Key('home.backup')), findsNothing);
    });

    for (final size in [const Size(320, 640), const Size(1200, 800)]) {
      for (final lang in ['es', 'en']) {
        testWidgets('sin desbordes con letra grande: $size $lang', (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = 1.6;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final targets = FakeTargets()..fail = BackupFailure.permission;
          final db = await pumpApp(tester, size,
              clock: FakeClock(), overrides: [backupTargetsProvider.overrideWithValue(targets)]);
          await inApp(tester, () => addSession(db, day.subtract(const Duration(days: 31))));
          await inApp(tester, () => db.updateSettings(AppSettingsCompanion(language: Value(lang))));
          await tester.pumpAndSettle();
          await tapKeyIn(tester, 'home.backup.open');
          await tapKeyIn(tester, 'settings.backup.auto');
          await tapKeyIn(tester, 'backup.target.folder');
          await tapKeyIn(tester, 'settings.backup.now');
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  test('Android: los motivos del sistema llegan con su nombre', () {
    // Los mismos códigos que usa BackupTargets.kt.
    final kotlin = File('android/app/src/main/kotlin/com/jlavanzarfit/app/BackupTargets.kt').readAsStringSync();
    for (final f in BackupFailure.values) {
      expect(kotlin, contains('"${f.name}"'));
    }
  });
}
