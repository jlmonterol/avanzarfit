import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/units.dart';
import '../../../app/router.dart';
import '../../../core/widgets/line_chart.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/presentation/body_weight_dialog.dart';
import '../../workout/presentation/workout_format.dart';
import '../domain/body_assessment.dart';
import '../domain/progress_math.dart';
import 'measurements_screen.dart';
import 'progress_widgets.dart';

/// Qué se grafica en Cuerpo.
enum BodyMetric { weight, muscle, fat, skeletal }

/// Cuerpo: peso y composición corporal, con gráfica y comparación. El
/// pesaje se registra aquí mismo.
class BodyScreen extends ConsumerStatefulWidget {
  const BodyScreen({super.key});

  @override
  ConsumerState<BodyScreen> createState() => _BodyScreenState();
}

class _BodyScreenState extends ConsumerState<BodyScreen> {
  ChartPeriod _range = const ChartPeriod(ChartRange.all);
  BodyMetric _metric = BodyMetric.weight;

  static double? valueOf(BodyWeightEntry e, BodyMetric m) => switch (m) {
        BodyMetric.weight => e.weightKg,
        BodyMetric.muscle => e.muscleMassKg,
        BodyMetric.fat => e.bodyFatPct,
        BodyMetric.skeletal => e.skeletalMassKg,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider).value;
    final entries = ref.watch(bodyWeightsProvider).value;
    final profile = ref.watch(profileProvider).value;
    final body = settings == null || entries == null
        ? const Center(child: CircularProgressIndicator())
        : _content(context, l, theme, settings, entries, profile);
    return Scaffold(
      appBar: AppBar(title: Text(l.progressTabBody)),
      floatingActionButton: settings == null
          ? null
          : FloatingActionButton.extended(
              key: const Key('body.add'),
              onPressed: () => recordBodyWeight(context, ref, settings.weightUnit),
              icon: const Icon(Icons.add),
              label: Text(l.bodyAdd),
            ),
      body: body,
    );
  }

  Widget _content(BuildContext context, AppLocalizations l, ThemeData theme, AppSetting settings,
      List<BodyWeightEntry> entries, Profile? profile) {
    // Fechas sin hora guardadas como medianoche UTC: se muestran tal cual.
    final chrono = entries.reversed.toList();
    final now = DateTime.now();
    DateTime day(BodyWeightEntry e) => DateTime(e.date.year, e.date.month, e.date.day);
    String kg(double v) => formatWeight(v, settings, decimals: 1);
    String pct(double v) => '${Units.fixed(v, 1)} %';
    String fmt(BodyMetric m) => switch (m) {
          BodyMetric.weight => l.metricBodyWeight,
          BodyMetric.muscle => l.bodyMuscle,
          BodyMetric.fat => l.bodyFat,
          BodyMetric.skeletal => l.bodySkeletal,
        };
    String Function(double) formatter(BodyMetric m) => m == BodyMetric.fat ? pct : kg;
    // Solo se ofrecen las medidas que alguna vez se registraron.
    final metrics = [
      for (final m in BodyMetric.values)
        if (m == BodyMetric.weight || chrono.any((e) => valueOf(e, m) != null)) m,
    ];
    final metric = metrics.contains(_metric) ? _metric : BodyMetric.weight;
    final points = [
      for (final e in chrono)
        if (valueOf(e, metric) != null && _range.contains(day(e), now))
          ChartPoint(day(e), valueOf(e, metric)!),
    ];
    final last = chrono.isEmpty ? null : chrono.last;

    return ListView(
      key: const Key('body.list'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(last == null ? l.bodyEmpty : l.bodyLatest(kg(last.weightKg)),
                    style: theme.textTheme.titleMedium),
                if (last != null) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final m in metrics.where((m) => m != BodyMetric.weight))
                        if (valueOf(last, m) != null)
                          Chip(
                            key: Key('body.latest.${m.name}'),
                            label: Text('${fmt(m)}: ${formatter(m)(valueOf(last, m)!)}'),
                          ),
                    ],
                  ),
                ],
                if (last != null) ...[
                  const SizedBox(height: 12),
                  BodyAssessmentCard(entries: chrono, profile: profile, settings: settings),
                ],
                const SizedBox(height: 12),
                MeasurementsCard(settings: settings),
                const SizedBox(height: 8),
                Text(l.bodyCompositionHint, style: theme.textTheme.bodySmall),
                if (chrono.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  if (metrics.length > 1)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SegmentedButton<BodyMetric>(
                        key: const Key('body.metric'),
                        showSelectedIcon: false,
                        segments: [
                          for (final m in metrics) ButtonSegment(value: m, label: Text(fmt(m))),
                        ],
                        selected: {metric},
                        onSelectionChanged: (s) => setState(() => _metric = s.first),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 12, 12, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          points.isEmpty
                              ? SizedBox(height: 120, child: Center(child: Text(l.chartNoData)))
                              : LineChart(points: points, formatValue: formatter(metric)),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: RangeChips(value: _range, onChanged: (r) => setState(() => _range = r)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  for (final m in metrics) ...[
                    const SizedBox(height: 8),
                    ComparisonTable<BodyWeightEntry>(
                      title: m == BodyMetric.weight ? l.compareTitleBody : fmt(m),
                      items: [for (final e in chrono) if (valueOf(e, m) != null) e],
                      dateOf: day,
                      today: now,
                      columns: [
                        CompareColumn(fmt(m), (e) => valueOf(e as BodyWeightEntry, m)!, formatter(m),
                            lowerIsBetter: m == BodyMetric.fat),
                      ],
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Evaluación del último pesaje: IMC, grasa corporal e índice de masa libre
/// de grasa, cada uno con su nivel; y qué cambió frente al pesaje anterior
/// con grasa registrada (masa sin grasa y grasa en kg).
class BodyAssessmentCard extends StatelessWidget {
  const BodyAssessmentCard({super.key, required this.entries, required this.profile, required this.settings});

  /// Pesajes del más antiguo al más reciente.
  final List<BodyWeightEntry> entries;
  final Profile? profile;
  final AppSetting settings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final last = entries.last;
    final height = profile?.heightCm;
    final sex = profile?.sex;
    final birth = profile?.birthDate;
    final age = birth == null ? null : BodyAssessment.ageOn(birth, last.date);
    final fat = last.bodyFatPct;
    final rows = <Widget>[];

    Widget row(String key, String name, String value, BodyLevel level, String levelText) {
      final color = levelColor(level, theme);
      return Padding(
        key: Key('body.rate.$key'),
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(name, style: theme.textTheme.bodyMedium)),
            Text(value, style: theme.textTheme.titleSmall),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(levelText,
                  key: Key('body.level.$key'),
                  style: theme.textTheme.labelMedium?.copyWith(color: color, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    }

    if (height != null && height > 0) {
      final r = BodyAssessment.rateBmi(last.weightKg, height);
      rows.add(row('bmi', l.bodyBmi, Units.fixed(r.value, 1), r.level, l.bodyBmiLevel(r.level.name)));
    }
    if (fat != null && sex != null && age != null) {
      final r = BodyAssessment.rateFat(fat, sex, age);
      rows.add(row('fat', l.bodyFat, '${Units.fixed(fat, 1)} %', r.level, l.bodyLevel(r.level.name)));
    }
    if (fat != null && sex != null && height != null && height > 0) {
      final r = BodyAssessment.rateFfmi(last.weightKg, fat, height, sex);
      rows.add(row('ffmi', l.bodyFfmi, Units.fixed(r.value, 1), r.level, l.bodyLevel(r.level.name)));
    }

    // Qué cambió desde el pesaje anterior con grasa: ¿músculo o grasa?
    String? change;
    if (fat != null) {
      final prev = entries.reversed.skip(1).where((e) => e.bodyFatPct != null).firstOrNull;
      if (prev != null) {
        String kg(double v) => '${v >= 0 ? '+' : '−'}${formatWeight(v.abs(), settings, decimals: 1)}';
        final dLean = BodyAssessment.fatFreeMass(last.weightKg, fat) -
            BodyAssessment.fatFreeMass(prev.weightKg, prev.bodyFatPct!);
        final dFat = last.weightKg * fat / 100 - prev.weightKg * prev.bodyFatPct! / 100;
        final day = DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag()).format(prev.date);
        change = l.bodyChangeSince(day, kg(dLean), kg(dFat));
      }
    }

    final missing = height == null || sex == null || birth == null;
    return Card(
      key: const Key('body.assessment'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.bodyAssessmentTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            ...rows,
            if (change != null) ...[
              const SizedBox(height: 8),
              Text(change, key: const Key('body.change'), style: theme.textTheme.bodyMedium),
            ],
            if (fat == null) ...[
              const SizedBox(height: 8),
              Text(l.bodyAssessmentNeedsFat, style: theme.textTheme.bodySmall),
            ],
            if (missing) ...[
              const SizedBox(height: 8),
              Text(l.bodyAssessmentNeedsProfile, style: theme.textTheme.bodySmall),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  key: const Key('body.profile'),
                  onPressed: () => context.push(Routes.profile),
                  child: Text(l.bodyAssessmentOpenProfile),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(l.bodyAssessmentNote, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  static Color levelColor(BodyLevel level, ThemeData theme) => switch (level) {
        BodyLevel.normal => const Color(0xFF2E7D32),
        BodyLevel.excellent => const Color(0xFF1565C0),
        BodyLevel.low || BodyLevel.high => const Color(0xFFEF6C00),
        BodyLevel.veryHigh => theme.colorScheme.error,
      };
}
