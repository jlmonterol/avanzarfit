import 'dart:io';

import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/data/seed/catalog_seed.dart';
import 'package:avanzarfit/features/catalog/data/catalog_repository.dart';
import 'package:avanzarfit/features/catalog/domain/exercise_search.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SeedCatalog seed;
  setUpAll(() => seed = SeedCatalog.parse(File(SeedCatalog.assetPath).readAsStringSync()));

  /// Claves de los ejercicios del catálogo que encuentra [query], de la mejor
  /// coincidencia a la peor.
  List<String> search(String query) {
    final tokens = searchTokens(query);
    final rows = [
      for (final e in seed.exercises)
        (e.key, searchScore(tokens, e.names['es']!, [...e.names.values, ...e.aliases])),
    ].where((r) => r.$2 > 0).toList()
      ..sort((a, b) => b.$2.compareTo(a.$2));
    return [for (final r in rows) r.$1];
  }

  group('normalizar', () {
    test('sin tildes, mayúsculas ni signos', () {
      expect(normalizeSearch('  Peso Muerto RUMANO  '), 'peso muerto rumano');
      expect(normalizeSearch('Fondos en paralelas (Dips)'), 'fondos en paralelas dips');
      expect(normalizeSearch('Elevación de talones'), 'elevacion de talones');
      expect(normalizeSearch('Push-up'), 'push up');
      expect(searchTokens('press de banca'), ['press', 'banca']);
    });
  });

  group('buscar en el catálogo', () {
    test('las palabras en cualquier orden y con otros nombres', () {
      expect(search('Press de Banca inclinado'), contains('gym_incline_bench_press'));
      expect(search('press banca inclinado').take(5), contains('gym_incline_bench_press'));
      expect(search('inclinado banca'), contains('gym_db_incline_press'));
    });

    test('los nombres alternativos encuentran el ejercicio', () {
      expect(search('dips'), contains('cal_dip'));
      expect(search('Fondos en barras paralelas').first, 'cal_dip');
      expect(search('fondos'), containsAll(['cal_dip', 'cal_bench_dip', 'cal_ring_dip']));
      expect(search('lagartijas').first, 'cal_push_up');
      expect(search('estocadas'), contains('cal_lunge'));
      expect(search('rdl'), contains('gym_romanian_deadlift'));
      expect(search('press militar'), contains('gym_overhead_press'));
    });

    test('el nombre en inglés también sirve', () {
      expect(search('pull-up'), contains('cal_pull_up'));
      expect(search('squat'), contains('gym_back_squat'));
    });

    test('el nombre principal exacto va primero', () {
      expect(search('Peso muerto').first, 'gym_deadlift');
      expect(search('sentadilla búlgara').first, 'cal_bulgarian_split_squat');
    });

    test('sin coincidencias no devuelve nada', () {
      expect(search('xyz123'), isEmpty);
    });
  });

  group('catálogo ampliado', () {
    test('tiene entre 500 y 600 ejercicios y nombres únicos', () {
      expect(seed.exercises.length, inInclusiveRange(500, 600));
      final names = seed.exercises.map((e) => e.names['es']!.toLowerCase()).toList();
      expect(names.toSet().length, names.length, reason: 'nombres repetidos');
    });

    test('variantes que faltaban ahora existen', () {
      final keys = seed.exercises.map((e) => e.key).toSet();
      expect(keys, containsAll([
        'gym_smith_incline_press',
        'gym_incline_db_fly',
        'gym_sumo_deadlift',
        'gym_rope_pushdown',
        'cal_band_pull_up',
        'cal_copenhagen_plank',
        'run_intervals',
        'bike_spinning',
      ]));
      expect(seed.exercises.any((e) => e.names['es']!.toLowerCase().contains('maleta')), isFalse);
      expect(search('paseo del granjero'), containsAll(['gym_farmers_walk', 'gym_suitcase_carry']));
    });

    test('una base con el catálogo anterior recibe solo los nuevos', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final old = SeedCatalog(
        version: 1,
        muscleGroups: seed.muscleGroups,
        exercises: seed.exercises.take(150).toList(),
      );
      await applySeed(db, old);
      final pushUp = await (db.select(db.exercises)..where((t) => t.builtinKey.equals('cal_push_up')))
          .getSingle();
      await applySeed(db, seed);
      expect(await db.select(db.exercises).get(), hasLength(seed.exercises.length));
      final again = await (db.select(db.exercises)..where((t) => t.builtinKey.equals('cal_push_up')))
          .getSingle();
      expect(again.id, pushUp.id, reason: 'los existentes conservan su id');
    });
  });

  group('ejercicios propios', () {
    test('se guardan sus otros nombres y se buscan por ellos', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = CatalogRepository(db);
      final id = await repo.saveExercise(
        name: 'Remo con toalla',
        discipline: Discipline.calisthenics,
        measureType: MeasureType.bodyweightReps,
        usesBodyweight: true,
        aliases: [' Remo puerta ', 'Door row', ''],
      );
      final e = (await repo.getExercise(id))!.exercise;
      expect(e.aliases, 'Remo puerta, Door row');
      final names = seed.names.searchNames(e);
      expect(searchScore(searchTokens('door row'), e.name, names), greaterThan(0));
      expect(searchScore(searchTokens('puerta'), e.name, names), greaterThan(0));
      expect(searchScore(searchTokens('anillas'), e.name, names), 0);
    });
  });
}
