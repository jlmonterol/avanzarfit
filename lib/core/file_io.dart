import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Resultado de guardar un archivo.
sealed class SaveResult {
  const SaveResult();
}

/// Guardado donde la persona eligió (o compartido desde el celular).
class Saved extends SaveResult {
  const Saved();
}

/// El diálogo no está disponible (ej. Linux sin portal de escritorio): se
/// guardó en esta ruta.
class SavedAt extends SaveResult {
  const SavedAt(this.path);
  final String path;
}

class Cancelled extends SaveResult {
  const Cancelled();
}

/// En el celular se comparte y los archivos se eligen con el sistema; la carpeta
/// de la app no está a la vista.
final _phone = Platform.isAndroid || Platform.isIOS;

/// Guardar, compartir y abrir archivos. En las pruebas se reemplaza.
class FileIo {
  const FileIo();

  static String mimeOf(String fileName) => switch (p.extension(fileName).toLowerCase()) {
        '.zip' => 'application/zip',
        '.png' => 'image/png',
        '.xlsx' => 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        _ => 'application/json',
      };

  /// Pide dónde guardar [text]. Si el diálogo no funciona en este equipo,
  /// lo deja en la carpeta de descargas.
  Future<SaveResult> save(String fileName, String text) => saveBytes(fileName, utf8.encode(text));

  /// Como [save], con el contenido en bytes.
  Future<SaveResult> saveBytes(String fileName, Uint8List bytes) async {
    try {
      final uri = await FilePicker.saveFile(
        fileName: fileName,
        bytes: bytes,
        mimeType: mimeOf(fileName),
      );
      if (uri == null) return const Cancelled();
      // En escritorio algunos diálogos solo devuelven la ruta: escribir si
      // el archivo quedó vacío o no existe.
      if (uri.scheme == 'file') {
        final f = File(uri.toFilePath());
        if (!f.existsSync() || f.lengthSync() == 0) await f.writeAsBytes(bytes);
      }
      return const Saved();
    } catch (_) {
      if (_phone) rethrow;
      final dir = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
      final path = p.join(dir.path, fileName);
      await File(path).writeAsBytes(bytes);
      return SavedAt(path);
    }
  }

  /// En Android e iOS abre el menú de compartir (WhatsApp, correo, Drive…). En
  /// computador pide dónde guardar.
  Future<SaveResult> share(String fileName, String text) async {
    if (!_phone) return save(fileName, text);
    final result = await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(utf8.encode(text), mimeType: mimeOf(fileName))],
      fileNameOverrides: [fileName],
    ));
    return result.status == ShareResultStatus.dismissed ? const Cancelled() : const Saved();
  }

  /// Como [share], con el contenido en bytes (imágenes, Excel).
  Future<SaveResult> shareBytes(String fileName, Uint8List bytes) async {
    if (!_phone) return saveBytes(fileName, bytes);
    final result = await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(bytes, mimeType: mimeOf(fileName))],
      fileNameOverrides: [fileName],
    ));
    return result.status == ShareResultStatus.dismissed ? const Cancelled() : const Saved();
  }

  /// Abre un archivo y devuelve su texto (null si se canceló).
  Future<String?> open() async {
    final bytes = await openBytes();
    return bytes == null ? null : utf8.decode(bytes, allowMalformed: true);
  }

  /// Abre un archivo y devuelve su contenido (null si se canceló).
  Future<Uint8List?> openBytes() async {
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    return file.xFile.readAsBytes();
  }
}

final fileIoProvider = Provider<FileIo>((ref) => const FileIo());
