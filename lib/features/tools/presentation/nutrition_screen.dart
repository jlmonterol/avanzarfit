import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/energy.dart';
import '../data/saved_plates_repository.dart';
import '../domain/nutrition.dart';
import 'energy_screen.dart' show EnergyInputs;

/// Base de alimentos de fábrica (USDA FoodData Central), cargada una vez.
/// Se decodifica aquí mismo (130 KB): `loadString` lo haría en otro isolate.
final foodDbProvider = FutureProvider<FoodDb>((ref) async {
  final bytes = await rootBundle.load('assets/nutrition/foods.json');
  return FoodDb.fromJson(utf8.decode(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes)));
});

/// Colores de las partes del plato (los de AmazingCalc).
const plateColors = {
  PlatePart.vegetables: Color(0xFF5DAE4B),
  PlatePart.proteins: Color(0xFFD9704F),
  PlatePart.carbohydrates: Color(0xFFEBB943),
};

/// Calculadora nutricional: elegir un alimento y su porción, armar el plato
/// (la comida completa), ver vitaminas y minerales y compararlo con el plato
/// saludable. El plato y el modelo se guardan entre visitas.
class NutritionScreen extends ConsumerStatefulWidget {
  const NutritionScreen({super.key});

  @override
  ConsumerState<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends ConsumerState<NutritionScreen> {
  final _search = TextEditingController();
  final _qty = TextEditingController(text: '1');
  String? _group;
  Food? _food;
  int _measure = 0;
  List<PlateItem> _plate = [];
  PlateModel _model = PlateModel.minsa;
  bool _loaded = false;
  ({double kcal, double protein})? _goal;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
    _qty.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    _qty.dispose();
    super.dispose();
  }

  /// Plato guardado y meta del día (de Calorías y proteína).
  Future<void> _load(FoodDb foods) async {
    _loaded = true;
    final db = ref.read(databaseProvider);
    final settings = await db.select(db.appSettings).getSingleOrNull();
    final (plate, model) = _decodePlate(foods, settings?.nutritionJson);
    ({double kcal, double protein})? goal;
    final energy = settings?.energyJson;
    if (energy != null) {
      try {
        final inputs = EnergyInputs.fromJson((jsonDecode(energy) as Map).cast<String, Object?>());
        final p = inputs.person;
        if (p != null && validateEnergy(p) == null) {
          final plan = energyPlan(p, inputs.goal, inputs.proteinLevel, inputs.vegetarian, inputs.meals);
          goal = (kcal: plan.kcal, protein: plan.protein.mid);
        }
      } on Object {
        goal = null;
      }
    }
    if (!mounted) return;
    setState(() {
      _plate = plate;
      _model = model;
      _goal = goal;
    });
  }

  /// Plato en JSON: el modelo y cada alimento con su cantidad y medida.
  String _encodePlate() => jsonEncode({
        'model': _model.name,
        'items': [
          for (final it in _plate)
            {'food': it.food.id, 'qty': it.qty, 'measure': it.measure.labelEn, 'grams': it.measure.grams},
        ],
      });

  static (List<PlateItem>, PlateModel) _decodePlate(FoodDb foods, String? json) {
    final plate = <PlateItem>[];
    var model = PlateModel.minsa;
    if (json == null) return (plate, model);
    try {
      final m = jsonDecode(json) as Map<String, dynamic>;
      model = PlateModel.values.firstWhere((v) => v.name == m['model'], orElse: () => PlateModel.minsa);
      for (final it in m['items'] as List) {
        final food = foods.byId[it['food'] as int];
        if (food == null) continue;
        final grams = (it['grams'] as num).toDouble();
        final measure = food.measures.firstWhere(
          (x) => x.labelEn == it['measure'] && x.grams == grams,
          orElse: () => Measure(it['measure'] as String, it['measure'] as String, grams),
        );
        plate.add(PlateItem(food, (it['qty'] as num).toDouble(), measure));
      }
    } on Object {
      // Un plato guardado que no se puede leer se descarta.
    }
    return (plate, model);
  }

  Future<void> _save() async {
    await ref.read(databaseProvider).updateSettings(AppSettingsCompanion(nutritionJson: Value(_encodePlate())));
  }

  /// Guarda el plato actual con un nombre y un tiempo de comida.
  Future<void> _savePlateAs(AppLocalizations l) async {
    final name = TextEditingController();
    var meal = _suggestMeal(DateTime.now());
    final formKey = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l.nutriSaveTitle),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const Key('nutri.save.name'),
                  controller: name,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: l.nutriSaveName),
                  validator: (v) => (v ?? '').trim().isEmpty ? l.nutriSaveNameMissing : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<MealTime>(
                  key: const Key('nutri.save.meal'),
                  initialValue: meal,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l.nutriMealTime),
                  items: [
                    for (final m in MealTime.values) DropdownMenuItem(value: m, child: Text(mealTimeName(l, m))),
                  ],
                  onChanged: (v) => setState(() => meal = v ?? meal),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
            FilledButton(
              key: const Key('nutri.save.ok'),
              onPressed: () {
                if (formKey.currentState!.validate()) Navigator.pop(context, true);
              },
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    await ref.read(savedPlatesRepositoryProvider).save(name: name.text, meal: meal, itemsJson: _encodePlate());
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.nutriSaved(name.text.trim()))));
  }

  /// Tiempo de comida probable según la hora.
  static MealTime _suggestMeal(DateTime now) => switch (now.hour) {
        < 9 => MealTime.breakfast,
        < 11 => MealTime.midMorning,
        < 15 => MealTime.lunch,
        < 18 => MealTime.afternoon,
        _ => MealTime.dinner,
      };

  /// Lista de platos guardados por tiempo de comida: tocar uno lo pone en el
  /// plato (con su modelo); también se pueden borrar.
  Future<void> _openSaved(AppLocalizations l, bool english) async {
    final foods = ref.read(foodDbProvider).value;
    if (foods == null) return;
    final json = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final list = ref.watch(savedPlatesProvider).value ?? const <SavedPlate>[];
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.6,
            builder: (context, controller) => ListView(
              controller: controller,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                  child: Text(l.nutriMyPlates, style: Theme.of(context).textTheme.titleMedium),
                ),
                if (list.isEmpty)
                  Padding(padding: const EdgeInsets.all(24), child: Text(l.nutriNoSaved)),
                for (final meal in MealTime.values)
                  if (list.any((p) => p.meal == meal)) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
                      child: Text(mealTimeName(l, meal),
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(color: Theme.of(context).colorScheme.primary)),
                    ),
                    for (final p in list.where((p) => p.meal == meal))
                      Builder(builder: (context) {
                        final (items, _) = _decodePlate(foods, p.itemsJson);
                        final t = plateTotal(items);
                        return ListTile(
                          key: Key('nutri.saved.${p.name}'),
                          title: Text(p.name),
                          subtitle: Text('${items.map((i) => i.food.name(english)).join(', ')}\n'
                              '${t['kcal']!.toStringAsFixed(0)} kcal · '
                              '${t['protein_g']!.toStringAsFixed(1)} g ${l.nutriProteinShort}'),
                          isThreeLine: true,
                          onTap: () => Navigator.pop(context, p.itemsJson),
                          trailing: IconButton(
                            key: Key('nutri.saved.delete.${p.name}'),
                            tooltip: l.delete,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => ref.read(savedPlatesRepositoryProvider).delete(p.id),
                          ),
                        );
                      }),
                  ],
              ],
            ),
          );
        },
      ),
    );
    if (json == null || !mounted) return;
    final (plate, model) = _decodePlate(foods, json);
    setState(() => _model = model);
    _setPlate(plate);
  }

  void _setPlate(List<PlateItem> plate) {
    setState(() => _plate = plate);
    _save();
  }

  void _select(Food f) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _food = f;
      // Con medida casera, la primera casera ("1 taza"); si no, gramos.
      _measure = f.portions.isEmpty ? 0 : weightMeasures.length;
      _qty.text = f.portions.isEmpty ? '100' : '1';
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final foods = ref.watch(foodDbProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.nutriTitle)),
      body: foods.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (db) {
          if (!_loaded) _load(db);
          return _body(context, l, db);
        },
      ),
    );
  }

  Widget _body(BuildContext context, AppLocalizations l, FoodDb db) {
    final english = Localizations.localeOf(context).languageCode == 'en';
    return ListView(
      key: const Key('nutri.list'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _picker(context, l, db, english),
                const SizedBox(height: 12),
                _portion(context, l, english),
                const SizedBox(height: 12),
                _plateCard(context, l, english),
                const SizedBox(height: 12),
                _healthyPlate(context, l, english),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---------- elegir el alimento ----------

  Widget _picker(BuildContext context, AppLocalizations l, FoodDb db, bool english) {
    final theme = Theme.of(context);
    final matches = [for (final f in db.foods) if (foodMatches(f, _group, _search.text)) f]
      ..sort((a, b) => fold(a.name(english)).compareTo(fold(b.name(english))));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('nutri.search'),
              controller: _search,
              decoration: InputDecoration(
                labelText: l.nutriSearch,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(icon: const Icon(Icons.clear), onPressed: _search.clear),
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String?>(
              key: const Key('nutri.group'),
              initialValue: _group,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.nutriGroup),
              items: [
                DropdownMenuItem(value: null, child: Text(l.nutriAllGroups)),
                for (final g in db.groups) DropdownMenuItem(value: g.key, child: Text(g.name(english))),
              ],
              onChanged: (v) => setState(() => _group = v),
            ),
            const SizedBox(height: 8),
            Text(l.nutriResults(matches.length), style: theme.textTheme.bodySmall),
            SizedBox(
              height: 260,
              child: matches.isEmpty
                  ? Center(child: Text(l.nutriNoResults))
                  : ListView.builder(
                      key: const Key('nutri.results'),
                      itemCount: matches.length,
                      itemBuilder: (_, i) {
                        final f = matches[i];
                        return ListTile(
                          key: Key('nutri.food.${f.id}'),
                          dense: true,
                          selected: _food?.id == f.id,
                          title: Text(f.name(english)),
                          trailing: Text(l.nutriPer100(f.per100g['kcal']!.toStringAsFixed(0))),
                          onTap: () => _select(f),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- la porción ----------

  Widget _portion(BuildContext context, AppLocalizations l, bool english) {
    final theme = Theme.of(context);
    final food = _food;
    if (food == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(l.nutriChoose, key: const Key('nutri.choose')),
        ),
      );
    }
    final measures = food.measures;
    final measure = measures[_measure.clamp(0, measures.length - 1)];
    final qty = parseQty(_qty.text);
    final grams = qty == null ? null : qty * measure.grams;
    final values = grams == null ? null : compute(food, grams);
    return Card(
      key: const Key('nutri.portion'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(food.name(english), style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 96,
                  child: TextField(
                    key: const Key('nutri.qty'),
                    controller: _qty,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                    decoration: InputDecoration(
                      labelText: l.nutriQty,
                      errorText: qty == null ? l.nutriTypeNumber : null,
                      errorMaxLines: 2,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    key: ValueKey('nutri.measure.${food.id}'),
                    initialValue: _measure.clamp(0, measures.length - 1),
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l.nutriMeasure),
                    items: [
                      for (var i = 0; i < measures.length; i++)
                        DropdownMenuItem(
                          value: i,
                          child: Text(measures[i].label(english), overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) => setState(() => _measure = v ?? 0),
                  ),
                ),
              ],
            ),
            if (values != null) ...[
              const SizedBox(height: 8),
              Text(l.nutriGrams(gramsText(grams!)), key: const Key('nutri.grams')),
              const SizedBox(height: 4),
              Text(_macroLine(l, values), key: const Key('nutri.portionLine'), style: theme.textTheme.titleSmall),
              if (energySplit(values) case final s?)
                Text(_splitLine(l, s), style: theme.textTheme.bodySmall),
              ExpansionTile(
                key: const Key('nutri.portionMicros'),
                tilePadding: EdgeInsets.zero,
                title: Text(l.nutriMicros),
                children: [_microTable(context, l, english, values, null)],
              ),
            ],
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(child: _sourceLink(context, l, food)),
                FilledButton.icon(
                  key: const Key('nutri.add'),
                  onPressed: qty == null || qty == 0
                      ? null
                      : () {
                          _setPlate([..._plate, PlateItem(food, qty, measure)]);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(SnackBar(content: Text(l.nutriAdded(food.name(english)))));
                        },
                  icon: const Icon(Icons.add),
                  label: Text(l.nutriAdd),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// "Fuente: USDA FoodData Central" con el enlace al registro (se copia).
  Widget _sourceLink(BuildContext context, AppLocalizations l, Food food) {
    final url = sourceUrl(food);
    final text = Text(l.nutriSource, style: Theme.of(context).textTheme.bodySmall);
    if (url == null) return text;
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        key: const Key('nutri.source'),
        style: TextButton.styleFrom(padding: EdgeInsets.zero),
        onPressed: () async {
          await Clipboard.setData(ClipboardData(text: url));
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.nutriSourceCopied)));
          }
        },
        icon: const Icon(Icons.link, size: 18),
        label: Text(l.nutriSourceRecord(food.fdcId!), style: Theme.of(context).textTheme.bodySmall),
      ),
    );
  }

  // ---------- el plato ----------

  Widget _plateCard(BuildContext context, AppLocalizations l, bool english) {
    final theme = Theme.of(context);
    final total = plateTotal(_plate);
    final goal = _goal;
    return Card(
      key: const Key('nutri.plate'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(l.nutriPlate, style: theme.textTheme.titleMedium)),
                IconButton(
                  key: const Key('nutri.myPlates'),
                  tooltip: l.nutriMyPlates,
                  icon: const Icon(Icons.menu_book_outlined),
                  onPressed: () => _openSaved(l, english),
                ),
                if (_plate.isNotEmpty)
                  IconButton(
                    key: const Key('nutri.savePlate'),
                    tooltip: l.nutriSaveTitle,
                    icon: const Icon(Icons.bookmark_add_outlined),
                    onPressed: () => _savePlateAs(l),
                  ),
                if (_plate.isNotEmpty)
                  TextButton.icon(
                    key: const Key('nutri.clear'),
                    onPressed: () => _setPlate([]),
                    icon: const Icon(Icons.delete_sweep_outlined),
                    label: Text(l.nutriClear),
                  ),
              ],
            ),
            if (_plate.isEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 8, top: 4),
                child: Text(l.nutriEmpty, key: const Key('nutri.empty')),
              ),
            for (var i = 0; i < _plate.length; i++)
              ListTile(
                key: Key('nutri.item.$i'),
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(_plate[i].food.name(english)),
                subtitle: Text(l.nutriItem(
                  qtyText(_plate[i].qty),
                  _plate[i].measure.label(english),
                  gramsText(_plate[i].grams),
                  _plate[i].values['kcal']!.toStringAsFixed(0),
                )),
                trailing: IconButton(
                  key: Key('nutri.remove.$i'),
                  tooltip: l.delete,
                  icon: const Icon(Icons.close),
                  onPressed: () => _setPlate([..._plate]..removeAt(i)),
                ),
              ),
            if (_plate.isNotEmpty) ...[
              const Divider(),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l.nutriTotal(_macroLine(l, total)),
                        key: const Key('nutri.total'), style: theme.textTheme.titleSmall),
                    if (energySplit(total) case final s?)
                      Text(_splitLine(l, s), key: const Key('nutri.split'), style: theme.textTheme.bodySmall),
                    const SizedBox(height: 8),
                    if (goal != null)
                      Text(
                        l.nutriGoal(
                          (100 * total['kcal']! / goal.kcal).toStringAsFixed(0),
                          goal.kcal.toStringAsFixed(0),
                          goal.protein == 0 ? '0' : (100 * total['protein_g']! / goal.protein).toStringAsFixed(0),
                          goal.protein.toStringAsFixed(0),
                        ),
                        key: const Key('nutri.goal'),
                      )
                    else
                      Row(
                        children: [
                          Expanded(child: Text(l.nutriGoalMissing, style: theme.textTheme.bodySmall)),
                          TextButton(
                            key: const Key('nutri.openEnergy'),
                            onPressed: () async {
                              await context.push(Routes.toolEnergy);
                              final db = ref.read(foodDbProvider).value;
                              if (db != null) _load(db);
                            },
                            child: Text(l.toolEnergy),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              ExpansionTile(
                key: const Key('nutri.plateMicros'),
                tilePadding: const EdgeInsets.only(right: 8),
                title: Text(l.nutriMicros),
                children: [_microTable(context, l, english, total, _plate)],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Tabla de los 22 minerales y vitaminas: cantidad y % del valor diario.
  /// Con [plate], los totales a los que les falta algún dato son un mínimo.
  Widget _microTable(
      BuildContext context, AppLocalizations l, bool english, Map<String, double?> v, List<PlateItem>? plate) {
    final theme = Theme.of(context);
    final head = theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold);
    TableRow header(String title) => TableRow(children: [
          Padding(padding: const EdgeInsets.only(top: 8, bottom: 4), child: Text(title, style: head)),
          Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Text(l.nutriAmount, style: head, textAlign: TextAlign.end)),
          Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Text(l.nutriDaily, style: head, textAlign: TextAlign.end)),
        ]);
    TableRow row(String key) {
      final partial = plate != null && v[key] != null && plateMissing(plate, key) > 0;
      return TableRow(
        key: ValueKey('nutri.micro.$key'),
        children: [
          Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: Text(microName(key, english))),
          Text(microAmount(key, v[key], partial: partial), textAlign: TextAlign.end),
          Text(microPercent(key, v[key], partial: partial), textAlign: TextAlign.end),
        ],
      );
    }

    final micro = nutrientKeys.skip(firstMicro);
    return Padding(
      padding: const EdgeInsets.only(right: 8, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Table(
            columnWidths: const {0: FlexColumnWidth(3), 1: FlexColumnWidth(2), 2: FlexColumnWidth(1.4)},
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              header(l.nutriMinerals),
              for (final k in micro.where(minerals.contains)) row(k),
              header(l.nutriVitamins),
              for (final k in micro.where((k) => !minerals.contains(k))) row(k),
            ],
          ),
          const SizedBox(height: 8),
          Text(l.nutriMicroNote, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }

  // ---------- plato saludable ----------

  Widget _healthyPlate(BuildContext context, AppLocalizations l, bool english) {
    final theme = Theme.of(context);
    final check = plateCheck(_plate, _model);
    final advice = check == null ? null : plateAdvice(_plate, _model, check, english: english).split('\n');
    return Card(
      key: const Key('nutri.healthy'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.nutriHealthyPlate, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<PlateModel>(
              key: const Key('nutri.model'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: PlateModel.minsa, label: Text(l.nutriModelMinsa)),
                ButtonSegment(value: PlateModel.harvard, label: Text(l.nutriModelHarvard)),
              ],
              selected: {_model},
              onSelectionChanged: (s) {
                setState(() => _model = s.first);
                _save();
              },
            ),
            const SizedBox(height: 4),
            Text(_model == PlateModel.minsa ? l.nutriModelMinsaHint : l.nutriModelHarvardHint,
                style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            if (check == null)
              Text(l.nutriPlateCheckEmpty, key: const Key('nutri.checkEmpty'))
            else ...[
              Center(
                child: SizedBox(
                  key: const Key('nutri.chart'),
                  width: 180,
                  height: 180,
                  child: CustomPaint(painter: _PlatePainter(check.pct, theme.colorScheme.surface)),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                children: [
                  for (final (part, name) in [
                    (PlatePart.vegetables, l.nutriPartVegetables),
                    (PlatePart.proteins, l.nutriPartProteins),
                    (PlatePart.carbohydrates, l.nutriPartCarbs),
                  ])
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Container(width: 12, height: 12, color: plateColors[part]),
                      const SizedBox(width: 4),
                      Text(name, style: theme.textTheme.bodySmall),
                    ]),
                ],
              ),
              Text(l.nutriChartHint, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
              const SizedBox(height: 12),
              for (var i = 0; i < advice!.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    advice[i],
                    key: Key('nutri.advice.$i'),
                    style: i < 3
                        ? theme.textTheme.bodyMedium?.copyWith(
                            color: check.status[i] == 0 ? null : theme.colorScheme.error,
                          )
                        : i == advice.length - 1
                            ? theme.textTheme.bodySmall
                            : theme.textTheme.bodyMedium,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  String _macroLine(AppLocalizations l, Map<String, double?> v) => l.nutriMacros(
        v['kcal']!.toStringAsFixed(0),
        v['protein_g']!.toStringAsFixed(1),
        v['fat_g']!.toStringAsFixed(1),
        v['carbs_g']!.toStringAsFixed(1),
        (v['fiber_g'] ?? 0).toStringAsFixed(1),
      );

  String _splitLine(AppLocalizations l, List<double> s) =>
      l.nutriSplit(s[0].toStringAsFixed(0), s[1].toStringAsFixed(0), s[2].toStringAsFixed(0));
}

/// Gramos: sin decimales si son enteros ("158"), si no con uno ("13.5").
String gramsText(double g) => g == g.roundToDouble() ? g.toStringAsFixed(0) : g.toStringAsFixed(1);

/// Cantidad: "1", "1.5", "0.25".
String qtyText(double q) {
  if (q == q.roundToDouble()) return q.toStringAsFixed(0);
  return q.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');
}

/// Anillo exterior con la meta (50/25/25) y círculo interior con el plato.
class _PlatePainter extends CustomPainter {
  _PlatePainter(this.pct, this.gap);

  /// % de verduras, proteínas y carbohidratos dentro del plato.
  final List<double> pct;
  final Color gap;

  static const _parts = [PlatePart.vegetables, PlatePart.proteins, PlatePart.carbohydrates];

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    void slices(double radius, List<double> shares, {double alpha = 1}) {
      var start = -math.pi / 2;
      for (var i = 0; i < 3; i++) {
        final sweep = 2 * math.pi * shares[i] / 100;
        if (sweep <= 0) continue;
        canvas.drawArc(Rect.fromCircle(center: c, radius: radius), start, sweep, true,
            Paint()..color = plateColors[_parts[i]]!.withValues(alpha: alpha));
        start += sweep;
      }
    }

    // Meta: anillo claro; plato servido: círculo interior.
    slices(r, const [50, 25, 25], alpha: 0.45);
    canvas.drawCircle(c, r * 0.78, Paint()..color = gap);
    slices(r * 0.72, pct);
  }

  @override
  bool shouldRepaint(_PlatePainter old) => old.pct != pct || old.gap != gap;
}

/// Nombre del tiempo de comida.
String mealTimeName(AppLocalizations l, MealTime m) => switch (m) {
      MealTime.breakfast => l.mealBreakfast,
      MealTime.midMorning => l.mealMidMorning,
      MealTime.brunch => l.mealBrunch,
      MealTime.lunch => l.mealLunch,
      MealTime.afternoon => l.mealAfternoon,
      MealTime.dinner => l.mealDinner,
    };
