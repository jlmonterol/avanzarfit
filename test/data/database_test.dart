import 'package:avanzarfit/data/db/database.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  test('al crear la base existe una fila de ajustes con valores por defecto',
      () async {
    final settings = await db.watchSettings().first;
    expect(settings.language, isNull);
    expect(settings.themeMode, AppThemeMode.system);
    expect(settings.weightUnit, WeightUnit.kg);
    expect(settings.distanceUnit, DistanceUnit.km);
  });

  test('los ajustes se actualizan y se emiten', () async {
    await db.updateSettings(const AppSettingsCompanion(
      language: Value('en'),
      weightUnit: Value(WeightUnit.lb),
    ));
    final settings = await db.watchSettings().first;
    expect(settings.language, 'en');
    expect(settings.weightUnit, WeightUnit.lb);
  });

  test('los registros reciben UUID y fechas automáticamente', () async {
    final ex = await db.into(db.exercises).insertReturning(
          ExercisesCompanion.insert(
            name: 'Dominadas',
            discipline: Discipline.calisthenics,
            measureType: MeasureType.bodyweightReps,
          ),
        );
    expect(ex.id, hasLength(36));
    expect(ex.createdAt.isUtc, isTrue);
    expect(ex.archived, isFalse);
  });

  test('las disciplinas del perfil se guardan y leen como conjunto', () async {
    final p = await db.into(db.profiles).insertReturning(
          ProfilesCompanion.insert(
            firstName: const Value('Ana'),
            disciplines: const Value({Discipline.running, Discipline.gym}),
          ),
        );
    final read = await (db.select(db.profiles)..where((t) => t.id.equals(p.id)))
        .getSingle();
    expect(read.disciplines, {Discipline.gym, Discipline.running});
  });

  test('borrar una sesión borra sus ejercicios y series', () async {
    final ex = await db.into(db.exercises).insertReturning(
          ExercisesCompanion.insert(
            name: 'Press banca',
            discipline: Discipline.gym,
            measureType: MeasureType.weightReps,
          ),
        );
    final session = await db.into(db.sessions).insertReturning(
          SessionsCompanion.insert(startedAt: DateTime.utc(2026, 12, 19)),
        );
    final se = await db.into(db.sessionExercises).insertReturning(
          SessionExercisesCompanion.insert(
            sessionId: session.id,
            exerciseId: ex.id,
            position: 0,
          ),
        );
    await db.into(db.workoutSets).insert(WorkoutSetsCompanion.insert(
          sessionExerciseId: se.id,
          position: 0,
          reps: const Value(8),
          weightKg: const Value(60),
        ));

    await (db.delete(db.sessions)..where((t) => t.id.equals(session.id))).go();

    expect(await db.select(db.sessionExercises).get(), isEmpty);
    expect(await db.select(db.workoutSets).get(), isEmpty);
    // El ejercicio del catálogo se conserva.
    expect(await db.select(db.exercises).get(), hasLength(1));
  });

  test('no se puede borrar un ejercicio usado en el historial', () async {
    final ex = await db.into(db.exercises).insertReturning(
          ExercisesCompanion.insert(
            name: 'Sentadilla',
            discipline: Discipline.gym,
            measureType: MeasureType.weightReps,
          ),
        );
    final session = await db.into(db.sessions).insertReturning(
          SessionsCompanion.insert(startedAt: DateTime.utc(2026, 12, 19)),
        );
    await db.into(db.sessionExercises).insert(SessionExercisesCompanion.insert(
          sessionId: session.id,
          exerciseId: ex.id,
          position: 0,
        ));

    expect(
      () => (db.delete(db.exercises)..where((t) => t.id.equals(ex.id))).go(),
      throwsA(isA<SqliteException>()),
    );
  });

  test('el día de la semana del plan debe estar entre 1 y 7', () async {
    final r = await db
        .into(db.routines)
        .insertReturning(RoutinesCompanion.insert(name: 'Empuje A'));
    await db.into(db.routineWeekdays).insert(
        RoutineWeekdaysCompanion.insert(routineId: r.id, weekday: 1));
    expect(
      () => db.into(db.routineWeekdays).insert(
          RoutineWeekdaysCompanion.insert(routineId: r.id, weekday: 8)),
      throwsA(isA<SqliteException>()),
    );
  });
}
