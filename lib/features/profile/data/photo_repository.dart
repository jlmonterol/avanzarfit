
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/photos/photo_store.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../data/db/tables.dart' show nowUtc;
import 'profile_repository.dart' show dateOnly;

/// Foto de perfil y fotos de progreso. Los archivos viven en [PhotoStore];
/// la base guarda sus nombres.
class PhotoRepository {
  PhotoRepository(this._db, this._store);
  final AppDatabase _db;
  final PhotoStore _store;

  /// Cambia la foto de perfil ([jpeg] null la quita). Crea el perfil si aún
  /// no existe.
  Future<void> setProfilePhoto(Uint8List? jpeg) async {
    final name = jpeg == null ? null : await _store.add(jpeg);
    String? old;
    await _db.transaction(() async {
      final existing = await (_db.select(_db.profiles)..limit(1)).getSingleOrNull();
      old = existing?.photo;
      final changes = ProfilesCompanion(photo: Value(name), updatedAt: Value(nowUtc()));
      if (existing == null) {
        await _db.into(_db.profiles).insert(changes);
      } else {
        await (_db.update(_db.profiles)..where((t) => t.id.equals(existing.id))).write(changes);
      }
    });
    if (old != null && old != name) await _store.delete(old!);
  }

  /// Registros de fotos, del más reciente al más antiguo.
  Stream<List<ProgressPhoto>> watchProgressPhotos() => (_db.select(_db.progressPhotos)
        ..orderBy([(t) => OrderingTerm.desc(t.date), (t) => OrderingTerm.desc(t.createdAt)]))
      .watch();

  Future<ProgressPhoto?> getProgressPhoto(String id) =>
      (_db.select(_db.progressPhotos)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Crea o edita un registro. En [front] y [side], [PhotoChange.keep] deja
  /// la foto que había, [PhotoChange.remove] la quita y [PhotoChange.set] la
  /// reemplaza.
  Future<String> saveProgressPhoto({
    String? id,
    required DateTime date,
    required PhotoChange front,
    required PhotoChange side,
    String notes = '',
  }) async {
    final existing = id == null ? null : await getProgressPhoto(id);
    final frontName = await _apply(front, existing?.front);
    final sideName = await _apply(side, existing?.side);
    final companion = ProgressPhotosCompanion(
      date: Value(dateOnly(date)),
      front: Value(frontName),
      side: Value(sideName),
      notes: Value(notes.trim()),
      updatedAt: Value(nowUtc()),
    );
    final String savedId;
    if (existing == null) {
      savedId = (await _db.into(_db.progressPhotos).insertReturning(companion)).id;
    } else {
      await (_db.update(_db.progressPhotos)..where((t) => t.id.equals(existing.id)))
          .write(companion);
      savedId = existing.id;
    }
    for (final (old, now) in [(existing?.front, frontName), (existing?.side, sideName)]) {
      if (old != null && old != now) await _store.delete(old);
    }
    return savedId;
  }

  Future<String?> _apply(PhotoChange change, String? current) async => switch (change) {
        PhotoKeep() => current,
        PhotoRemove() => null,
        PhotoSet(:final jpeg) => await _store.add(jpeg),
      };

  Future<void> deleteProgressPhoto(String id) async {
    final row = await getProgressPhoto(id);
    if (row == null) return;
    await (_db.delete(_db.progressPhotos)..where((t) => t.id.equals(id))).go();
    for (final name in [row.front, row.side]) {
      if (name != null) await _store.delete(name);
    }
  }
}

sealed class PhotoChange {
  const PhotoChange();
  static const keep = PhotoKeep();
  static const remove = PhotoRemove();
  factory PhotoChange.set(Uint8List jpeg) = PhotoSet;
}

class PhotoKeep extends PhotoChange {
  const PhotoKeep();
}

class PhotoRemove extends PhotoChange {
  const PhotoRemove();
}

class PhotoSet extends PhotoChange {
  const PhotoSet(this.jpeg);
  final Uint8List jpeg;
}

final photoRepositoryProvider = Provider(
    (ref) => PhotoRepository(ref.watch(databaseProvider), ref.watch(photoStoreProvider)));

final progressPhotosProvider = StreamProvider<List<ProgressPhoto>>(
    (ref) => ref.watch(photoRepositoryProvider).watchProgressPhotos());
