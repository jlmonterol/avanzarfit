import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/workout_notification.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../backup/data/auto_backup.dart';
import '../../backup/presentation/auto_backup_settings.dart';
import '../../backup/presentation/file_flows.dart';
import '../../home/data/home_parts.dart';
import '../../home/domain/home_part.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/presentation/photo_widgets.dart';
import '../../reminder/reminder.dart';
import '../../timer/presentation/timer_colors.dart';
import '../../timer/presentation/timer_colors_screen.dart';
import '../../workout/presentation/rest_alerts.dart';
import 'app_colors_screen.dart';

const _systemLanguage = 'system';

/// Grupos de Ajustes que se abren en su propia pantalla.
enum SettingsGroup { home, units, training, timer, backup, help }

String _groupTitle(AppLocalizations l, SettingsGroup g) => switch (g) {
      SettingsGroup.home => l.settingsHomeTile,
      SettingsGroup.units => l.settingsUnits,
      SettingsGroup.training => l.settingsTraining,
      SettingsGroup.timer => l.settingsTimerTile,
      SettingsGroup.backup => l.settingsBackupTile,
      SettingsGroup.help => l.settingsHelpTile,
    };

String _poolLength(AppLocalizations l, int n, PoolUnit unit) =>
    unit == PoolUnit.m ? l.poolLengthM(n) : l.poolLengthYd(n);

/// Un nombre largo se encoge en vez de partirse en dos líneas.
Widget _segmentLabel(String text) =>
    FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1, softWrap: false));

/// Ajustes: el perfil, la apariencia (tema, idioma y colores) y un panel con lo demás. Cada recuadro muestra
/// lo que está elegido.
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

    final distance = switch (settings.distanceUnit) {
      DistanceUnit.km => l.unitKm,
      DistanceUnit.mi => l.unitMi,
      DistanceUnit.m => l.unitM,
    };
    _Tile group(SettingsGroup g, IconData icon, String hint) => _Tile(
          key: Key('settings.group.${g.name}'),
          icon: icon,
          title: _groupTitle(l, g),
          hint: hint,
          onTap: () => context.push(Routes.settingsGroup(g)),
        );
    final tiles = [
      group(SettingsGroup.home, Icons.home_outlined, l.settingsHomeTileHint),
      group(
          SettingsGroup.units,
          Icons.straighten,
          '${settings.weightUnit == WeightUnit.kg ? l.unitKg : l.unitLb} · $distance · '
          '${_poolLength(l, settings.poolLength, settings.poolUnit)}'),
      group(SettingsGroup.training, Icons.fitness_center, l.settingsTrainingTile),
      group(
          SettingsGroup.timer,
          Icons.timer_outlined,
          '${settings.timerVoice ? l.settingsVoiceOn : l.settingsVoiceOff} · '
          '${timerSchemeName(l, ref.watch(timerSchemeProvider).id)}'),
      group(
          SettingsGroup.backup,
          Icons.save_alt,
          switch (ref.watch(backupPlanProvider)) {
            final p? when p.failure != null => l.settingsBackupTileFail,
            final p? when p.enabled => l.settingsBackupTileOn,
            _ => l.settingsBackupTileHint,
          }),
      _Tile(
        key: const Key('settings.archived'),
        icon: Icons.inventory_2_outlined,
        title: l.archivedTitle,
        hint: l.settingsArchivedTileHint,
        onTap: () => context.push(Routes.archived),
      ),
      group(SettingsGroup.help, Icons.menu_book_outlined, l.settingsHelpTileHint),
      _Tile(
        key: const Key('settings.about'),
        icon: Icons.info_outline,
        title: l.settingsAbout,
        hint: l.settingsAboutTileHint,
        onTap: () => context.push(Routes.about),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l.navSettings)),
      body: LayoutBuilder(builder: (context, box) {
        final columns = box.maxWidth >= 760 ? 4 : 2;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _ProfileCard(),
                    const SizedBox(height: 12),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _SegmentedTile<AppThemeMode>(
                              key: const Key('settings.theme'),
                              title: l.settingsTheme,
                              selected: settings.themeMode,
                              segments: {
                                AppThemeMode.system: l.themeSystem,
                                AppThemeMode.light: l.themeLight,
                                AppThemeMode.dark: l.themeDark,
                              },
                              onChanged: (v) => db.updateSettings(AppSettingsCompanion(themeMode: Value(v))),
                            ),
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
                            ListTile(
                              key: const Key('settings.appColors'),
                              leading: const Icon(Icons.palette_outlined),
                              title: Text(l.appColorsTitle),
                              subtitle: Text(appColorName(l, AppColor.byName(settings.appColor))),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => context.push(Routes.appColors),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (var i = 0; i < tiles.length; i += columns)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var j = i; j < i + columns; j++) ...[
                                if (j > i) const SizedBox(width: 12),
                                Expanded(child: tiles[j]),
                              ],
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

/// Foto y nombre; abre el perfil.
class _ProfileCard extends ConsumerWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;
    final profile = ref.watch(profileProvider).value;
    final name = '${profile?.firstName ?? ''} ${profile?.lastName ?? ''}'.trim();
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.primaryContainer,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        key: const Key('settings.profile'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        // Borde para que las iniciales no se pierdan sobre el mismo color.
        leading: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: 1.5)),
          child: const ProfileAvatar(radius: 24),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.settingsProfile,
                style: name.isEmpty
                    ? theme.textTheme.titleMedium?.copyWith(color: color)
                    : theme.textTheme.labelLarge?.copyWith(color: color, fontWeight: FontWeight.w700)),
            if (name.isNotEmpty)
              Text(name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(color: color)),
          ],
        ),
        subtitle: Text(l.settingsProfileHint, style: theme.textTheme.bodySmall?.copyWith(color: color)),
        trailing: Icon(Icons.chevron_right, color: color),
        onTap: () => context.push(Routes.profile),
      ),
    );
  }
}

/// Recuadro del panel: ícono, nombre y lo que hay elegido o contiene.
class _Tile extends StatelessWidget {
  const _Tile({super.key, required this.icon, required this.title, required this.hint, required this.onTap});
  final IconData icon;
  final String title, hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon, size: 22, color: cs.onPrimaryContainer),
                ),
                const SizedBox(height: 10),
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(hint, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Las opciones de un grupo de Ajustes.
class SettingsGroupScreen extends ConsumerWidget {
  const SettingsGroupScreen({super.key, required this.group});
  final SettingsGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value;
    final db = ref.read(databaseProvider);
    return Scaffold(
      appBar: AppBar(title: Text(_groupTitle(l, group))),
      body: settings == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: _options(context, ref, l, settings, db),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  List<Widget> _options(
          BuildContext context, WidgetRef ref, AppLocalizations l, AppSetting settings, AppDatabase db) =>
      switch (group) {
        SettingsGroup.home => [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(l.homePartsHint, style: Theme.of(context).textTheme.bodyMedium),
            ),
            for (final p in HomePart.values)
              SwitchListTile(
                key: Key('settings.home.${p.name}'),
                secondary: Icon(switch (p) {
                  HomePart.week => Icons.calendar_view_week,
                  HomePart.next => Icons.emoji_events_outlined,
                  HomePart.goals => Icons.flag_outlined,
                  HomePart.food => Icons.restaurant_menu,
                  HomePart.last => Icons.history,
                  HomePart.tip => Icons.lightbulb_outline,
                }),
                title: Text(switch (p) {
                  HomePart.week => l.homePartWeek,
                  HomePart.next => l.homePartNext,
                  HomePart.goals => l.goalsTitle,
                  HomePart.food => l.homePartFood,
                  HomePart.last => l.homeLastWorkout,
                  HomePart.tip => l.homePartTip,
                }),
                subtitle: Text(switch (p) {
                  HomePart.week => l.homePartWeekHint,
                  HomePart.next => l.homePartNextHint,
                  HomePart.goals => l.homePartGoalsHint,
                  HomePart.food => l.foodOnHomeHint,
                  HomePart.last => l.homePartLastHint,
                  HomePart.tip => l.homePartTipHint,
                }),
                value: ref.watch(homePartsProvider).contains(p),
                onChanged: (v) => setHomePart(db, p, v),
              ),
          ],
        SettingsGroup.units => [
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
                        ButtonSegment(value: PoolUnit.m, label: _segmentLabel(l.poolUnitM)),
                        ButtonSegment(value: PoolUnit.yd, label: _segmentLabel(l.poolUnitYd)),
                      ],
                      selected: {settings.poolUnit},
                      onSelectionChanged: (v) => db.updateSettings(AppSettingsCompanion(poolUnit: Value(v.single))),
                    ),
                    SegmentedButton<int>(
                      key: const Key('settings.poolLength'),
                      showSelectedIcon: false,
                      segments: [
                        for (final n in const [25, 50])
                          ButtonSegment(value: n, label: _segmentLabel(_poolLength(l, n, settings.poolUnit))),
                      ],
                      selected: {settings.poolLength},
                      onSelectionChanged: (v) => db.updateSettings(AppSettingsCompanion(poolLength: Value(v.single))),
                    ),
                  ],
                ),
              ),
            ),
          ],
        SettingsGroup.training => [
            SwitchListTile(
              key: const Key('settings.progression'),
              title: Text(l.settingsProgression),
              subtitle: Text(l.settingsProgressionHint),
              value: settings.progressionHints,
              onChanged: (v) => db.updateSettings(AppSettingsCompanion(progressionHints: Value(v))),
            ),
            SwitchListTile(
              key: const Key('settings.celebrations'),
              title: Text(l.settingsCelebrations),
              subtitle: Text(l.settingsCelebrationsHint),
              value: settings.celebrations,
              onChanged: (v) => db.updateSettings(AppSettingsCompanion(celebrations: Value(v))),
            ),
            SwitchListTile(
              key: const Key('settings.rir'),
              title: Text(l.settingsRir),
              subtitle: Text(l.settingsRirHint),
              value: settings.rirEnabled,
              onChanged: (v) => db.updateSettings(AppSettingsCompanion(rirEnabled: Value(v))),
            ),
            if (ref.watch(workoutNotifierProvider).supportsRestAlerts)
              Builder(builder: (context) {
                final blocked = ref.watch(restAlertsBlockedProvider).value ?? false;
                return ListTile(
                  key: const Key('settings.restAlert'),
                  title: Text(l.settingsRestAlert),
                  subtitle: Text(blocked ? l.settingsRestAlertBlocked : l.settingsRestAlertReady),
                  trailing: blocked
                      ? FilledButton.tonal(
                          onPressed: () => ref.read(workoutNotifierProvider).allowRestAlerts(),
                          child: Text(l.restAlertAllow),
                        )
                      // Del ancho de un interruptor, para quedar centrado con ellos.
                      : SizedBox(
                          width: 60,
                          child: Icon(Icons.check_circle,
                              key: const Key('settings.restAlert.ready'),
                              size: 36,
                              color: Theme.of(context).colorScheme.primary),
                        ),
                );
              }),
            if (ref.watch(workoutNotifierProvider).supportsReminders) const ReminderSettings(),
          ],
        SettingsGroup.timer => [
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
          ],
        SettingsGroup.backup => [
            const AutoBackupSettings(),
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
          ],
        SettingsGroup.help => [
            ListTile(
              key: const Key('settings.manual'),
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(l.manualTitle),
              subtitle: Text(l.settingsManualTileHint),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Routes.manual),
            ),
            ListTile(
              key: const Key('settings.guide'),
              leading: const Icon(Icons.auto_stories_outlined),
              title: Text(l.settingsGuide),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Routes.guide),
            ),
          ],
      };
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
              ButtonSegment<T>(value: e.key, label: _segmentLabel(e.value)),
          ],
          selected: {selected},
          onSelectionChanged: (s) => onChanged(s.single),
        ),
      ),
    );
  }
}
