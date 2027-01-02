import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/backup_plan.dart';

/// Lo que la persona autorizó: su ruta o dirección y su nombre.
typedef PickedTarget = ({String id, String label});

class BackupTargetException implements Exception {
  const BackupTargetException(this.failure);
  final BackupFailure failure;
  @override
  String toString() => 'BackupTargetException($failure)';
}

/// Dónde se guardan las copias automáticas. En las pruebas se reemplaza.
abstract class BackupTargets {
  const BackupTargets();

  /// Si este sistema permite la copia automática. Sin ella queda la manual.
  bool get supported => true;

  /// Se puede elegir un archivo de Google Drive u otra nube.
  bool get supportsCloud;

  /// Pide una carpeta (null si se canceló).
  Future<PickedTarget?> pickFolder(String title);

  /// Pide dónde crear el archivo que se irá actualizando (null si se canceló).
  Future<PickedTarget?> pickCloudFile(String fileName);

  /// Guarda [bytes] y devuelve la ruta o dirección del archivo. Lanza
  /// [BackupTargetException] si no quedó bien guardado.
  Future<String> write(BackupPlan plan, String fileName, Uint8List bytes);

  /// Borra una copia anterior. Si ya no está, no pasa nada.
  Future<void> delete(String id);

  /// Devuelve el permiso sobre un destino que ya no se usa.
  Future<void> release(String target);
}

/// Windows y Linux: una carpeta del equipo.
class FolderBackupTargets extends BackupTargets {
  const FolderBackupTargets();

  @override
  bool get supportsCloud => false;

  @override
  Future<PickedTarget?> pickFolder(String title) async {
    final uri = await FilePicker.pickDirectory(dialogTitle: title);
    if (uri == null) return null;
    final path = uri.toFilePath();
    return (id: path, label: path);
  }

  @override
  Future<PickedTarget?> pickCloudFile(String fileName) async => null;

  @override
  Future<String> write(BackupPlan plan, String fileName, Uint8List bytes) async {
    final folder = Directory(plan.target!);
    try {
      // No se crea: si no está, puede ser una memoria USB desconectada.
      if (!await folder.exists()) throw const BackupTargetException(BackupFailure.missing);
      var path = p.join(folder.path, fileName);
      for (var n = 2; await File(path).exists(); n++) {
        path = p.join(folder.path, '${p.basenameWithoutExtension(fileName)} ($n)${p.extension(fileName)}');
      }
      // Con otro nombre hasta terminar: así nunca queda una copia a medias que
      // parezca buena.
      final part = File('$path.parcial');
      try {
        await part.writeAsBytes(bytes, flush: true);
        if (!_same(await part.readAsBytes(), bytes)) {
          throw const BackupTargetException(BackupFailure.io);
        }
        await part.rename(path);
      } catch (_) {
        try {
          await part.delete();
        } on FileSystemException {
          // No alcanzó a crearse.
        }
        rethrow;
      }
      return path;
    } on FileSystemException catch (e) {
      // 5: acceso denegado en Windows; 13: en Linux.
      final code = e.osError?.errorCode;
      throw BackupTargetException(
          code == (Platform.isWindows ? 5 : 13) ? BackupFailure.permission : BackupFailure.io);
    }
  }

  static bool _same(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  Future<void> delete(String id) async {
    try {
      await File(id).delete();
    } on FileSystemException {
      // Ya no estaba o se movió.
    }
  }

  @override
  Future<void> release(String target) async {}
}

/// Android: el selector de archivos del sistema, que da permiso solo para la
/// carpeta o el archivo elegido (ver `BackupTargets.kt`). La app no usa
/// internet: a la nube lo sube la aplicación dueña del archivo.
class AndroidBackupTargets extends BackupTargets {
  const AndroidBackupTargets();
  static const _channel = MethodChannel('avanzarfit/backup');

  @override
  bool get supportsCloud => true;

  static PickedTarget? _picked(Map<Object?, Object?>? m) =>
      m == null ? null : (id: m['id'] as String, label: m['label'] as String? ?? '');

  @override
  Future<PickedTarget?> pickFolder(String title) async =>
      _picked(await _channel.invokeMapMethod('pickFolder'));

  @override
  Future<PickedTarget?> pickCloudFile(String fileName) async =>
      _picked(await _channel.invokeMapMethod('pickFile', {'name': fileName}));

  @override
  Future<String> write(BackupPlan plan, String fileName, Uint8List bytes) async {
    // Por un archivo temporal: una copia con muchas fotos puede ser grande.
    final temp = File(p.join((await getTemporaryDirectory()).path, 'copia_automatica.zip'));
    try {
      await temp.writeAsBytes(bytes, flush: true);
      return (await _channel.invokeMethod<String>('write', {
        'target': plan.target,
        'cloud': plan.cloud,
        'name': fileName,
        'path': temp.path,
      }))!;
    } on PlatformException catch (e) {
      throw BackupTargetException(BackupFailure.values.asNameMap()[e.code] ?? BackupFailure.io);
    } on FileSystemException {
      throw const BackupTargetException(BackupFailure.io);
    } finally {
      if (await temp.exists()) await temp.delete();
    }
  }

  @override
  Future<void> delete(String id) => _channel.invokeMethod('delete', {'id': id});

  @override
  Future<void> release(String target) => _channel.invokeMethod('release', {'id': target});
}

/// iOS: por ahora solo la copia manual. Escribir después en la carpeta que eligió
/// la persona necesita código propio de iOS (marcadores de seguridad).
class NoBackupTargets extends BackupTargets {
  const NoBackupTargets();

  @override
  bool get supported => false;
  @override
  bool get supportsCloud => false;
  @override
  Future<PickedTarget?> pickFolder(String title) async => null;
  @override
  Future<PickedTarget?> pickCloudFile(String fileName) async => null;
  @override
  Future<String> write(BackupPlan plan, String fileName, Uint8List bytes) async =>
      throw const BackupTargetException(BackupFailure.missing);
  @override
  Future<void> delete(String id) async {}
  @override
  Future<void> release(String target) async {}
}

final backupTargetsProvider = Provider<BackupTargets>((ref) => Platform.isAndroid
    ? const AndroidBackupTargets()
    : Platform.isIOS
        ? const NoBackupTargets()
        : const FolderBackupTargets());
