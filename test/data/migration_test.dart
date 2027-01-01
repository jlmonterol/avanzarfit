import 'dart:io';

import 'package:avanzarfit/data/db/database.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Base en memoria que arranca con el esquema v1 (etapa 1) y datos de
/// ejemplo, para que drift la migre al abrirla.
AppDatabase openV1Database() => AppDatabase(NativeDatabase.memory(setup: (raw) {
      raw.execute(File('test/fixtures/schema_v1.sql').readAsStringSync());
      raw.execute("INSERT INTO app_settings (id, theme_mode, weight_unit, distance_unit) "
          "VALUES (1, 'system', 'kg', 'km')");
      raw.execute("INSERT INTO routines (id, name, archived, created_at, updated_at) "
          "VALUES ('r1', 'Empuje A', 0, '2026-12-19T00:00:00.000Z', '2026-12-19T00:00:00.000Z')");
      raw.execute("INSERT INTO routine_weekdays (routine_id, weekday) VALUES ('r1', 1), ('r1', 4)");
      raw.execute('PRAGMA user_version = 1');
    }));

void main() {
  test('migrar de v1 a la última versión conserva rutinas y días, y agrega lo nuevo', () async {
    final db = openV1Database();
    addTearDown(db.close);

    final routines = await db.select(db.routines).get();
    expect(routines.single.name, 'Empuje A');
    expect(routines.single.splitId, isNull);
    final days = await db.select(db.routineWeekdays).get();
    expect(days.map((d) => d.weekday).toSet(), {1, 4});

    // La tabla y las columnas nuevas funcionan.
    final split = await db
        .into(db.splits)
        .insertReturning(SplitsCompanion.insert(name: 'PPL', type: SplitType.ppl));
    await (db.update(db.routines)..where((t) => t.id.equals('r1')))
        .write(RoutinesCompanion(splitId: Value(split.id), splitPosition: const Value(0)));
    expect((await db.select(db.routines).getSingle()).splitId, split.id);

    // v4: variante de división y otros nombres de ejercicios.
    await (db.update(db.splits)..where((t) => t.id.equals(split.id)))
        .write(const SplitsCompanion(variant: Value('ul2')));
    expect((await db.select(db.splits).getSingle()).variant, 'ul2');

    // v3: foto de perfil y fotos de progreso.
    await db.into(db.profiles).insert(const ProfilesCompanion(photo: Value('a.jpg')));
    expect((await db.select(db.profiles).getSingle()).photo, 'a.jpg');
    await db.into(db.progressPhotos).insert(
        ProgressPhotosCompanion.insert(date: DateTime.utc(2026, 12, 1), front: const Value('b.jpg')));
    expect((await db.select(db.progressPhotos).getSingle()).front, 'b.jpg');

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.single, db.schemaVersion);
  });

  test('migrar de v3 agrega la variante, los otros nombres, el sexo y la calculadora', () async {
    final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
      raw.execute(File('test/fixtures/schema_v1.sql').readAsStringSync());
      raw.execute("INSERT INTO app_settings (id, theme_mode, weight_unit, distance_unit) "
          "VALUES (1, 'system', 'kg', 'km')");
      // Lo que agregaron v2 y v3, tal como quedó en esas versiones.
      raw.execute('CREATE TABLE "splits" ("id" TEXT NOT NULL, "created_at" TEXT NOT NULL, '
          '"updated_at" TEXT NOT NULL, "name" TEXT NOT NULL, "type" TEXT NOT NULL, "notes" TEXT NULL, '
          '"is_active" INTEGER NOT NULL DEFAULT 0, "archived" INTEGER NOT NULL DEFAULT 0, PRIMARY KEY ("id"))');
      raw.execute('ALTER TABLE routines ADD COLUMN split_id TEXT NULL REFERENCES splits (id) ON DELETE SET NULL');
      raw.execute('ALTER TABLE routines ADD COLUMN split_position INTEGER NULL');
      raw.execute('ALTER TABLE profiles ADD COLUMN photo TEXT NULL');
      raw.execute('CREATE TABLE "progress_photos" ("id" TEXT NOT NULL, "created_at" TEXT NOT NULL, '
          '"updated_at" TEXT NOT NULL, "date" TEXT NOT NULL, "front" TEXT NULL, "side" TEXT NULL, '
          '"notes" TEXT NOT NULL DEFAULT \'\', PRIMARY KEY ("id"))');
      raw.execute("INSERT INTO splits (id, created_at, updated_at, name, type) VALUES "
          "('s1', '2026-12-19T00:00:00.000Z', '2026-12-19T00:00:00.000Z', 'TP', 'upperLower')");
      raw.execute("INSERT INTO exercises (id, created_at, updated_at, name, discipline, measure_type) VALUES "
          "('e1', '2026-12-19T00:00:00.000Z', '2026-12-19T00:00:00.000Z', 'Remo raro', 'gym', 'weightReps')");
      raw.execute('PRAGMA user_version = 3');
    }));
    addTearDown(db.close);

    final split = await db.select(db.splits).getSingle();
    expect(split.name, 'TP');
    expect(split.variant, isNull);
    final exercise = await db.select(db.exercises).getSingle();
    expect(exercise.aliases, '');
    await (db.update(db.exercises)..where((t) => t.id.equals('e1')))
        .write(const ExercisesCompanion(aliases: Value('Remo extraño')));
    expect((await db.select(db.exercises).getSingle()).aliases, 'Remo extraño');
    // v5: sexo en el perfil y datos de la calculadora en los ajustes.
    await db.into(db.profiles).insert(ProfilesCompanion.insert(sex: const Value(Sex.female)));
    expect((await db.select(db.profiles).getSingle()).sex, Sex.female);
    await db.updateSettings(const AppSettingsCompanion(energyJson: Value('{"age":30}')));
    expect((await db.select(db.appSettings).getSingle()).energyJson, '{"age":30}');
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    // v6: rango de series por semana, 12 a 20 por defecto.
    final settings = await db.select(db.appSettings).getSingle();
    expect((settings.weeklySetsMin, settings.weeklySetsMax), (12, 20));
    // v7: planes y series del método Bilbo.
    expect(await db.select(db.bilboPlans).get(), isEmpty);
    expect(await db.select(db.bilboEntries).get(), isEmpty);
    // v8: series al fallo.
    final cols = await db.customSelect('PRAGMA table_info(workout_sets)').get();
    expect(cols.map((c) => c.data['name']), contains('is_failure'));
    // v9: natación.
    final swim = await db.customSelect('PRAGMA table_info(swim_sets)').get();
    expect(swim.map((c) => c.data['name']), containsAll(['block', 'reps', 'distance_m', 'send_off_s', 'time_s']));
    final items = await db.customSelect('PRAGMA table_info(routine_items)').get();
    expect(items.map((c) => c.data['name']), contains('swim_block'));
    // v10: composición corporal.
    final body = await db.customSelect('PRAGMA table_info(body_weight_entries)').get();
    expect(body.map((c) => c.data['name']),
        containsAll(['muscle_mass_kg', 'body_fat_pct', 'skeletal_mass_kg']));
    // v11: unidad de peso por ejercicio.
    final ex = await db.customSelect('PRAGMA table_info(exercises)').get();
    expect(ex.map((c) => c.data['name']), contains('weight_unit'));
    // v12: plato de la calculadora nutricional.
    final st = await db.customSelect('PRAGMA table_info(app_settings)').get();
    expect(st.map((c) => c.data['name']), contains('nutrition_json'));
    // v13: descanso automático por ejercicio y días de descanso.
    final se = await db.customSelect('PRAGMA table_info(session_exercises)').get();
    expect(se.map((c) => c.data['name']), contains('rest_s'));
    expect(st.map((c) => c.data['name']), contains('rest_weekdays'));
    // v14: tramos sin tiempo, hora de la serie, platos guardados, informe.
    final cs = await db.customSelect('PRAGMA table_info(cardio_segments)').get();
    expect(cs.firstWhere((c) => c.data['name'] == 'duration_s').data['notnull'], 0);
    final ws = await db.customSelect('PRAGMA table_info(workout_sets)').get();
    expect(ws.map((c) => c.data['name']), contains('completed_at'));
    final st2 = await db.customSelect('PRAGMA table_info(app_settings)').get();
    expect(st2.map((c) => c.data['name']), contains('report_options_json'));
    final sp = await db.customSelect('PRAGMA table_info(saved_plates)').get();
    expect(sp.map((c) => c.data['name']), containsAll(['name', 'meal', 'items_json']));
    // v15: quien ya usaba la app no ve la guía de la primera vez.
    expect(settings.welcomeDone, isTrue);
    // v16: esfuerzo por serie y sugerencia de progresión.
    expect((settings.rirEnabled, settings.progressionHints), (false, true));
    expect(ws.map((c) => c.data['name']), contains('rir'));
    expect((await db.select(db.exercises).getSingle()).progressionStepKg, isNull);
    // v17: superseries en el entrenamiento.
    expect(se.map((c) => c.data['name']), contains('superset_group'));
    // v18: medidas corporales.
    expect(await db.select(db.bodyMeasurements).get(), isEmpty);
    // v19: metas.
    expect(await db.select(db.userGoals).get(), isEmpty);
    // v20: colores de los temporizadores.
    expect(settings.timerColors, 'classic');
    // v21: voz en los temporizadores.
    expect(settings.timerVoice, isTrue);
    // v22: categoría de ejercicios con bandas.
    expect(version.data.values.single, 27);
    // v23: tema de colores; quien actualiza sigue con el verde.
    expect(settings.appColor, 'green');
    expect(settings.celebrations, isTrue);
    expect(await db.select(db.seenAchievements).get(), isEmpty);
    expect(await db.select(db.weekPlans).get(), isEmpty);
    // v24: registro de comida.
    expect(await db.select(db.customFoods).get(), isEmpty);
    expect(await db.select(db.foodEntries).get(), isEmpty);
    expect((settings.foodSummaryView, settings.foodOnHome), (false, true));
    // v25: copia automática, apagada.
    expect(settings.backupJson, isNull);
    // v26: recordatorio, apagado.
    expect(settings.reminderJson, isNull);
    // v27: quien viene de antes conserva lo que veía en Inicio.
    expect(settings.homeParts, 'goals,last,tip');
  });
}
