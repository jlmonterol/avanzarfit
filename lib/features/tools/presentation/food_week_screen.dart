import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/feedback.dart' show clockProvider;
import '../../../core/units.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../profile/data/profile_repository.dart';
import '../data/food_log_repository.dart';
import '../domain/food_log.dart';
import 'food_widgets.dart';

/// Los últimos 7 días frente a la meta y, con 4 semanas anotadas, el gasto
/// real estimado. Tocar un día vuelve al registro en ese día.
class FoodWeekScreen extends ConsumerWidget {
  const FoodWeekScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final today = DateUtils.dateOnly(ref.watch(clockProvider)());
    final from = addDays(today, -expenditureWindow);
    final entries = ref.watch(foodRangeProvider((dayKey(from), dayKey(today)))).value;
    final weights = ref.watch(bodyWeightsProvider).value;
    final settings = ref.watch(settingsProvider).value;
    final goal = ref.watch(dayGoalProvider);
    if (entries == null || weights == null || settings == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.foodWeek)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final byDay = <String, FoodMacros>{};
    for (final e in entries) {
      byDay[e.day] = (byDay[e.day] ?? FoodMacros.zero) + e.macros;
    }
    final days = [for (var i = -6; i <= 0; i++) addDays(today, i)];
    // Hoy no cuenta en el promedio: aún falta comer.
    final mean = dailyMean([for (final d in days) if (d != today) ?byDay[dayKey(d)]]);
    final real = estimateExpenditure(
      byDay.map((k, v) => MapEntry(k, v.kcal)),
      [for (final w in weights.reversed) (date: w.date.toUtc(), kg: w.weightKg)],
      today,
    );
    final soft = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant);

    return Scaffold(
      appBar: AppBar(title: Text(l.foodWeek)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (mean == null)
                            Text(l.foodWeekEmpty)
                          else ...[
                            Text(l.foodWeekMean(wholeText(context, mean.mean.kcal)),
                                key: const Key('food.week.mean'), style: theme.textTheme.headlineSmall),
                            Text(l.foodWeekMeanHint(mean.days, wholeText(context, mean.mean.protein)), style: soft),
                          ],
                          const SizedBox(height: 16),
                          _WeekBars(
                            days: days,
                            kcal: [for (final d in days) byDay[dayKey(d)]?.kcal ?? 0],
                            goal: goal?.kcal,
                            onDay: (d) => context.pop(d),
                          ),
                          if (goal != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Container(width: 16, height: 2, color: cs.tertiary),
                                const SizedBox(width: 8),
                                Expanded(child: Text(l.foodWeekGoal(wholeText(context, goal.kcal)), style: soft)),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _Expenditure(real: real, settings: settings, formula: goal?.tdee),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekBars extends StatelessWidget {
  const _WeekBars({required this.days, required this.kcal, required this.goal, required this.onDay});
  final List<DateTime> days;
  final List<double> kcal;
  final double? goal;
  final void Function(DateTime) onDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    const height = 130.0;
    final top = math.max(kcal.reduce(math.max), goal ?? 0) * 1.08;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, d) in days.indexed)
            Expanded(
              child: Semantics(
                button: true,
                label: '${foodDayText(context, d)}: ${wholeText(context, kcal[i])} kcal',
                excludeSemantics: true,
                onTap: () => onDay(d),
                child: InkWell(
                  key: Key('food.week.$i'),
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onDay(d),
                  child: Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(kcal[i] == 0 ? '—' : wholeText(context, kcal[i]),
                            style: theme.textTheme.labelSmall),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        height: height,
                        width: double.infinity,
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            FractionallySizedBox(
                              widthFactor: 0.68,
                              child: Container(
                                height: kcal[i] == 0 || top == 0 ? 4 : math.max(4, height * kcal[i] / top),
                                decoration: BoxDecoration(
                                  // Hoy, más claro: el día no ha terminado.
                                  color: kcal[i] == 0
                                      ? cs.outlineVariant
                                      : i == days.length - 1
                                          ? cs.primary.withValues(alpha: 0.5)
                                          : cs.primary,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                            ),
                            if (goal != null && top > 0)
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: height * goal! / top,
                                child: Container(height: 2, color: cs.tertiary),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(DateFormat.E(locale).format(d), style: theme.textTheme.labelMedium),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
  }
}

/// "¿Funciona tu meta?": el gasto real o lo que falta para estimarlo.
class _Expenditure extends StatelessWidget {
  const _Expenditure({required this.real, required this.settings, required this.formula});
  final Expenditure real;
  final AppSetting settings;
  final double? formula;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final kcal = real.kcal;
    // De 10 en 10: es una estimación.
    String round10(double v) => wholeText(context, (v / 10).round() * 10.0);
    String weight(double kg) =>
        '${Units.format(Units.kgToDisplay(kg.abs(), settings.weightUnit), decimals: 1)} ${Units.weightLabel(settings.weightUnit)}';
    return Card(
      key: const Key('food.real'),
      margin: EdgeInsets.zero,
      color: kcal == null ? null : cs.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: kcal == null ? null : cs.onPrimaryContainer),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.foodRealTitle, style: theme.textTheme.titleMedium?.copyWith(
                  color: kcal == null ? null : cs.onPrimaryContainer)),
              const SizedBox(height: 8),
              if (kcal == null) ...[
                Text(l.foodRealIntro),
                const SizedBox(height: 8),
                Text(l.foodRealMissing('${real.loggedDays}', '$expenditureMinDays', '${real.weighIns}',
                    '$expenditureMinWeights')),
                const SizedBox(height: 4),
                TextButton.icon(
                  key: const Key('food.real.weight'),
                  onPressed: () => context.push(Routes.body),
                  icon: const Icon(Icons.monitor_weight_outlined),
                  label: Text(l.foodAddWeight),
                ),
              ] else ...[
                Text(l.foodRealValue(round10(kcal)),
                    key: const Key('food.real.value'),
                    style: theme.textTheme.titleLarge?.copyWith(color: cs.onPrimaryContainer)),
                const SizedBox(height: 8),
                Text(real.kgChange!.abs() < 0.15
                    ? l.foodRealSame(wholeText(context, real.meanKcal!))
                    : real.kgChange! < 0
                        ? l.foodRealDown(wholeText(context, real.meanKcal!), weight(real.kgChange!))
                        : l.foodRealUp(wholeText(context, real.meanKcal!), weight(real.kgChange!))),
                if (formula != null) ...[
                  const SizedBox(height: 8),
                  Text(l.foodRealFormula(round10(formula!))),
                ],
                const SizedBox(height: 8),
                Text(l.foodRealNote, style: theme.textTheme.bodySmall?.copyWith(color: cs.onPrimaryContainer)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
