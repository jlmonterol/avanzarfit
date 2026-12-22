import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../data/db/tables.dart' show nowUtc;

/// Fecha sin hora, guardada como medianoche UTC del día indicado.
DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

class ProfileRepository {
  ProfileRepository(this._db);
  final AppDatabase _db;

  Stream<Profile?> watchProfile() =>
      (_db.select(_db.profiles)..limit(1)).watchSingleOrNull();

  Future<Profile?> getProfile() => (_db.select(_db.profiles)..limit(1)).getSingleOrNull();

  Future<void> saveProfile({
    required String firstName,
    required String lastName,
    DateTime? birthDate,
    double? heightCm,
    Goal? goal,
    Sex? sex,
    required Set<Discipline> disciplines,
  }) async {
    final companion = ProfilesCompanion(
      firstName: Value(firstName.trim()),
      lastName: Value(lastName.trim()),
      birthDate: Value(birthDate == null ? null : dateOnly(birthDate)),
      heightCm: Value(heightCm),
      goal: Value(goal),
      sex: Value(sex),
      disciplines: Value(disciplines),
      updatedAt: Value(nowUtc()),
    );
    await _db.transaction(() async {
      final existing =
          await (_db.select(_db.profiles)..limit(1)).getSingleOrNull();
      if (existing == null) {
        await _db.into(_db.profiles).insert(companion);
      } else {
        await (_db.update(_db.profiles)
              ..where((t) => t.id.equals(existing.id)))
            .write(companion);
      }
    });
  }

  /// Historial de peso corporal, del más reciente al más antiguo.
  Stream<List<BodyWeightEntry>> watchBodyWeights() =>
      (_db.select(_db.bodyWeightEntries)
            ..orderBy([
              (t) => OrderingTerm.desc(t.date),
              (t) => OrderingTerm.desc(t.createdAt),
            ]))
          .watch();

  /// Registra un pesaje; la composición corporal es opcional.
  Future<void> addBodyWeight(
    DateTime date,
    double weightKg, {
    double? muscleMassKg,
    double? bodyFatPct,
    double? skeletalMassKg,
  }) =>
      _db.into(_db.bodyWeightEntries).insert(
            BodyWeightEntriesCompanion.insert(
              date: dateOnly(date),
              weightKg: weightKg,
              muscleMassKg: Value(muscleMassKg),
              bodyFatPct: Value(bodyFatPct),
              skeletalMassKg: Value(skeletalMassKg),
            ),
          );

  Future<void> deleteBodyWeight(String id) =>
      (_db.delete(_db.bodyWeightEntries)..where((t) => t.id.equals(id))).go();

  /// Medidas corporales, de la más antigua a la más reciente.
  Stream<List<BodyMeasurement>> watchMeasurements() => (_db.select(_db.bodyMeasurements)
        ..orderBy([(t) => OrderingTerm.asc(t.date), (t) => OrderingTerm.asc(t.createdAt)]))
      .watch();

  /// Guarda las medidas de un día (en cm). Si un contorno ya tenía medida ese
  /// día, la reemplaza.
  Future<void> saveMeasurements(DateTime date, Map<BodySite, double> valuesCm) => _db.transaction(() async {
        final day = dateOnly(date);
        for (final MapEntry(key: site, value: cm) in valuesCm.entries) {
          final updated = await (_db.update(_db.bodyMeasurements)
                ..where((t) => t.date.equals(day) & t.site.equalsValue(site)))
              .write(BodyMeasurementsCompanion(valueCm: Value(cm), updatedAt: Value(nowUtc())));
          if (updated > 0) continue;
          await _db
              .into(_db.bodyMeasurements)
              .insert(BodyMeasurementsCompanion.insert(date: day, site: site, valueCm: cm));
        }
      });

  Future<void> deleteMeasurement(String id) =>
      (_db.delete(_db.bodyMeasurements)..where((t) => t.id.equals(id))).go();

  Future<void> restoreMeasurement(BodyMeasurement m) => _db.into(_db.bodyMeasurements).insertOnConflictUpdate(m);

  /// Peso vigente en [date]: el último registrado ese día o antes.
  Future<double?> bodyWeightAt(DateTime date) async {
    final row = await (_db.select(_db.bodyWeightEntries)
          ..where((t) => t.date.isSmallerOrEqualValue(dateOnly(date)))
          ..orderBy([
            (t) => OrderingTerm.desc(t.date),
            (t) => OrderingTerm.desc(t.createdAt),
          ])
          ..limit(1))
        .getSingleOrNull();
    return row?.weightKg;
  }
}

final profileRepositoryProvider =
    Provider((ref) => ProfileRepository(ref.watch(databaseProvider)));

final profileProvider = StreamProvider<Profile?>(
    (ref) => ref.watch(profileRepositoryProvider).watchProfile());

final bodyWeightsProvider = StreamProvider<List<BodyWeightEntry>>(
    (ref) => ref.watch(profileRepositoryProvider).watchBodyWeights());

final measurementsProvider = StreamProvider<List<BodyMeasurement>>(
    (ref) => ref.watch(profileRepositoryProvider).watchMeasurements());
