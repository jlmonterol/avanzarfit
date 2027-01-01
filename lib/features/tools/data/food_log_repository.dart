import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../data/db/tables.dart' show newId, nowUtc;
import '../domain/food_log.dart';
import '../domain/nutrition.dart';

extension FoodEntryMacros on FoodEntry {
  FoodMacros get macros => FoodMacros(kcal, proteinG, carbsG, fatG);
  double get grams => qty * unitGrams;
}

extension CustomFoodRef on CustomFood {
  FoodMacros get macros => FoodMacros(kcal, proteinG, carbsG, fatG);
  FoodRef get asRef => FoodRef(
      customAsFood(name: name, portionName: portionName, portionGrams: portionGrams, perPortion: macros),
      customId: id);
}

FoodMacros sumEntries(Iterable<FoodEntry> entries) =>
    entries.fold(FoodMacros.zero, (a, e) => a + e.macros);

String _foodKey(FoodEntry e) => e.customFoodId ?? (e.foodId == null ? e.name : '#${e.foodId}');

/// Lo último que se comió, sin repetir alimentos: cada uno con su cantidad más
/// reciente. [latest] viene de la más reciente a la más antigua.
List<FoodEntry> recentFoods(List<FoodEntry> latest, {int limit = 30}) {
  final seen = <String>{};
  return [
    for (final e in latest)
      if (seen.add(_foodKey(e))) e,
  ].take(limit).toList();
}

/// Lo que más se repite (dos veces o más), con su cantidad más reciente.
List<FoodEntry> frequentFoods(List<FoodEntry> latest, {int limit = 4}) {
  final count = <String, int>{};
  for (final e in latest) {
    count.update(_foodKey(e), (n) => n + 1, ifAbsent: () => 1);
  }
  final list = [
    for (final (i, e) in recentFoods(latest, limit: latest.length).indexed)
      if (count[_foodKey(e)]! > 1) (i, e),
  ];
  // Con la misma frecuencia, primero lo más reciente.
  list.sort((a, b) {
    final c = count[_foodKey(b.$2)]!.compareTo(count[_foodKey(a.$2)]!);
    return c != 0 ? c : a.$1.compareTo(b.$1);
  });
  return [for (final (_, e) in list.take(limit)) e];
}

/// Un alimento con su cantidad, listo para anotar.
typedef FoodPortion = ({FoodRef ref, String name, double qty, Measure measure});

/// Registro de comida y alimentos propios.
class FoodLogRepository {
  FoodLogRepository(this._db);
  final AppDatabase _db;

  /// Entradas de [from] a [to] (días incluidos), en el orden en que se anotaron.
  Stream<List<FoodEntry>> watchRange(String from, String to) => (_db.select(_db.foodEntries)
        ..where((t) => t.day.isBetweenValues(from, to))
        ..orderBy([(t) => OrderingTerm.asc(t.day), (t) => OrderingTerm.asc(t.createdAt), (t) => OrderingTerm.asc(t.rowId)]))
      .watch();

  /// Las últimas entradas, de la más reciente a la más antigua.
  Stream<List<FoodEntry>> watchLatest() => (_db.select(_db.foodEntries)
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt), (t) => OrderingTerm.desc(t.rowId)])
        ..limit(400))
      .watch();

  FoodEntriesCompanion _values(FoodPortion p) {
    final m = p.ref.of(p.qty * p.measure.grams);
    return FoodEntriesCompanion(
      name: Value(p.name),
      foodId: Value(p.ref.customId == null && p.ref.food.id > 0 ? p.ref.food.id : null),
      customFoodId: Value(p.ref.customId),
      qty: Value(p.qty),
      measure: Value(p.measure.labelEn),
      unitGrams: Value(p.measure.grams),
      kcal: Value(m.kcal),
      proteinG: Value(m.protein),
      carbsG: Value(m.carbs),
      fatG: Value(m.fat),
    );
  }

  /// Anota [portions] y devuelve sus ids, para poder deshacer.
  Future<List<String>> add(String day, MealTime meal, Iterable<FoodPortion> portions) =>
      _insertAll([for (final p in portions) _values(p)], day, meal);

  /// Copia entradas a otro día y comida, con los mismos valores.
  Future<List<String>> copy(Iterable<FoodEntry> entries, String day, MealTime meal) => _insertAll([
        for (final e in entries)
          FoodEntriesCompanion(
            name: Value(e.name),
            foodId: Value(e.foodId),
            customFoodId: Value(e.customFoodId),
            qty: Value(e.qty),
            measure: Value(e.measure),
            unitGrams: Value(e.unitGrams),
            kcal: Value(e.kcal),
            proteinG: Value(e.proteinG),
            carbsG: Value(e.carbsG),
            fatG: Value(e.fatG),
          ),
      ], day, meal);

  Future<List<String>> _insertAll(List<FoodEntriesCompanion> rows, String day, MealTime meal) =>
      _db.transaction(() async {
        final ids = <String>[];
        for (final r in rows) {
          final id = newId();
          ids.add(id);
          await _db.into(_db.foodEntries).insert(r.copyWith(id: Value(id), day: Value(day), meal: Value(meal)));
        }
        return ids;
      });

  Future<void> update(String id, MealTime meal, FoodPortion p) =>
      (_db.update(_db.foodEntries)..where((t) => t.id.equals(id)))
          .write(_values(p).copyWith(meal: Value(meal), updatedAt: Value(nowUtc())));

  Future<void> delete(Iterable<String> ids) => (_db.delete(_db.foodEntries)..where((t) => t.id.isIn(ids))).go();

  Future<void> restore(FoodEntry e) => _db.into(_db.foodEntries).insertOnConflictUpdate(e);

  Stream<List<CustomFood>> watchCustom() =>
      (_db.select(_db.customFoods)..orderBy([(t) => OrderingTerm.asc(t.name.collate(Collate.noCase))])).watch();

  /// Crea un alimento propio, o corrige el de [id]. Lo ya anotado no cambia.
  Future<CustomFood> saveCustom({
    String? id,
    required String name,
    required String portionName,
    required double portionGrams,
    required FoodMacros perPortion,
  }) async {
    final values = CustomFoodsCompanion(
      name: Value(name.trim()),
      portionName: Value(portionName.trim()),
      portionGrams: Value(portionGrams),
      kcal: Value(perPortion.kcal),
      proteinG: Value(perPortion.protein),
      carbsG: Value(perPortion.carbs),
      fatG: Value(perPortion.fat),
      updatedAt: Value(nowUtc()),
    );
    if (id == null) return _db.into(_db.customFoods).insertReturning(values);
    final rows = await (_db.update(_db.customFoods)..where((t) => t.id.equals(id))).writeReturning(values);
    return rows.single;
  }

  Future<void> deleteCustom(String id) => (_db.delete(_db.customFoods)..where((t) => t.id.equals(id))).go();
}

final foodLogRepositoryProvider = Provider((ref) => FoodLogRepository(ref.watch(databaseProvider)));

/// Entradas entre dos días (`2026-12-25`, `2026-12-31`).
final foodRangeProvider = StreamProvider.autoDispose.family<List<FoodEntry>, (String, String)>(
    (ref, r) => ref.watch(foodLogRepositoryProvider).watchRange(r.$1, r.$2));

final latestFoodsProvider =
    StreamProvider.autoDispose<List<FoodEntry>>((ref) => ref.watch(foodLogRepositoryProvider).watchLatest());
final customFoodsProvider =
    StreamProvider<List<CustomFood>>((ref) => ref.watch(foodLogRepositoryProvider).watchCustom());
