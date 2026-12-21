import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/feedback.dart';
import '../../../core/units.dart';
import '../../../core/widgets/line_chart.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../progress/data/progress_repository.dart';
import '../../routines/data/routine_repository.dart';
import '../data/bilbo_repository.dart';
import '../domain/bilbo.dart';
import '../domain/one_rm.dart';

/// Peso en las unidades de Ajustes, con su unidad.
String _w(double kg, WeightUnit unit) =>
    '${Units.format(Units.kgToDisplay(kg, unit), decimals: 1)} ${Units.weightLabel(unit)}';

/// Paso de los discos en las unidades de Ajustes, en kg.
double _stepKg(WeightUnit unit) => unit == WeightUnit.kg ? 2.5 : Units.displayToKg(5, unit);

String _exerciseName(WidgetRef ref, BuildContext context, String id) {
  final e = ref.watch(exerciseByIdProvider).value?[id]?.exercise;
  if (e == null) return '…';
  return ref.watch(catalogNamesProvider).exercise(e, Localizations.localeOf(context).languageCode);
}

/// Colores de los ciclos en la gráfica.
List<Color> _cycleColors(ColorScheme cs) =>
    [cs.primary, cs.tertiary, cs.secondary, const Color(0xFFE53935), const Color(0xFF43A047)];

Widget _centered(Widget child) => Center(
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: child),
    );

/// Herramientas → Método Bilbo: la explicación y los planes.
class BilboScreen extends ConsumerWidget {
  const BilboScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final plans = ref.watch(bilboPlansProvider).value;
    final unit = ref.watch(settingsProvider).value?.weightUnit ?? WeightUnit.kg;
    return Scaffold(
      appBar: AppBar(title: Text(l.toolBilbo)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('bilbo.new'),
        onPressed: () => context.push(Routes.bilboNew),
        icon: const Icon(Icons.add),
        label: Text(l.bilboNewPlan),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          _centered(Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: theme.colorScheme.secondaryContainer,
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  key: const Key('bilbo.info'),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: const Icon(Icons.menu_book_outlined),
                  title: Text(l.bilboWhatIs),
                  subtitle: Text(l.bilboWhatIsHint),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(Routes.bilboInfo),
                ),
              ),
              const SizedBox(height: 16),
              Text(l.bilboPlans, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              if (plans == null)
                const Center(child: CircularProgressIndicator())
              else if (plans.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(l.bilboNoPlans, key: const Key('bilbo.empty'), textAlign: TextAlign.center),
                )
              else
                for (final p in plans)
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      key: Key('bilbo.plan.${p.plan.id}'),
                      leading: CircleAvatar(child: Text('${p.plan.cycle}')),
                      title: Text(_exerciseName(ref, context, p.plan.exerciseId)),
                      subtitle: Text([
                        l.bilboCycleN(p.plan.cycle),
                        p.status.cycleEnded ? l.bilboCycleEnded : l.bilboNext(_w(p.status.nextWeightKg!, unit)),
                      ].join(' · ')),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(Routes.bilboPlan(p.plan.id)),
                    ),
                  ),
            ],
          )),
        ],
      ),
    );
  }
}

/// Explicación del método.
class BilboInfoScreen extends StatelessWidget {
  const BilboInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sections = [
      (Icons.lightbulb_outline, l.bilboInfo1Title, l.bilboInfo1Body),
      (Icons.trending_up, l.bilboInfo2Title, l.bilboInfo2Body),
      (Icons.autorenew, l.bilboInfo3Title, l.bilboInfo3Body),
      (Icons.fitness_center, l.bilboInfo4Title, l.bilboInfo4Body),
      (Icons.sports_gymnastics, l.bilboInfo5Title, l.bilboInfo5Body),
      (Icons.health_and_safety_outlined, l.bilboInfo6Title, l.bilboInfo6Body),
      (Icons.science_outlined, l.bilboInfo7Title, l.bilboInfo7Body),
      (Icons.phone_android, l.bilboInfoApp, l.bilboInfoAppBody),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.bilboWhatIs)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _centered(Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (icon, title, body) in sections)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(icon, color: theme.colorScheme.primary),
                            const SizedBox(width: 12),
                            Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(body, style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
                      ],
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(l.bilboSources, key: const Key('bilbo.sources'), style: theme.textTheme.bodySmall),
              ),
            ],
          )),
        ],
      ),
    );
  }
}

/// Crear un plan: ejercicio, peso inicial (sugerido con el 1RM), aumento y
/// mínimo de repeticiones.
class BilboNewPlanScreen extends ConsumerStatefulWidget {
  const BilboNewPlanScreen({super.key});

  @override
  ConsumerState<BilboNewPlanScreen> createState() => _BilboNewPlanScreenState();
}

class _BilboNewPlanScreenState extends ConsumerState<BilboNewPlanScreen> {
  String? _exerciseId;
  final _start = TextEditingController();
  late final _increment = TextEditingController();
  final _minReps = TextEditingController(text: '$bilboDefaultMinReps');
  String? _suggestion;
  String? _error;

  @override
  void initState() {
    super.initState();
    final unit = ref.read(settingsProvider).value?.weightUnit ?? WeightUnit.kg;
    _increment.text = Units.format(Units.kgToDisplay(_stepKg(unit), unit), decimals: 1);
  }

  @override
  void dispose() {
    _start.dispose();
    _increment.dispose();
    _minReps.dispose();
    super.dispose();
  }

  Future<void> _pickExercise(WeightUnit unit) async {
    final l = AppLocalizations.of(context);
    final id = await context.push<String>(Routes.exercisePicker);
    if (id == null || !mounted) return;
    final best = await ref.read(progressRepositoryProvider).bestSetFor(
          id,
          maxReps: maxReps,
          score: (w, r) => oneRmAll(w, r).average,
        );
    if (!mounted) return;
    setState(() {
      _exerciseId = id;
      _error = null;
      if (best == null) {
        _suggestion = l.bilboNoOneRm;
      } else {
        final oneRmKg = oneRmAll(best.weightKg, best.reps).average;
        final start = bilboSuggestedStart(oneRmKg, _stepKg(unit));
        _start.text = Units.format(Units.kgToDisplay(start, unit), decimals: 1);
        _suggestion = l.bilboSuggested(_w(start, unit), _w(oneRmKg, unit));
      }
    });
  }

  Future<void> _save(WeightUnit unit) async {
    final l = AppLocalizations.of(context);
    final start = Units.parse(_start.text);
    final inc = Units.parse(_increment.text) ?? 0;
    final minReps = int.tryParse(_minReps.text.trim());
    String? error;
    if (_exerciseId == null) {
      error = l.bilboErrorExercise;
    } else if (start == null || start <= 0) {
      error = l.bilboErrorWeight;
    } else if (minReps == null || minReps < 5 || minReps > bilboMaxReps) {
      error = l.bilboErrorReps;
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final id = await ref.read(bilboRepositoryProvider).createPlan(
          exerciseId: _exerciseId!,
          startWeightKg: Units.displayToKg(start!, unit),
          incrementKg: Units.displayToKg(inc, unit),
          minReps: minReps!,
        );
    if (mounted) context.pushReplacement(Routes.bilboPlan(id));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final unit = ref.watch(settingsProvider).value?.weightUnit ?? WeightUnit.kg;
    final unitLabel = Units.weightLabel(unit);
    Widget number(String key, TextEditingController c, String label, {String? suffix, bool decimal = true}) =>
        TextField(
          key: Key('bilbo.$key'),
          controller: c,
          keyboardType: decimal ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.number,
          inputFormatters: [
            decimal ? FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')) : FilteringTextInputFormatter.digitsOnly,
          ],
          decoration: InputDecoration(labelText: label, suffixText: suffix),
          onChanged: (_) => setState(() => _error = null),
        );
    return Scaffold(
      appBar: AppBar(title: Text(l.bilboNewPlan)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _centered(Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.bilboExercise, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('bilbo.pickExercise'),
                onPressed: () => _pickExercise(unit),
                icon: const Icon(Icons.fitness_center),
                label: Text(_exerciseId == null ? l.bilboChooseExercise : _exerciseName(ref, context, _exerciseId!)),
              ),
              if (_suggestion != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_suggestion!, key: const Key('bilbo.suggestion'), style: theme.textTheme.bodySmall),
                ),
              const SizedBox(height: 16),
              number('start', _start, l.bilboStartWeight, suffix: unitLabel),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: number('increment', _increment, l.bilboIncrement, suffix: unitLabel)),
                  const SizedBox(width: 12),
                  Expanded(child: number('minReps', _minReps, l.bilboMinReps, decimal: false)),
                ],
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(_error!,
                      key: const Key('bilbo.error'), style: TextStyle(color: theme.colorScheme.error)),
                ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('bilbo.create'),
                onPressed: () => _save(unit),
                icon: const Icon(Icons.check),
                label: Text(l.bilboCreate),
              ),
            ],
          )),
        ],
      ),
    );
  }
}

/// Seguimiento de un plan: la serie de hoy, registrar, fin de ciclo,
/// gráfica, ciclos y series.
class BilboPlanScreen extends ConsumerStatefulWidget {
  const BilboPlanScreen({super.key, required this.planId});
  final String planId;

  @override
  ConsumerState<BilboPlanScreen> createState() => _BilboPlanScreenState();
}

class _BilboPlanScreenState extends ConsumerState<BilboPlanScreen> {
  DateTime? _lastTrained;
  String? _lastFor;

  Future<void> _loadLastTrained(String exerciseId) async {
    _lastFor = exerciseId;
    final d = await ref.read(bilboRepositoryProvider).lastTrained(exerciseId);
    if (mounted) setState(() => _lastTrained = d);
  }

  Future<void> _register(BilboPlanWithSets p, WeightUnit unit) async {
    final l = AppLocalizations.of(context);
    final weight = TextEditingController(
        text: Units.format(Units.kgToDisplay(p.status.nextWeightKg!, unit), decimals: 1));
    final reps = TextEditingController();
    final result = await showDialog<(double, int)>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.bilboRegister),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('bilbo.log.reps'),
              controller: reps,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: l.bilboRepsDone),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('bilbo.log.weight'),
              controller: weight,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              decoration: InputDecoration(labelText: l.bilboWeightUsed, suffixText: Units.weightLabel(unit)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          FilledButton(
            key: const Key('bilbo.log.save'),
            onPressed: () {
              final r = int.tryParse(reps.text.trim());
              final w = Units.parse(weight.text);
              if (r == null || r <= 0 || w == null || w <= 0) return;
              Navigator.pop(context, (Units.displayToKg(w, unit), r));
            },
            child: Text(l.save),
          ),
        ],
      ),
    );
    if (result == null) return;
    await ref.read(bilboRepositoryProvider).addSet(
          p.plan.id,
          cycle: p.plan.cycle,
          weightKg: result.$1,
          reps: result.$2,
          date: ref.read(clockProvider)().toUtc(),
        );
    await _loadLastTrained(p.plan.exerciseId);
  }

  Future<void> _startNext(BilboPlanWithSets p, WeightUnit unit) async {
    final l = AppLocalizations.of(context);
    final c = TextEditingController(text: Units.format(Units.kgToDisplay(p.plan.startWeightKg, unit), decimals: 1));
    final weight = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.bilboStartNext(p.plan.cycle + 1)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.bilboStartNextHint),
            const SizedBox(height: 12),
            TextField(
              key: const Key('bilbo.next.weight'),
              controller: c,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              decoration: InputDecoration(labelText: l.bilboStartWeight, suffixText: Units.weightLabel(unit)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          FilledButton(
            key: const Key('bilbo.next.save'),
            onPressed: () {
              final w = Units.parse(c.text);
              if (w != null && w > 0) Navigator.pop(context, Units.displayToKg(w, unit));
            },
            child: Text(l.bilboStartNext(p.plan.cycle + 1)),
          ),
        ],
      ),
    );
    if (weight == null) return;
    await ref.read(bilboRepositoryProvider).startNextCycle(p.plan.id, p.plan.cycle, weight);
  }

  Future<void> _createRoutine(BilboPlanWithSets p, String exerciseName) async {
    final l = AppLocalizations.of(context);
    await ref.read(routineRepositoryProvider).saveRoutine(
      name: l.bilboRoutineName(exerciseName),
      items: [
        RoutineItemDraft(
          exerciseId: p.plan.exerciseId,
          targetSets: 1,
          targetRepsMin: p.plan.minReps,
          targetRepsMax: bilboMaxReps,
          restS: 180,
          notes: l.bilboRoutineBilboNote,
        ),
        RoutineItemDraft(
          exerciseId: p.plan.exerciseId,
          targetSets: 4,
          targetRepsMin: 8,
          targetRepsMax: 12,
          restS: 90,
          notes: l.bilboRoutineWorkNote,
        ),
      ],
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.bilboRoutineCreated)));
  }

  Future<void> _editSettings(BilboPlanWithSets p, WeightUnit unit) async {
    final l = AppLocalizations.of(context);
    final inc = TextEditingController(text: Units.format(Units.kgToDisplay(p.plan.incrementKg, unit), decimals: 1));
    final min = TextEditingController(text: '${p.plan.minReps}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.bilboSettings),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: inc,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: l.bilboIncrement, suffixText: Units.weightLabel(unit)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: min,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: l.bilboMinReps),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.save)),
        ],
      ),
    );
    if (ok != true) return;
    final i = Units.parse(inc.text);
    final m = int.tryParse(min.text.trim());
    await ref.read(bilboRepositoryProvider).updatePlan(
          p.plan.id,
          incrementKg: i == null || i < 0 ? null : Units.displayToKg(i, unit),
          minReps: m == null || m < 5 || m > bilboMaxReps ? null : m,
        );
  }

  Future<void> _archive(BilboPlanWithSets p) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l.bilboArchiveConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.archive)),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(bilboRepositoryProvider).archivePlan(p.plan.id);
    if (mounted) context.pop();
  }

  Future<void> _deleteSet(String id) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.bilboDeleteSet),
        content: Text(l.bilboDeleteSetConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.delete)),
        ],
      ),
    );
    if (ok == true) await ref.read(bilboRepositoryProvider).deleteSet(id);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final unit = ref.watch(settingsProvider).value?.weightUnit ?? WeightUnit.kg;
    final plans = ref.watch(bilboPlansProvider).value;
    final p = plans?.where((x) => x.plan.id == widget.planId).firstOrNull;
    final entries = ref.watch(bilboEntriesProvider(widget.planId)).value ?? const <BilboEntry>[];
    if (p == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    if (_lastFor != p.plan.exerciseId) _loadLastTrained(p.plan.exerciseId);
    final name = _exerciseName(ref, context, p.plan.exerciseId);
    final status = p.status;
    final now = ref.read(clockProvider)();
    final tooSoon = bilboTooSoon(_lastTrained, now) && !status.cycleEnded;
    final dateFmt = DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag());
    final cycles = bilboCycles(p.sets, p.plan.minReps);
    final colors = _cycleColors(cs);

    final today = status.cycleEnded
        ? Card(
            key: const Key('bilbo.ended'),
            color: cs.tertiaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.bilboEndedTitle(p.plan.cycle),
                      style: theme.textTheme.titleLarge?.copyWith(color: cs.onTertiaryContainer)),
                  const SizedBox(height: 8),
                  Builder(builder: (context) {
                    final current = cycles.firstWhere((c) => c.cycle == p.plan.cycle);
                    final last = status.sets.last.reps;
                    return Text(
                      current.bestWeightKg == null
                          ? l.bilboEndedNoBest(last, p.plan.minReps)
                          : l.bilboEndedBody(last, p.plan.minReps, current.sessions, _w(current.bestWeightKg!, unit)),
                      style: TextStyle(color: cs.onTertiaryContainer),
                    );
                  }),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    key: const Key('bilbo.startNext'),
                    onPressed: () => _startNext(p, unit),
                    icon: const Icon(Icons.autorenew),
                    label: Text(l.bilboStartNext(p.plan.cycle + 1)),
                  ),
                ],
              ),
            ),
          )
        : Card(
            color: cs.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text('${l.bilboToday} · ${l.bilboCycleN(p.plan.cycle)}',
                      style: theme.textTheme.titleMedium?.copyWith(color: cs.onPrimaryContainer)),
                  FittedBox(
                    child: Text(_w(status.nextWeightKg!, unit),
                        key: const Key('bilbo.nextWeight'),
                        style: theme.textTheme.displayMedium
                            ?.copyWith(color: cs.onPrimaryContainer, fontWeight: FontWeight.w700)),
                  ),
                  Text(l.bilboTodayHint,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(color: cs.onPrimaryContainer)),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    key: const Key('bilbo.register'),
                    onPressed: () => _register(p, unit),
                    icon: const Icon(Icons.add_task),
                    label: Text(l.bilboRegister),
                  ),
                ],
              ),
            ),
          );

    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: [
          IconButton(
            key: const Key('bilbo.settings'),
            tooltip: l.bilboSettings,
            icon: const Icon(Icons.tune),
            onPressed: () => _editSettings(p, unit),
          ),
          IconButton(
            tooltip: l.bilboArchive,
            icon: const Icon(Icons.archive_outlined),
            onPressed: () => _archive(p),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _centered(Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (tooSoon)
                Card(
                  key: const Key('bilbo.tooSoon'),
                  color: cs.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(Icons.timer_outlined, color: cs.onErrorContainer),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(l.bilboTooSoon(now.difference(_lastTrained!).inHours),
                              style: TextStyle(color: cs.onErrorContainer)),
                        ),
                      ],
                    ),
                  ),
                ),
              today,
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const Key('bilbo.routine'),
                  onPressed: () => _createRoutine(p, name),
                  icon: const Icon(Icons.playlist_add),
                  label: Text(l.bilboSuggestedRoutine),
                ),
              ),
              if (p.sets.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(l.bilboChart, style: theme.textTheme.titleSmall),
                Text(l.bilboChartHint, style: theme.textTheme.bodySmall),
                const SizedBox(height: 8),
                LineChart(
                  key: const Key('bilbo.chart'),
                  points: [
                    for (final s in p.sets) ChartPoint(s.date, Units.kgToDisplay(s.weightKg, unit), series: s.cycle - 1),
                  ],
                  formatValue: (v) => Units.format(v, decimals: 1),
                  seriesColors: colors,
                ),
                const SizedBox(height: 16),
                Text(l.bilboCycles, style: theme.textTheme.titleSmall),
                for (final c in cycles)
                  Card(
                    key: Key('bilbo.cycle.${c.cycle}'),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: colors[(c.cycle - 1) % colors.length],
                        foregroundColor: Colors.white,
                        child: Text('${c.cycle}'),
                      ),
                      title: Text('${l.bilboCycleN(c.cycle)} · ${dateFmt.format(c.from.toLocal())}'),
                      subtitle: Text([
                        l.bilboCycleSummary(c.sessions, _w(c.startWeightKg, unit), _w(c.lastWeightKg, unit), c.firstReps),
                        if (c.bestWeightKg != null) l.bilboCycleBest(_w(c.bestWeightKg!, unit)),
                      ].join('\n')),
                      isThreeLine: c.bestWeightKg != null,
                    ),
                  ),
                const SizedBox(height: 16),
                Text(l.bilboSets, style: theme.textTheme.titleSmall),
                for (final e in entries)
                  ListTile(
                    key: Key('bilbo.set.${e.id}'),
                    dense: true,
                    leading: Icon(Icons.circle, size: 12, color: colors[(e.cycle - 1) % colors.length]),
                    title: Text(l.bilboSetLine(_w(e.weightKg, unit), e.reps)),
                    subtitle: Text('${dateFmt.format(e.date.toLocal())} · ${l.bilboCycleN(e.cycle)}'),
                    trailing: IconButton(
                      tooltip: l.bilboDeleteSet,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _deleteSet(e.id),
                    ),
                  ),
              ],
            ],
          )),
        ],
      ),
    );
  }
}
