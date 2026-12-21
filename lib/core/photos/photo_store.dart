import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../data/db/tables.dart' show newId;

/// Nombre válido de un archivo de foto: un id y la extensión .jpg. Se valida
/// al importar respaldos para no escribir fuera de la carpeta de fotos.
final photoNamePattern = RegExp(r'^[A-Za-z0-9_-]{1,64}\.jpg$');

/// Fotos de la app (perfil y progreso). La base de datos guarda solo el
/// nombre del archivo.
abstract class PhotoStore {
  /// Guarda [jpeg] con un nombre nuevo y lo devuelve.
  Future<String> add(Uint8List jpeg) async {
    final name = '${newId()}.jpg';
    await write(name, jpeg);
    return name;
  }

  Future<void> write(String name, Uint8List bytes);
  Future<Uint8List?> read(String name);
  Future<bool> exists(String name);
  Future<void> delete(String name);
  Future<List<String>> list();
  ImageProvider image(String name);

  /// Borra las fotos que ya no usa ningún registro.
  Future<void> deleteAllExcept(Set<String> keep) async {
    for (final name in await list()) {
      if (!keep.contains(name)) await delete(name);
    }
  }
}

/// Fotos en la carpeta de datos de la app (`<datos>/photos`).
class FilePhotoStore extends PhotoStore {
  FilePhotoStore(String dataDir) : dir = Directory(p.join(dataDir, 'photos'));
  final Directory dir;

  File _file(String name) {
    if (!photoNamePattern.hasMatch(name)) throw ArgumentError.value(name, 'name');
    return File(p.join(dir.path, name));
  }

  @override
  Future<void> write(String name, Uint8List bytes) async {
    await dir.create(recursive: true);
    await _file(name).writeAsBytes(bytes, flush: true);
  }

  @override
  Future<Uint8List?> read(String name) async {
    final f = _file(name);
    return await f.exists() ? f.readAsBytes() : null;
  }

  @override
  Future<bool> exists(String name) => _file(name).exists();

  @override
  Future<void> delete(String name) async {
    final f = _file(name);
    if (await f.exists()) await f.delete();
  }

  @override
  Future<List<String>> list() async {
    if (!await dir.exists()) return const [];
    return [
      await for (final e in dir.list())
        if (e is File && photoNamePattern.hasMatch(p.basename(e.path))) p.basename(e.path),
    ];
  }

  @override
  ImageProvider image(String name) => FileImage(_file(name));
}

/// Fotos en memoria, para las pruebas.
class MemoryPhotoStore extends PhotoStore {
  final files = <String, Uint8List>{};

  @override
  Future<void> write(String name, Uint8List bytes) async => files[name] = bytes;
  @override
  Future<Uint8List?> read(String name) async => files[name];
  @override
  Future<bool> exists(String name) async => files.containsKey(name);
  @override
  Future<void> delete(String name) async => files.remove(name);
  @override
  Future<List<String>> list() async => files.keys.toList();
  @override
  ImageProvider image(String name) => MemoryImage(files[name] ?? _transparentPixel);
}

/// PNG de 1×1 transparente.
final _transparentPixel = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, //
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
]);

/// Se reemplaza en main() con la carpeta real y en las pruebas con
/// [MemoryPhotoStore].
final photoStoreProvider = Provider<PhotoStore>(
  (ref) => throw UnimplementedError('photoStoreProvider sin configurar'),
);
