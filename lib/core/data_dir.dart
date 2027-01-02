import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const _dbFile = 'avanzarfit.sqlite';

Future<Directory>? _dataDir;

/// Carpeta de los datos de la app (base de datos y fotos).
///
/// En Android e iOS, la privada de la app. En Windows y Linux,
/// `JLMLSoft/AvanzarFIT`, junto a los otros programas del desarrollador;
/// la primera vez trae los datos de la carpeta que usaban las versiones
/// anteriores.
Future<Directory> appDataDirectory() => _dataDir ??= () async {
      final dirs = desktopDataDirs(Platform.environment, windows: Platform.isWindows, linux: Platform.isLinux);
      if (dirs == null) return getApplicationSupportDirectory();
      return prepareDataDir(Directory(dirs.current), [for (final d in dirs.old) Directory(d)]);
    }();

/// Carpeta actual y las anteriores (la primera que tenga datos es la buena);
/// null si no es un computador o el sistema no dice cuál es la del usuario.
({String current, List<String> old})? desktopDataDirs(Map<String, String> env,
    {required bool windows, required bool linux}) {
  String? value(String k) => (env[k] ?? '').isEmpty ? null : env[k];
  if (windows) {
    final local = value('LOCALAPPDATA'), roaming = value('APPDATA');
    if (local == null) return null;
    final w = p.windows;
    return (
      current: w.join(local, 'JLMLSoft', 'AvanzarFIT'),
      old: [if (roaming != null) w.join(roaming, 'AvanzarFIT', 'AvanzarFIT')],
    );
  }
  if (linux) {
    final home = value('HOME');
    if (home == null) return null;
    final x = p.posix;
    final share = value('XDG_DATA_HOME') ?? x.join(home, '.local', 'share');
    return (
      current: x.join(home, 'JLMLSoft', 'AvanzarFIT'),
      // La segunda es la del instalador: path_provider la usaba si ya existía.
      old: [x.join(share, 'com.jlavanzarfit.app'), x.join(share, 'avanzarfit')],
    );
  }
  return null;
}

/// Deja lista [current]. Si aún no tiene base de datos y alguna de [old] sí,
/// copia de allí la base y las fotos. Lo anterior no se borra. Si algo falla,
/// devuelve la carpeta anterior para que la app abra con los datos de siempre
/// y lo intenta de nuevo la próxima vez.
Future<Directory> prepareDataDir(Directory current, List<Directory> old) async {
  final db = File(p.join(current.path, _dbFile));
  if (await db.exists()) return current;

  Directory? from;
  for (final d in old) {
    if (await File(p.join(d.path, _dbFile)).exists()) {
      from = d;
      break;
    }
  }
  if (from == null) {
    await current.create(recursive: true);
    return current;
  }

  try {
    await current.create(recursive: true);
    final photos = Directory(p.join(from.path, 'photos'));
    if (await photos.exists()) {
      final to = await Directory(p.join(current.path, 'photos')).create();
      await for (final f in photos.list()) {
        if (f is File) await _copy(f, p.join(to.path, p.basename(f.path)));
      }
    }
    // Cambios que SQLite aún no había pasado al archivo principal.
    for (final suffix in ['-wal', '-journal']) {
      final f = File(p.join(from.path, '$_dbFile$suffix'));
      final to = p.join(current.path, '$_dbFile$suffix');
      if (await f.exists()) {
        await _copy(f, to);
      } else if (await File(to).exists()) {
        await File(to).delete();
      }
    }
    // La base va de última y con otro nombre: si la copia se interrumpe, la
    // próxima vez se repite completa.
    final copy = await _copy(File(p.join(from.path, _dbFile)), '${db.path}.copia');
    await copy.rename(db.path);
    return current;
  } on FileSystemException {
    return from;
  }
}

Future<File> _copy(File from, String to) async {
  final copy = await from.copy(to);
  if (await copy.length() != await from.length()) {
    throw FileSystemException('Copia incompleta', to);
  }
  return copy;
}
