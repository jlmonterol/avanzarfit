import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/units.dart';
import '../../../data/db/database.dart';
import '../../../l10n/app_localizations.dart';
import '../data/food_log_repository.dart';
import '../domain/food_log.dart';
import '../domain/nutrition.dart';
import 'food_widgets.dart';
import 'nutrition_screen.dart' show foodDbProvider, mealTimeName;

/// Lo que se eligió en la hoja; [delete] solo al editar.
typedef PortionChoice = ({MealTime meal, double qty, Measure measure, bool delete});

/// Hoja para elegir la cantidad de un alimento y ver lo que aporta. Con
/// [editing] también se puede cambiar de comida o eliminar.
Future<PortionChoice?> showPortionSheet(
  BuildContext context, {
  required FoodRef ref,
  required String name,
  required MealTime meal,
  double? qty,
  Measure? measure,
  bool editing = false,
}) =>
    showModalBottomSheet<PortionChoice>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) =>
          _PortionSheet(foodRef: ref, name: name, meal: meal, qty: qty, measure: measure, editing: editing),
    );

/// Corrige o elimina lo que ya se anotó.
Future<void> editEntry(BuildContext context, WidgetRef ref, FoodEntry e) async {
  final l = AppLocalizations.of(context);
  final repo = ref.read(foodLogRepositoryProvider);
  final foods = ref.read(foodDbProvider).value;
  final custom =
      (ref.read(customFoodsProvider).value ?? const <CustomFood>[]).where((c) => c.id == e.customFoodId).firstOrNull;
  final name = entryName(e, foods, isEnglish(context));
  final known = foods?.byId[e.foodId];
  // Los propios se recalculan con los valores que se anotaron, aunque después
  // se hayan corregido.
  final food = known ??
      Food(0, e.name, e.name, '', '', null, {
        for (final (k, v) in [('kcal', e.kcal), ('protein_g', e.proteinG), ('carbs_g', e.carbsG), ('fat_g', e.fatG)])
          k: e.grams > 0 ? v * 100 / e.grams : 0,
      }, [
        if (custom != null) Measure(custom.portionName, custom.portionName, custom.portionGrams),
      ]);
  final foodRef = FoodRef(food, customId: e.customFoodId);
  final measure = food.measures.where((m) => m.labelEn == e.measure && m.grams == e.unitGrams).firstOrNull ??
      Measure(e.measure, e.measure, e.unitGrams);
  final r = await showPortionSheet(context,
      ref: foodRef, name: name, meal: e.meal, qty: e.qty, measure: measure, editing: true);
  if (r == null) return;
  if (r.delete) {
    await repo.delete([e.id]);
    if (context.mounted) showUndo(context, l.foodDeleted(name), () => repo.restore(e));
    return;
  }
  await repo.update(e.id, r.meal, (ref: foodRef, name: e.name, qty: r.qty, measure: r.measure));
}

class _PortionSheet extends StatefulWidget {
  const _PortionSheet({
    required this.foodRef,
    required this.name,
    required this.meal,
    required this.editing,
    this.qty,
    this.measure,
  });
  final FoodRef foodRef;
  final String name;
  final MealTime meal;
  final double? qty;
  final Measure? measure;
  final bool editing;

  @override
  State<_PortionSheet> createState() => _PortionSheetState();
}

class _PortionSheetState extends State<_PortionSheet> {
  late final List<Measure> _measures;
  late int _index;
  late final TextEditingController _qty;
  late MealTime _meal = widget.meal;

  @override
  void initState() {
    super.initState();
    final food = widget.foodRef.food;
    final given = widget.measure;
    _measures = [...food.measures];
    final (start, qty) = food.startMeasure;
    _index = start;
    if (given != null) {
      _index = _measures.indexWhere((m) => m.labelEn == given.labelEn && m.grams == given.grams);
      if (_index < 0) {
        _measures.add(given);
        _index = _measures.length - 1;
      }
    }
    _qty = TextEditingController(text: widget.qty == null ? qty : Units.format(widget.qty!));
  }

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final english = isEnglish(context);
    final colors = macroColors(theme.brightness);
    final qty = parseQty(_qty.text);
    final valid = qty != null && qty > 0 && qty <= 100000;
    final measure = _measures[_index];
    final grams = valid ? qty * measure.grams : 0.0;
    final m = widget.foodRef.of(grams);
    Widget macro(String label, String value, [Color? color]) => Padding(
          padding: const EdgeInsets.only(right: 20, top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: theme.textTheme.titleMedium?.copyWith(color: color)),
              Text(label, style: theme.textTheme.bodySmall),
            ],
          ),
        );
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.name, style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 104,
                child: TextField(
                  key: const Key('food.qty'),
                  controller: _qty,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                  decoration: InputDecoration(
                    labelText: l.nutriQty,
                    errorText: valid ? null : l.nutriTypeNumber,
                    errorMaxLines: 3,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<int>(
                  key: const Key('food.measure'),
                  initialValue: _index,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l.nutriMeasure),
                  items: [
                    for (final (i, x) in _measures.indexed)
                      DropdownMenuItem(value: i, child: Text(x.label(english), overflow: TextOverflow.ellipsis)),
                  ],
                  onChanged: (v) => setState(() => _index = v ?? _index),
                ),
              ),
            ],
          ),
          if (widget.editing) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<MealTime>(
              key: const Key('food.meal'),
              initialValue: _meal,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.foodMeal),
              items: [for (final x in MealTime.values) DropdownMenuItem(value: x, child: Text(mealTimeName(l, x)))],
              onChanged: (v) => setState(() => _meal = v ?? _meal),
            ),
          ],
          const SizedBox(height: 4),
          Wrap(
            children: [
              macro(l.nutriGrams(wholeGrams(grams)), '${wholeText(context, m.kcal)} kcal'),
              macro(l.foodProtein, '${wholeGrams(m.protein)} g', colors.protein),
              macro(l.foodCarbs, '${wholeGrams(m.carbs)} g', colors.carbs),
              macro(l.foodFat, '${wholeGrams(m.fat)} g', colors.fat),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              if (widget.editing) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('food.delete'),
                    onPressed: () =>
                        Navigator.pop(context, (meal: _meal, qty: 0.0, measure: measure, delete: true)),
                    icon: const Icon(Icons.delete_outline),
                    label: FittedBox(fit: BoxFit.scaleDown, child: Text(l.delete)),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: FilledButton(
                  key: const Key('food.save'),
                  onPressed: valid
                      ? () => Navigator.pop(context, (meal: _meal, qty: qty, measure: measure, delete: false))
                      : null,
                  child: Text(widget.editing ? l.save : l.foodAddToMeal(mealTimeName(l, _meal)),
                      textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
