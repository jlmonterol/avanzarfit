import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/units.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../profile/data/profile_repository.dart';
import '../domain/energy.dart';

/// Datos de la calculadora que se recuerdan entre visitas.
class EnergyInputs {
  const EnergyInputs({
    this.male = false,
    this.age = 30,
    this.heightCm = 165,
    this.weightKg = 65,
    this.fatPct,
    this.activity = 0,
    this.formula = BmrFormula.mifflin,
    this.goal = EnergyGoal.maintain,
    this.proteinLevel = 0,
    this.vegetarian = false,
    this.meals = 4,
  });

  final bool male;
  final double? age, heightCm, weightKg, fatPct;
  final int activity;
  final BmrFormula formula;
  final EnergyGoal goal;
  final int proteinLevel;
  final bool vegetarian;
  final int meals;

  EnergyInputs copyWith({
    bool? male,
    double? Function()? age,
    double? Function()? heightCm,
    double? Function()? weightKg,
    double? Function()? fatPct,
    int? activity,
    BmrFormula? formula,
    EnergyGoal? goal,
    int? proteinLevel,
    bool? vegetarian,
    int? meals,
  }) =>
      EnergyInputs(
        male: male ?? this.male,
        age: age == null ? this.age : age(),
        heightCm: heightCm == null ? this.heightCm : heightCm(),
        weightKg: weightKg == null ? this.weightKg : weightKg(),
        fatPct: fatPct == null ? this.fatPct : fatPct(),
        activity: activity ?? this.activity,
        formula: formula ?? this.formula,
        goal: goal ?? this.goal,
        proteinLevel: proteinLevel ?? this.proteinLevel,
        vegetarian: vegetarian ?? this.vegetarian,
        meals: meals ?? this.meals,
      );

  /// Faltan datos o no son números: no se calcula.
  EnergyPerson? get person => age == null || heightCm == null || weightKg == null
      ? null
      : EnergyPerson(
          male: male,
          age: age!,
          heightCm: heightCm!,
          weightKg: weightKg!,
          fatPct: fatPct,
          activity: activity,
          formula: formula,
        );

  Map<String, Object?> toJson() => {
        'male': male,
        'age': age,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'fatPct': fatPct,
        'activity': activity,
        'formula': formula.name,
        'goal': goal.name,
        'proteinLevel': proteinLevel,
        'vegetarian': vegetarian,
        'meals': meals,
      };

  factory EnergyInputs.fromJson(Map<String, Object?> j) {
    double? d(String k) => (j[k] as num?)?.toDouble();
    int i(String k, int fallback, int max) {
      final v = (j[k] as num?)?.toInt() ?? fallback;
      return v < 0 || v > max ? fallback : v;
    }

    return EnergyInputs(
      male: j['male'] == true,
      age: d('age'),
      heightCm: d('heightCm'),
      weightKg: d('weightKg'),
      fatPct: d('fatPct'),
      activity: i('activity', 0, 4),
      formula: BmrFormula.values.asNameMap()[j['formula']] ?? BmrFormula.mifflin,
      goal: EnergyGoal.values.asNameMap()[j['goal']] ?? EnergyGoal.maintain,
      proteinLevel: i('proteinLevel', 0, 4),
      vegetarian: j['vegetarian'] == true,
      meals: i('meals', 4, 10),
    );
  }

  /// Con los datos del perfil (sexo, edad, estatura, último peso) donde los
  /// haya; lo demás queda igual.
  EnergyInputs withProfile(Profile? profile, double? latestWeightKg, DateTime today) => copyWith(
        male: profile?.sex == null ? null : profile!.sex == Sex.male,
        age: profile?.birthDate == null ? null : () => ageAt(profile!.birthDate!, today).toDouble(),
        heightCm: profile?.heightCm == null ? null : () => profile!.heightCm,
        weightKg: latestWeightKg == null ? null : () => latestWeightKg,
      );
}

String _activityName(AppLocalizations l, int i) => [
      l.energyActivity0,
      l.energyActivity1,
      l.energyActivity2,
      l.energyActivity3,
      l.energyActivity4,
    ][i];

String _activityHint(AppLocalizations l, int i) => [
      l.energyActivityHint0,
      l.energyActivityHint1,
      l.energyActivityHint2,
      l.energyActivityHint3,
      l.energyActivityHint4,
    ][i];

String _formulaName(AppLocalizations l, BmrFormula f) => switch (f) {
      BmrFormula.mifflin => l.energyFormula0,
      BmrFormula.hbRevised => l.energyFormula1,
      BmrFormula.hbOriginal => l.energyFormula2,
      BmrFormula.katch => l.energyFormula3,
    };

String energyGoalName(AppLocalizations l, EnergyGoal g) => switch (g) {
      EnergyGoal.maintain => l.energyGoal0,
      EnergyGoal.lose025 => l.energyGoal1,
      EnergyGoal.lose05 => l.energyGoal2,
      EnergyGoal.lose1 => l.energyGoal3,
      EnergyGoal.gain5 => l.energyGoal4,
      EnergyGoal.gain10 => l.energyGoal5,
    };

String _proteinName(AppLocalizations l, int i) => [
      l.energyProtein0,
      l.energyProtein1,
      l.energyProtein2,
      l.energyProtein3,
      l.energyProtein4,
    ][i];

String _errorText(AppLocalizations l, EnergyError e) => switch (e) {
      EnergyError.age => l.energyErrorAge,
      EnergyError.height => l.energyErrorHeight,
      EnergyError.weight => l.energyErrorWeight,
      EnergyError.fat => l.energyErrorFat,
    };

/// Herramientas → Calorías y proteína. Todo se recalcula al cambiar
/// cualquier dato, sin botón Calcular, y los datos se recuerdan.
class EnergyScreen extends ConsumerStatefulWidget {
  const EnergyScreen({super.key});

  @override
  ConsumerState<EnergyScreen> createState() => _EnergyScreenState();
}

class _EnergyScreenState extends ConsumerState<EnergyScreen> {
  EnergyInputs? _inputs;

  /// Cambia cada vez que los campos de texto deben volver a llenarse (al
  /// cargar o al tomar los datos del perfil).
  int _fill = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = ref.read(databaseProvider);
    final settings = await db.select(db.appSettings).getSingleOrNull();
    final saved = settings?.energyJson;
    EnergyInputs inputs;
    if (saved != null) {
      try {
        inputs = EnergyInputs.fromJson((jsonDecode(saved) as Map).cast<String, Object?>());
      } on Object {
        inputs = await _fromProfile(const EnergyInputs());
      }
    } else {
      inputs = await _fromProfile(const EnergyInputs());
    }
    if (mounted) setState(() => _inputs = inputs);
  }

  Future<EnergyInputs> _fromProfile(EnergyInputs base) async {
    final repo = ref.read(profileRepositoryProvider);
    final profile = await repo.getProfile();
    final weight = await repo.bodyWeightAt(DateTime.now());
    return base.withProfile(profile, weight, DateTime.now());
  }

  Future<void> _useProfile() async {
    final inputs = await _fromProfile(_inputs!);
    _update(inputs, refill: true);
  }

  void _update(EnergyInputs inputs, {bool refill = false}) {
    setState(() {
      _inputs = inputs;
      if (refill) _fill++;
    });
    ref
        .read(databaseProvider)
        .updateSettings(AppSettingsCompanion(energyJson: Value(jsonEncode(inputs.toJson()))));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final inputs = _inputs;
    return Scaffold(
      appBar: AppBar(title: Text(l.toolEnergy)),
      body: inputs == null
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(builder: (context, box) {
              final form = _Form(
                key: ValueKey(_fill),
                inputs: inputs,
                onChanged: _update,
                onUseProfile: _useProfile,
              );
              final results = _Results(inputs: inputs, onGoal: (g) => _update(inputs.copyWith(goal: g)));
              // En pantallas anchas, datos y resultados lado a lado.
              if (box.maxWidth >= 900) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        child: ListView(padding: const EdgeInsets.all(16), children: [form])),
                    Expanded(
                        child: ListView(padding: const EdgeInsets.all(16), children: [results])),
                  ],
                );
              }
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Column(children: [form, const SizedBox(height: 16), results]),
                    ),
                  ),
                ],
              );
            }),
    );
  }
}

class _Form extends StatefulWidget {
  const _Form({super.key, required this.inputs, required this.onChanged, required this.onUseProfile});
  final EnergyInputs inputs;
  final ValueChanged<EnergyInputs> onChanged;
  final VoidCallback onUseProfile;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  static String _num(double? v) =>
      v == null ? '' : (v == v.roundToDouble() ? '${v.round()}' : Units.format(v));

  late final _age = TextEditingController(text: _num(widget.inputs.age));
  late final _height = TextEditingController(text: _num(widget.inputs.heightCm));
  late final _weight = TextEditingController(text: _num(widget.inputs.weightKg));
  late final _fat = TextEditingController(text: _num(widget.inputs.fatPct));

  @override
  void dispose() {
    for (final c in [_age, _height, _weight, _fat]) {
      c.dispose();
    }
    super.dispose();
  }

  EnergyInputs get i => widget.inputs;

  Widget _number(String key, TextEditingController c, String label,
          EnergyInputs Function(double?) apply) =>
      TextField(
        key: Key('energy.$key'),
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
        decoration: InputDecoration(labelText: label),
        onChanged: (t) => widget.onChanged(apply(Units.parse(t))),
      );

  Widget _dropdown<T>(String key, String label, T value, List<T> values, String Function(T) name,
          ValueChanged<T> onChanged) =>
      DropdownButtonFormField<T>(
        key: Key('energy.$key'),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final v in values)
            DropdownMenuItem(value: v, child: Text(name(v), overflow: TextOverflow.ellipsis)),
        ],
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    const gap = SizedBox(height: 12);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Si no cabe en una línea, el botón pasa debajo del título.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l.energyYourData, style: theme.textTheme.titleMedium),
                TextButton.icon(
                  key: const Key('energy.useProfile'),
                  onPressed: widget.onUseProfile,
                  icon: const Icon(Icons.person_outline),
                  label: Text(l.energyUseProfile),
                ),
              ],
            ),
            gap,
            SegmentedButton<bool>(
              key: const Key('energy.sex'),
              segments: [
                ButtonSegment(value: false, label: Text(l.sexFemale), icon: const Icon(Icons.female)),
                ButtonSegment(value: true, label: Text(l.sexMale), icon: const Icon(Icons.male)),
              ],
              selected: {i.male},
              onSelectionChanged: (v) => widget.onChanged(i.copyWith(male: v.first)),
            ),
            gap,
            Row(
              children: [
                Expanded(child: _number('age', _age, l.energyAge, (v) => i.copyWith(age: () => v))),
                const SizedBox(width: 12),
                Expanded(
                    child: _number('height', _height, l.energyHeight, (v) => i.copyWith(heightCm: () => v))),
              ],
            ),
            gap,
            Row(
              children: [
                Expanded(
                    child: _number('weight', _weight, l.energyWeight, (v) => i.copyWith(weightKg: () => v))),
                const SizedBox(width: 12),
                Expanded(child: _number('fat', _fat, l.energyFat, (v) => i.copyWith(fatPct: () => v))),
              ],
            ),
            gap,
            _dropdown<int>('activity', l.energyActivity, i.activity, [0, 1, 2, 3, 4],
                (v) => _activityName(l, v), (v) => widget.onChanged(i.copyWith(activity: v))),
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 4),
              child: Text(_activityHint(l, i.activity), style: theme.textTheme.bodySmall),
            ),
            gap,
            _dropdown<BmrFormula>('formula', l.energyFormula, i.formula, BmrFormula.values,
                (v) => _formulaName(l, v), (v) => widget.onChanged(i.copyWith(formula: v))),
            gap,
            _dropdown<EnergyGoal>('goal', l.energyGoal, i.goal, EnergyGoal.values,
                (v) => energyGoalName(l, v), (v) => widget.onChanged(i.copyWith(goal: v))),
            gap,
            _dropdown<int>('protein', l.energyProtein, i.proteinLevel, [0, 1, 2, 3, 4],
                (v) => _proteinName(l, v), (v) => widget.onChanged(i.copyWith(proteinLevel: v))),
            SwitchListTile(
              key: const Key('energy.vegetarian'),
              contentPadding: EdgeInsets.zero,
              title: Text(l.energyVegetarian),
              value: i.vegetarian,
              onChanged: (v) => widget.onChanged(i.copyWith(vegetarian: v)),
            ),
            Row(
              children: [
                Expanded(child: Text(l.energyMeals, style: theme.textTheme.bodyLarge)),
                IconButton(
                  key: const Key('energy.meals.minus'),
                  tooltip: '−',
                  icon: const Icon(Icons.remove),
                  onPressed: i.meals <= 1 ? null : () => widget.onChanged(i.copyWith(meals: i.meals - 1)),
                ),
                Text('${i.meals}', key: const Key('energy.meals'), style: theme.textTheme.titleMedium),
                IconButton(
                  key: const Key('energy.meals.plus'),
                  tooltip: '+',
                  icon: const Icon(Icons.add),
                  onPressed: i.meals >= 10 ? null : () => widget.onChanged(i.copyWith(meals: i.meals + 1)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.inputs, required this.onGoal});
  final EnergyInputs inputs;
  final ValueChanged<EnergyGoal> onGoal;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final n0 = NumberFormat('#,##0', locale);
    final n1 = NumberFormat('#,##0.0', locale);
    final n2 = NumberFormat('0.00', locale);
    String signed0(double v) => v.round() == 0 ? '0' : '${v > 0 ? '+' : '−'}${n0.format(v.abs())}';
    String signed2(double v) => v.abs() < 0.005 ? '0' : '${v > 0 ? '+' : '−'}${n2.format(v.abs())} kg';

    final p = inputs.person;
    final error = p == null ? EnergyError.age : validateEnergy(p);
    final disclaimer = Card(
      color: cs.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.health_and_safety_outlined, color: cs.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(l.energyDisclaimer, style: theme.textTheme.bodySmall)),
          ],
        ),
      ),
    );

    if (p == null || error != null) {
      // Si falta un número se indica el primer dato que no sirve.
      final e = p == null
          ? (inputs.age == null
              ? EnergyError.age
              : inputs.heightCm == null
                  ? EnergyError.height
                  : EnergyError.weight)
          : error!;
      return Column(
        children: [
          Card(
            color: cs.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: cs.onErrorContainer),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(_errorText(l, e),
                        key: const Key('energy.error'),
                        style: theme.textTheme.bodyMedium?.copyWith(color: cs.onErrorContainer)),
                  ),
                ],
              ),
            ),
          ),
          disclaimer,
        ],
      );
    }

    final plan = energyPlan(p, inputs.goal, inputs.proteinLevel, inputs.vegetarian, inputs.meals);
    final g = tdee(p);
    final pr = plan.protein;
    final m = plan.macros;

    Widget big(String key, String value, String label, IconData icon) => Expanded(
          child: Card(
            color: cs.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(icon, color: cs.onPrimaryContainer),
                  FittedBox(
                    child: Text(value,
                        key: Key('energy.$key'),
                        style: theme.textTheme.displaySmall
                            ?.copyWith(color: cs.onPrimaryContainer, fontWeight: FontWeight.w700)),
                  ),
                  Text(label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: cs.onPrimaryContainer)),
                ],
              ),
            ),
          ),
        );

    Widget macro(String name, double grams, double pct, Color color) => Expanded(
          child: Column(
            children: [
              Text('${n0.format(grams)} g', style: theme.textTheme.titleLarge),
              Text('$name · ${n0.format(pct)} %',
                  textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
              const SizedBox(height: 4),
              Container(height: 4, width: 40, color: color),
            ],
          ),
        );

    final proteinColor = cs.primary, fatColor = cs.tertiary, carbColor = cs.secondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.energyFor(energyGoalName(l, inputs.goal)),
            key: const Key('energy.for'), style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            big('kcal', n0.format(plan.kcal), l.energyKcalDay, Icons.local_fire_department_outlined),
            big('proteinG', n0.format(pr.mid), l.energyProteinDay, Icons.egg_alt_outlined),
          ],
        ),
        if (plan.raisedToMin)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Text(l.energyRaised(n0.format(plan.kcal)),
                key: const Key('energy.raised'),
                style: theme.textTheme.bodyMedium?.copyWith(color: cs.error)),
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.energyBmr(n0.format(bmr(p)))),
                Text(l.energyTdee(n0.format(g), NumberFormat('0.###', locale).format(activityFactor(p.activity)))),
                Text(l.energyBmi(n1.format(bmi(p)))),
                const Divider(height: 24),
                Text(
                  l.energyProteinLine(n0.format(pr.low), n0.format(pr.high), n1.format(pr.gPerKgLow),
                      n1.format(pr.gPerKgHigh), n0.format(pr.perMeal), plan.meals),
                  key: const Key('energy.proteinLine'),
                ),
                if (pr.adjusted)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(l.energyReference(n0.format(pr.weightUsed)),
                        style: theme.textTheme.bodySmall),
                  ),
                const Divider(height: 24),
                Text(l.energySplit, style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox(
                    height: 12,
                    child: Row(
                      children: [
                        for (final (pct, color) in [
                          (m.pctProtein, proteinColor),
                          (m.pctFat, fatColor),
                          (m.pctCarb, carbColor),
                        ])
                          if (pct > 0)
                            Expanded(flex: (pct * 10).round().clamp(1, 1000), child: ColoredBox(color: color)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  key: const Key('energy.macros'),
                  children: [
                    macro(l.energyProteinMacro, pr.mid, m.pctProtein, proteinColor),
                    macro(l.energyFatMacro, m.fatG, m.pctFat, fatColor),
                    macro(l.energyCarbMacro, m.carbG, m.pctCarb, carbColor),
                  ],
                ),
              ],
            ),
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(l.energyGoalsTable, style: theme.textTheme.titleSmall),
                ),
                for (final goal in EnergyGoal.values)
                  _GoalRow(
                    key: Key('energy.goalRow.${goal.name}'),
                    name: energyGoalName(l, goal),
                    kcal: n0.format(goalKcal(p, goal)),
                    diff: goal == EnergyGoal.maintain ? '0' : signed0(goalKcal(p, goal) - g),
                    rate: goal == EnergyGoal.maintain ? '0' : signed2(goalRate(p, goal)),
                    note: switch (goalNote(p, goal)) {
                      GoalNote.belowMin => l.energyNoteBelowMin,
                      GoalNote.over1Pct => l.energyNoteOver1,
                      GoalNote.none => null,
                    },
                    selected: goal == inputs.goal,
                    labels: (l.energyColKcal, l.energyColDiff, l.energyColRate),
                    onTap: () => onGoal(goal),
                  ),
              ],
            ),
          ),
        ),
        disclaimer,
      ],
    );
  }
}

/// Fila de la tabla de objetivos; tocarla elige ese objetivo.
class _GoalRow extends StatelessWidget {
  const _GoalRow({
    super.key,
    required this.name,
    required this.kcal,
    required this.diff,
    required this.rate,
    required this.note,
    required this.selected,
    required this.labels,
    required this.onTap,
  });

  final String name, kcal, diff, rate;
  final String? note;
  final bool selected;
  final (String, String, String) labels;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    Widget cell(String value, String label) => Expanded(
          child: Column(
            children: [
              Text(value, style: theme.textTheme.titleSmall),
              Text(label, style: theme.textTheme.labelSmall),
            ],
          ),
        );
    return Material(
      color: selected ? cs.secondaryContainer : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (selected) Icon(Icons.check, size: 18, color: cs.primary),
                  if (selected) const SizedBox(width: 4),
                  Expanded(child: Text(name, style: theme.textTheme.bodyMedium)),
                  if (note != null)
                    Text(note!, style: theme.textTheme.labelSmall?.copyWith(color: cs.error)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  cell(kcal, labels.$1),
                  cell(diff, labels.$2),
                  cell(rate, labels.$3),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
