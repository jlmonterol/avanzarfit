import 'dart:ui' show PointerDeviceKind;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/intro.dart';
import '../../app/router.dart';
import '../../core/labels.dart';
import '../../core/units.dart';
import '../../core/widgets/edge_color.dart';
import '../../core/widgets/number_field.dart';
import '../../data/db/database.dart';
import '../../data/db/database_provider.dart';
import '../../l10n/app_localizations.dart';
import '../backup/presentation/file_flows.dart';
import '../profile/data/profile_repository.dart';
import 'welcome_art.dart';

/// Si la guía se abre sola la primera vez. Las pruebas la apagan.
final welcomeEnabledProvider = Provider<bool>((ref) => true);

/// Guía de la primera vez: cuatro láminas y cómo empezar. Con [replay]
/// (desde Ajustes) solo muestra las láminas y vuelve.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key, this.replay = false});
  final bool replay;

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  static const _scenes = WelcomeScene.values;
  final _pages = PageController();
  int _page = 0;
  bool _profile = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int page) => MediaQuery.disableAnimationsOf(context)
      ? _pages.jumpToPage(page)
      : _pages.animateToPage(page, duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);

  void _next() {
    if (widget.replay && _page == _scenes.length - 1) {
      context.pop();
    } else {
      _goTo(_page + 1);
    }
  }

  void _skip() => widget.replay ? context.pop() : _goTo(_scenes.length);

  Future<void> _finish() async {
    await ref.read(databaseProvider).updateSettings(const AppSettingsCompanion(welcomeDone: Value(true)));
    if (mounted) context.go(Routes.home);
  }

  Future<void> _import() async {
    if (await importBackup(context, ref, intoEmpty: true) && mounted) await _finish();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final base = Theme.of(context);
    final p = WelcomePalette.of(context);
    final scheme = base.colorScheme.copyWith(
      surface: p.background,
      onSurface: p.ink,
      onSurfaceVariant: p.soft,
      primary: p.accent,
      onPrimary: p.onAccent,
      secondaryContainer: p.accent,
      onSecondaryContainer: p.onAccent,
      outline: p.line,
      outlineVariant: p.line,
    );
    final theme = ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      inputDecorationTheme: const InputDecorationThemeData(border: OutlineInputBorder()),
    );
    final onScene = _page < _scenes.length;

    final Widget body = _profile
        ? _QuickProfile(onDone: _finish)
        : Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Visibility(
                  visible: onScene,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 12, 0),
                    child: TextButton(
                      key: const Key('welcome.skip'),
                      style: TextButton.styleFrom(foregroundColor: p.soft),
                      onPressed: _skip,
                      child: Text(
                        widget.replay ? MaterialLocalizations.of(context).closeButtonLabel : l.welcomeSkip,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ScrollConfiguration(
                  // En computador también se pasa arrastrando con el ratón.
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(dragDevices: PointerDeviceKind.values.toSet(), scrollbars: false),
                  child: PageView(
                    key: const Key('welcome.pages'),
                    controller: _pages,
                    onPageChanged: (i) => setState(() => _page = i),
                    children: [
                      for (final s in _scenes) _ScenePage(scene: s, palette: p),
                      if (!widget.replay)
                        _StartPage(
                          onProfile: () => setState(() => _profile = true),
                          onSkip: _finish,
                          onImport: _import,
                        ),
                    ],
                  ),
                ),
              ),
              if (onScene)
                Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 920),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                      child: Row(
                        children: [
                          for (var i = 0; i < _scenes.length; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(right: 7),
                              width: i == _page ? 24 : 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: i == _page ? p.accent : p.line,
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: FilledButton(
                                key: const Key('welcome.next'),
                                onPressed: _next,
                                child: Text(
                                  widget.replay && _page == _scenes.length - 1
                                      ? l.welcomeDone
                                      : l.welcomeNext,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );

    return PopScope(
      // Atrás regresa a la lámina anterior antes de salir.
      canPop: !_profile && _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_profile) {
          setState(() {
            _profile = false;
            _page = 0;
          });
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _pages.hasClients) _pages.jumpToPage(_scenes.length);
          });
        } else {
          _goTo(_page - 1);
        }
      },
      child: Theme(
        data: theme,
        child: EdgeColor(
          color: theme.scaffoldBackgroundColor,
          child: Scaffold(
            key: const Key('welcome'),
            body: SafeArea(child: body),
          ),
        ),
      ),
    );
  }
}

/// Una lámina: dibujo, título y una frase. En pantallas anchas el dibujo va
/// a la izquierda.
class _ScenePage extends ConsumerStatefulWidget {
  const _ScenePage({required this.scene, required this.palette});
  final WelcomeScene scene;
  final WelcomePalette palette;

  @override
  ConsumerState<_ScenePage> createState() => _ScenePageState();
}

class _ScenePageState extends ConsumerState<_ScenePage> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
  late final ValueNotifier<bool> _introVisible = ref.read(introVisibleProvider);

  @override
  void initState() {
    super.initState();
    _introVisible.addListener(_start);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _start();
  }

  /// Espera a que se quite el logo para que se vea la animación completa.
  void _start() {
    if (_introVisible.value || _c.value > 0) return;
    MediaQuery.disableAnimationsOf(context) ? _c.value = 1 : _c.forward();
  }

  @override
  void dispose() {
    _introVisible.removeListener(_start);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (title, body, description) = switch (widget.scene) {
      WelcomeScene.log => (l.welcomeLogTitle, l.welcomeLogBody, l.welcomeLogArt),
      WelcomeScene.improve => (l.welcomeImproveTitle, l.welcomeImproveBody, l.welcomeImproveArt),
      WelcomeScene.disciplines => (
        l.welcomeDisciplinesTitle,
        l.welcomeDisciplinesBody,
        l.welcomeDisciplinesArt,
      ),
      WelcomeScene.progress => (l.welcomeProgressTitle, l.welcomeProgressBody, l.welcomeProgressArt),
    };
    final art = Semantics(
      image: true,
      label: description,
      child: CustomPaint(
        size: Size.infinite,
        painter: WelcomeArt(
          scene: widget.scene,
          palette: widget.palette,
          progress: _c,
          fontFamily: theme.textTheme.bodyMedium?.fontFamily,
          text: (
            set: '${l.workoutSet} 1',
            before: '40 kg',
            after: '${Units.format(42.5)} kg',
            last: l.welcomeLastTime,
            today: l.welcomeToday,
            record: l.welcomeRecord,
            measures: [
              l.welcomeMeasureWeight,
              l.welcomeMeasureReps,
              l.welcomeMeasurePace,
              l.welcomeMeasureDistance,
              l.welcomeMeasureTime,
            ],
          ),
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 640 && box.maxWidth > box.maxHeight;
        Widget words(TextAlign align) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            Text(
              title,
              textAlign: align,
              style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: align,
              style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        );
        if (wide) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920, maxHeight: 480),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Expanded(flex: 5, child: art),
                    const SizedBox(width: 40),
                    Expanded(flex: 4, child: SingleChildScrollView(child: words(TextAlign.start))),
                  ],
                ),
              ),
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: ConstrainedBox(constraints: const BoxConstraints(maxHeight: 460), child: art),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 20),
                child: ConstrainedBox(
                  // El mismo alto en todas las láminas: el dibujo no salta.
                  constraints: const BoxConstraints(minHeight: 104),
                  child: words(TextAlign.center),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Última pantalla: crear el perfil, empezar sin él o traer una copia.
class _StartPage extends StatelessWidget {
  const _StartPage({required this.onProfile, required this.onSkip, required this.onImport});
  final VoidCallback onProfile, onSkip, onImport;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    const tall = Size.fromHeight(50);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(32),
                  child: Image.asset(
                    'assets/images/icon_512.png',
                    width: 120,
                    height: 120,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l.welcomeStartTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                l.welcomeStartBody,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 36),
              FilledButton(
                key: const Key('welcome.profile'),
                style: FilledButton.styleFrom(minimumSize: tall),
                onPressed: onProfile,
                child: Text(l.welcomeStartProfile),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                key: const Key('welcome.noProfile'),
                style: OutlinedButton.styleFrom(
                  minimumSize: tall,
                  foregroundColor: theme.colorScheme.onSurface,
                ),
                onPressed: onSkip,
                child: Text(l.welcomeStartSkip),
              ),
              const SizedBox(height: 12),
              TextButton(
                key: const Key('welcome.import'),
                style: TextButton.styleFrom(minimumSize: tall),
                onPressed: onImport,
                child: Text(l.welcomeStartImport),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Perfil corto: lo justo para empezar. Lo demás se completa en Perfil.
class _QuickProfile extends ConsumerStatefulWidget {
  const _QuickProfile({required this.onDone});
  final Future<void> Function() onDone;

  @override
  ConsumerState<_QuickProfile> createState() => _QuickProfileState();
}

class _QuickProfileState extends ConsumerState<_QuickProfile> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _weight = TextEditingController();
  final _disciplines = <Discipline>{};
  Goal? _goal;
  WeightUnit _weightUnit = WeightUnit.kg;
  DistanceUnit _distanceUnit = DistanceUnit.km;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _weight.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final repo = ref.read(profileRepositoryProvider);
    await ref
        .read(databaseProvider)
        .updateSettings(
          AppSettingsCompanion(weightUnit: Value(_weightUnit), distanceUnit: Value(_distanceUnit)),
        );
    await repo.saveProfile(firstName: _name.text, lastName: '', goal: _goal, disciplines: _disciplines);
    final weight = Units.parse(_weight.text);
    if (weight != null && weight > 0) {
      await repo.addBodyWeight(DateTime.now(), Units.displayToKg(weight, _weightUnit));
    }
    await widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget label(String t) => Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 8),
      child: Text(t, style: theme.textTheme.titleSmall),
    );
    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.welcomeProfileTitle,
                  style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  l.welcomeProfileBody,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('welcome.name'),
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: l.profileFirstName),
                  validator: (v) => v == null || v.trim().isEmpty ? l.requiredField : null,
                ),
                label(l.welcomeProfileDisciplines),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final d in profileDisciplines)
                      FilterChip(
                        key: Key('welcome.discipline.${d.name}'),
                        label: Text(l.discipline(d)),
                        selected: _disciplines.contains(d),
                        onSelected: (on) => setState(() => on ? _disciplines.add(d) : _disciplines.remove(d)),
                      ),
                  ],
                ),
                label(l.profileGoal),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final g in Goal.values)
                      ChoiceChip(
                        key: Key('welcome.goal.${g.name}'),
                        label: Text(l.goal(g)),
                        selected: _goal == g,
                        onSelected: (on) => setState(() => _goal = on ? g : null),
                      ),
                  ],
                ),
                label(l.settingsUnits),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    SegmentedButton<WeightUnit>(
                      key: const Key('welcome.weightUnit'),
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(value: WeightUnit.kg, label: Text(l.unitKg)),
                        ButtonSegment(value: WeightUnit.lb, label: Text(l.unitLb)),
                      ],
                      selected: {_weightUnit},
                      onSelectionChanged: (v) => setState(() => _weightUnit = v.single),
                    ),
                    SegmentedButton<DistanceUnit>(
                      key: const Key('welcome.distanceUnit'),
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(value: DistanceUnit.km, label: Text(l.unitKm)),
                        ButtonSegment(value: DistanceUnit.mi, label: Text(l.unitMi)),
                      ],
                      selected: {_distanceUnit},
                      onSelectionChanged: (v) => setState(() => _distanceUnit = v.single),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                NumberField(
                  key: const Key('welcome.weight'),
                  controller: _weight,
                  label: l.welcomeProfileWeight(Units.weightLabel(_weightUnit)),
                  max: 999,
                ),
                const SizedBox(height: 12),
                Text(
                  l.profileHealthNote,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  key: const Key('welcome.save'),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                  onPressed: _saving ? null : _save,
                  child: Text(l.welcomeProfileSave),
                ),
                const SizedBox(height: 8),
                TextButton(
                  key: const Key('welcome.profile.skip'),
                  onPressed: _saving ? null : widget.onDone,
                  child: Text(l.welcomeStartSkip),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
