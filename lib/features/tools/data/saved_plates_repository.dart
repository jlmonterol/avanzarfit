import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../data/db/tables.dart' show nowUtc;

/// Platos guardados de la calculadora nutricional.
class SavedPlatesRepository {
  SavedPlatesRepository(this._db);
  final AppDatabase _db;

  /// Por tiempo de comida (en el orden del día) y nombre.
  Stream<List<SavedPlate>> watchAll() => (_db.select(_db.savedPlates)
        ..orderBy([(t) => OrderingTerm.asc(t.name.collate(Collate.noCase))]))
      .watch()
      .map((l) => l..sort((a, b) => a.meal.index.compareTo(b.meal.index)));

  /// Guarda un plato nuevo; si ya hay uno con ese nombre y tiempo de comida,
  /// lo reemplaza.
  Future<void> save({required String name, required MealTime meal, required String itemsJson}) async {
    final existing = await (_db.select(_db.savedPlates)
          ..where((t) => t.name.equals(name.trim()) & t.meal.equalsValue(meal)))
        .getSingleOrNull();
    if (existing != null) {
      await (_db.update(_db.savedPlates)..where((t) => t.id.equals(existing.id)))
          .write(SavedPlatesCompanion(itemsJson: Value(itemsJson), updatedAt: Value(nowUtc())));
      return;
    }
    await _db.into(_db.savedPlates).insert(
          SavedPlatesCompanion.insert(name: name.trim(), meal: meal, itemsJson: itemsJson),
        );
  }

  Future<void> delete(String id) => (_db.delete(_db.savedPlates)..where((t) => t.id.equals(id))).go();
}

final savedPlatesRepositoryProvider = Provider((ref) => SavedPlatesRepository(ref.watch(databaseProvider)));

final savedPlatesProvider =
    StreamProvider<List<SavedPlate>>((ref) => ref.watch(savedPlatesRepositoryProvider).watchAll());
