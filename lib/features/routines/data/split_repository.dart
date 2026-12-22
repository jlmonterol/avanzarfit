import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../data/db/tables.dart' show nowUtc;
import 'routine_repository.dart';

/// División con sus rutinas en orden de rotación.
class SplitWithRoutines {
  const SplitWithRoutines(this.split, this.routines);
  final Split split;
  final List<RoutineSummary> routines;

  String get id => split.id;
}

class SplitRepository {
  SplitRepository(this._db);
  final AppDatabase _db;

  Stream<List<Split>> watchSplits() => (_db.select(_db.splits)
        ..where((t) => t.archived.equals(false))
        ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
      .watch();

  Future<Split?> getSplit(String id) =>
      (_db.select(_db.splits)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Crea o actualiza una división y fija sus rutinas en el orden dado. Las
  /// rutinas que salen de la lista quedan sin división. Devuelve su id.
  Future<String> saveSplit({
    String? id,
    required String name,
    required SplitType type,
    String? variant,
    String? notes,
    required List<String> routineIds,
  }) {
    return _db.transaction(() async {
      final companion = SplitsCompanion(
        name: Value(name.trim()),
        type: Value(type),
        variant: variant == null ? const Value.absent() : Value(variant),
        notes: Value(notes == null || notes.trim().isEmpty ? null : notes.trim()),
        updatedAt: Value(nowUtc()),
      );
      final String splitId;
      if (id == null) {
        splitId = (await _db.into(_db.splits).insertReturning(companion)).id;
      } else {
        splitId = id;
        await (_db.update(_db.splits)..where((t) => t.id.equals(id))).write(companion);
      }
      await (_db.update(_db.routines)
            ..where((t) => t.splitId.equals(splitId) & t.id.isNotIn(routineIds)))
          .write(const RoutinesCompanion(splitId: Value(null), splitPosition: Value(null)));
      for (var i = 0; i < routineIds.length; i++) {
        await (_db.update(_db.routines)..where((t) => t.id.equals(routineIds[i])))
            .write(RoutinesCompanion(
          splitId: Value(splitId),
          splitPosition: Value(i),
          updatedAt: Value(nowUtc()),
        ));
      }
      return splitId;
    });
  }

  /// Ordena las rutinas de la división según su variante: primero las que
  /// tienen el nombre de una rutina de la plantilla, en ese orden; después
  /// las demás, en el orden que tenían.
  Future<void> sortByTemplate(String splitId, String languageCode) => _db.transaction(() async {
        final split = await getSplit(splitId);
        if (split == null) return;
        final template = [
          for (final n in variantFor(split.type, split.variant).names(languageCode)) n.toLowerCase(),
        ];
        final routines = await (_db.select(_db.routines)
              ..where((t) => t.splitId.equals(splitId))
              ..orderBy([(t) => OrderingTerm.asc(t.splitPosition)]))
            .get();
        int rank(Routine r) {
          final i = template.indexOf(r.name.trim().toLowerCase());
          return i < 0 ? template.length : i;
        }

        // List.sort no es estable: desempatar por la posición original.
        final indexed = [...routines.indexed]..sort((a, b) {
            final r = rank(a.$2).compareTo(rank(b.$2));
            return r != 0 ? r : a.$1.compareTo(b.$1);
          });
        final sorted = [for (final (_, r) in indexed) r];
        for (var i = 0; i < sorted.length; i++) {
          await (_db.update(_db.routines)..where((t) => t.id.equals(sorted[i].id)))
              .write(RoutinesCompanion(splitPosition: Value(i)));
        }
      });

  /// Marca la división activa (o ninguna con null).
  Future<void> setActive(String? id) => _db.transaction(() async {
        await _db.update(_db.splits).write(const SplitsCompanion(isActive: Value(false)));
        if (id != null) {
          await (_db.update(_db.splits)..where((t) => t.id.equals(id)))
              .write(const SplitsCompanion(isActive: Value(true)));
        }
      });

  /// Archiva la división; sus rutinas se conservan, sin división.
  Future<void> archiveSplit(String id) => _db.transaction(() async {
        await (_db.update(_db.splits)..where((t) => t.id.equals(id))).write(
            SplitsCompanion(
                archived: const Value(true),
                isActive: const Value(false),
                updatedAt: Value(nowUtc())));
        await (_db.update(_db.routines)..where((t) => t.splitId.equals(id))).write(
            const RoutinesCompanion(splitId: Value(null), splitPosition: Value(null)));
      });

  Stream<List<Split>> watchArchived() => (_db.select(_db.splits)
        ..where((t) => t.archived.equals(true))
        ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
      .watch();

  /// Devuelve la división a la lista, vacía: al archivarla sus rutinas
  /// quedaron sueltas.
  Future<void> restoreSplit(String id) =>
      (_db.update(_db.splits)..where((t) => t.id.equals(id)))
          .write(SplitsCompanion(archived: const Value(false), updatedAt: Value(nowUtc())));
}

/// Una forma de organizar un tipo de división: las rutinas que la componen,
/// en orden de rotación (ej. Torso-Pierna en 2 días o en 4).
class SplitVariant {
  const SplitVariant(this.key, this.type, this._es, this._en);

  /// Variante personalizada: el usuario escribe los nombres de las rutinas.
  /// Se guarda en la clave misma ("custom:Nombre 1|Nombre 2").
  factory SplitVariant.custom(SplitType type, List<String> names) {
    final clean = [
      for (final n in names)
        if (n.trim().isNotEmpty) n.trim().replaceAll('|', '/'),
    ];
    return SplitVariant('$customPrefix${clean.join('|')}', type, clean, clean);
  }

  static const customPrefix = 'custom:';

  final String key;
  final SplitType type;
  final List<String> _es;
  final List<String> _en;

  List<String> names(String languageCode) => languageCode == 'en' ? _en : _es;

  bool get isCustom => key.startsWith(customPrefix);

  /// Variante libre: sin rutinas sugeridas.
  bool get isFree => !isCustom && _es.isEmpty;
}

/// Ordenadas de la más simple a la más completa dentro de cada tipo: la
/// primera es la estándar y la que se propone por defecto.
const splitVariants = <SplitVariant>[
  SplitVariant('ppl3', SplitType.ppl, ['Empuje', 'Jalón', 'Pierna'], ['Push', 'Pull', 'Legs']),
  SplitVariant('ppl6', SplitType.ppl,
      ['Empuje A', 'Jalón A', 'Pierna A', 'Empuje B', 'Jalón B', 'Pierna B'],
      ['Push A', 'Pull A', 'Legs A', 'Push B', 'Pull B', 'Legs B']),
  SplitVariant('ul2', SplitType.upperLower, ['Torso', 'Pierna'], ['Upper', 'Lower']),
  SplitVariant('ul4', SplitType.upperLower, ['Torso A', 'Pierna A', 'Torso B', 'Pierna B'],
      ['Upper A', 'Lower A', 'Upper B', 'Lower B']),
  SplitVariant('fb1', SplitType.fullBody, ['Full Body'], ['Full Body']),
  SplitVariant('fb2', SplitType.fullBody, ['Full Body A', 'Full Body B'], ['Full Body A', 'Full Body B']),
  SplitVariant('fb3', SplitType.fullBody, ['Full Body A', 'Full Body B', 'Full Body C'],
      ['Full Body A', 'Full Body B', 'Full Body C']),
  SplitVariant('bro5', SplitType.broSplit, ['Pecho', 'Espalda', 'Hombros', 'Brazos', 'Pierna'],
      ['Chest', 'Back', 'Shoulders', 'Arms', 'Legs']),
  SplitVariant('bro6', SplitType.broSplit,
      ['Pecho', 'Espalda', 'Pierna', 'Hombros', 'Brazos', 'Abdomen y core'],
      ['Chest', 'Back', 'Legs', 'Shoulders', 'Arms', 'Abs and core']),
  SplitVariant('free', SplitType.hybrid, [], []),
  SplitVariant('phul', SplitType.hybrid,
      ['Torso fuerza', 'Pierna fuerza', 'Torso hipertrofia', 'Pierna hipertrofia'],
      ['Upper power', 'Lower power', 'Upper hypertrophy', 'Lower hypertrophy']),
  SplitVariant('pplul', SplitType.hybrid, ['Empuje', 'Jalón', 'Pierna', 'Torso', 'Pierna B'],
      ['Push', 'Pull', 'Legs', 'Upper', 'Legs B']),
];

/// Variantes fijas de un tipo; la primera es la estándar. La personalizada
/// se ofrece aparte, al final.
List<SplitVariant> variantsOf(SplitType type) => [for (final v in splitVariants) if (v.type == type) v];

/// Clave de la variante estándar de un tipo (la que se propone al crear).
String defaultVariantKey(SplitType type) => variantsOf(type).first.key;

/// Variante guardada de una división. Las divisiones creadas antes de que
/// existieran las variantes no tienen clave: usaban la plantilla más
/// completa de entonces.
SplitVariant variantFor(SplitType type, String? key) {
  if (key != null && key.startsWith(SplitVariant.customPrefix)) {
    final body = key.substring(SplitVariant.customPrefix.length);
    return SplitVariant.custom(type, body.isEmpty ? const [] : body.split('|'));
  }
  final options = variantsOf(type);
  final wanted = key ?? const {SplitType.upperLower: 'ul4', SplitType.fullBody: 'fb3'}[type];
  return options.firstWhere((v) => v.key == wanted, orElse: () => options.first);
}

/// Nombres de rutinas que se proponen al crear una división de cada tipo
/// (variante por defecto).
List<String> splitTemplate(SplitType type, String languageCode) =>
    variantsOf(type).first.names(languageCode);

/// Agrupa las rutinas por división, en orden de rotación. Las rutinas sin
/// división quedan en [ungrouped].
({List<SplitWithRoutines> splits, List<RoutineSummary> ungrouped}) groupBySplit(
  List<Split> splits,
  List<RoutineSummary> routines,
) {
  final bySplit = <String, List<RoutineSummary>>{};
  final ungrouped = <RoutineSummary>[];
  final ids = {for (final s in splits) s.id};
  for (final r in routines) {
    final sid = r.routine.splitId;
    if (sid != null && ids.contains(sid)) {
      (bySplit[sid] ??= []).add(r);
    } else {
      ungrouped.add(r);
    }
  }
  return (
    splits: [
      for (final s in splits)
        SplitWithRoutines(
          s,
          (bySplit[s.id] ?? [])
            ..sort((a, b) =>
                (a.routine.splitPosition ?? 0).compareTo(b.routine.splitPosition ?? 0)),
        ),
    ],
    ungrouped: ungrouped,
  );
}

/// División que define la rotación: la marcada como activa o, si solo hay
/// una con rutinas, esa.
SplitWithRoutines? activeSplitOf(List<SplitWithRoutines> splits) {
  for (final s in splits) {
    if (s.split.isActive) return s;
  }
  final withRoutines = splits.where((s) => s.routines.isNotEmpty).toList();
  return withRoutines.length == 1 ? withRoutines.single : null;
}

enum SuggestionReason { scheduled, rotation }

class TodaySuggestion {
  const TodaySuggestion(this.routine, this.reason, {this.split});
  final RoutineSummary routine;
  final SuggestionReason reason;
  final SplitWithRoutines? split;
}

/// Rutina sugerida para hoy: la programada para este día o, si no hay, la
/// siguiente de la división activa después de [lastTrainedId].
///
/// Un día marcado como descanso ([restDays]) no sugiere nada.
TodaySuggestion? suggestFor({
  required DateTime now,
  required List<RoutineSummary> routines,
  required Map<int, String> schedule,
  SplitWithRoutines? activeSplit,
  String? lastTrainedId,
  Set<int> restDays = const {},
}) {
  final scheduledId = schedule[now.weekday];
  if (scheduledId != null) {
    for (final r in routines) {
      if (r.id == scheduledId) return TodaySuggestion(r, SuggestionReason.scheduled);
    }
  }
  if (restDays.contains(now.weekday)) return null;
  final rotation = activeSplit?.routines ?? const [];
  if (rotation.isEmpty) return null;
  final last = rotation.indexWhere((r) => r.id == lastTrainedId);
  final next = rotation[(last + 1) % rotation.length];
  return TodaySuggestion(next, SuggestionReason.rotation, split: activeSplit);
}

final splitRepositoryProvider =
    Provider((ref) => SplitRepository(ref.watch(databaseProvider)));

final archivedSplitsProvider =
    StreamProvider<List<Split>>((ref) => ref.watch(splitRepositoryProvider).watchArchived());

final splitRowsProvider =
    StreamProvider<List<Split>>((ref) => ref.watch(splitRepositoryProvider).watchSplits());

/// Divisiones con sus rutinas y las rutinas sin división.
final groupedRoutinesProvider = Provider<
    AsyncValue<({List<SplitWithRoutines> splits, List<RoutineSummary> ungrouped})>>((ref) {
  final splits = ref.watch(splitRowsProvider);
  final routines = ref.watch(routinesProvider);
  if (splits.value == null || routines.value == null) return const AsyncLoading();
  return AsyncData(groupBySplit(splits.value!, routines.value!));
});

final scheduleProvider = StreamProvider<Map<int, String>>(
    (ref) => ref.watch(routineRepositoryProvider).watchSchedule());

/// Días de descanso de la programación ("6,7" → {6, 7}).
Set<int> restDaysOf(AppSetting? settings) => {
      for (final p in (settings?.restWeekdays ?? '').split(','))
        if (int.tryParse(p.trim()) case final d? when d >= 1 && d <= 7) d,
    };

final restDaysProvider = Provider<Set<int>>((ref) => restDaysOf(ref.watch(settingsProvider).value));

/// Hoy es día de descanso (y no hay una rutina programada para hoy).
final todayIsRestProvider = Provider<bool>((ref) {
  final today = DateTime.now().weekday;
  return ref.watch(restDaysProvider).contains(today) && ref.watch(scheduleProvider).value?[today] == null;
});

/// Marca o desmarca un día de la semana como descanso.
Future<void> setRestDay(AppDatabase db, int weekday, bool rest) async {
  final settings = await db.select(db.appSettings).getSingleOrNull();
  final days = restDaysOf(settings);
  rest ? days.add(weekday) : days.remove(weekday);
  await db.updateSettings(AppSettingsCompanion(restWeekdays: Value((days.toList()..sort()).join(','))));
}

/// Sugerencia de Inicio (null mientras carga o si no hay nada que sugerir).
final todaySuggestionProvider = StreamProvider<TodaySuggestion?>((ref) {
  final grouped = ref.watch(groupedRoutinesProvider).value;
  final schedule = ref.watch(scheduleProvider).value;
  final routines = ref.watch(routinesProvider).value;
  if (grouped == null || schedule == null || routines == null) {
    return Stream.value(null);
  }
  final active = activeSplitOf(grouped.splits);
  final restDays = ref.watch(restDaysProvider);
  final ids = [for (final r in active?.routines ?? const <RoutineSummary>[]) r.id];
  return ref.watch(routineRepositoryProvider).watchLastTrained(ids).map(
        (last) => suggestFor(
          now: DateTime.now(),
          routines: routines,
          schedule: schedule,
          activeSplit: active,
          lastTrainedId: last,
          restDays: restDays,
        ),
      );
});
