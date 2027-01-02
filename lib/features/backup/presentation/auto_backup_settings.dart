import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/dates.dart';
import '../../../core/feedback.dart' show clockProvider;
import '../../../l10n/app_localizations.dart';
import '../data/auto_backup.dart';
import '../data/backup_targets.dart';
import '../domain/backup_plan.dart';

/// «hoy, 17:30», «ayer, 17:30» o la fecha con la hora.
String backupWhen(BuildContext context, DateTime at, DateTime now) {
  final l = AppLocalizations.of(context);
  final local = at.toLocal();
  final time = TimeOfDay.fromDateTime(local).format(context);
  return switch (BackupPlan.daysBetween(local, now)) {
    0 => l.backupToday(time),
    1 when local.isBefore(now) => l.backupYesterday(time),
    _ => l.backupOnDay(formatDay(context, local), time),
  };
}

String backupFailureText(AppLocalizations l, BackupFailure f) => switch (f) {
      BackupFailure.permission => l.backupFailPermission,
      BackupFailure.missing => l.backupFailMissing,
      BackupFailure.io => l.backupFailIo,
    };

/// Copia automática en Ajustes: cómo va, dónde se guarda y cada cuánto.
class AutoBackupSettings extends ConsumerStatefulWidget {
  const AutoBackupSettings({super.key});

  @override
  ConsumerState<AutoBackupSettings> createState() => _AutoBackupSettingsState();
}

class _AutoBackupSettingsState extends ConsumerState<AutoBackupSettings> {
  bool _busy = false;

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  /// Pide el destino y hace la primera copia de una vez: así se sabe que
  /// funciona.
  Future<void> _choose() async {
    final l = AppLocalizations.of(context);
    final targets = ref.read(backupTargetsProvider);
    var cloud = false;
    if (targets.supportsCloud) {
      final choice = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => const _TargetSheet(),
      );
      if (choice == null || !mounted) return;
      cloud = choice;
    }
    try {
      final picked = cloud
          ? await targets.pickCloudFile(AutoBackup.cloudFileName)
          : await targets.pickFolder(l.backupPickFolder);
      if (picked == null || !mounted) return;
      await ref.read(autoBackupProvider).setTarget(picked, cloud: cloud);
    } catch (_) {
      if (mounted) _snack(l.backupPickError);
      return;
    }
    if (mounted) await _copyNow();
  }

  Future<void> _copyNow() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    final result = await ref.read(autoBackupProvider).run(force: true);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case AutoBackupResult.done:
        _snack(l.backupSaved);
      case AutoBackupResult.empty:
        _snack(l.backupNothingYet);
      // El motivo queda escrito en la tarjeta.
      case AutoBackupResult.failed || AutoBackupResult.skipped:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final plan = ref.watch(backupPlanProvider) ?? const BackupPlan();
    final auto = ref.read(autoBackupProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StatusCard(
          plan: plan,
          busy: _busy,
          now: ref.watch(clockProvider)(),
          desktop: !ref.read(backupTargetsProvider).supportsCloud,
        ),
        if (ref.read(backupTargetsProvider).supported)
          SwitchListTile(
            key: const Key('settings.backup.auto'),
            secondary: const Icon(Icons.autorenew),
            title: Text(l.backupAuto),
            subtitle: Text(l.backupAutoHint),
            value: plan.enabled,
            onChanged: _busy ? null : (on) => on ? _choose() : auto.turnOff(),
          ),
        if (plan.enabled) ...[
          ListTile(
            key: const Key('settings.backup.target'),
            leading: Icon(plan.cloud ? Icons.cloud_outlined : Icons.folder_outlined),
            title: Text(l.backupWhere),
            subtitle: Text(plan.label.isEmpty ? l.backupChosenPlace : plan.label),
            trailing: const Icon(Icons.chevron_right),
            onTap: _busy ? null : _choose,
          ),
          ListTile(
            title: Text(l.backupHowOften),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<int>(
                key: const Key('settings.backup.days'),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: 1, label: Text(l.backupDaily)),
                  ButtonSegment(value: 7, label: Text(l.backupWeekly)),
                  ButtonSegment(value: 30, label: Text(l.backupMonthly)),
                ],
                selected: {plan.days},
                onSelectionChanged: (v) => auto.update((p) => p.withDays(v.single)),
              ),
            ),
          ),
          ListTile(
            key: const Key('settings.backup.now'),
            leading: const Icon(Icons.backup_outlined),
            title: Text(l.backupNow),
            onTap: _busy ? null : _copyNow,
          ),
        ],
        const Divider(height: 24),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.plan, required this.busy, required this.now, required this.desktop});
  final bool desktop;
  final BackupPlan plan;
  final bool busy;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final failure = busy ? null : plan.failure;
    final latest = plan.latest;
    final (background, color, icon) = failure != null
        ? (cs.errorContainer, cs.onErrorContainer, Icons.error_outline)
        : latest == null
            ? (cs.surfaceContainerHigh, cs.onSurface, Icons.shield_outlined)
            : (cs.primaryContainer, cs.onPrimaryContainer, Icons.verified_user_outlined);
    final date = latest == null ? l.backupNone : l.backupLast(backupWhen(context, latest, now));
    return Card(
      key: const Key('settings.backup.status'),
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      elevation: 0,
      color: background,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            busy
                ? SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 3, color: color))
                : Icon(icon, color: color),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(busy ? l.backupSaving : failure != null ? l.backupFailTitle : date,
                      style: theme.textTheme.titleSmall?.copyWith(color: color)),
                  if (!busy) ...[
                    const SizedBox(height: 2),
                    Text(
                      failure != null
                          ? '${backupFailureText(l, failure)}\n$date'
                          : !plan.enabled
                              ? l.backupOffNote
                              : plan.cloud
                                  ? l.backupCloudNote
                                  : desktop
                                      ? l.backupFolderNoteDesktop(BackupPlan.keep)
                                      : l.backupFolderNote(BackupPlan.keep),
                      style: theme.textTheme.bodySmall?.copyWith(color: color),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Android: nube o carpeta del teléfono, con lo que protege cada una.
class _TargetSheet extends StatelessWidget {
  const _TargetSheet();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget option(String key, bool cloud, IconData icon, String title, String hint) => ListTile(
          key: Key(key),
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(hint),
          onTap: () => Navigator.pop(context, cloud),
        );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(l.backupWhereTitle, style: Theme.of(context).textTheme.titleLarge),
            ),
            option('backup.target.cloud', true, Icons.cloud_outlined, l.backupToCloud, l.backupToCloudHint),
            option('backup.target.folder', false, Icons.folder_outlined, l.backupToFolder,
                l.backupToFolderHint(BackupPlan.keep)),
          ],
        ),
      ),
    );
  }
}
