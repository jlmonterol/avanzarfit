import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database.dart';

/// Base de datos única de la app. En las pruebas se reemplaza por una en
/// memoria con `databaseProvider.overrideWithValue(...)`.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Preferencias del equipo (idioma, tema, unidades), reactivas.
final settingsProvider = StreamProvider<AppSetting>(
  (ref) => ref.watch(databaseProvider).watchSettings(),
);
