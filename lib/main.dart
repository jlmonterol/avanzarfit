import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/data_dir.dart';
import 'core/photos/photo_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Las fotos van junto a la base de datos, en la carpeta de datos de la app.
  final dataDir = await appDataDirectory();
  runApp(ProviderScope(
    overrides: [photoStoreProvider.overrideWithValue(FilePhotoStore(dataDir.path))],
    child: const AvanzarFitApp(),
  ));
}
