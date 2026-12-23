import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/units.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../backup/presentation/file_flows.dart';
import '../../timer/presentation/timer_colors.dart';
import '../../timer/presentation/timer_colors_screen.dart';

const _systemLanguage = 'system';

/// Ajustes: idioma, tema, unidades, perfil y copia de seguridad.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value;
    final db = ref.read(databaseProvider);

    if (settings == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.navSettings)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.navSettings)),
      body: ListView(
        children: [
          _SectionHeader(l.settingsAppearance),
          _SegmentedTile<String>(
            key: const Key('settings.language'),
            title: l.settingsLanguage,
            selected: settings.language ?? _systemLanguage,
            segments: {
              _systemLanguage: l.languageSystem,
              'es': l.languageEs,
              'en': l.languageEn,
            },
            onChanged: (v) => db.updateSettings(AppSettingsCompanion(
              language: Value(v == _systemLanguage ? null : v),
            )),
          ),
          _SegmentedTile<AppThemeMode>(
            key: const Key('settings.theme'),
            title: l.settingsTheme,
            selected: settings.themeMode,
            segments: {
              AppThemeMode.system: l.themeSystem,
              AppThemeMode.light: l.themeLight,
              AppThemeMode.dark: l.themeDark,
            },
            onChanged: (v) =>
                db.updateSettings(AppSettingsCompanion(themeMode: Value(v))),
          ),
          _SectionHeader(l.settingsTimers),
          SwitchListTile(
            key: const Key('settings.timerVoice'),
            secondary: const Icon(Icons.record_voice_over_outlined),
            title: Text(l.settingsTimerVoice),
            subtitle: Text(l.settingsTimerVoiceHint),
            value: settings.timerVoice,
            onChanged: (v) => db.updateSettings(AppSettingsCompanion(timerVoice: Value(v))),
          ),
          ListTile(
            key: const Key('settings.timerColors'),
            leading: const Icon(Icons.palette_outlined),
            title: Text(l.timerColorsTitle),
            subtitle: Text(timerSchemeName(l, ref.watch(timerSchemeProvider).id)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Routes.timerColors),
          ),
          _SectionHeader(l.settingsUnits),
          _SegmentedTile<WeightUnit>(
            key: const Key('settings.weightUnit'),
            title: l.settingsWeightUnit,
            selected: settings.weightUnit,
            segments: {WeightUnit.kg: l.unitKg, WeightUnit.lb: l.unitLb},
            onChanged: (v) =>
                db.updateSettings(AppSettingsCompanion(weightUnit: Value(v))),
          ),
          _SegmentedTile<DistanceUnit>(
            key: const Key('settings.distanceUnit'),
            title: l.settingsDistanceUnit,
            selected: settings.distanceUnit,
            segments: {DistanceUnit.km: l.unitKm, DistanceUnit.mi: l.unitMi, DistanceUnit.m: l.unitM},
            onChanged: (v) =>
                db.updateSettings(AppSettingsCompanion(distanceUnit: Value(v))),
          ),
          // Natación: unidad y largo de la piscina, en una sola fila.
          ListTile(
            key: const Key('settings.pool'),
            title: Text(l.settingsPool),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  SegmentedButton<PoolUnit>(
                    key: const Key('settings.poolUnit'),
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: PoolUnit.m, label: Text(l.poolUnitM)),
                      ButtonSegment(value: PoolUnit.yd, label: Text(l.poolUnitYd)),
                    ],
                    selected: {settings.poolUnit},
                    onSelectionChanged: (v) => db.updateSettings(AppSettingsCompanion(poolUnit: Value(v.single))),
                  ),
                  SegmentedButton<int>(
                    key: const Key('settings.poolLength'),
                    showSelectedIcon: false,
                    segments: [
                      for (final n in const [25, 50])
                        ButtonSegment(value: n, label: Text('$n ${Units.poolLabel(settings.poolUnit)}')),
                    ],
                    selected: {settings.poolLength},
                    onSelectionChanged: (v) => db.updateSettings(AppSettingsCompanion(poolLength: Value(v.single))),
                  ),
                ],
              ),
            ),
          ),
          _SectionHeader(l.settingsTraining),
          SwitchListTile(
            key: const Key('settings.progression'),
            title: Text(l.settingsProgression),
            subtitle: Text(l.settingsProgressionHint),
            value: settings.progressionHints,
            onChanged: (v) => db.updateSettings(AppSettingsCompanion(progressionHints: Value(v))),
          ),
          SwitchListTile(
            key: const Key('settings.rir'),
            title: Text(l.settingsRir),
            subtitle: Text(l.settingsRirHint),
            value: settings.rirEnabled,
            onChanged: (v) => db.updateSettings(AppSettingsCompanion(rirEnabled: Value(v))),
          ),
          _SectionHeader(l.settingsData),
          ListTile(
            key: const Key('settings.profile'),
            leading: const Icon(Icons.person_outline),
            title: Text(l.settingsProfile),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Routes.profile),
          ),
          ListTile(
            key: const Key('settings.archived'),
            leading: const Icon(Icons.inventory_2_outlined),
            title: Text(l.archivedTitle),
            subtitle: Text(l.archivedHint),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Routes.archived),
          ),
          ListTile(
            key: const Key('settings.backup.export'),
            leading: const Icon(Icons.save_alt),
            title: Text(l.backupExport),
            subtitle: Text(l.backupExportHint),
            onTap: () => exportBackup(context, ref),
          ),
          ListTile(
            key: const Key('settings.backup.import'),
            leading: const Icon(Icons.upload_file),
            title: Text(l.backupImport),
            subtitle: Text(l.backupImportHint),
            onTap: () => importBackup(context, ref),
          ),
          const Divider(),
          ListTile(
            key: const Key('settings.guide'),
            leading: const Icon(Icons.auto_stories_outlined),
            title: Text(l.settingsGuide),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Routes.guide),
          ),
          ListTile(
            key: const Key('settings.about'),
            leading: const Icon(Icons.info_outline),
            title: Text(l.settingsAbout),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Routes.about),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
      child: Text(
        text,
        style: theme.textTheme.labelLarge
            ?.copyWith(color: theme.colorScheme.primary),
      ),
    );
  }
}

class _SegmentedTile<T extends Object> extends StatelessWidget {
  const _SegmentedTile({
    super.key,
    required this.title,
    required this.selected,
    required this.segments,
    required this.onChanged,
  });

  final String title;
  final T selected;
  final Map<T, String> segments;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: SegmentedButton<T>(
          showSelectedIcon: false,
          segments: [
            for (final e in segments.entries)
              ButtonSegment<T>(value: e.key, label: Text(e.value)),
          ],
          selected: {selected},
          onSelectionChanged: (s) => onChanged(s.single),
        ),
      ),
    );
  }
}
