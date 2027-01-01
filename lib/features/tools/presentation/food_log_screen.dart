import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/feedback.dart' show clockProvider;
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/data/home_parts.dart';
import '../../home/domain/home_part.dart';
import '../data/food_log_repository.dart';
import '../domain/food_log.dart';
import '../domain/nutrition.dart';
import 'food_portion_sheet.dart';
import 'food_widgets.dart';
import 'nutrition_screen.dart' show foodDbProvider, mealTimeName;

/// Las comidas que siempre se ven; las demás, cuando tienen algo.
const _mainMeals = {MealTime.breakfast, MealTime.lunch, MealTime.dinner};

/// Registro de comida de un día, con dos vistas: el detalle de cada alimento o
/// el resumen con anillos. Se recuerda la elegida.
class FoodLogScreen extends ConsumerStatefulWidget {
  const FoodLogScreen({super.key});

  @override
  ConsumerState<FoodLogScreen> createState() => _FoodLogScreenState();
}

class _FoodLogScreenState extends ConsumerState<FoodLogScreen> {
  late DateTime _day;
  final _open = <MealTime>{};

  @override
  void initState() {
    super.initState();
    _day = DateUtils.dateOnly(ref.read(clockProvider)());
  }

  DateTime get _today => DateUtils.dateOnly(ref.read(clockProvider)());

  Future<void> _pickDay() async {
    final d = await showDatePicker(
        context: context, initialDate: _day, firstDate: DateTime(2020), lastDate: _today);
    if (d != null && mounted) setState(() => _day = d);
  }

  Future<void> _openWeek() async {
    final d = await context.push<DateTime>(Routes.foodWeek);
    if (d != null && mounted) setState(() => _day = d);
  }

  void _add(MealTime meal) => context.push(Routes.foodAdd(dayKey(_day), meal));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value;
    final key = dayKey(_day);
    final entries = ref.watch(foodRangeProvider((key, key))).value;
    final foods = ref.watch(foodDbProvider).value;
    final goal = ref.watch(dayGoalProvider);
    ref.watch(customFoodsProvider);
    final latest = ref.watch(latestFoodsProvider).value ?? const <FoodEntry>[];
    final db = ref.read(databaseProvider);
    final summary = settings?.foodSummaryView ?? false;
    final onHome = ref.watch(homePartsProvider).contains(HomePart.food);
    final isToday = _day == _today;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.foodScreenTitle),
        actions: [
          IconButton(
            key: const Key('food.week'),
            tooltip: l.foodWeek,
            icon: const Icon(Icons.bar_chart),
            onPressed: _openWeek,
          ),
          IconButton(
            key: const Key('food.share'),
            tooltip: l.foodShareTitle,
            icon: const Icon(Icons.share_outlined),
            onPressed: () => context.push(Routes.foodShare(key)),
          ),
          PopupMenuButton<void>(
            key: const Key('food.menu'),
            itemBuilder: (_) => [
              CheckedPopupMenuItem(
                key: const Key('food.onHome'),
                checked: onHome,
                onTap: () => setHomePart(db, HomePart.food, !onHome),
                child: Text(l.foodOnHome),
              ),
            ],
          ),
        ],
      ),
      body: settings == null || entries == null || foods == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              key: const Key('food.list'),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _dayRow(context, l, isToday),
                        SegmentedButton<bool>(
                          key: const Key('food.view'),
                          showSelectedIcon: false,
                          segments: [
                            ButtonSegment(
                                value: false,
                                icon: const Icon(Icons.view_agenda_outlined),
                                label: Text(l.foodViewDetail)),
                            ButtonSegment(
                                value: true,
                                icon: const Icon(Icons.donut_large_outlined),
                                label: Text(l.foodViewSummary)),
                          ],
                          selected: {summary},
                          onSelectionChanged: (v) =>
                              db.updateSettings(AppSettingsCompanion(foodSummaryView: Value(v.single))),
                        ),
                        const SizedBox(height: 12),
                        summary
                            ? _Rings(total: sumEntries(entries), goal: goal)
                            : _Bars(total: sumEntries(entries), goal: goal),
                        if (goal == null) _goalMissing(context, l),
                        if (summary && isToday) ..._quick(context, l, latest, foods),
                        if (summary)
                          _summaryMeals(context, l, entries, foods)
                        else
                          for (final m in MealTime.values)
                            if (_mainMeals.contains(m) || entries.any((e) => e.meal == m))
                              _mealCard(context, l, m, [for (final e in entries) if (e.meal == m) e], foods),
                        const SizedBox(height: 8),
                        _otherMeal(l, entries),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _dayRow(BuildContext context, AppLocalizations l, bool isToday) {
    final date = foodDayText(context, _day);
    final text = isToday
        ? l.foodToday(date)
        : _day == addDays(_today, -1)
            ? l.foodYesterday(date)
            : date;
    return Row(
      children: [
        IconButton(
          key: const Key('food.prev'),
          tooltip: l.foodPrevDay,
          icon: const Icon(Icons.chevron_left),
          onPressed: () => setState(() => _day = addDays(_day, -1)),
        ),
        Expanded(
          child: TextButton(
            key: const Key('food.day'),
            onPressed: _pickDay,
            child: FittedBox(fit: BoxFit.scaleDown, child: Text(text)),
          ),
        ),
        IconButton(
          key: const Key('food.next'),
          tooltip: l.foodNextDay,
          icon: const Icon(Icons.chevron_right),
          onPressed: isToday ? null : () => setState(() => _day = addDays(_day, 1)),
        ),
      ],
    );
  }

  Widget _goalMissing(BuildContext context, AppLocalizations l) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text(l.foodGoalMissing, style: Theme.of(context).textTheme.bodySmall),
            TextButton(
              key: const Key('food.goal'),
              onPressed: () => context.push(Routes.toolEnergy),
              child: Text(l.foodGoalButton),
            ),
          ],
        ),
      );

  /// Lo que más se come, para anotarlo en la comida que toca a esta hora.
  List<Widget> _quick(BuildContext context, AppLocalizations l, List<FoodEntry> latest, FoodDb foods) {
    final list = frequentFoods(latest);
    if (list.isEmpty) return const [];
    final english = isEnglish(context);
    final meal = suggestMeal(ref.read(clockProvider)());
    return [
      const SizedBox(height: 16),
      Text('${l.foodQuick} · ${mealTimeName(l, meal)}', style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 4),
      Wrap(
        spacing: 8,
        children: [
          for (final e in list)
            ActionChip(
              key: Key('food.quick.${e.name}'),
              avatar: const Icon(Icons.add),
              tooltip: entryPortion(e, foods, english),
              label: Text(entryName(e, foods, english), overflow: TextOverflow.ellipsis),
              onPressed: () async {
                final ids = await ref.read(foodLogRepositoryProvider).copy([e], dayKey(_day), meal);
                if (context.mounted) showAdded(context, ref, meal, entryName(e, foods, english), ids);
              },
            ),
        ],
      ),
    ];
  }

  Widget _mealCard(BuildContext context, AppLocalizations l, MealTime meal, List<FoodEntry> items, FoodDb foods) {
    final theme = Theme.of(context);
    final t = sumEntries(items);
    return Card(
      key: Key('food.meal.${meal.name}'),
      margin: const EdgeInsets.only(top: 10),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Icon(mealIcon(meal), color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    children: [
                      Text(mealTimeName(l, meal), style: theme.textTheme.titleMedium),
                      if (items.isNotEmpty)
                        Text(l.foodMealLine(wholeText(context, t.kcal), wholeText(context, t.protein)),
                            style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
          for (final e in items) _item(context, l, e, foods),
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
              child: TextButton.icon(
                key: Key('food.add.${meal.name}'),
                onPressed: () => _add(meal),
                icon: const Icon(Icons.add_circle_outline),
                label: Text(l.foodAdd, semanticsLabel: l.foodAddToMeal(mealTimeName(l, meal))),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(BuildContext context, AppLocalizations l, FoodEntry e, FoodDb foods) {
    final theme = Theme.of(context);
    final english = isEnglish(context);
    final soft = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Column(
      children: [
        const Divider(height: 1, indent: 16, endIndent: 16),
        InkWell(
          key: Key('food.item.${e.name}'),
          onTap: () => editEntry(context, ref, e),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entryName(e, foods, english), style: theme.textTheme.bodyMedium),
                      Text(entryPortion(e, foods, english), style: soft),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${wholeText(context, e.kcal)} kcal', style: theme.textTheme.titleSmall),
                    Text(l.foodProteinShort(wholeGrams(e.proteinG)), style: soft),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Vista de resumen: una fila por comida; al tocarla se ve su detalle.
  Widget _summaryMeals(BuildContext context, AppLocalizations l, List<FoodEntry> entries, FoodDb foods) {
    final theme = Theme.of(context);
    final english = isEnglish(context);
    return Card(
      margin: const EdgeInsets.only(top: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final m in MealTime.values)
            if (_mainMeals.contains(m) || entries.any((e) => e.meal == m))
              Builder(builder: (context) {
                final items = [for (final e in entries) if (e.meal == m) e];
                final open = _open.contains(m) && items.isNotEmpty;
                return Column(
                  children: [
                    if (m != MealTime.breakfast) const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      key: Key('food.row.${m.name}'),
                      contentPadding: const EdgeInsets.only(left: 16, right: 4),
                      leading: Icon(mealIcon(m), color: theme.colorScheme.primary),
                      title: Text(mealTimeName(l, m)),
                      subtitle: Text(
                        items.isEmpty
                            ? l.foodNothing
                            : '${wholeText(context, sumEntries(items).kcal)} kcal · '
                                '${items.map((e) => entryName(e, foods, english)).join(', ')}',
                        maxLines: open ? null : 2,
                        overflow: open ? null : TextOverflow.ellipsis,
                      ),
                      trailing: IconButton.filledTonal(
                        key: Key('food.add.${m.name}'),
                        tooltip: l.foodAddToMeal(mealTimeName(l, m)),
                        icon: const Icon(Icons.add),
                        onPressed: () => _add(m),
                      ),
                      onTap: items.isEmpty
                          ? () => _add(m)
                          : () => setState(() => open ? _open.remove(m) : _open.add(m)),
                    ),
                    if (open)
                      for (final e in items) _item(context, l, e, foods),
                  ],
                );
              }),
        ],
      ),
    );
  }

  /// Media mañana, brunch y media tarde: solo aparecen si se usan.
  Widget _otherMeal(AppLocalizations l, List<FoodEntry> entries) {
    final rest = [
      for (final m in MealTime.values)
        if (!_mainMeals.contains(m) && !entries.any((e) => e.meal == m)) m,
    ];
    if (rest.isEmpty) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerLeft,
      child: MenuAnchor(
        menuChildren: [
          for (final m in rest)
            MenuItemButton(
              key: Key('food.other.${m.name}'),
              leadingIcon: Icon(mealIcon(m)),
              onPressed: () => _add(m),
              child: Text(mealTimeName(l, m)),
            ),
        ],
        builder: (context, controller, _) => TextButton.icon(
          key: const Key('food.other'),
          onPressed: () => controller.isOpen ? controller.close() : controller.open(),
          icon: const Icon(Icons.add),
          label: Text(l.foodOtherMeal),
        ),
      ),
    );
  }
}

/// Vista de detalle: cuatro barras frente a la meta.
class _Bars extends StatelessWidget {
  const _Bars({required this.total, required this.goal});
  final FoodMacros total;
  final DayGoal? goal;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final g = goal;
    final colors = macroColors(theme.brightness);
    final on = cs.onPrimaryContainer;
    final track = on.withValues(alpha: 0.18);
    final left = g == null ? 0.0 : g.kcal - total.kcal;
    Widget macro(String label, double value, double? target, Color color) => Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(label, style: TextStyle(color: on))),
                  Text(
                    target == null
                        ? '${wholeText(context, value)} g'
                        : l.foodGramsOf(wholeText(context, value), wholeText(context, target)),
                    style: theme.textTheme.titleSmall?.copyWith(color: on),
                  ),
                ],
              ),
              if (target != null) ...[
                const SizedBox(height: 4),
                FoodBar(value: value / target, color: color, track: track),
              ],
            ],
          ),
        );
    return Card(
      key: const Key('food.bars'),
      margin: EdgeInsets.zero,
      color: cs.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Text.rich(
                  TextSpan(children: [
                    TextSpan(
                      text: wholeText(context, total.kcal),
                      style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700, color: on),
                    ),
                    TextSpan(text: g == null ? ' kcal' : ' ${l.foodOf('${wholeText(context, g.kcal)} kcal')}'),
                  ]),
                  style: TextStyle(color: on),
                ),
                if (g != null)
                  Text(
                    left >= 0 ? l.foodLeft(wholeText(context, left)) : l.foodOver(wholeText(context, -left)),
                    style: theme.textTheme.titleSmall?.copyWith(color: on),
                  ),
              ],
            ),
            if (g != null) ...[
              const SizedBox(height: 6),
              FoodBar(value: total.kcal / g.kcal, color: cs.primary, track: track),
            ],
            macro(l.foodProtein, total.protein, g?.protein, colors.protein),
            macro(l.foodCarbs, total.carbs, g?.carbs, colors.carbs),
            macro(l.foodFat, total.fat, g?.fat, colors.fat),
          ],
        ),
      ),
    );
  }
}

/// Vista de resumen: un anillo grande con lo que falta y tres pequeños.
class _Rings extends StatelessWidget {
  const _Rings({required this.total, required this.goal});
  final FoodMacros total;
  final DayGoal? goal;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final g = goal;
    final colors = macroColors(theme.brightness);
    final left = g == null ? 0.0 : g.kcal - total.kcal;
    Widget macro(String label, double value, double? target, Color color) => Expanded(
          child: Column(
            children: [
              FoodRing(
                value: target == null ? 0 : value / target,
                size: 68,
                stroke: 7,
                color: color,
                child: Text('${wholeText(context, value)} g', style: theme.textTheme.titleSmall),
              ),
              const SizedBox(height: 6),
              FittedBox(fit: BoxFit.scaleDown, child: Text(label, style: theme.textTheme.bodySmall)),
              if (target != null)
                Text(l.foodOf('${wholeText(context, target)} g'),
                    style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
            ],
          ),
        );
    return Card(
      key: const Key('food.rings'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            FoodRing(
              value: g == null ? 0 : total.kcal / g.kcal,
              size: 172,
              stroke: 15,
              color: cs.primary,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    g == null
                        ? l.foodRingEaten
                        : left >= 0
                            ? l.foodRingLeft
                            : l.foodRingOver,
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(wholeText(context, g == null ? total.kcal : left.abs()),
                      style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700)),
                  Text(g == null ? 'kcal' : 'kcal ${l.foodOf(wholeText(context, g.kcal))}',
                      style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                macro(l.foodProtein, total.protein, g?.protein, colors.protein),
                macro(l.foodCarbs, total.carbs, g?.carbs, colors.carbs),
                macro(l.foodFat, total.fat, g?.fat, colors.fat),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
