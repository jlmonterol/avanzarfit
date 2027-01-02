import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/feedback.dart' show clockProvider;
import '../../../l10n/app_localizations.dart';
import '../../backup/data/auto_backup.dart';
import '../../backup/data/backup_targets.dart';
import '../../backup/domain/backup_plan.dart';
import '../../backup/presentation/auto_backup_settings.dart';
import '../../settings/presentation/settings_screen.dart' show SettingsGroup;
import 'home_section.dart';

/// Aviso en Inicio, solo si hace falta: la copia automática falla o hace mucho
/// que no hay una copia de seguridad.
class HomeBackup extends ConsumerWidget {
  const HomeBackup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(backupPlanProvider);
    final first = ref.watch(firstSessionDateProvider);
    final now = ref.watch(clockProvider)();
    if (plan == null || !first.hasValue || !plan.needsAttention(now, first.value)) {
      return const SizedBox.shrink();
    }
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final failure = plan.failure;
    final auto = ref.watch(backupTargetsProvider).supported;
    final latest = plan.latest;
    void open() => context.push(Routes.settingsGroup(SettingsGroup.backup));
    return HomeSection(
      key: const Key('home.backup'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(failure == null ? Icons.shield_outlined : Icons.error_outline,
              color: failure == null ? theme.colorScheme.primary : theme.colorScheme.error),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(failure == null ? l.backupRemindTitle : l.backupFailTitle,
                    style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  failure != null
                      ? backupFailureText(l, failure)
                      : latest == null
                          ? l.backupRemindNever
                          : l.backupRemindOld(BackupPlan.daysBetween(latest, now)),
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton.tonal(
                      key: const Key('home.backup.open'),
                      onPressed: open,
                      child: Text(failure != null
                          ? l.backupFailAction
                          : auto
                              ? l.backupRemindAction
                              : l.backupExport),
                    ),
                    if (failure == null)
                      TextButton(
                        key: const Key('home.backup.later'),
                        onPressed: () => ref.read(autoBackupProvider).update((p) =>
                            p.snoozed(now.add(const Duration(days: BackupPlan.remindAfterDays)))),
                        child: Text(l.backupRemindLater),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
