import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Recibe las capturas de `integration_test/` y las guarda en la carpeta de la
/// variable SHOTS (por defecto, `build/capturas`).
Future<void> main() {
  final dir = Platform.environment['SHOTS'] ?? 'build/capturas';
  return integrationDriver(
    onScreenshot: (name, bytes, [args]) async {
      (File('$dir/$name.png')..parent.createSync(recursive: true)).writeAsBytesSync(bytes);
      return true;
    },
  );
}
