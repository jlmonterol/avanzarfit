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
import 'package:avanzarfit/features/achievements/presentation/celebration.dart';
import 'package:avanzarfit/features/backup/data/auto_backup.dart';
import 'package:avanzarfit/features/catalog/data/catalog_repository.dart';
import 'package:avanzarfit/features/welcome/welcome_screen.dart';
import 'package:avanzarfit/features/home/domain/home_part.dart';
import 'package:drift/drift.dart' show Value;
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
  bool celebrate = false,
  // Como alguien nuevo, Inicio solo trae el consejo.
  bool allHomeParts = true,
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
      celebrationsEnabledProvider.overrideWithValue(celebrate),
      feedbackProvider.overrideWithValue(feedback ?? SilentFeedback()),
      if (clock != null) clockProvider.overrideWithValue(() => clock.now),
      backupInBackgroundProvider.overrideWithValue(false),
      fileIoProvider.overrideWithValue(files ?? FakeFileIo()),
      photoStoreProvider.overrideWithValue(photos ?? MemoryPhotoStore()),
      photoPickerProvider.overrideWithValue(picker ?? FakePhotoPicker()),
      ...overrides,
    ],
  );
  // Cargar el catálogo antes de montar la app y en tiempo real: si se crea
  // dentro del reloj simulado de la prueba, la espera nunca termina.
  await tester.runAsync(() => container.read(seedCatalogProvider.future));
  if (allHomeParts) {
    await tester.runAsync(() => db.updateSettings(
        AppSettingsCompanion(homeParts: Value(HomePart.encode(HomePart.values.toSet())))));
  }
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

/// Lleva a la vista el elemento con esa clave y lo toca (p. ej. un recuadro de
/// Ajustes).
Future<void> tapKeyIn(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key)).last;
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

/// Si una imagen de reporte trae el logo (su celeste vivo) arriba a la derecha.
bool hasReportLogo(Uint8List png) {
  final image = img.decodePng(png)!;
  var cyan = 0;
  for (var y = 0; y < 330; y++) {
    for (var x = image.width * 3 ~/ 4; x < image.width; x++) {
      final p = image.getPixel(x, y);
      if (p.r < 70 && p.g > 150 && p.b > 220) cyan++;
    }
  }
  return cyan > 300;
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
