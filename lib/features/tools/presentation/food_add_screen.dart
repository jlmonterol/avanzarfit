import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/feedback.dart' show clockProvider;
import '../../../core/units.dart';
import '../../../data/db/database.dart';
import '../../../l10n/app_localizations.dart';
import '../data/food_log_repository.dart';
import '../data/saved_plates_repository.dart';
import '../domain/food_log.dart';
import '../domain/nutrition.dart';
import 'food_portion_sheet.dart';
import 'food_widgets.dart';
import 'nutrition_screen.dart' show foodDbProvider, mealTimeName;

enum _Tab { recent, plates, own }

/// Agregar alimentos a una comida: buscador, lo reciente, los platos guardados
/// y los alimentos propios. Se queda abierta para anotar varios.
class FoodAddScreen extends ConsumerStatefulWidget {
  const FoodAddScreen({super.key, required this.day, required this.meal});
  final String day;
  final MealTime meal;

  @override
  ConsumerState<FoodAddScreen> createState() => _FoodAddScreenState();
}

class _FoodAddScreenState extends ConsumerState<FoodAddScreen> {
  final _search = TextEditingController();
  var _tab = _Tab.recent;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  FoodLogRepository get _repo => ref.read(foodLogRepositoryProvider);

  /// Elige la cantidad y anota.
  Future<void> _choose(FoodRef food, String name) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final r = await showPortionSheet(context, ref: food, name: name, meal: widget.meal);
    if (r == null || !mounted) return;
    final ids =
        await _repo.add(widget.day, widget.meal, [(ref: food, name: name, qty: r.qty, measure: r.measure)]);
    if (!mounted) return;
    _search.clear();
    setState(() {});
    showAdded(context, ref, widget.meal, name, ids);
  }

  Future<void> _copy(List<FoodEntry> entries, String what) async {
    final ids = await _repo.copy(entries, widget.day, widget.meal);
    if (mounted) showAdded(context, ref, widget.meal, what, ids);
  }

  Future<void> _own([CustomFood? food]) async {
    final saved = await context.push<CustomFood>(Routes.foodOwn, extra: food);
    if (saved != null && food == null && mounted) await _choose(saved.asRef, saved.name);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final foods = ref.watch(foodDbProvider).value;
    final entries = (ref.watch(foodRangeProvider((widget.day, widget.day))).value ?? const <FoodEntry>[])
        .where((e) => e.meal == widget.meal)
        .toList();
    final total = sumEntries(entries);
    final filter = _search.text.trim();
    return Scaffold(
      appBar: AppBar(title: Text(l.foodAddTo(mealTimeName(l, widget.meal)))),
      // Lo que lleva esta comida, siempre a la vista.
      bottomNavigationBar: Material(
        color: Theme.of(context).colorScheme.surfaceContainer,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    entries.isEmpty
                        ? l.foodNothing
                        : l.foodMealLine(wholeText(context, total.kcal), wholeText(context, total.protein)),
                    key: const Key('food.mealTotal'),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                FilledButton(
                  key: const Key('food.done'),
                  onPressed: () => context.pop(),
                  child: Text(l.foodDone),
                ),
              ],
            ),
          ),
        ),
      ),
      body: foods == null
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: TextField(
                        key: const Key('food.search'),
                        controller: _search,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          labelText: l.foodSearch,
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _search.text.isEmpty
                              ? null
                              : IconButton(
                                  key: const Key('food.search.clear'),
                                  tooltip: l.nutriClear,
                                  icon: const Icon(Icons.close),
                                  onPressed: () => setState(_search.clear),
                                ),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    Expanded(child: filter.isEmpty ? _tabs(context, l, foods) : _results(context, l, foods, filter)),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _results(BuildContext context, AppLocalizations l, FoodDb foods, String filter) {
    final english = isEnglish(context);
    final own = [
      for (final c in ref.watch(customFoodsProvider).value ?? const <CustomFood>[])
        if (foodMatches(c.asRef.food, null, filter)) c,
    ];
    final list = [for (final f in foods.foods) if (foodMatches(f, null, filter)) f];
    // Primero los que empiezan por lo escrito.
    final k = fold(filter);
    final starts = [for (final f in list) if (fold(f.name(english)).startsWith(k)) f];
    final sorted = [...starts, ...list.where((f) => !starts.contains(f))];
    return ListView.builder(
      key: const Key('food.results'),
      itemCount: own.length + sorted.length + 1,
      itemBuilder: (context, i) {
        if (i < own.length) return _ownTile(context, l, own[i]);
        if (i < own.length + sorted.length) {
          final f = sorted[i - own.length];
          return ListTile(
            key: Key('food.result.${f.id}'),
            title: Text(f.name(english)),
            subtitle: Text(l.foodPer100(
                wholeText(context, f.per100g['kcal'] ?? 0), Units.format(f.per100g['protein_g'] ?? 0, decimals: 1))),
            onTap: () => _choose(FoodRef(f), f.name(english)),
          );
        }
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (own.isEmpty && sorted.isEmpty) ...[
                Text(l.foodNoMatch, textAlign: TextAlign.center),
                const SizedBox(height: 8),
              ],
              _createButton(l),
            ],
          ),
        );
      },
    );
  }

  Widget _createButton(AppLocalizations l) => OutlinedButton.icon(
        key: const Key('food.create'),
        onPressed: _own,
        icon: const Icon(Icons.add),
        label: Text(l.foodCreate),
      );

  Widget _ownTile(BuildContext context, AppLocalizations l, CustomFood c) => ListTile(
        key: Key('food.own.${c.name}'),
        title: Text(c.name),
        subtitle: Text('${c.portionName} · ${l.foodMealLine(wholeText(context, c.kcal), wholeGrams(c.proteinG))}'),
        trailing: IconButton(
          key: Key('food.own.edit.${c.name}'),
          tooltip: l.edit,
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => _own(c),
        ),
        onTap: () => _choose(c.asRef, c.name),
      );

  Widget _tabs(BuildContext context, AppLocalizations l, FoodDb foods) => ListView(
        key: const Key('food.tabs'),
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<_Tab>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: _Tab.recent, label: Text(l.foodRecent)),
                ButtonSegment(value: _Tab.plates, label: Text(l.foodPlates)),
                ButtonSegment(value: _Tab.own, label: Text(l.foodOwn)),
              ],
              selected: {_tab},
              onSelectionChanged: (v) => setState(() => _tab = v.single),
            ),
          ),
          const SizedBox(height: 8),
          ...switch (_tab) {
            _Tab.recent => _recent(context, l, foods),
            _Tab.plates => _plates(context, l, foods),
            _Tab.own => _ownList(context, l),
          },
        ],
      );

  Widget _hint(String text) =>
      Padding(padding: const EdgeInsets.all(24), child: Text(text, textAlign: TextAlign.center));

  List<Widget> _recent(BuildContext context, AppLocalizations l, FoodDb foods) {
    final english = isEnglish(context);
    final day = DateTime.parse(widget.day);
    final before = dayKey(addDays(day, -1));
    final previous = (ref.watch(foodRangeProvider((before, before))).value ?? const <FoodEntry>[])
        .where((e) => e.meal == widget.meal)
        .toList();
    final recent = recentFoods(ref.watch(latestFoodsProvider).value ?? const []);
    final isToday = widget.day == dayKey(ref.read(clockProvider)());
    final repeat = isToday ? l.foodRepeatYesterday : l.foodRepeatPrevious;
    final cs = Theme.of(context).colorScheme;
    return [
      if (previous.isNotEmpty)
        Card(
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          color: cs.primaryContainer,
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            key: const Key('food.repeat'),
            textColor: cs.onPrimaryContainer,
            iconColor: cs.onPrimaryContainer,
            leading: const Icon(Icons.replay),
            title: Text(repeat),
            subtitle: Text('${previous.map((e) => entryName(e, foods, english)).join(', ')} · '
                '${wholeText(context, sumEntries(previous).kcal)} kcal'),
            onTap: () => _copy(previous, repeat),
          ),
        ),
      if (recent.isEmpty) _hint(l.foodNoRecent),
      for (final e in recent)
        ListTile(
          key: Key('food.recent.${e.name}'),
          title: Text(entryName(e, foods, english)),
          subtitle: Text('${entryPortion(e, foods, english)} · ${wholeText(context, e.kcal)} kcal'),
          trailing: IconButton.filledTonal(
            key: Key('food.recent.add.${e.name}'),
            tooltip: l.foodAdd,
            icon: const Icon(Icons.add),
            onPressed: () => _copy([e], entryName(e, foods, english)),
          ),
          // Tocar el nombre permite cambiar la cantidad.
          onTap: () {
            final food = foods.byId[e.foodId];
            final own = (ref.read(customFoodsProvider).value ?? const <CustomFood>[])
                .where((c) => c.id == e.customFoodId)
                .firstOrNull;
            if (food != null) {
              _choose(FoodRef(food), food.name(english));
            } else if (own != null) {
              _choose(own.asRef, own.name);
            } else {
              _copy([e], e.name);
            }
          },
        ),
    ];
  }

  List<Widget> _plates(BuildContext context, AppLocalizations l, FoodDb foods) {
    final english = isEnglish(context);
    final list = ref.watch(savedPlatesProvider).value ?? const <SavedPlate>[];
    return [
      if (list.isEmpty) _hint(l.foodNoPlates),
      for (final p in list)
        Builder(builder: (context) {
          final (items, _) = decodePlate(foods, p.itemsJson);
          final t = plateTotal(items);
          Future<void> add() async {
            final ids = await _repo.add(widget.day, widget.meal, [
              for (final i in items)
                (ref: FoodRef(i.food), name: i.food.name(english), qty: i.qty, measure: i.measure),
            ]);
            if (context.mounted) showAdded(context, ref, widget.meal, p.name, ids);
          }

          return ListTile(
            key: Key('food.plate.${p.name}'),
            title: Text(p.name),
            subtitle: Text('${items.map((i) => i.food.name(english)).join(', ')} · '
                '${l.foodMealLine(wholeText(context, t['kcal'] ?? 0), wholeText(context, t['protein_g'] ?? 0))}'),
            trailing: IconButton.filledTonal(tooltip: l.foodAdd, icon: const Icon(Icons.add), onPressed: add),
            onTap: add,
          );
        }),
      Center(
        child: TextButton(
          key: const Key('food.openNutrition'),
          onPressed: () => context.push(Routes.toolNutrition),
          child: Text(l.nutriTitle),
        ),
      ),
    ];
  }

  List<Widget> _ownList(BuildContext context, AppLocalizations l) {
    final list = ref.watch(customFoodsProvider).value ?? const <CustomFood>[];
    return [
      if (list.isEmpty) _hint(l.foodNoOwn),
      for (final c in list) _ownTile(context, l, c),
      const SizedBox(height: 8),
      Center(child: _createButton(l)),
    ];
  }
}
