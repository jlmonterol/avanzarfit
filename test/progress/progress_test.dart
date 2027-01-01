import 'dart:io';

import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/data/seed/catalog_seed.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/progress/data/progress_repository.dart';
import 'package:avanzarfit/features/progress/domain/progress_math.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Epley: 100 kg × 10 ≈ 133,3; una repetición es el mismo peso', () {
    expect(epley1rm(100, 10), closeTo(133.33, 0.01));
    expect(epley1rm(100, 1), 100);
    expect(epley1rm(0, 10), 0);
  });

  group('comparaciones', () {
    final today = DateTime(2026, 12, 21);
    final dates = [
      DateTime(2025, 12, 1), // antes de 1 año
      DateTime(2026, 6, 20), // ≤ 6 meses (21 jun)
      DateTime(2026, 11, 21), // = 1 mes exacto
      DateTime(2026, 12, 6), // = 15 días
      DateTime(2026, 12, 14, 19), // = 1 semana, de tarde
      DateTime(2026, 12, 20), // última
    ];

    test('toma la sesión más reciente en o antes de cada fecha, sin la última', () {
      final c = comparisons(dates, (d) => d, today);
      expect({for (final x in c) x.period: x.reference}, {
        ComparePeriod.week: DateTime(2026, 12, 14, 19),
        ComparePeriod.fortnight: DateTime(2026, 12, 6),
        ComparePeriod.month: DateTime(2026, 11, 21),
        ComparePeriod.quarter: DateTime(2026, 6, 20),
        ComparePeriod.half: DateTime(2026, 6, 20),
        ComparePeriod.year: DateTime(2025, 12, 1),
      });
    });

    test('sin sesiones anteriores no hay referencia', () {
      final c = comparisons([DateTime(2026, 12, 20)], (d) => d, today);
      expect(c.every((x) => x.reference == null), isTrue);
    });

    test('cambio porcentual', () {
      expect(percentChange(100, 110), closeTo(10, 1e-9));
      expect(percentChange(0, 5), isNull);
    });
  });

  group('historial por ejercicio', () {
    late AppDatabase db;
    late SessionRepository sessions;
    late ProgressRepository progress;
    late ProfileRepository profiles;
    late Map<String, String> ids;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      await applySeed(db, SeedCatalog.parse(File(SeedCatalog.assetPath).readAsStringSync()));
      profiles = ProfileRepository(db);
      sessions = SessionRepository(db, profiles);
      progress = ProgressRepository(db);
      ids = {for (final e in await db.select(db.exercises).get()) e.builtinKey!: e.id};
    });
    tearDown(() => db.close());

    /// Registra una sesión pasada con series (peso, reps) de un ejercicio.
    Future<void> log(DateTime date, String key, List<(double?, int)> sets,
        {bool warmupFirst = false}) async {
      final id = await sessions.startSession(startedAt: date, finished: true);
      await sessions.addExercise(id, ids[key]!);
      var d = (await sessions.getSession(id))!;
      final entry = d.exercises.last;
      // La sesión se prellena con las series de la vez anterior: dejar
      // exactamente las que se registran.
      for (var i = entry.sets.length; i < sets.length; i++) {
        await sessions.addSet(entry.id);
      }
      for (final extra in entry.sets.skip(sets.length)) {
        await sessions.deleteSet(extra.id);
      }
      d = (await sessions.getSession(id))!;
      final rows = d.exercises.last.sets;
      for (final r in rows) {
        await sessions.setWarmup(r.id, false);
      }
      for (var i = 0; i < sets.length; i++) {
        await sessions.setWeight(rows[i].id, sets[i].$1, propagate: false);
        await sessions.setReps(rows[i].id, sets[i].$2);
      }
      if (warmupFirst) await sessions.setWarmup(rows.first.id, true);
    }

    test('estadísticas por sesión, sin calentamiento, y récords', () async {
      await log(DateTime(2026, 11, 1, 18), 'gym_bench_press', [(40, 10), (80, 8), (80, 6)],
          warmupFirst: true);
      await log(DateTime(2026, 12, 1, 18), 'gym_bench_press', [(85, 5), (80, 9)]);
      final h = await progress.exerciseHistory(ids['gym_bench_press']!);
      expect(h, hasLength(2));
      expect(h.first.sets, 2, reason: 'el calentamiento no cuenta');
      expect(h.first.maxWeightKg, 80);
      expect(h.first.volumeKg, 80 * 8 + 80 * 6);
      expect(h.first.best1rmKg, closeTo(epley1rm(80, 8), 1e-9));
      expect(h.last.maxReps, 9);

      final r = records(h, metricsFor(MeasureType.weightReps));
      expect(r[ProgressMetric.weight]!.value, 85);
      expect(r[ProgressMetric.weight]!.stat.date, h.last.date);
      expect(r[ProgressMetric.reps]!.value, 9);
      expect(r[ProgressMetric.volume]!.value, 85 * 5 + 80 * 9);
      expect(r[ProgressMetric.oneRm]!.value, closeTo(epley1rm(80, 9), 1e-9));

      final list = await progress.exercisesWithHistory();
      expect(list.single.exercise.builtinKey, 'gym_bench_press');
      expect(list.single.sessionCount, 2);
    });

    test('calistenia: el 1RM y el volumen suman el peso corporal', () async {
      await profiles.addBodyWeight(DateTime(2026, 1, 1), 70);
      await log(DateTime(2026, 12, 1, 18), 'cal_pull_up', [(10, 5), (null, 10)]);
      final h = await progress.exerciseHistory(ids['cal_pull_up']!);
      expect(h.single.maxWeightKg, 10);
      expect(h.single.volumeKg, 80 * 5 + 70 * 10);
      expect(h.single.best1rmKg, closeTo(epley1rm(70, 10), 1e-9));
    });

    test('running: distancia y ritmo por kilómetro', () async {
      final id = await sessions.startSession(startedAt: DateTime(2026, 12, 2, 6), finished: true);
      await sessions.addExercise(id, ids['run_outdoor']!);
      final entry = (await sessions.getSession(id))!.exercises.single;
      await sessions.addSegment(entry.id, distanceM: 5000, durationS: 1500);
      final h = await progress.exerciseHistory(ids['run_outdoor']!);
      expect(h.single.distanceM, 5000);
      expect(h.single.paceSPerKm, 300);
      final r = records(h, metricsFor(MeasureType.distanceTime));
      expect(r[ProgressMetric.pace]!.value, 300);
    });

    test('las sesiones en curso no cuentan', () async {
      final id = await sessions.startSession();
      await sessions.addExercise(id, ids['cal_push_up']!);
      expect(await progress.exercisesWithHistory(), isEmpty);
    });
  });
}
