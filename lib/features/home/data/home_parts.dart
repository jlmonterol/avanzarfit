import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../domain/home_part.dart';

/// Los apartados que la persona ve en Inicio.
final homePartsProvider = Provider<Set<HomePart>>((ref) =>
    HomePart.decode(ref.watch(settingsProvider.select((s) => s.value?.homeParts)) ?? ''));

/// Muestra o quita un apartado de Inicio.
Future<void> setHomePart(AppDatabase db, HomePart part, bool visible) => db.transaction(() async {
      final now = HomePart.decode((await db.select(db.appSettings).getSingle()).homeParts);
      visible ? now.add(part) : now.remove(part);
      await db.updateSettings(AppSettingsCompanion(homeParts: Value(HomePart.encode(now))));
    });
