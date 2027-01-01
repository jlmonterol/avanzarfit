import 'dart:io';

import 'package:avanzarfit/core/data_dir.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tmp, current, old, older;
  File f(Directory d, String name) => File(p.join(d.path, name));
  void put(Directory d, String name, String text) => f(d, name)
    ..createSync(recursive: true)
    ..writeAsStringSync(text);

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('avanzarfit_datos');
    current = Directory(p.join(tmp.path, 'JLMLSoft', 'AvanzarFIT'));
    old = Directory(p.join(tmp.path, 'antes'));
    older = Directory(p.join(tmp.path, 'instalador'));
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  test('carpeta de datos en Windows, Linux y Android', () {
    final w = desktopDataDirs({'LOCALAPPDATA': r'C:\U\ana\AppData\Local', 'APPDATA': r'C:\U\ana\AppData\Roaming'},
        windows: true, linux: false)!;
    expect(w.current, r'C:\U\ana\AppData\Local\JLMLSoft\AvanzarFIT');
    expect(w.old, [r'C:\U\ana\AppData\Roaming\AvanzarFIT\AvanzarFIT']);
    final x = desktopDataDirs({'HOME': '/home/ana'}, windows: false, linux: true)!;
    expect(x.current, '/home/ana/JLMLSoft/AvanzarFIT');
    expect(x.old, ['/home/ana/.local/share/com.jlavanzarfit.app', '/home/ana/.local/share/avanzarfit']);
    expect(desktopDataDirs({'HOME': '/data'}, windows: false, linux: false), isNull);
  });

  test('sin datos anteriores crea la carpeta vacía', () async {
    expect((await prepareDataDir(current, [old])).path, current.path);
    expect(current.listSync(), isEmpty);
  });

  test('trae la base y las fotos, sin borrar lo anterior ni tocar a los vecinos', () async {
    put(current.parent, 'user_data.db', 'otro programa');
    old.createSync();
    put(older, 'avanzarfit.sqlite', 'base');
    put(older, 'avanzarfit.sqlite-wal', 'cambios');
    put(older, 'photos/a.jpg', 'foto');
    put(older, 'avanzarfit', 'programa');
    expect((await prepareDataDir(current, [old, older])).path, current.path);
    expect(f(current, 'avanzarfit.sqlite').readAsStringSync(), 'base');
    expect(f(current, 'avanzarfit.sqlite-wal').readAsStringSync(), 'cambios');
    expect(f(current, 'photos/a.jpg').readAsStringSync(), 'foto');
    expect(f(current, 'avanzarfit').existsSync(), isFalse);
    expect(f(older, 'avanzarfit.sqlite').existsSync(), isTrue);
    expect(f(current.parent, 'user_data.db').readAsStringSync(), 'otro programa');
  });

  test('si ya hay datos en la carpeta nueva, no los reemplaza', () async {
    put(current, 'avanzarfit.sqlite', 'nueva');
    put(old, 'avanzarfit.sqlite', 'vieja');
    await prepareDataDir(current, [old]);
    expect(f(current, 'avanzarfit.sqlite').readAsStringSync(), 'nueva');
  });

  test('repite una copia interrumpida', () async {
    put(old, 'avanzarfit.sqlite', 'base');
    put(current, 'avanzarfit.sqlite.copia', 'ba');
    put(current, 'avanzarfit.sqlite-wal', 'sobra');
    await prepareDataDir(current, [old]);
    expect(f(current, 'avanzarfit.sqlite').readAsStringSync(), 'base');
    expect(f(current, 'avanzarfit.sqlite-wal').existsSync(), isFalse);
  });

  test('si no puede copiar, sigue con la carpeta anterior', () async {
    put(old, 'avanzarfit.sqlite', 'base');
    // Un archivo ocupa el lugar de la carpeta.
    put(tmp, 'JLMLSoft', 'x');
    expect((await prepareDataDir(current, [old])).path, old.path);
  });

  test('los números de los dibujos conservan los miles', () {
    final svg = File('assets/concepts/es/caloric_balance.svg').readAsStringSync();
    for (final n in ['2.000', '2.400', '2.600']) {
      expect(svg, contains(n));
    }
  });
}
