import 'dart:convert';
import 'dart:isolate';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/photos/photo_store.dart';
import '../db/database.dart';
import '../db/database_provider.dart';

/// Error de un archivo que no se puede importar.
class BackupFormatException implements Exception {
  const BackupFormatException(this.reason);
  final BackupError reason;
  @override
  String toString() => 'BackupFormatException($reason)';
}

enum BackupError { notJson, wrongFormat, newerVersion, corrupt }

enum ImportMode { merge, replace }

/// Lo que trae un respaldo, para mostrarlo antes de importarlo.
class BackupSummary {
  const BackupSummary({
    required this.exportedAt,
    required this.sessions,
    required this.routines,
    required this.customExercises,
    required this.bodyWeights,
    this.photos = 0,
  });
  final DateTime? exportedAt;
  final int sessions;
  final int routines;
  final int customExercises;
  final int bodyWeights;
  final int photos;
}

/// Respaldo leído y validado, listo para importar.
class ParsedBackup {
  ParsedBackup._(this.tables, this.summary, [this.photos = const {}]);
  final Map<String, List<Map<String, Object?>>> tables;
  final BackupSummary summary;

  /// Archivos de fotos que trae la copia (nombre → bytes).
  final Map<String, Uint8List> photos;
}

/// Copia de seguridad completa: un ZIP con `backup.json` y la carpeta
/// `photos/`. También se importan las copias anteriores en JSON suelto.
///
/// Se guarda cada tabla tal como está en SQLite (columnas, fechas ISO en
/// texto, booleanos 0/1). Los ajustes del equipo (idioma, tema, unidades) no
/// viajan: cada equipo conserva los suyos.
class BackupService {
  BackupService(this._db, this._photos);
  final AppDatabase _db;
  final PhotoStore _photos;

  static const format = 'avanzarfit-backup';
  static const formatVersion = 1;
  static const jsonEntry = 'backup.json';
  static const photosFolder = 'photos/';

  /// Tablas en orden de dependencias: los padres antes que los hijos.
  List<TableInfo> get _tables => [
        _db.profiles,
        _db.bodyWeightEntries,
        _db.bodyMeasurements,
        _db.muscleGroups,
        _db.exercises,
        _db.exerciseMuscleGroups,
        _db.splits,
        _db.routines,
        _db.routineWeekdays,
        _db.routineItems,
        _db.sessions,
        _db.sessionExercises,
        _db.workoutSets,
        _db.cardioSegments,
        _db.swimSets,
        _db.savedPlates,
        _db.customFoods,
        _db.foodEntries,
        _db.timerPresets,
        _db.progressPhotos,
        _db.bilboPlans,
        _db.bilboEntries,
        _db.userGoals,
        _db.seenAchievements,
        _db.weekPlans,
      ];

  /// Nombres de fotos que usan los registros de [tables] (filas de SQLite).
  static Set<String> _photoNames(Map<String, List<Map<String, Object?>>> tables) => {
        for (final r in tables['profiles'] ?? const <Map<String, Object?>>[])
          if (r['photo'] is String) r['photo'] as String,
        for (final r in tables['progress_photos'] ?? const <Map<String, Object?>>[])
          for (final c in const ['front', 'side'])
            if (r[c] is String) r[c] as String,
      };

  Future<Set<String>> _usedPhotos() async {
    final tables = <String, List<Map<String, Object?>>>{
      for (final t in ['profiles', 'progress_photos'])
        t: [for (final r in await _db.customSelect('SELECT * FROM $t').get()) r.data],
    };
    return _photoNames(tables);
  }

  /// La copia completa en ZIP: datos y fotos. Con [background], el archivo se
  /// arma en otro hilo para no trabar la pantalla.
  Future<Uint8List> exportZip({DateTime? now, bool background = false}) async {
    final data = await _collect(now);
    final photos = <String, Uint8List>{
      for (final name in await _usedPhotos()) name: ?await _photos.read(name),
    };
    return background ? _zipInBackground(data, photos) : _zip(data, photos);
  }

  // Aparte y estático: lo que se envía al otro hilo no puede arrastrar la base.
  static Future<Uint8List> _zipInBackground(Map<String, Object?> data, Map<String, Uint8List> photos) =>
      Isolate.run(() => _zip(data, photos));

  static Uint8List _zip(Map<String, Object?> data, Map<String, Uint8List> photos) {
    final archive = Archive()..add(ArchiveFile.string(jsonEntry, _encode(data)));
    // Las fotos ya vienen comprimidas en JPEG.
    photos.forEach((name, bytes) =>
        archive.add(ArchiveFile.noCompress('$photosFolder$name', bytes.length, bytes)));
    return ZipEncoder().encodeBytes(archive);
  }

  static String _encode(Map<String, Object?> data) =>
      const JsonEncoder.withIndent(' ').convert(data);

  /// Valida un archivo de copia (ZIP o JSON) sin tocar la base de datos.
  ParsedBackup parseBytes(Uint8List bytes) {
    final isZip = bytes.length > 4 && bytes[0] == 0x50 && bytes[1] == 0x4B;
    if (!isZip) return parse(utf8.decode(bytes, allowMalformed: true));
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw const BackupFormatException(BackupError.corrupt);
    }
    final entry = archive.findFile(jsonEntry);
    if (entry == null) throw const BackupFormatException(BackupError.wrongFormat);
    final parsed = parse(utf8.decode(entry.content, allowMalformed: true));
    final wanted = _photoNames(parsed.tables);
    final photos = <String, Uint8List>{
      for (final f in archive)
        if (f.isFile && f.name.startsWith(photosFolder))
          if (f.name.substring(photosFolder.length) case final name
              when photoNamePattern.hasMatch(name) && wanted.contains(name))
            name: f.content,
    };
    final s = parsed.summary;
    return ParsedBackup._(
      parsed.tables,
      BackupSummary(
        exportedAt: s.exportedAt,
        sessions: s.sessions,
        routines: s.routines,
        customExercises: s.customExercises,
        bodyWeights: s.bodyWeights,
        photos: photos.length,
      ),
      photos,
    );
  }

  Future<String> exportJson({DateTime? now}) async => _encode(await _collect(now));

  Future<Map<String, Object?>> _collect(DateTime? now) async {
    final tables = <String, Object>{};
    // En una transacción: la copia automática corre mientras se usa la app, y
    // un cambio a mitad de la lectura la dejaría incoherente.
    await _db.transaction(() async {
      for (final t in _tables) {
        final rows = await _db.customSelect('SELECT * FROM ${t.actualTableName}').get();
        tables[t.actualTableName] = [for (final r in rows) r.data];
      }
    });
    return {
      'format': format,
      'formatVersion': formatVersion,
      'schemaVersion': _db.schemaVersion,
      'exportedAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
      'tables': tables,
    };
  }

  /// Valida el archivo sin tocar la base de datos.
  ParsedBackup parse(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      throw const BackupFormatException(BackupError.notJson);
    }
    if (json is! Map || json['format'] != format) {
      throw const BackupFormatException(BackupError.wrongFormat);
    }
    final fv = json['formatVersion'], sv = json['schemaVersion'];
    if (fv is! int || sv is! int) throw const BackupFormatException(BackupError.corrupt);
    if (fv > formatVersion || sv > _db.schemaVersion) {
      throw const BackupFormatException(BackupError.newerVersion);
    }
    final raw = json['tables'];
    if (raw is! Map) throw const BackupFormatException(BackupError.corrupt);
    final tables = <String, List<Map<String, Object?>>>{};
    for (final t in _tables) {
      final rows = raw[t.actualTableName] ?? const [];
      if (rows is! List) throw const BackupFormatException(BackupError.corrupt);
      final columns = {for (final c in t.$columns) c.name};
      tables[t.actualTableName] = [
        for (final r in rows)
          if (r is Map)
            {
              for (final e in r.entries)
                if (columns.contains(e.key)) e.key as String: _checkValue(e.value),
            }
          else
            throw const BackupFormatException(BackupError.corrupt),
      ];
      // Cada fila debe tener su clave primaria.
      final keys = [for (final c in t.$primaryKey) c.name];
      if (tables[t.actualTableName]!.any((r) => keys.any((k) => r[k] == null))) {
        throw const BackupFormatException(BackupError.corrupt);
      }
    }
    DateTime? exportedAt;
    if (json['exportedAt'] is String) exportedAt = DateTime.tryParse(json['exportedAt'] as String);
    return ParsedBackup._(
      tables,
      BackupSummary(
        exportedAt: exportedAt,
        sessions: tables['sessions']!.length,
        routines: tables['routines']!.where((r) => r['archived'] != 1).length,
        customExercises: tables['exercises']!.where((r) => r['builtin_key'] == null).length,
        bodyWeights: tables['body_weight_entries']!.length,
      ),
    );
  }

  static Object? _checkValue(Object? v) {
    if (v == null || v is String || v is int || v is double || v is bool) {
      return v is bool ? (v ? 1 : 0) : v;
    }
    throw const BackupFormatException(BackupError.corrupt);
  }

  /// Importa el respaldo en una sola transacción: si algo falla, no cambia
  /// nada.
  ///
  /// - [ImportMode.replace]: borra todo (menos los ajustes) y carga el
  ///   respaldo.
  /// - [ImportMode.merge]: agrega lo que no existe; si un registro está en
  ///   ambos lados, gana el modificado más recientemente.
  Future<void> import(ParsedBackup backup, ImportMode mode) async {
    await _db.transaction(() async {
      if (mode == ImportMode.replace) {
        for (final t in _tables.reversed) {
          await _db.customStatement('DELETE FROM ${t.actualTableName}');
        }
        for (final t in _tables) {
          for (final row in backup.tables[t.actualTableName]!) {
            await _insert(t.actualTableName, row);
          }
        }
      } else {
        await _merge(backup);
      }
      final broken = await _db.customSelect('PRAGMA foreign_key_check').get();
      if (broken.isNotEmpty) throw const BackupFormatException(BackupError.corrupt);
    });
    // Fotos: agregar las de la copia y borrar las que ya nadie usa (las
    // reemplazadas o, al reemplazar todo, las de este equipo).
    for (final MapEntry(key: name, value: bytes) in backup.photos.entries) {
      if (!await _photos.exists(name)) await _photos.write(name, bytes);
    }
    await _photos.deleteAllExcept(await _usedPhotos());
    _db.markTablesUpdated(_db.allTables);
  }

  Future<void> _insert(String table, Map<String, Object?> row, {String conflict = ''}) {
    final cols = row.keys.toList();
    return _db.customStatement(
      'INSERT $conflict INTO $table (${cols.join(', ')}) '
      'VALUES (${List.filled(cols.length, '?').join(', ')})',
      [for (final c in cols) row[c]],
    );
  }

  Future<void> _merge(ParsedBackup backup) async {
    // Los ejercicios y grupos del catálogo base tienen otro id en cada
    // equipo: se emparejan por su clave.
    final remap = <String, String>{};
    for (final table in ['muscle_groups', 'exercises']) {
      final local = {
        for (final r in await _db
            .customSelect('SELECT id, builtin_key FROM $table WHERE builtin_key IS NOT NULL')
            .get())
          r.read<String>('builtin_key'): r.read<String>('id'),
      };
      for (final row in backup.tables[table]!) {
        final key = row['builtin_key'];
        final localId = local[key];
        if (key != null && localId != null && localId != row['id']) {
          remap[row['id'] as String] = localId;
        }
      }
    }
    // Un solo perfil: el del respaldo se fusiona con el de este equipo.
    final localProfile =
        await _db.customSelect('SELECT id FROM profiles LIMIT 1').getSingleOrNull();
    for (final row in backup.tables['profiles']!) {
      if (localProfile != null) remap[row['id'] as String] = localProfile.read<String>('id');
    }

    String? mapped(Object? id) => id == null ? null : remap[id] ?? id as String;
    String? mapJson(Object? text) {
      if (text is! String || remap.isEmpty) return text as String?;
      var out = text;
      remap.forEach((from, to) => out = out.replaceAll(from, to));
      return out;
    }

    const fkColumns = {'exercise_id', 'muscle_group_id'};
    final activeBefore = (await _db
            .customSelect('SELECT id FROM splits WHERE is_active = 1 LIMIT 1')
            .getSingleOrNull())
        ?.read<String>('id');
    final takenDays = {
      for (final r in await _db.customSelect('SELECT weekday FROM routine_weekdays').get())
        r.read<int>('weekday'),
    };

    for (final t in _tables) {
      final name = t.actualTableName;
      final hasId = t.$primaryKey.length == 1 && t.$primaryKey.single.name == 'id';
      for (final original in backup.tables[name]!) {
        final row = {
          for (final e in original.entries)
            e.key: e.key == 'id' || fkColumns.contains(e.key)
                ? mapped(e.value)
                : e.key == 'timer_config_json' || e.key == 'config_json'
                    ? mapJson(e.value)
                    : e.value,
        };
        if (!hasId) {
          if (name == 'routine_weekdays') {
            // La programación admite una rutina por día: manda la local.
            if (!takenDays.add(row['weekday'] as int)) continue;
          }
          await _insert(name, row, conflict: 'OR IGNORE');
          continue;
        }
        final local = await _db
            .customSelect('SELECT updated_at FROM $name WHERE id = ?', variables: [
          Variable<String>(row['id'] as String),
        ]).getSingleOrNull();
        if (local == null) {
          await _insert(name, row);
        } else if (_isNewer(row['updated_at'], local.read<String>('updated_at'))) {
          final cols = row.keys.where((c) => c != 'id').toList();
          if (name == 'exercises' || name == 'muscle_groups') cols.remove('builtin_key');
          await _db.customStatement(
            'UPDATE $name SET ${cols.map((c) => '$c = ?').join(', ')} WHERE id = ?',
            [for (final c in cols) row[c], row['id']],
          );
        }
      }
    }

    // Una sola división activa: si ya había una aquí, se mantiene.
    if (activeBefore != null) {
      await _db.customStatement(
          'UPDATE splits SET is_active = CASE WHEN id = ? THEN 1 ELSE 0 END', [activeBefore]);
    } else {
      await _db.customStatement(
          'UPDATE splits SET is_active = 0 WHERE is_active = 1 AND id NOT IN '
          '(SELECT id FROM splits WHERE is_active = 1 ORDER BY updated_at DESC LIMIT 1)');
    }
  }

  static bool _isNewer(Object? imported, String local) {
    final a = imported is String ? DateTime.tryParse(imported) : null;
    final b = DateTime.tryParse(local);
    if (a == null) return false;
    if (b == null) return true;
    return a.isAfter(b);
  }
}

final backupServiceProvider = Provider(
    (ref) => BackupService(ref.watch(databaseProvider), ref.watch(photoStoreProvider)));

/// Nombre sugerido del archivo: avanzarfit-2026-12-19.zip.
String backupFileName(DateTime now) {
  String two(int n) => n.toString().padLeft(2, '0');
  return 'avanzarfit-${now.year}-${two(now.month)}-${two(now.day)}.zip';
}
