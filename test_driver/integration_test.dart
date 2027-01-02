import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Recibe las capturas de `integration_test/app_test.dart` y las guarda en la
/// carpeta de la variable SHOTS (por defecto, `build/capturas`).
Future<void> main() {
  final dir = Directory(Platform.environment['SHOTS'] ?? 'build/capturas')..createSync(recursive: true);
  return integrationDriver(
    onScreenshot: (name, bytes, [args]) async {
      File('${dir.path}/$name.png').writeAsBytesSync(bytes);
      return true;
    },
  );
}
