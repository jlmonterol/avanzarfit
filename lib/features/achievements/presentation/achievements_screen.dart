import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../profile/data/profile_repository.dart';
import '../data/achievement_repository.dart';
import '../domain/achievements.dart';
import 'achievement_texts.dart';
import 'medal.dart';

/// Lista de logros: los que se llevan, los que faltan y cómo conseguirlos.
class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
  AchievementGroup? _group;
  bool _history = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(achievementsProvider).value;
    final settings = ref.watch(settingsProvider).value;
    final profile = ref.watch(profileProvider).value;
    final disciplines = profile?.disciplines ?? const <Discipline>{};
    if (state == null || settings == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.achTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final items = visibleAchievements(state.all, disciplines);
    final level = AchievementLevel.of(items);
    final history = achievementHistory(items);
    final families = {for (final a in items) if (_group == null || a.family.group == _group) a.family};
    return Scaffold(
      appBar: AppBar(title: Text(l.achTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _LevelCard(
                    level: level,
                    extras: items.where((a) => a.isExtra && a.earned).length,
                    streak: state.streak,
                    sex: profile?.sex,
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(
                          value: false, icon: const Icon(Icons.emoji_events_outlined), label: Text(l.achMedals)),
                      ButtonSegment(value: true, icon: const Icon(Icons.history), label: Text(l.historyTitle)),
                    ],
                    selected: {_history},
                    onSelectionChanged: (v) => setState(() => _history = v.first),
                  ),
                  const SizedBox(height: 12),
                  if (_history)
                    ..._timeline(context, l, history, settings)
                  else ...[
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final g in [null, ...AchievementGroup.values])
                        if (g == null || items.any((a) => a.family.group == g))
                          ChoiceChip(
                            key: Key('achievements.group.${g?.name ?? 'all'}'),
                            label: Text(g == null ? l.catalogAll : achievementGroupName(l, g)),
                            selected: _group == g,
                            onSelected: (_) => setState(() => _group = g),
                          ),
                    ],
                  ),
                  for (final f in families) ...[
                    const SizedBox(height: 20),
                    Semantics(
                        header: true,
                        child: Text(achievementFamilyName(l, f), style: theme.textTheme.titleMedium)),
                    const SizedBox(height: 8),
                    LayoutBuilder(builder: (context, box) {
                      final columns = (box.maxWidth / 112).floor().clamp(2, 6);
                      return Wrap(
                        runSpacing: 8,
                        children: [
                          for (final a in items)
                            if (a.family == f)
                              SizedBox(
                                width: (box.maxWidth / columns).floorToDouble(),
                                child: _Tile(achievement: a, settings: settings),
                              ),
                        ],
                      );
                    }),
                  ],
                  if (profile?.sex == null) ...[
                    const SizedBox(height: 20),
                    Text(l.achNoSexHint, style: theme.textTheme.bodySmall),
                  ],
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Las ganadas por mes, de la más reciente a la más antigua.
  List<Widget> _timeline(
      BuildContext context, AppLocalizations l, List<Achievement> history, AppSetting settings) {
    final theme = Theme.of(context);
    if (history.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l.achHistoryEmpty, key: const Key('achievements.empty'), textAlign: TextAlign.center),
        ),
      ];
    }
    DateTime month(Achievement a) => DateTime(a.earnedOn!.year, a.earnedOn!.month);
    return [
      for (final (i, a) in history.indexed) ...[
        if (i == 0 || month(a) != month(history[i - 1]))
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Semantics(
              header: true,
              child: Text(MaterialLocalizations.of(context).formatMonthYear(a.earnedOn!),
                  style: theme.textTheme.titleMedium),
            ),
          ),
        ListTile(
          key: Key('achievements.history.${a.key}'),
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          leading: Medal(achievement: a, settings: settings, width: 44),
          title: Text(achievementName(l, a, settings)),
          subtitle: Text(achievementDate(context, a.earnedOn!)),
          onTap: () => _showDetail(context, a, settings),
        ),
      ],
    ];
  }
}

void _showDetail(BuildContext context, Achievement a, AppSetting settings) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _Detail(achievement: a, settings: settings),
    );

/// Nivel, avance hacia el siguiente y racha. Al tocarla, la lista de niveles.
class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.level, required this.extras, required this.streak, required this.sex});
  final AchievementLevel level;
  final int extras, streak;
  final Sex? sex;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final ink = cs.onPrimaryContainer;
    final body = theme.textTheme.bodyMedium?.copyWith(color: ink);
    return Card(
      margin: EdgeInsets.zero,
      color: cs.primaryContainer,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('achievements.level'),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          showDragHandle: true,
          builder: (_) => _Levels(level: level, sex: sex),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _LevelNumber(level.number, reached: true),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.achLevel(level.number), style: theme.textTheme.labelLarge?.copyWith(color: ink)),
                        Text(achievementLevelName(l, level.number, sex),
                            key: const Key('achievements.levelName'),
                            style: theme.textTheme.titleLarge?.copyWith(color: ink, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: ink),
                ],
              ),
              const SizedBox(height: 8),
              Text(achievementLevelHint(l, level.number), style: body),
              const SizedBox(height: 12),
              ExcludeSemantics(
                child: LinearProgressIndicator(
                  value: level.fraction,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                  backgroundColor: cs.surface.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(height: 8),
              if (!level.isLast)
                Text(l.achLevelMissing(level.missing, achievementLevelName(l, level.number + 1, sex)),
                    style: body?.copyWith(fontWeight: FontWeight.w600)),
              Text(
                [
                  l.achCount(level.earned, level.total),
                  if (extras > 0) l.achExtras(extras),
                ].join(' · '),
                key: const Key('achievements.count'),
                style: body,
              ),
              if (streak > 0) Text(l.achStreakNow(streak), style: body),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelNumber extends StatelessWidget {
  const _LevelNumber(this.number, {required this.reached});
  final int number;
  final bool reached;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ink = reached ? cs.onPrimary : cs.onSurfaceVariant;
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: 24,
        backgroundColor: reached ? cs.primary : cs.surfaceContainerHighest,
        child: number == AchievementLevel.maxLevel
            ? Icon(Icons.military_tech, color: ink, size: 28)
            : MediaQuery.withNoTextScaling(
                child: Text('$number', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: ink))),
      ),
    );
  }
}

/// Todos los niveles y cuántas medallas pide cada uno.
class _Levels extends StatelessWidget {
  const _Levels({required this.level, required this.sex});
  final AchievementLevel level;
  final Sex? sex;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SingleChildScrollView(
      key: const Key('achievements.levels'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.achLevels, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          for (var n = 1; n <= AchievementLevel.maxLevel; n++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: _LevelNumber(n, reached: n <= level.number),
              title: Text(achievementLevelName(l, n, sex),
                  style: TextStyle(fontWeight: n == level.number ? FontWeight.w700 : null)),
              subtitle: Text(n == level.number
                  ? l.achLevelYours
                  : n == 1
                      ? l.achLevelStart
                      : l.achLevelNeeds(level.needed(n))),
              trailing: n < level.number ? Icon(Icons.check, color: theme.colorScheme.primary) : null,
            ),
          const SizedBox(height: 8),
          Text(l.achExtraHint, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.achievement, required this.settings});
  final Achievement achievement;
  final AppSetting settings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final a = achievement;
    // El número y su unidad no se separan al partir la línea.
    String keep(String s) =>
        s.replaceAllMapped(RegExp(r'(\d) (kg|lb|km|m|t|min)\b'), (m) => '${m[1]}\u00A0${m[2]}');
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          key: Key('achievement.${a.key}'),
          borderRadius: BorderRadius.circular(12),
          onTap: () => _showDetail(context, a, settings),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            child: Column(
              children: [
                Medal(achievement: a, settings: settings, width: 72),
                const SizedBox(height: 4),
                Text(keep(achievementName(l, a, settings)),
                    textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
                Text(
                  a.earned ? l.achEarned : keep(achievementProgress(l, a, settings)),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: a.earned ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                    fontWeight: a.earned ? FontWeight.w600 : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.achievement, required this.settings});
  final Achievement achievement;
  final AppSetting settings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final a = achievement;
    return SingleChildScrollView(
      key: const Key('achievement.detail'),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: Medal(achievement: a, settings: settings, width: 128)),
          const SizedBox(height: 8),
          Text(achievementName(l, a, settings), textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(achievementHow(l, a, settings), textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
          if (a.isExtra) ...[
            const SizedBox(height: 8),
            Text(l.achExtraHint, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
          ],
          if (a.family.isLift && !a.earned) ...[
            const SizedBox(height: 8),
            Text(l.achLiftSafety, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
          ],
          const SizedBox(height: 16),
          if (a.earnedOn case final at?)
            Text(l.achEarnedOn(achievementDate(context, at)),
                key: const Key('achievement.earnedOn'),
                textAlign: TextAlign.center, style: theme.textTheme.titleSmall)
          else ...[
            if (!a.family.isSkill) ...[
              ExcludeSemantics(
                child: LinearProgressIndicator(
                    value: a.fraction, minHeight: 8, borderRadius: BorderRadius.circular(4)),
              ),
              const SizedBox(height: 8),
            ],
            Text(achievementProgress(l, a, settings),
                textAlign: TextAlign.center, style: theme.textTheme.titleSmall),
          ],
          const SizedBox(height: 16),
          FilledButton(onPressed: () => Navigator.pop(context), child: Text(l.summaryClose)),
        ],
      ),
    );
  }
}
