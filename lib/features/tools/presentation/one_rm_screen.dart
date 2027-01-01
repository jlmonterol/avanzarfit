import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/units.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../progress/data/progress_repository.dart';
import '../domain/one_rm.dart';

/// Herramientas → Calculadora de 1RM: con el peso y las repeticiones de
/// una serie estima el máximo para una repetición (Epley, Brzycki, Lander y
/// su promedio) y arma la tabla de porcentajes.
class OneRmScreen extends ConsumerStatefulWidget {
  const OneRmScreen({super.key});

  @override
  ConsumerState<OneRmScreen> createState() => _OneRmScreenState();
}

class _OneRmScreenState extends ConsumerState<OneRmScreen> {
  final _weight = TextEditingController();
  final _reps = TextEditingController(text: '5');

  /// Serie tomada del historial, para mostrar de dónde salió.
  String? _source;

  @override
  void dispose() {
    _weight.dispose();
    _reps.dispose();
    super.dispose();
  }

  Future<void> _useBestSet(WeightUnit unit) async {
    final l = AppLocalizations.of(context);
    final id = await context.push<String>(Routes.exercisePicker);
    if (id == null || !mounted) return;
    final best = await ref.read(progressRepositoryProvider).bestSetFor(
          id,
          maxReps: maxReps,
          score: (w, r) => oneRmAll(w, r).average,
        );
    if (!mounted) return;
    final exercise = ref.read(exerciseByIdProvider).value?[id]?.exercise;
    final lang = Localizations.localeOf(context).languageCode;
    final name = exercise == null ? '' : ref.read(catalogNamesProvider).exercise(exercise, lang);
    if (best == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.oneRmNoSets(name))));
      return;
    }
    final w = Units.kgToDisplay(best.weightKg, unit);
    setState(() {
      _weight.text = Units.format(w, decimals: 1);
      _reps.text = '${best.reps}';
      _source = l.oneRmFrom(name, DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
          .format(best.date.toLocal()));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final settings = ref.watch(settingsProvider).value;
    // El catálogo debe estar cargado para nombrar el ejercicio elegido.
    ref.watch(exerciseByIdProvider);
    if (settings == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final unit = settings.weightUnit;
    final unitLabel = Units.weightLabel(unit);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final n1 = NumberFormat('#,##0.0', locale);
    String w(double v) => '${n1.format(v)} $unitLabel';

    final weight = Units.parse(_weight.text);
    final reps = int.tryParse(_reps.text.trim());
    String? error;
    if (weight == null || weight <= 0) {
      error = l.oneRmErrorWeight;
    } else if (reps == null || reps < minReps || reps > maxReps) {
      error = l.oneRmErrorReps(maxReps);
    }

    final input = Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.oneRmYourSet, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('oneRm.weight'),
                    controller: _weight,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                    decoration: InputDecoration(labelText: l.oneRmWeight, suffixText: unitLabel),
                    onChanged: (_) => setState(() => _source = null),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    key: const Key('oneRm.reps'),
                    controller: _reps,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(labelText: l.oneRmReps),
                    onChanged: (_) => setState(() => _source = null),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('oneRm.best'),
                onPressed: () => _useBestSet(unit),
                icon: const Icon(Icons.history),
                label: Text(l.oneRmUseBest),
              ),
            ),
            if (_source != null)
              Text(_source!, key: const Key('oneRm.source'), style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );

    final disclaimer = Card(
      color: cs.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.health_and_safety_outlined, color: cs.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(l.oneRmDisclaimer, style: theme.textTheme.bodySmall)),
          ],
        ),
      ),
    );

    final List<Widget> results;
    if (error != null) {
      results = [
        Card(
          color: cs.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(error,
                key: const Key('oneRm.error'),
                style: theme.textTheme.bodyMedium?.copyWith(color: cs.onErrorContainer)),
          ),
        ),
      ];
    } else {
      final r = oneRmAll(weight!, reps!);
      final step = unit == WeightUnit.kg ? 2.5 : 5.0;
      results = [
        Card(
          color: cs.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(l.oneRmEstimated,
                    style: theme.textTheme.titleMedium?.copyWith(color: cs.onPrimaryContainer)),
                FittedBox(
                  child: Text(w(r.average),
                      key: const Key('oneRm.average'),
                      style: theme.textTheme.displayMedium
                          ?.copyWith(color: cs.onPrimaryContainer, fontWeight: FontWeight.w700)),
                ),
                Text(l.oneRmAverageHint,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(color: cs.onPrimaryContainer)),
              ],
            ),
          ),
        ),
        if (reps > preciseReps)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Text(l.oneRmLessPrecise(preciseReps),
                key: const Key('oneRm.warning'), style: theme.textTheme.bodyMedium?.copyWith(color: cs.error)),
          ),
        Card(
          child: Column(
            children: [
              for (final (key, name, value) in [
                ('epley', 'Epley', r.epley),
                ('brzycki', 'Brzycki', r.brzycki),
                ('lander', 'Lander', r.lander),
              ])
                ListTile(
                  dense: true,
                  title: Text(name),
                  trailing: Text(w(value), key: Key('oneRm.$key'), style: theme.textTheme.titleMedium),
                ),
            ],
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.oneRmTable, style: theme.textTheme.titleSmall),
                Text(l.oneRmTableHint(Units.format(step, decimals: 1), unitLabel),
                    style: theme.textTheme.bodySmall),
                const SizedBox(height: 8),
                Table(
                  key: const Key('oneRm.table'),
                  columnWidths: const {0: FlexColumnWidth(1), 1: FlexColumnWidth(2), 2: FlexColumnWidth(2)},
                  children: [
                    TableRow(children: [
                      for (final h in ['%', l.oneRmColWeight, l.oneRmColReps])
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(h, style: theme.textTheme.labelMedium),
                        ),
                    ]),
                    for (final pct in oneRmPercents)
                      TableRow(children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text('$pct %'),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(w(roundToStep(r.average * pct / 100, step)),
                              key: Key('oneRm.pct.$pct'), style: theme.textTheme.titleSmall),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text('≈ ${repsAtPercent(pct)}'),
                        ),
                      ]),
                  ],
                ),
              ],
            ),
          ),
        ),
      ];
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.toolOneRm)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [input, const SizedBox(height: 8), ...results, disclaimer],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
