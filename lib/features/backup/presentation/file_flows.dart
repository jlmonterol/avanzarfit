import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/dates.dart';
import '../../../core/feedback.dart' show clockProvider;
import '../../../core/file_io.dart';
import '../../../core/labels.dart';
import '../../../data/backup/backup_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../routines/data/routine_share.dart';
import '../data/auto_backup.dart';

/// Flujos de archivos: copia de seguridad y compartir rutinas.

void _snack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

String _errorText(AppLocalizations l, BackupError e, {required bool routines}) => switch (e) {
      BackupError.notJson => l.fileErrorNotJson,
      BackupError.wrongFormat =>
        routines ? l.fileErrorWrongFormatRoutines : l.fileErrorWrongFormatBackup,
      BackupError.newerVersion => l.fileErrorNewer,
      BackupError.corrupt => l.fileErrorCorrupt,
    };

/// Devuelve si se guardó.
Future<bool> _save(
  BuildContext context,
  Future<SaveResult> Function() action,
  String doneText,
) async {
  final l = AppLocalizations.of(context);
  try {
    final result = await action();
    if (context.mounted) {
      switch (result) {
        case Saved():
          _snack(context, doneText);
        case SavedAt(:final path):
          _snack(context, l.fileSavedAt(path));
        case Cancelled():
          break;
      }
    }
    return result is! Cancelled;
  } catch (_) {
    if (context.mounted) _snack(context, l.fileErrorSave);
    return false;
  }
}

Future<String?> _open(BuildContext context, WidgetRef ref) async {
  try {
    return await ref.read(fileIoProvider).open();
  } catch (_) {
    if (context.mounted) _snack(context, AppLocalizations.of(context).fileErrorOpen);
    return null;
  }
}

Future<void> exportBackup(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final zip = await ref.read(backupServiceProvider).exportZip();
  if (!context.mounted) return;
  final auto = ref.read(autoBackupProvider);
  final now = ref.read(clockProvider)();
  if (await _save(context,
      () => ref.read(fileIoProvider).saveBytes(backupFileName(DateTime.now()), zip), l.backupSaved)) {
    await auto.update((p) => p.exported(now));
  }
}

/// Devuelve si se importó. Con [intoEmpty] (primera vez en este equipo) no
/// pregunta cómo importarla: no hay datos que combinar ni reemplazar.
Future<bool> importBackup(BuildContext context, WidgetRef ref, {bool intoEmpty = false}) async {
  final l = AppLocalizations.of(context);
  final service = ref.read(backupServiceProvider);
  final Uint8List? bytes;
  try {
    bytes = await ref.read(fileIoProvider).openBytes();
  } catch (_) {
    if (context.mounted) _snack(context, l.fileErrorOpen);
    return false;
  }
  if (bytes == null || !context.mounted) return false;
  final ParsedBackup parsed;
  try {
    parsed = service.parseBytes(bytes);
  } on BackupFormatException catch (e) {
    _snack(context, _errorText(l, e.reason, routines: false));
    return false;
  }

  final mode = intoEmpty
      ? ImportMode.merge
      : await showDialog<ImportMode>(
          context: context,
          builder: (context) => _ImportModeDialog(summary: parsed.summary),
        );
  if (mode == null || !context.mounted) return false;
  if (mode == ImportMode.replace) {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.backupReplace),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.backupReplaceConfirm),
            const SizedBox(height: 12),
            Text(l.backupReplaceTip, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(
            key: const Key('backup.replace.confirm'),
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.backupReplace),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return false;
  }
  try {
    await service.import(parsed, mode);
    if (context.mounted) _snack(context, l.backupImported);
    return true;
  } catch (_) {
    if (context.mounted) _snack(context, l.fileErrorCorrupt);
    return false;
  }
}

class _ImportModeDialog extends StatelessWidget {
  const _ImportModeDialog({required this.summary});
  final BackupSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget option(ImportMode mode, IconData icon, String title, String hint) => Card(
          margin: const EdgeInsets.only(top: 8),
          child: ListTile(
            key: Key('backup.mode.${mode.name}'),
            leading: Icon(icon),
            title: Text(title),
            subtitle: Text(hint),
            onTap: () => Navigator.pop(context, mode),
          ),
        );
    return AlertDialog(
      title: Text(l.backupImportTitle),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                summary.exportedAt == null
                    ? l.backupContentsUnknownDate
                    : l.backupContents(formatDay(context, summary.exportedAt!.toLocal())),
                style: theme.textTheme.titleSmall,
              ),
              Text(l.backupCounts(summary.sessions, summary.routines, summary.customExercises,
                  summary.bodyWeights)),
              if (summary.photos > 0) Text(l.backupPhotoCount(summary.photos)),
              const SizedBox(height: 16),
              Text(l.backupHowTitle, style: theme.textTheme.titleSmall),
              option(ImportMode.merge, Icons.merge_type, l.backupMerge, l.backupMergeHint),
              option(ImportMode.replace, Icons.swap_horiz, l.backupReplace, l.backupReplaceHint),
            ],
          ),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel))],
    );
  }
}

Future<void> shareRoutine(BuildContext context, WidgetRef ref, String routineId, String name) async {
  final l = AppLocalizations.of(context);
  final json = await ref.read(routineShareServiceProvider).exportRoutine(routineId);
  if (!context.mounted) return;
  await _save(context, () => ref.read(fileIoProvider).share(routineFileName(name), json),
      l.routineShared);
}

Future<void> shareSplit(BuildContext context, WidgetRef ref, String splitId, String name) async {
  final l = AppLocalizations.of(context);
  final json = await ref.read(routineShareServiceProvider).exportSplit(splitId);
  if (!context.mounted) return;
  await _save(context, () => ref.read(fileIoProvider).share(routineFileName(name), json),
      l.routineShared);
}

Future<void> importRoutines(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final service = ref.read(routineShareServiceProvider);
  final text = await _open(context, ref);
  if (text == null || !context.mounted) return;
  final SharedRoutinesPreview preview;
  try {
    preview = await service.preview(text);
  } on BackupFormatException catch (e) {
    if (context.mounted) _snack(context, _errorText(l, e.reason, routines: true));
    return;
  }
  if (!context.mounted) return;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.routinesImportTitle),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (preview.splitName != null)
                Text(l.routinesImportSplit(preview.splitName!, l.splitTypeName(preview.splitType!)),
                    style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(l.routinesImportRoutines(preview.routineNames.join(', '))),
              if (preview.newExercises.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(l.routinesImportNewExercises(preview.newExercises.join(', '))),
              ],
              const SizedBox(height: 12),
              Text(l.routinesImportNote, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
        FilledButton(
          key: const Key('routines.import.confirm'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.routinesImportAction),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  try {
    final n = await service.import(text);
    if (context.mounted) _snack(context, l.routinesImported(n));
  } catch (_) {
    if (context.mounted) _snack(context, l.fileErrorCorrupt);
  }
}
