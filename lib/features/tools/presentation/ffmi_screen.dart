import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/dates.dart';
import '../../../core/feedback.dart' show clockProvider;
import '../../../core/units.dart';
import '../../../core/widgets/line_chart.dart';
import '../../../core/widgets/number_field.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../profile/data/profile_repository.dart';
import '../domain/ffmi.dart';

/// Herramientas → Índice de masa magra (FFMI): el valor con su margen frente a
/// la población y a deportistas, y su evolución con los pesos guardados.
class FfmiScreen extends ConsumerStatefulWidget {
  const FfmiScreen({super.key});

  @override
  ConsumerState<FfmiScreen> createState() => _FfmiScreenState();
}

class _FfmiScreenState extends ConsumerState<FfmiScreen> {
  final _weight = TextEditingController();
  final _height = TextEditingController();
  final _fat = TextEditingController();
  Sex? _sex;
  bool _editing = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_weight, _height, _fat]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_weight, _height, _fat]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Datos del perfil y del último pesaje con % de grasa.
  void _load(Profile? profile, List<BodyWeightEntry> weights, WeightUnit unit) {
    _loaded = true;
    final last = weights.where((w) => w.bodyFatPct != null).firstOrNull ?? weights.firstOrNull;
    _sex = profile?.sex;
    if (last != null) {
      _weight.text = Units.format(Units.kgToDisplay(last.weightKg, unit), decimals: 1);
      _fat.text = last.bodyFatPct == null ? '' : Units.format(last.bodyFatPct!, decimals: 1);
    }
    final height = profile?.heightCm;
    if (height != null) _height.text = Units.format(Units.cmToDisplay(height, unit), decimals: 1);
    _editing = _sex == null || [_weight, _height, _fat].any((c) => c.text.isEmpty);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value;
    final weights = ref.watch(bodyWeightsProvider).value;
    final profileState = ref.watch(profileProvider);
    final profile = profileState.value;
    if (settings == null || weights == null || !profileState.hasValue) {
      return Scaffold(
        appBar: AppBar(title: Text(l.ffmiTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final unit = settings.weightUnit;
    if (!_loaded) _load(profile, weights, unit);
    final kg = Units.parse(_weight.text), h = Units.parse(_height.text), fat = Units.parse(_fat.text);
    final sex = _sex;
    final complete = sex != null && kg != null && h != null && fat != null;
    final result = complete
        ? ffmiResult(
            weightKg: Units.displayToKg(kg, unit), heightCm: Units.displayToCm(h, unit), fatPct: fat, sex: sex)
        : null;
    final birth = profile?.birthDate;
    final minor = birth != null && ageAt(birth, ref.read(clockProvider)()) < 18;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l.ffmiTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _editing || !complete ? _form(l, unit) : _dataCard(context, l, unit, sex, fat),
                  const SizedBox(height: 12),
                  if (result == null)
                    Text(complete ? l.ffmiOutOfRange : l.ffmiMissing,
                        key: const Key('ffmi.missing'),
                        style: complete ? TextStyle(color: theme.colorScheme.error) : null)
                  else ...[
                    _resultCard(context, l, result, sex!),
                    const SizedBox(height: 12),
                    _leanCard(context, l, result, unit),
                    const SizedBox(height: 12),
                    _note(context, l.ffmiNote),
                    if (minor) _note(context, l.ffmiMinor),
                  ],
                  const SizedBox(height: 12),
                  _evolution(context, l, weights, sex, h == null ? null : Units.displayToCm(h, unit)),
                  const SizedBox(height: 8),
                  _sources(context, l),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dataCard(BuildContext context, AppLocalizations l, WeightUnit unit, Sex sex, double fat) => Card(
        margin: EdgeInsets.zero,
        child: ListTile(
          key: const Key('ffmi.data'),
          title: Text(l.ffmiData),
          subtitle: Text(l.ffmiDataLine(
            sex == Sex.male ? l.sexMale : l.sexFemale,
            '${_weight.text} ${Units.weightLabel(unit)}',
            '${_height.text} ${Units.heightLabel(unit)}',
            Units.format(fat, decimals: 1),
          )),
          trailing: TextButton(
            key: const Key('ffmi.change'),
            onPressed: () => setState(() => _editing = true),
            child: Text(l.ffmiChange),
          ),
        ),
      );

  Widget _form(AppLocalizations l, WeightUnit unit) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<Sex>(
            key: const Key('ffmi.sex'),
            showSelectedIcon: false,
            emptySelectionAllowed: true,
            segments: [
              ButtonSegment(value: Sex.male, label: Text(l.sexMale)),
              ButtonSegment(value: Sex.female, label: Text(l.sexFemale)),
            ],
            selected: {?_sex},
            onSelectionChanged: (v) => setState(() => _sex = v.firstOrNull ?? _sex),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: NumberField(
                    key: const Key('ffmi.weight'),
                    controller: _weight,
                    label: l.ffmiWeight(Units.weightLabel(unit))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: NumberField(
                    key: const Key('ffmi.height'),
                    controller: _height,
                    label: l.ffmiHeight(Units.heightLabel(unit))),
              ),
            ],
          ),
          const SizedBox(height: 12),
          NumberField(key: const Key('ffmi.fat'), controller: _fat, label: l.ffmiFat),
        ],
      );

  Widget _resultCard(BuildContext context, AppLocalizations l, FfmiResult r, Sex sex) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    String f(double v) => Units.fixed(v, 1);
    final pop = ffmiPopulation(sex);
    final reference = ffmiReference(sex);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text.rich(TextSpan(children: [
                    TextSpan(
                        text: f(r.value),
                        style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700)),
                    const TextSpan(text: ' kg/m²'),
                  ]), key: const Key('ffmi.value')),
                ),
                Text('FFMI', style: theme.textTheme.titleSmall?.copyWith(color: cs.primary)),
              ],
            ),
            const SizedBox(height: 12),
            Semantics(
              label: '${l.ffmiPopulation}: ${l.ffmiRange(f(pop.low), f(pop.high))}. '
                  '${l.ffmiReference}: ${f(reference)}.',
              child: CustomPaint(
                key: const Key('ffmi.scale'),
                size: Size(double.infinity, 40 + MediaQuery.textScalerOf(context).scale(12) * 2.8),
                painter: _ScalePainter(
                  result: r,
                  population: pop,
                  reference: reference,
                  populationText: '${l.ffmiPopulation}\n${l.ffmiRange(f(pop.low), f(pop.high))}',
                  referenceText: '${l.ffmiReference}\n${Units.format(reference)}',
                  scheme: cs,
                  scaler: MediaQuery.textScalerOf(context),
                  style: theme.textTheme.bodySmall!,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(l.ffmiMargin(f(r.low), f(r.high)),
                key: const Key('ffmi.margin'),
                style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }

  Widget _leanCard(BuildContext context, AppLocalizations l, FfmiResult r, WeightUnit unit) {
    final cs = Theme.of(context).colorScheme;
    String w(double kg) =>
        '${Units.format(Units.kgToDisplay(kg.abs(), unit), decimals: 1)} ${Units.weightLabel(unit)}';
    Widget row(String key, String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Expanded(child: Text(label, style: TextStyle(color: cs.onPrimaryContainer))),
              const SizedBox(width: 12),
              Text(value,
                  key: Key(key), style: TextStyle(color: cs.onPrimaryContainer, fontWeight: FontWeight.w700)),
            ],
          ),
        );
    return Card(
      margin: EdgeInsets.zero,
      color: cs.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            row('ffmi.lean', l.ffmiLean, w(r.leanKg)),
            row('ffmi.toReference', r.toReferenceKg >= 0 ? l.ffmiToReference : l.ffmiAbove, w(r.toReferenceKg)),
          ],
        ),
      ),
    );
  }

  Widget _note(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, size: 20, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
          ],
        ),
      );

  /// El mismo índice con cada peso guardado que tenga % de grasa.
  Widget _evolution(
      BuildContext context, AppLocalizations l, List<BodyWeightEntry> weights, Sex? sex, double? heightCm) {
    final theme = Theme.of(context);
    final points = <ChartPoint>[
      if (sex != null && heightCm != null)
        // Del más antiguo al más reciente; de un mismo día, el último.
        for (final (i, w) in weights.indexed.toList().reversed)
          if (w.bodyFatPct != null &&
              !weights.take(i).any((o) => o.date == w.date && o.bodyFatPct != null))
            if (ffmiResult(weightKg: w.weightKg, heightCm: heightCm, fatPct: w.bodyFatPct!, sex: sex) case final r?)
              ChartPoint(DateTime(w.date.toUtc().year, w.date.toUtc().month, w.date.toUtc().day), r.value),
    ];
    final enough = points.length > 1;
    final change = enough ? points.last.value - points.first.value : 0.0;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.ffmiEvolution, style: theme.textTheme.titleMedium),
            if (enough) ...[
              Text(
                l.ffmiChangeSince(
                    '${change < -0.05 ? '−' : change > 0.05 ? '+' : ''}${Units.fixed(change.abs(), 1)}',
                    formatDay(context, points.first.date)),
                key: const Key('ffmi.change.total'),
                style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary),
              ),
              LineChart(key: const Key('ffmi.chart'), points: points, formatValue: (v) => Units.fixed(v, 1), height: 200),
            ] else ...[
              const SizedBox(height: 8),
              Text(l.ffmiEvolutionEmpty, key: const Key('ffmi.noChart')),
            ],
            TextButton.icon(
              key: const Key('ffmi.log'),
              onPressed: () => context.push(Routes.body),
              icon: const Icon(Icons.monitor_weight_outlined),
              label: Text(l.ffmiLog),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sources(BuildContext context, AppLocalizations l) => ExpansionTile(
        key: const Key('ffmi.sources'),
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        title: Text(l.ffmiSources),
        children: [
          for (final (what, source) in [
            (l.ffmiSource1, 'Kyle et al., 2003 · Nutrition 19(7-8)'),
            (l.ffmiSource2, 'Kouri et al., 1995 · Clin J Sport Med 5(4)'),
            (l.ffmiSource3, 'Trexler et al., 2017 · PubMed 27930454'),
            (l.ffmiSource4, 'Harty et al., 2019 · J Sports Sci 37(20)'),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(what),
                  SelectableText(source, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
        ],
      );
}

/// Escala con la franja de la población, la referencia alta y el valor con su
/// margen.
class _ScalePainter extends CustomPainter {
  _ScalePainter({
    required this.result,
    required this.population,
    required this.reference,
    required this.populationText,
    required this.referenceText,
    required this.scheme,
    required this.scaler,
    required this.style,
  });
  final FfmiResult result;
  final ({double low, double high}) population;
  final double reference;
  final String populationText, referenceText;
  final ColorScheme scheme;
  final TextScaler scaler;
  final TextStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    // Los extremos se abren si el valor no cabe.
    final min = math.min(population.low - 1.5, result.low - 0.5);
    final max = math.max(reference + 2.5, result.high + 0.5);
    double x(double v) => 10 + (v - min) / (max - min) * (size.width - 20);
    const y = 16.0;
    RRect bar(double from, double to, double h) =>
        RRect.fromLTRBR(from, y - h / 2, to, y + h / 2, Radius.circular(h / 2));
    canvas.drawRRect(bar(0, size.width, 12), Paint()..color = scheme.outlineVariant);
    canvas.drawRect(Rect.fromLTRB(x(population.low), y - 6, x(population.high), y + 6),
        Paint()..color = Color.alphaBlend(scheme.primary.withValues(alpha: 0.45), scheme.surface));
    canvas.drawRRect(
        bar(x(result.low), x(result.high), 24), Paint()..color = scheme.primary.withValues(alpha: 0.28));
    canvas.drawRect(Rect.fromCenter(center: Offset(x(reference), y), width: 3, height: 30),
        Paint()..color = scheme.tertiary);
    canvas.drawCircle(Offset(x(result.value), y), 11, Paint()..color = scheme.surface);
    canvas.drawCircle(Offset(x(result.value), y), 8.5, Paint()..color = scheme.primary);

    TextPainter label(String text) => TextPainter(
          text: TextSpan(text: text, style: style.copyWith(color: scheme.onSurfaceVariant)),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          textScaler: scaler,
        )..layout(maxWidth: size.width / 2);
    final a = label(populationText), b = label(referenceText);
    final bx = (x(reference) - b.width / 2).clamp(0.0, size.width - b.width);
    // Con letra grande no se montan: la población se corre a la izquierda.
    final ax = math.max(
        0.0, math.min(x((population.low + population.high) / 2) - a.width / 2, bx - a.width - 8));
    a.paint(canvas, Offset(ax, 36));
    b.paint(canvas, Offset(bx, 36));
  }

  @override
  bool shouldRepaint(_ScalePainter old) =>
      old.result.value != result.value ||
      old.result.low != result.low ||
      old.reference != reference ||
      old.scheme != scheme ||
      old.scaler != scaler;
}
