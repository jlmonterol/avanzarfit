import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import 'timer_colors.dart';

String timerSchemeName(AppLocalizations l, TimerSchemeId id) => switch (id) {
      TimerSchemeId.classic => l.timerSchemeClassic,
      TimerSchemeId.ocean => l.timerSchemeOcean,
      TimerSchemeId.sunset => l.timerSchemeSunset,
      TimerSchemeId.forest => l.timerSchemeForest,
      TimerSchemeId.lavender => l.timerSchemeLavender,
      TimerSchemeId.traffic => l.timerSchemeTraffic,
      TimerSchemeId.neon => l.timerSchemeNeon,
      TimerSchemeId.blackWhite => l.timerSchemeBlackWhite,
      TimerSchemeId.yellowBlack => l.timerSchemeYellowBlack,
      TimerSchemeId.colorBlind => l.timerSchemeColorBlind,
    };

/// Elegir los colores de los temporizadores, el cronómetro y el descanso.
class TimerColorsScreen extends ConsumerWidget {
  const TimerColorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final selected = ref.watch(timerSchemeProvider);
    final db = ref.read(databaseProvider);

    List<Widget> section(String title, String hint, bool high) => [
          const SizedBox(height: 16),
          Text(title, style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary)),
          Text(hint, style: theme.textTheme.bodySmall),
          const SizedBox(height: 4),
          for (final s in timerSchemes)
            if (s.highVisibility == high)
              _SchemeCard(
                scheme: s,
                selected: s.id == selected.id,
                onTap: () => db.updateSettings(AppSettingsCompanion(timerColors: Value(s.id.name))),
              ),
        ];

    return Scaffold(
      appBar: AppBar(title: Text(l.timerColorsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.timerColorsHint, style: theme.textTheme.bodyMedium),
                  ...section(l.timerColorsNormal, l.timerColorsNormalHint, false),
                  ...section(l.timerColorsHigh, l.timerColorsHighHint, true),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SchemeCard extends StatelessWidget {
  const _SchemeCard({required this.scheme, required this.selected, required this.onTap});
  final TimerScheme scheme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    Widget tile(String label, TimerTone tone) {
      final c = scheme.of(tone, theme.brightness);
      return Expanded(
        child: Container(
          height: 64,
          padding: const EdgeInsets.all(4),
          color: c.background,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              children: [
                Text(label, style: TextStyle(fontSize: 12, color: c.text, fontWeight: FontWeight.w600)),
                Text('0:42', style: TextStyle(fontSize: 24, color: c.text, fontWeight: FontWeight.w800, height: 1.1)),
                const SizedBox(height: 3),
                Container(width: 44, height: 4, color: c.accent),
              ],
            ),
          ),
        ),
      );
    }

    return Semantics(
      selected: selected,
      button: true,
      child: Card(
        key: Key('timerColors.${scheme.id.name}'),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: selected ? cs.primary : cs.outlineVariant, width: selected ? 3 : 1),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Text(timerSchemeName(l, scheme.id), style: theme.textTheme.titleSmall)),
                    Icon(selected ? Icons.check_circle : Icons.circle_outlined,
                        color: selected ? cs.primary : cs.outline),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    children: [
                      tile(l.phasePrepare, TimerTone.prepare),
                      tile(l.phaseWork, TimerTone.work),
                      tile(l.phaseRest, TimerTone.rest),
                      tile(l.phaseFinalRest, TimerTone.finalRest),
                    ],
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
