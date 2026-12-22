import 'dart:convert';
import 'dart:typed_data';

import 'package:avanzarfit/core/file_io.dart';
import 'package:avanzarfit/core/photos/photo_picker.dart';
import 'package:avanzarfit/core/photos/photo_store.dart';
import 'package:image/image.dart' as img;
import 'package:avanzarfit/app/app.dart';
import 'package:avanzarfit/app/intro.dart';
import 'package:avanzarfit/core/feedback.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/data/db/database_provider.dart';
import 'package:avanzarfit/features/catalog/data/catalog_repository.dart';
import 'package:avanzarfit/features/welcome/welcome_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Monta la app con una base en memoria y un tamaño de pantalla dado, y
/// espera a que se cargue el catálogo inicial.
/// Reloj simulado que las pruebas avanzan a mano.
class FakeClock {
  DateTime now = DateTime(2026, 12, 21, 18);
  void advance(Duration d) => now = now.add(d);
}

Future<AppDatabase> pumpApp(
  WidgetTester tester,
  Size size, {
  FakeClock? clock,
  SilentFeedback? feedback,
  FakeFileIo? files,
  MemoryPhotoStore? photos,
  FakePhotoPicker? picker,
  bool intro = false,
  bool welcome = false,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.localesTestValue = const [Locale('es')];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);

  final db = AppDatabase(NativeDatabase.memory());
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      introEnabledProvider.overrideWithValue(intro),
      welcomeEnabledProvider.overrideWithValue(welcome),
      feedbackProvider.overrideWithValue(feedback ?? SilentFeedback()),
      if (clock != null) clockProvider.overrideWithValue(() => clock.now),
      fileIoProvider.overrideWithValue(files ?? FakeFileIo()),
      photoStoreProvider.overrideWithValue(photos ?? MemoryPhotoStore()),
      photoPickerProvider.overrideWithValue(picker ?? FakePhotoPicker()),
      ...overrides,
    ],
  );
  // Cargar el catálogo antes de montar la app y en tiempo real: si se crea
  // dentro del reloj simulado de la prueba, la espera nunca termina.
  await tester.runAsync(() => container.read(seedCatalogProvider.future));
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: const AvanzarFitApp(),
  ));
  // El intro tiene una animación sin fin: con él solo se avanza un cuadro.
  intro ? await tester.pump() : await tester.pumpAndSettle();
  addTearDown(() async {
    // Desmontar primero para cerrar las consultas reactivas de drift.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    container.dispose();
    // Dejar terminar en el reloj simulado las consultas que quedaron en
    // curso al cancelar los streams; si no, cerrar la base espera por ellas.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // Cerrar fuera del reloj simulado de la prueba, o la espera no termina.
    await tester.runAsync(db.close);
  });
  return db;
}

/// Ejecuta [f] en el reloj simulado de la prueba (como la app), avanzando
/// fotogramas hasta que termine. Con runAsync las transacciones de drift no
/// terminan mientras la app escucha la base.
Future<T> inApp<T>(WidgetTester tester, Future<T> Function() f) async {
  late T result;
  var done = false;
  f().then((v) {
    result = v;
    done = true;
  });
  for (var i = 0; i < 200 && !done; i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
  expect(done, isTrue, reason: 'la operación con la base no terminó');
  return result;
}

/// Archivos simulados: guarda en memoria y "abre" lo que se le dé (texto o
/// bytes).
class FakeFileIo extends FileIo {
  FakeFileIo();
  final saved = <String, Uint8List>{};
  Object? toOpen;

  @override
  Future<SaveResult> saveBytes(String fileName, Uint8List bytes) async {
    saved[fileName] = bytes;
    return const Saved();
  }

  @override
  Future<SaveResult> share(String fileName, String text) => save(fileName, text);

  @override
  Future<SaveResult> shareBytes(String fileName, Uint8List bytes) => saveBytes(fileName, bytes);

  @override
  Future<Uint8List?> openBytes() async => switch (toOpen) {
        final String text => utf8.encode(text),
        final Uint8List bytes => bytes,
        _ => null,
      };
}

/// Foto simulada: devuelve una imagen pequeña generada.
class FakePhotoPicker extends PhotoPicker {
  FakePhotoPicker({this.camera = true});
  bool camera;
  int picks = 0;

  @override
  Future<bool> hasCamera() async => camera;

  @override
  Future<Uint8List?> pick(BuildContext context, PhotoSource source) async {
    picks++;
    return testJpeg(color: picks);
  }

  @override
  Future<Uint8List> process(Uint8List raw, {bool square = false}) async => raw;
}

/// JPEG de 4×4 de un color.
Uint8List testJpeg({int color = 1}) {
  final image = img.Image(width: 4, height: 4)
    ..clear(img.ColorRgb8(color * 40 % 256, 100, 150));
  return img.encodeJpg(image);
}
