import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/units.dart';
import '../../../core/widgets/number_field.dart';
import '../../../data/db/database_provider.dart';
import '../../../data/db/enums.dart';
import '../../../l10n/app_localizations.dart';
import '../../profile/data/profile_repository.dart';
import '../domain/creatine.dart';

/// Situaciones en las que no se da una dosis: primero hay que consultar.
enum _Caution { minor, pregnancy, kidney }

/// Herramientas → Creatina: cuánta tomar según el peso, con o sin carga.
class CreatineScreen extends ConsumerStatefulWidget {
  const CreatineScreen({super.key});

  @override
  ConsumerState<CreatineScreen> createState() => _CreatineScreenState();
}

class _CreatineScreenState extends ConsumerState<CreatineScreen> {
  final _weight = TextEditingController();
  bool _loading = false;
  bool _large = false;
  final _cautions = <_Caution>{};

  @override
  void initState() {
    super.initState();
    _weight.addListener(() => setState(() {}));
    _fromProfile();
  }

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  /// Último peso registrado y, si es menor de edad, su aviso.
  Future<void> _fromProfile() async {
    final repo = ref.read(profileRepositoryProvider);
    final today = DateTime.now();
    final profile = await repo.getProfile();
    final kg = await repo.bodyWeightAt(today);
    final settings = await ref.read(settingsProvider.future);
    if (!mounted) return;
    setState(() {
      final birth = profile?.birthDate;
      if (birth != null && ageAt(birth, today) < 18) _cautions.add(_Caution.minor);
    });
    if (kg != null && _weight.text.isEmpty) {
      _weight.text = numberText(Units.kgToDisplay(kg, settings.weightUnit));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final unit = ref.watch(settingsProvider).value?.weightUnit ?? WeightUnit.kg;
    final typed = Units.parse(_weight.text);
    final kg = typed == null ? null : Units.displayToKg(typed, unit);
    final valid = kg != null && validCreatineWeight(kg);
    String g(double v) => '${Units.format(v)} g';

    Widget line(IconData icon, String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: cs.primary),
              const SizedBox(width: 12),
              Expanded(child: Text(text)),
            ],
          ),
        );

    Widget dose(String key, String title, String amount, String detail) => Card(
          color: cs.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(color: cs.onPrimaryContainer)),
                Text(amount,
                    key: Key(key),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w700, color: cs.onPrimaryContainer)),
                const SizedBox(height: 4),
                Text(detail,
                    textAlign: TextAlign.center, style: TextStyle(color: cs.onPrimaryContainer)),
              ],
            ),
          ),
        );

    List<Widget> result() {
      if (_cautions.isNotEmpty) {
        return [
          Card(
            key: const Key('creatine.caution'),
            color: cs.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.creatineAskFirst,
                      style: theme.textTheme.titleMedium?.copyWith(color: cs.onErrorContainer)),
                  for (final c in _Caution.values)
                    if (_cautions.contains(c)) ...[
                      const SizedBox(height: 8),
                      Text(
                        switch (c) {
                          _Caution.minor => l.creatineMinorWhy,
                          _Caution.pregnancy => l.creatinePregnancyWhy,
                          _Caution.kidney => l.creatineKidneyWhy,
                        },
                        style: TextStyle(color: cs.onErrorContainer),
                      ),
                    ],
                ],
              ),
            ),
          ),
        ];
      }
      if (_weight.text.trim().isEmpty) return const [];
      if (!valid) {
        String limit(double v) => Units.format(Units.kgToDisplay(v, unit).roundToDouble());
        return [
          Text(l.creatineWeightError(limit(30), limit(300), Units.weightLabel(unit)),
              key: const Key('creatine.error'), style: TextStyle(color: cs.error)),
        ];
      }
      final p = creatinePlan(kg, largeAthlete: _large);
      final range = l.creatineRange(Units.format(p.minG), Units.format(p.maxG));
      return [
        if (_loading) ...[
          dose('creatine.loading', l.creatineStep1, l.creatinePerDay(g(p.loadingDayG)),
              l.creatineSplit(creatineLoadingDoses, g(p.loadingDoseG))),
          const SizedBox(height: 8),
          dose('creatine.daily', l.creatineStep2, l.creatinePerDay(g(p.dailyG)), range),
        ] else
          dose('creatine.daily', l.creatineEveryDay, l.creatinePerDay(g(p.dailyG)), range),
        const SizedBox(height: 8),
        line(Icons.hourglass_bottom, _loading ? l.creatineReadyLoading : l.creatineReadyDaily),
        line(Icons.shopping_bag_outlined, l.creatineMonth(g(p.dailyG * 30))),
      ];
    }

    Widget caution(_Caution c, String label) => CheckboxListTile(
          key: Key('creatine.${c.name}'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(label),
          value: _cautions.contains(c),
          onChanged: (v) => setState(() => v! ? _cautions.add(c) : _cautions.remove(c)),
        );

    Widget heading(String text) => Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 4),
          child: Text(text, style: theme.textTheme.titleMedium),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.creatineTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.creatineIntro),
                  const SizedBox(height: 16),
                  NumberField(
                    key: const Key('creatine.weight'),
                    controller: _weight,
                    label: l.creatineWeight(Units.weightLabel(unit)),
                  ),
                  heading(l.creatineHow),
                  SegmentedButton<bool>(
                    key: const Key('creatine.method'),
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: false, label: Text(l.creatineNoLoading)),
                      ButtonSegment(value: true, label: Text(l.creatineLoading)),
                    ],
                    selected: {_loading},
                    onSelectionChanged: (v) => setState(() => _loading = v.single),
                  ),
                  const SizedBox(height: 8),
                  Text(_loading ? l.creatineLoadingHint : l.creatineNoLoadingHint,
                      style: theme.textTheme.bodySmall),
                  SwitchListTile(
                    key: const Key('creatine.large'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.creatineLarge),
                    subtitle: Text(l.creatineLargeHint),
                    value: _large,
                    onChanged: (v) => setState(() => _large = v),
                  ),
                  heading(l.creatineCautions),
                  caution(_Caution.minor, l.creatineMinor),
                  caution(_Caution.pregnancy, l.creatinePregnancy),
                  caution(_Caution.kidney, l.creatineKidney),
                  const SizedBox(height: 16),
                  ...result(),
                  heading(l.creatineTips),
                  line(Icons.science_outlined, l.creatineTipForm),
                  line(Icons.schedule, l.creatineTipTime),
                  line(Icons.fitness_center, l.creatineTipTraining),
                  line(Icons.water_drop_outlined, l.creatineTipWater),
                  line(Icons.biotech_outlined, l.creatineTipBlood),
                  const SizedBox(height: 8),
                  ExpansionTile(
                    key: const Key('creatine.sources'),
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: const EdgeInsets.only(bottom: 12),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    title: Text(l.creatineSources),
                    children: [
                      for (final (what, source) in [
                        (l.creatineSource1, 'Kreider et al., 2017 · ISSN · doi.org/10.1186/s12970-017-0173-z'),
                        (l.creatineSource2, 'Antonio et al., 2021 · PMC7871530'),
                        (l.creatineSource3, 'Hultman et al., 1996 · doi.org/10.1152/jappl.1996.81.1.232'),
                        (l.creatineSource4, 'Antonio et al., 2025 · doi.org/10.1080/15502783.2024.2441760'),
                        (l.creatineSource5, 'BMC Nephrology, 2025 · doi.org/10.1186/s12882-025-04558-6'),
                      ])
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(what),
                              SelectableText(source, style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(l.creatineDisclaimer, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
