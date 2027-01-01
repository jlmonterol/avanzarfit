import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/feedback.dart' show clockProvider;
import '../../../data/backup/backup_service.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../domain/backup_plan.dart';
import 'backup_targets.dart';

/// Resultado de pedir una copia automática.
enum AutoBackupResult { done, failed, empty, skipped }

/// Hace las copias automáticas y guarda cómo van.
class AutoBackup {
  AutoBackup(this._db, this._backup, this._targets, this._now, {this.background = true});
  final AppDatabase _db;
  final BackupService _backup;
  final BackupTargets _targets;
  final DateTime Function() _now;

  /// Armar el ZIP fuera del hilo de la pantalla (en las pruebas no).
  final bool background;

  Future<AutoBackupResult>? _running;

  /// Nombre fijo del archivo que se actualiza en la nube.
  static const cloudFileName = 'AvanzarFIT_copia_automatica.zip';

  static String folderFileName(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return 'AvanzarFIT_auto_${t.year}-${two(t.month)}-${two(t.day)}_${two(t.hour)}${two(t.minute)}.zip';
  }

  Future<BackupPlan> plan() async =>
      BackupPlan.decode((await _db.select(_db.appSettings).getSingle()).backupJson);

  /// Cambia el plan sin pisar otro cambio hecho al mismo tiempo.
  Future<void> update(BackupPlan Function(BackupPlan) change) => _db.transaction(() async {
        final next = change(await plan());
        await _db.updateSettings(AppSettingsCompanion(backupJson: Value(next.encode())));
      });

  Future<void> setTarget(PickedTarget t, {required bool cloud}) async {
    final old = (await plan()).target;
    await update((p) => p.withTarget(t.id, t.label, cloud: cloud));
    if (old != null && old != t.id) await _release(old);
  }

  Future<void> turnOff() async {
    final old = (await plan()).target;
    await update((p) => p.withoutTarget());
    if (old != null) await _release(old);
  }

  Future<void> _release(String target) async {
    try {
      await _targets.release(target);
    } catch (_) {
      // El permiso ya no existía.
    }
  }

  /// Hace la copia si toca, o siempre con [force]. Nunca hace dos a la vez.
  Future<AutoBackupResult> run({bool force = false}) =>
      _running ??= _run(force).whenComplete(() => _running = null);

  Future<AutoBackupResult> _run(bool force) async {
    final plan = await this.plan();
    final now = _now();
    if (!plan.enabled || !(force || plan.due(now))) return AutoBackupResult.skipped;
    // Sin datos no se copia: no se cambia una copia buena por una vacía.
    if (!await _hasData()) return AutoBackupResult.empty;
    final String id;
    try {
      final zip = await _backup.exportZip(now: now, background: background);
      id = await _targets.write(plan, plan.cloud ? cloudFileName : folderFileName(now), zip);
    } catch (e) {
      final failure = e is BackupTargetException ? e.failure : BackupFailure.io;
      await update((p) => p.target == plan.target ? p.failed(failure) : p);
      return AutoBackupResult.failed;
    }
    var extra = const <BackupFile>[];
    await update((p) {
      // Se cambió de destino mientras se guardaba: esa copia ya no cuenta.
      if (p.target != plan.target) return p;
      final (next, old) = p.succeeded(id, now);
      extra = old;
      return next;
    });
    for (final f in extra) {
      try {
        await _targets.delete(f.id);
      } catch (_) {
        // Una copia vieja que no se deja borrar no daña la nueva.
      }
    }
    return AutoBackupResult.done;
  }

  Future<bool> _hasData() async {
    final row = await _db
        .customSelect('SELECT EXISTS(SELECT 1 FROM sessions) OR EXISTS(SELECT 1 FROM routines) OR '
            'EXISTS(SELECT 1 FROM body_weight_entries) OR EXISTS(SELECT 1 FROM food_entries) OR '
            'EXISTS(SELECT 1 FROM body_measurements) OR EXISTS(SELECT 1 FROM progress_photos) AS ok')
        .getSingle();
    return row.read<bool>('ok');
  }
}

/// Armar el ZIP en otro hilo. Las pruebas de pantalla lo apagan.
final backupInBackgroundProvider = Provider<bool>((ref) => true);

final autoBackupProvider = Provider<AutoBackup>((ref) => AutoBackup(
      ref.watch(databaseProvider),
      ref.watch(backupServiceProvider),
      ref.watch(backupTargetsProvider),
      ref.watch(clockProvider),
      background: ref.watch(backupInBackgroundProvider),
    ));

/// El plan de copias de este equipo (null mientras se leen los ajustes).
final backupPlanProvider = Provider<BackupPlan?>((ref) {
  final settings = ref.watch(settingsProvider).value;
  return settings == null ? null : BackupPlan.decode(settings.backupJson);
});

/// Fecha del primer entrenamiento (null si no hay).
final firstSessionDateProvider = StreamProvider<DateTime?>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.sessions)
        ..orderBy([(s) => OrderingTerm.asc(s.startedAt)])
        ..limit(1))
      .watchSingleOrNull()
      .map((s) => s?.startedAt);
});
