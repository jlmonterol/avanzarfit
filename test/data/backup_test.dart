import 'dart:convert';
import 'dart:io';

import 'package:avanzarfit/core/photos/photo_store.dart';
import 'package:avanzarfit/data/backup/backup_service.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/data/seed/catalog_seed.dart';
import 'package:avanzarfit/features/catalog/data/catalog_repository.dart';
import 'package:avanzarfit/features/profile/data/photo_repository.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/routines/data/routine_share.dart';
import 'package:avanzarfit/features/routines/data/split_repository.dart';
import 'package:avanzarfit/features/timer/data/timer_repository.dart';
import 'package:avanzarfit/features/timer/domain/timer_config.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:avanzarfit/features/tools/data/bilbo_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Un equipo: base de datos con el catálogo (ids distintos en cada uno).
class Device {
  Device._(this.db);
  final AppDatabase db;
  late final profiles = ProfileRepository(db);
  late final sessions = SessionRepository(db, profiles);
  late final routines = RoutineRepository(db);
  late final splits = SplitRepository(db);
  late final catalog = CatalogRepository(db);
  final photos = MemoryPhotoStore();
  late final backup = BackupService(db, photos);
  late final photoRepo = PhotoRepository(db, photos);
  late final share = RoutineShareService(db);

  static Future<Device> create() async {
    final d = Device._(AppDatabase(NativeDatabase.memory()));
    await applySeed(d.db, SeedCatalog.parse(File(SeedCatalog.assetPath).readAsStringSync()));
    return d;
  }

  Future<String> id(String key) async => (await (db.select(db.exercises)
            ..where((t) => t.builtinKey.equals(key)))
          .getSingle())
      .id;

  Future<int> count(String table) async =>
      (await db.customSelect('SELECT COUNT(*) AS n FROM $table').getSingle()).read<int>('n');

  /// Sesión terminada con una serie de [key].
  Future<String> logSession(DateTime at, String key, double kg, int reps) async {
    final s = await sessions.startSession(startedAt: at, finished: true);
    await sessions.addExercise(s, await id(key));
    final set = (await sessions.getSession(s))!.exercises.single.sets.first;
    await sessions.setWeight(set.id, kg, propagate: false);
    await sessions.setReps(set.id, reps);
    return s;
  }
}

void main() {
  late Device a, b;
  setUp(() async {
    a = await Device.create();
    b = await Device.create();
  });
  tearDown(() async {
    await a.db.close();
    await b.db.close();
  });

  Future<void> fillA() async {
    await a.profiles.saveProfile(
        firstName: 'Ana', lastName: 'Ruiz', birthDate: DateTime(1990, 5, 3), disciplines: {Discipline.gym});
    await a.profiles.addBodyWeight(DateTime(2026, 12, 1), 70.5);
    final custom = await a.catalog.saveExercise(
        name: 'Remo con toalla', discipline: Discipline.calisthenics,
        measureType: MeasureType.bodyweightReps, usesBodyweight: true);
    final r = await a.routines.saveRoutine(name: 'Torso A', items: [
      RoutineItemDraft(exerciseId: await a.id('gym_bench_press'), targetSets: 3, targetRepsMin: 8),
      RoutineItemDraft(exerciseId: custom, targetSets: 4),
    ]);
    final split = await a.splits.saveSplit(name: 'TP', type: SplitType.upperLower, routineIds: [r]);
    await a.splits.setActive(split);
    await a.routines.setScheduledRoutine(2, r);
    await a.logSession(DateTime.utc(2026, 12, 2, 23), 'gym_bench_press', 80, 8);
    await TimerRepository(a.db, a.profiles).savePreset(
      name: 'Mi Tabata',
      config: TimerConfig.defaults(TimerMethodology.tabata).copyWith(
          exercises: [TimerExercise(exerciseId: await a.id('cal_push_up'), reps: 10)]),
    );
  }

  test('exportar y reemplazar en otro equipo deja los mismos datos', () async {
    await fillA();
    await b.logSession(DateTime.utc(2026, 1, 1), 'cal_pull_up', 0, 5);
    final json = await a.backup.exportJson();
    final parsed = b.backup.parse(json);
    expect(parsed.summary.sessions, 1);
    expect(parsed.summary.customExercises, 1);
    expect(parsed.summary.bodyWeights, 1);

    await b.backup.import(parsed, ImportMode.replace);
    for (final t in ['profiles', 'exercises', 'routines', 'splits', 'sessions', 'workout_sets',
        'routine_weekdays', 'timer_presets', 'body_weight_entries']) {
      expect(await b.count(t), await a.count(t), reason: t);
    }
    // La sesión propia de B desapareció; la de A está igual.
    final s = (await b.sessions.history()).single;
    expect(s.session.startedAt, DateTime.utc(2026, 12, 2, 23));
    final profile = await b.db.select(b.db.profiles).getSingle();
    expect(profile.firstName, 'Ana');
    expect(profile.disciplines, {Discipline.gym});
    expect(profile.birthDate, DateTime.utc(1990, 5, 3));
    // Los ajustes del equipo no se tocan.
    expect(await b.count('app_settings'), 1);
    // Y exportar de nuevo da el mismo contenido (salvo la fecha).
    Map<String, dynamic> tables(String j) => (jsonDecode(j) as Map<String, dynamic>)['tables'];
    expect(tables(await b.backup.exportJson()), tables(json));
  });

  test('combinar: une historiales, empareja el catálogo y no duplica', () async {
    await fillA();
    await b.profiles.saveProfile(firstName: 'B', lastName: '', disciplines: {});
    await b.logSession(DateTime.utc(2026, 11, 20, 23), 'gym_bench_press', 75, 8);
    final exercisesBefore = await b.count('exercises');

    await b.backup.import(b.backup.parse(await a.backup.exportJson()), ImportMode.merge);

    expect(await b.count('sessions'), 2);
    expect(await b.count('exercises'), exercisesBefore + 1, reason: 'solo el ejercicio propio');
    expect(await b.count('profiles'), 1);
    // El press de banca de A quedó apuntando al press de banca de B.
    final benchB = await b.id('gym_bench_press');
    final rows = await b.db.customSelect('SELECT DISTINCT exercise_id FROM session_exercises').get();
    expect(rows.map((r) => r.read<String>('exercise_id')), [benchB]);
    // Y el ejercicio del temporizador también.
    final preset = await b.db.select(b.db.timerPresets).getSingle();
    expect(preset.configJson, contains(await b.id('cal_push_up')));
    // El perfil de B se guardó después: se conserva.
    expect((await b.db.select(b.db.profiles).getSingle()).firstName, 'B');

    // Combinar otra vez no duplica nada.
    await b.backup.import(b.backup.parse(await a.backup.exportJson()), ImportMode.merge);
    expect(await b.count('sessions'), 2);
    expect(await b.count('workout_sets'), 2);
    expect(await b.count('routines'), 1);
  });

  test('combinar: si el registro existe en ambos lados gana el más reciente', () async {
    await fillA();
    await b.backup.import(b.backup.parse(await a.backup.exportJson()), ImportMode.replace);
    final routineId = (await a.db.select(a.db.routines).getSingle()).id;
    // B cambia el nombre después; A tiene un respaldo viejo.
    await (b.db.update(b.db.routines)..where((t) => t.id.equals(routineId))).write(
        RoutinesCompanion(name: const Value('Torso A (B)'), updatedAt: Value(DateTime.now().toUtc().add(const Duration(minutes: 1)))));
    await b.backup.import(b.backup.parse(await a.backup.exportJson()), ImportMode.merge);
    expect((await b.db.select(b.db.routines).getSingle()).name, 'Torso A (B)');

    // Ahora A cambia el nombre más tarde que B.
    await (a.db.update(a.db.routines)..where((t) => t.id.equals(routineId))).write(
        RoutinesCompanion(name: const Value('Torso A (A)'), updatedAt: Value(DateTime.now().toUtc().add(const Duration(minutes: 2)))));
    await b.backup.import(b.backup.parse(await a.backup.exportJson()), ImportMode.merge);
    expect((await b.db.select(b.db.routines).getSingle()).name, 'Torso A (A)');
  });

  test('archivos no válidos se rechazan sin cambiar nada', () async {
    expect(() => b.backup.parse('hola'),
        throwsA(isA<BackupFormatException>().having((e) => e.reason, 'reason', BackupError.notJson)));
    expect(() => b.backup.parse('{"format":"otra-app"}'),
        throwsA(isA<BackupFormatException>().having((e) => e.reason, 'r', BackupError.wrongFormat)));
    expect(
        () => b.backup.parse(jsonEncode({
              'format': BackupService.format, 'formatVersion': 1, 'schemaVersion': 99, 'tables': {}
            })),
        throwsA(isA<BackupFormatException>().having((e) => e.reason, 'r', BackupError.newerVersion)));

    // Una serie que apunta a un ejercicio de sesión inexistente: se revierte.
    await b.logSession(DateTime.utc(2026, 1, 1), 'cal_pull_up', 0, 5);
    final broken = jsonEncode({
      'format': BackupService.format,
      'formatVersion': 1,
      'schemaVersion': 2,
      'tables': {
        'workout_sets': [
          {'id': 'x', 'session_exercise_id': 'no-existe', 'position': 0,
            'created_at': '2026-01-01T00:00:00.000Z', 'updated_at': '2026-01-01T00:00:00.000Z',
            'is_warmup': 0, 'completed': 1}
        ]
      }
    });
    await expectLater(b.backup.import(b.backup.parse(broken), ImportMode.replace), throwsA(anything));
    expect(await b.count('sessions'), 1, reason: 'la transacción se revirtió');
  });

  group('compartir rutinas', () {
    test('una división completa con un ejercicio propio pasa a otro equipo', () async {
      await fillA();
      final splitId = (await a.db.select(a.db.splits).getSingle()).id;
      final text = await a.share.exportSplit(splitId);
      expect(text, isNot(contains('Ana')), reason: 'no lleva datos personales');

      final preview = await b.share.preview(text);
      expect(preview.splitName, 'TP');
      expect(preview.splitType, SplitType.upperLower);
      expect(preview.routineNames, ['Torso A']);
      expect(preview.newExercises, ['Remo con toalla']);

      expect(await b.share.import(text), 1);
      final split = await b.db.select(b.db.splits).getSingle();
      expect(split.isActive, isFalse);
      final routine = await b.db.select(b.db.routines).getSingle();
      expect(routine.splitId, split.id);
      expect(routine.splitPosition, 0);
      final items = (await b.routines.getRoutine(routine.id))!.items;
      expect(items.first.exerciseId, await b.id('gym_bench_press'));
      expect(items.first.targetRepsMin, 8);
      final remo = await (b.db.select(b.db.exercises)..where((t) => t.name.equals('Remo con toalla'))).getSingle();
      expect(items.last.exerciseId, remo.id);
      expect(remo.usesBodyweight, isTrue);
      expect(await b.count('routine_weekdays'), 0, reason: 'no lleva programación');

      // Importar de nuevo reutiliza el ejercicio propio.
      expect((await b.share.preview(text)).newExercises, isEmpty);
      await b.share.import(text);
      expect(await b.count('routines'), 2);
      expect(await (b.db.select(b.db.exercises)..where((t) => t.name.equals('Remo con toalla'))).get(), hasLength(1));
    });

    test('una rutina sola, y archivos de otro tipo se rechazan', () async {
      await fillA();
      final r = (await a.db.select(a.db.routines).getSingle()).id;
      final text = await a.share.exportRoutine(r);
      expect((await b.share.preview(text)).splitName, isNull);
      await b.share.import(text);
      expect((await b.db.select(b.db.routines).getSingle()).splitId, isNull);

      final backup = await a.backup.exportJson();
      await expectLater(b.share.preview(backup), throwsA(isA<BackupFormatException>()));
      expect(() => b.backup.parse(text), throwsA(isA<BackupFormatException>()));
    });

    test('nombre de archivo', () {
      expect(routineFileName('Pierna Ñandú B!'), 'pierna-nandu-b.avanzarfit.json');
      expect(routineFileName('***'), 'rutina.avanzarfit.json');
    });
  });

  group('fotos', () {
    Uint8List jpeg(int n) => Uint8List.fromList([0xFF, 0xD8, n, n, 0xFF, 0xD9]);

    test('cambiar o quitar fotos borra los archivos que ya no se usan', () async {
      await a.photoRepo.setProfilePhoto(jpeg(1));
      final first = (await a.db.select(a.db.profiles).getSingle()).photo!;
      await a.photoRepo.setProfilePhoto(jpeg(2));
      final second = (await a.db.select(a.db.profiles).getSingle()).photo!;
      expect(a.photos.files.keys, [second]);
      expect(first, isNot(second));

      final id = await a.photoRepo.saveProgressPhoto(
          date: DateTime(2026, 12, 1), front: PhotoChange.set(jpeg(3)), side: PhotoChange.set(jpeg(4)));
      expect(a.photos.files.length, 3);
      await a.photoRepo.saveProgressPhoto(
          id: id, date: DateTime(2026, 12, 1), front: PhotoChange.keep, side: PhotoChange.remove);
      final row = (await a.photoRepo.getProgressPhoto(id))!;
      expect(row.side, isNull);
      expect(a.photos.files.keys, containsAll([second, row.front]));
      expect(a.photos.files.length, 2);

      await a.photoRepo.deleteProgressPhoto(id);
      await a.photoRepo.setProfilePhoto(null);
      expect(a.photos.files, isEmpty);
    });

    test('la copia ZIP lleva las fotos y se restauran al importar', () async {
      await fillA();
      await a.photoRepo.setProfilePhoto(jpeg(1));
      await a.photoRepo.saveProgressPhoto(
          date: DateTime(2026, 12, 1), front: PhotoChange.set(jpeg(2)), side: PhotoChange.keep, notes: 'Inicio');

      final zip = await a.backup.exportZip();
      expect(zip.sublist(0, 2), [0x50, 0x4B]);
      final parsed = b.backup.parseBytes(zip);
      expect(parsed.summary.photos, 2);

      // B tenía su propia foto de progreso: al reemplazar se borra.
      await b.photoRepo.saveProgressPhoto(
          date: DateTime(2026, 11, 1), front: PhotoChange.set(jpeg(9)), side: PhotoChange.keep);
      await b.backup.import(parsed, ImportMode.replace);

      final profile = await b.db.select(b.db.profiles).getSingle();
      expect(profile.firstName, 'Ana');
      expect(b.photos.files[profile.photo!], jpeg(1));
      final progress = await b.db.select(b.db.progressPhotos).getSingle();
      expect(progress.notes, 'Inicio');
      expect(b.photos.files[progress.front!], jpeg(2));
      expect(b.photos.files.length, 2);
    });

    test('combinar conserva las fotos de ambos equipos', () async {
      await a.photoRepo.saveProgressPhoto(
          date: DateTime(2026, 12, 1), front: PhotoChange.set(jpeg(1)), side: PhotoChange.keep);
      await b.photoRepo.saveProgressPhoto(
          date: DateTime(2026, 11, 1), front: PhotoChange.set(jpeg(2)), side: PhotoChange.keep);
      await b.backup.import(b.backup.parseBytes(await a.backup.exportZip()), ImportMode.merge);
      expect(await b.count('progress_photos'), 2);
      expect(b.photos.files.length, 2);
    });

    test('se siguen importando las copias JSON anteriores', () async {
      await fillA();
      final json = await a.backup.exportJson();
      final parsed = b.backup.parseBytes(Uint8List.fromList(utf8.encode(json)));
      expect(parsed.photos, isEmpty);
      await b.backup.import(parsed, ImportMode.merge);
      expect((await b.db.select(b.db.profiles).getSingle()).firstName, 'Ana');
    });

    test('un ZIP sin copia o con nombres peligrosos no se acepta', () async {
      final other = ZipEncoder().encodeBytes(Archive()..add(ArchiveFile.string('hola.txt', 'x')));
      expect(() => b.backup.parseBytes(other),
          throwsA(isA<BackupFormatException>().having((e) => e.reason, 'reason', BackupError.wrongFormat)));

      final json = jsonDecode(await a.backup.exportJson()) as Map<String, dynamic>;
      (json['tables'] as Map)['progress_photos'] = [
        {
          'id': 'p1', 'date': '2026-12-01T00:00:00.000Z', 'front': '../evil.jpg', 'side': null,
          'notes': '', 'created_at': '2026-12-01T00:00:00.000Z', 'updated_at': '2026-12-01T00:00:00.000Z',
        },
      ];
      final zip = ZipEncoder().encodeBytes(Archive()
        ..add(ArchiveFile.string('backup.json', jsonEncode(json)))
        ..add(ArchiveFile.bytes('photos/../evil.jpg', jpeg(1))));
      final parsed = b.backup.parseBytes(zip);
      expect(parsed.photos, isEmpty);
    });
  });

  test('los planes Bilbo viajan en el respaldo con el ejercicio de cada equipo', () async {
    final bilbo = BilboRepository(a.db);
    final plan = await bilbo.createPlan(
        exerciseId: await a.id('gym_bench_press'), startWeightKg: 50, incrementKg: 2.5, minReps: 15);
    await bilbo.addSet(plan, cycle: 1, weightKg: 50, reps: 30, date: DateTime.utc(2026, 12, 1));
    await b.backup.import(b.backup.parse(await a.backup.exportJson()), ImportMode.replace);
    final p = await b.db.select(b.db.bilboPlans).getSingle();
    expect(p.exerciseId, await b.id('gym_bench_press'));
    final e = await b.db.select(b.db.bilboEntries).getSingle();
    expect((e.weightKg, e.reps, e.planId), (50.0, 30, p.id));
  });
}
