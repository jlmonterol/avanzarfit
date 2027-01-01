import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/units.dart';
import '../../../core/widgets/number_field.dart';
import '../../../data/db/database.dart';
import '../../../l10n/app_localizations.dart';
import '../data/food_log_repository.dart';
import '../domain/food_log.dart';
import 'food_widgets.dart';

/// Crear o corregir un alimento propio con los datos de su etiqueta. Al
/// guardar, vuelve con el alimento.
class CustomFoodScreen extends ConsumerStatefulWidget {
  const CustomFoodScreen({super.key, this.food});
  final CustomFood? food;

  @override
  ConsumerState<CustomFoodScreen> createState() => _CustomFoodScreenState();
}

class _CustomFoodScreenState extends ConsumerState<CustomFoodScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.food?.name);
  late final _portion = TextEditingController(text: widget.food?.portionName);
  late final _grams = TextEditingController(text: numberText(widget.food?.portionGrams));
  late final _kcal = TextEditingController(text: numberText(widget.food?.kcal));
  late final _protein = TextEditingController(text: numberText(widget.food?.proteinG));
  late final _carbs = TextEditingController(text: numberText(widget.food?.carbsG));
  late final _fat = TextEditingController(text: numberText(widget.food?.fatG));

  List<TextEditingController> get _numbers => [_grams, _kcal, _protein, _carbs, _fat];

  @override
  void initState() {
    super.initState();
    for (final c in _numbers) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _portion, ..._numbers]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save(AppLocalizations l) async {
    if (!_form.currentState!.validate()) return;
    final saved = await ref.read(foodLogRepositoryProvider).saveCustom(
          id: widget.food?.id,
          name: _name.text,
          portionName: _portion.text.trim().isEmpty ? l.foodOwnPortionDefault : _portion.text,
          portionGrams: Units.parse(_grams.text)!,
          perPortion: FoodMacros(Units.parse(_kcal.text)!, Units.parse(_protein.text)!,
              Units.parse(_carbs.text)!, Units.parse(_fat.text)!),
        );
    if (mounted) context.pop(saved);
  }

  Future<void> _delete(AppLocalizations l) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${l.delete}: ${widget.food!.name}'),
        content: Text(l.foodOwnDeleteHint),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(
            key: const Key('food.own.delete.ok'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(foodLogRepositoryProvider).deleteCustom(widget.food!.id);
    if (mounted) context.pop();
  }

  /// Avisa si lo escrito no cuadra; no impide guardar.
  Widget? _check(BuildContext context, AppLocalizations l) {
    final v = [for (final c in _numbers) Units.parse(c.text)];
    if (v.any((x) => x == null)) return null;
    final [grams!, kcal!, protein!, carbs!, fat!] = v;
    final cs = Theme.of(context).colorScheme;
    final heavy = protein + carbs + fat > grams * 1.05;
    final ok = !heavy && labelMatches(FoodMacros(kcal, protein, carbs, fat));
    return Padding(
      key: Key(ok ? 'food.own.ok' : 'food.own.warning'),
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          Icon(ok ? Icons.check_circle_outline : Icons.error_outline, color: ok ? cs.primary : cs.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(heavy
                ? l.foodOwnTooHeavy
                : ok
                    ? l.foodOwnMatch
                    : l.foodOwnMismatch(
                        wholeText(context, macroKcal(protein: protein, carbs: carbs, fat: fat)))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget number(String key, TextEditingController c, String label, {double max = 5000, bool positive = false}) =>
        NumberField(
          key: Key(key),
          controller: c,
          label: label,
          required: true,
          max: max,
          validator: positive ? (t) => Units.parse(t!)! > 0 ? null : l.foodOwnPositive : null,
        );
    Widget pair(Widget a, Widget b) => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Expanded(child: a), const SizedBox(width: 12), Expanded(child: b)],
          ),
        );
    return Scaffold(
      appBar: AppBar(
        title: Text(l.foodOwnNew),
        actions: [
          if (widget.food != null)
            IconButton(
              key: const Key('food.own.delete'),
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(l),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.foodOwnIntro),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('food.own.name'),
                    controller: _name,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(labelText: l.foodOwnName),
                    validator: (v) => (v ?? '').trim().isEmpty ? l.nutriSaveNameMissing : null,
                  ),
                  pair(
                    TextFormField(
                      key: const Key('food.own.portion'),
                      controller: _portion,
                      decoration: InputDecoration(labelText: l.foodOwnPortion),
                    ),
                    number('food.own.grams', _grams, l.foodOwnWeight, positive: true),
                  ),
                  pair(
                    number('food.own.kcal', _kcal, l.foodOwnKcal, max: 20000),
                    number('food.own.protein', _protein, l.foodOwnProtein),
                  ),
                  pair(
                    number('food.own.carbs', _carbs, l.foodOwnCarbs),
                    number('food.own.fat', _fat, l.foodOwnFat),
                  ),
                  ?_check(context, l),
                  const SizedBox(height: 24),
                  FilledButton(
                    key: const Key('food.own.save'),
                    onPressed: () => _save(l),
                    child: Text(l.save),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
