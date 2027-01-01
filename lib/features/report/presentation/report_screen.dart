import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/feedback.dart';
import '../../../core/labels.dart';
import '../../../core/file_io.dart';
import '../../../core/photos/photo_store.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../profile/data/profile_repository.dart';
import '../../progress/domain/progress_math.dart';
import '../../progress/presentation/progress_widgets.dart';
import '../data/report_repository.dart';
import '../domain/report.dart';
import '../domain/report_detail.dart';
import '../../routines/data/split_repository.dart';
import '../../workout/data/session_repository.dart';
import 'report_detail_view.dart';
import 'report_excel.dart';
import 'report_palette.dart';
import 'report_views.dart';
import 'report_brand.dart';

enum ReportView { full, card, detail }

/// Informe de progreso: elegir el período, ver el informe, la tarjeta o
/// el detalle, y exportar como imagen (PNG) o Excel (.xlsx).
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  ChartPeriod _period = const ChartPeriod(ChartRange.month);
  ReportView _view = ReportView.full;
  Future<ReportData>? _data;
  /// Rutina elegida en el detalle; null: todas.
  String? _routineId;
  final _boundary = GlobalKey();
  bool _busy = false;

  /// Nombre del período cuando se eligió un día o un ciclo de división.
  String? _periodName;

  /// Opción elegida en el combo: un [ChartRange] por nombre o 'cycle'.
  String _choice = ChartRange.month.name;

  static final _optionStyle = OutlinedButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    visualDensity: VisualDensity.compact,
  );

  static const _ranges = [
    ChartRange.today,
    ChartRange.week,
    ChartRange.fortnight,
    ChartRange.month,
    ChartRange.quarter,
    ChartRange.half,
    ChartRange.year,
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final now = ref.read(clockProvider)();
    final period = reportPeriod(_period, DateTime(now.year, now.month, now.day));
    _data = ref.read(reportRepositoryProvider).build(
          period,
          now: now,
          // El filtro por rutina es del detalle: los promedios semanales y las
          // comparaciones de las otras vistas necesitan todo el período.
          routineId: _view == ReportView.detail ? _routineId : null,
        );
  }

  ReportLabels _labels(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final names = ref.watch(catalogNamesProvider);
    final byId = ref.watch(exerciseByIdProvider).value ?? const <String, CatalogExercise>{};
    final groups = {for (final g in ref.watch(muscleGroupsProvider).value ?? const <MuscleGroup>[]) g.id: g};
    return ReportLabels(
      exerciseName: (id) => switch (byId[id]) {
        final CatalogExercise e => names.exercise(e.exercise, lang),
        _ => '…',
      },
      muscleName: (id) => switch (groups[id]) {
        final MuscleGroup g => names.muscleGroup(g, lang),
        _ => '…',
      },
      exerciseMuscle: (id) => byId[id]?.primaryGroupId,
      muscleKey: (id) => groups[id]?.builtinKey,
      exerciseOtherMuscles: (id) => byId[id]?.otherGroupIds ?? const [],
      disciplineName: l.discipline,
      periodName: _periodName ?? rangeLabel(l, _period.range),
    );
  }

  String _fileName(ReportData d, String kind, String ext) {
    final f = DateFormat('yyyy-MM-dd');
    return 'AvanzarFIT_${kind}_${f.format(d.period.from)}_${f.format(d.period.lastDay)}.$ext';
  }

  Future<void> _export(Future<SaveResult> Function() action) async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final result = await action();
      if (!mounted) return;
      final text = switch (result) {
        Saved() => l.reportSaved,
        SavedAt(:final path) => l.fileSavedAt(path),
        Cancelled() => null,
      };
      if (text != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(text)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l.fileErrorSave)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _setCustom(DateTime from, DateTime to, String? name, String choice) => setState(() {
        _period = ChartPeriod(ChartRange.custom, from: from, to: to);
        _periodName = name;
        _choice = choice;
        _load();
      });

  /// Rango de fechas propio ("Personalizado").
  Future<void> _pickRange() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: today,
      initialDateRange: _choice == ChartRange.custom.name && _period.from != null && _period.to != null
          ? DateTimeRange(start: _period.from!, end: _period.to!)
          : DateTimeRange(start: DateTime(today.year, today.month - 1, today.day), end: today),
    );
    if (picked == null || !mounted) return;
    _setCustom(picked.start, picked.end, null, ChartRange.custom.name);
  }

  void _onChoice(String? v) {
    if (v == null) return;
    if (v == ChartRange.custom.name) {
      _pickRange();
    } else if (v != 'cycle') {
      setState(() {
        _period = ChartPeriod(ChartRange.values.byName(v));
        _periodName = null;
        _choice = v;
        _load();
      });
    }
  }

  /// Combo con el período del informe.
  Widget _periodCombo(AppLocalizations l) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final fmt = DateFormat.yMMMd(locale);
    final from = _period.from, to = _period.to;
    final choices = <(String, String)>[
      for (final r in _ranges) (r.name, rangeLabel(l, r)),
      (ChartRange.custom.name, l.rangeCustom),
      if (_choice == 'cycle') ('cycle', _periodName ?? l.reportCycle),
    ];
    String shown(String value, String label) => switch (value) {
          'custom' when from != null && to != null => DateUtils.isSameDay(from, to)
              ? DateFormat.yMMMEd(locale).format(from)
              : '${fmt.format(from)} – ${fmt.format(to)}',
          _ => label,
        };
    return InputDecorator(
      decoration: InputDecoration(
        labelText: l.reportPeriod,
        prefixIcon: const Icon(Icons.date_range),
        border: const OutlineInputBorder(),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          key: const Key('report.period'),
          value: _choice,
          isExpanded: true,
          isDense: false,
          onChanged: _onChoice,
          selectedItemBuilder: (context) => [
            for (final (v, label) in choices)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(v == _choice ? shown(v, label) : label, overflow: TextOverflow.ellipsis),
              ),
          ],
          items: [
            for (final (v, label) in choices)
              DropdownMenuItem(value: v, child: Text(label, key: Key('report.period.$v'))),
          ],
        ),
      ),
    );
  }

  /// Combo del detalle para ver una sola rutina.
  Widget _routineCombo(AppLocalizations l, ReportData data) => InputDecorator(
        decoration: InputDecoration(
          labelText: l.reportRoutine,
          prefixIcon: const Icon(Icons.filter_list),
          border: const OutlineInputBorder(),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String?>(
            key: const Key('report.routine'),
            value: data.routine?.id,
            isExpanded: true,
            onChanged: (v) => setState(() {
              _routineId = v;
              _load();
            }),
            items: [
              DropdownMenuItem(child: Text(l.reportAllRoutines, key: const Key('report.routine.all'))),
              for (final r in data.routines)
                DropdownMenuItem(
                  value: r.id,
                  child: Text(r.name, key: Key('report.routine.${r.id}'), overflow: TextOverflow.ellipsis),
                ),
            ],
          ),
        ),
      );

  /// Último ciclo de una división: el entrenamiento más reciente de cada una
  /// de sus rutinas.
  Future<void> _pickCycle() async {
    final l = AppLocalizations.of(context);
    final grouped = ref.read(groupedRoutinesProvider).value;
    final splits = [for (final s in grouped?.splits ?? const <SplitWithRoutines>[]) if (s.routines.isNotEmpty) s];
    final split = splits.length == 1
        ? splits.single
        : await showModalBottomSheet<SplitWithRoutines>(
            context: context,
            showDragHandle: true,
            builder: (context) => ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                  child: Text(l.reportCycleChoose, style: Theme.of(context).textTheme.titleMedium),
                ),
                for (final s in splits)
                  ListTile(
                    key: Key('report.cycle.${s.split.id}'),
                    title: Text(s.split.name),
                    subtitle: Text(s.routines.map((r) => r.routine.name).join(' · ')),
                    onTap: () => Navigator.pop(context, s),
                  ),
              ],
            ),
          );
    if (split == null || !mounted) return;
    final history = await ref.read(sessionRepositoryProvider).history();
    final cycle = lastCycle(history, [for (final r in split.routines) r.id]);
    if (!mounted) return;
    if (cycle == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.reportCycleNone)));
      return;
    }
    _setCustom(cycle.from, cycle.to, l.reportCycleOf(split.split.name), 'cycle');
  }

  /// Qué secciones adicionales lleva el informe.
  Future<void> _customize() async {
    final l = AppLocalizations.of(context);
    final db = ref.read(databaseProvider);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final o = ReportOptions.fromJson(ref.watch(settingsProvider).value?.reportOptionsJson);
          void save(ReportOptions n) => db.updateSettings(AppSettingsCompanion(reportOptionsJson: Value(n.toJson())));
          Widget tile(String key, String title, bool value, ReportOptions Function(bool) change,
                  {String? subtitle, bool enabled = true}) =>
              SwitchListTile(
                key: Key('report.opt.$key'),
                title: Text(title),
                subtitle: subtitle == null ? null : Text(subtitle),
                value: value,
                onChanged: enabled ? (v) => save(change(v)) : null,
              );
          return SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                  child: Text(l.reportCustomizeTitle, style: Theme.of(context).textTheme.titleMedium),
                ),
                tile('generalSummary', l.reportOptGeneralSummary, o.generalSummary,
                    (v) => o.copyWith(generalSummary: v),
                    subtitle: l.reportOptGeneralSummaryHint),
                tile('distanceSummary', l.reportOptDistanceSummary, o.distanceSummary,
                    (v) => o.copyWith(distanceSummary: v),
                    subtitle: l.reportOptDistanceSummaryHint),
                tile('byMuscle', l.reportOptByMuscle, o.exercisesByMuscle, (v) => o.copyWith(exercisesByMuscle: v)),
                tile('totalReps', l.reportOptTotalReps, o.totalReps, (v) => o.copyWith(totalReps: v),
                    enabled: o.exercisesByMuscle),
                tile('maxWeight', l.reportOptMaxWeight, o.maxWeight, (v) => o.copyWith(maxWeight: v),
                    enabled: o.exercisesByMuscle),
                tile('maxReps', l.reportOptMaxReps, o.maxReps, (v) => o.copyWith(maxReps: v),
                    enabled: o.exercisesByMuscle),
                tile('distances', l.reportOptDistances, o.distances, (v) => o.copyWith(distances: v)),
                tile('rest', l.reportOptRest, o.rest, (v) => o.copyWith(rest: v), subtitle: l.reportOptRestHint),
              ],
            ),
          );
        },
      ),
    );
  }

  /// La vista a 1080 px de ancho, en PNG.
  Future<Uint8List> _png() async {
    final boundary = await brandedBoundary(_boundary);
    final width = _view == ReportView.card ? reportCardWidth : reportSheetWidth;
    final image = await boundary.toImage(pixelRatio: 1080 / width);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return bytes!.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value;
    final profile = ref.watch(profileProvider).value;
    final store = ref.watch(photoStoreProvider);
    final labels = _labels(context);
    final palette = ReportPalette.from(AppColor.byName(settings?.appColor));
    final options = ReportOptions.fromJson(settings?.reportOptionsJson);
    // Si cambia el perfil, la foto o una sesión, se vuelve a armar.
    ref.listen(profileProvider, (_, _) => setState(_load));

    return Scaffold(
      appBar: AppBar(title: Text(l.toolReport)),
      body: FutureBuilder<ReportData>(
        future: _data,
        builder: (context, snap) {
          final data = snap.data;
          final photo = profile?.photo == null ? null : store.image(profile!.photo!);
          final ready = data != null && settings != null && snap.connectionState == ConnectionState.done;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              _periodCombo(l),
              const SizedBox(height: 8),
              // Opciones del informe: ciclo de la división y qué incluye.
              // Los dos con borde y el mismo tamaño de letra; solo si no
              // caben en el ancho se reducen juntos.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton.icon(
                      key: const Key('report.cycle'),
                      style: _optionStyle,
                      icon: const Icon(Icons.view_week_outlined, size: 18),
                      label: Text(l.reportCycle),
                      onPressed: _pickCycle,
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      key: const Key('report.customize'),
                      style: _optionStyle,
                      icon: const Icon(Icons.tune, size: 18),
                      label: Text(l.reportCustomize),
                      onPressed: _customize,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, box) {
                  // En pantallas angostas, sin íconos: el texto cabe en dos
                  // líneas sin partir palabras.
                  final narrow = box.maxWidth < 480;
                  Widget label(String text, String key) =>
                      Text(text, key: Key(key), textAlign: TextAlign.center, maxLines: 2);
                  return SegmentedButton<ReportView>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: ReportView.full,
                        icon: narrow ? null : const Icon(Icons.description_outlined),
                        label: label(l.reportFull, 'report.view.full'),
                      ),
                      ButtonSegment(
                        value: ReportView.card,
                        icon: narrow ? null : const Icon(Icons.crop_portrait),
                        label: label(l.reportCard, 'report.view.card'),
                      ),
                      ButtonSegment(
                        value: ReportView.detail,
                        icon: narrow ? null : const Icon(Icons.list_alt),
                        label: label(l.reportDetail, 'report.view.detail'),
                      ),
                    ],
                    selected: {_view},
                    onSelectionChanged: (v) => setState(() {
                      _view = v.first;
                      if (_routineId != null) _load();
                    }),
                  );
                },
              ),
              if (_view == ReportView.detail && data != null && data.routines.isNotEmpty) ...[
                const SizedBox(height: 12),
                _routineCombo(l, data),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      key: const Key('report.png'),
                      onPressed: !ready || _busy
                          ? null
                          : () => _export(
                              () async => ref
                                  .read(fileIoProvider)
                                  .shareBytes(
                                    _fileName(data, switch (_view) {
                                      ReportView.full => 'informe',
                                      ReportView.card => 'tarjeta',
                                      ReportView.detail => 'detalle',
                                    }, 'png'),
                                    await _png(),
                                  ),
                            ),
                      icon: const Icon(Icons.image_outlined),
                      label: FittedBox(fit: BoxFit.scaleDown, child: Text(l.reportExportImage)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('report.xlsx'),
                      onPressed: !ready || _busy
                          ? null
                          : () => _export(
                              () => ref
                                  .read(fileIoProvider)
                                  .shareBytes(
                                    _fileName(data, 'informe', 'xlsx'),
                                    buildReportXlsx(l, data, labels, settings,
                                        options: options, headerColor: palette.header),
                                  ),
                            ),
                      icon: const Icon(Icons.table_chart_outlined),
                      label: FittedBox(fit: BoxFit.scaleDown, child: Text(l.reportExportExcel)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (!ready)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                if (data.sessions.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(l.reportEmpty, key: const Key('report.empty'), textAlign: TextAlign.center),
                  ),
                LayoutBuilder(
                  builder: (context, box) {
                    final width = _view == ReportView.card ? reportCardWidth : reportSheetWidth;
                    final view = RepaintBoundary(
                      key: _boundary,
                      child: switch (_view) {
                        ReportView.full =>
                          ReportSheet(data: data, labels: labels, settings: settings, photo: photo, options: options),
                        ReportView.card => ReportCard(
                            data: data, labels: labels, settings: settings, photo: photo, options: options),
                        ReportView.detail => ReportDetail(
                            data: data, labels: labels, settings: settings, options: options, photo: photo),
                      },
                    );
                    final framed = DecoratedBox(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ReportPaletteScope(palette: palette, child: view),
                    );
                    // En pantallas angostas se ve reducido; la imagen sale igual.
                    return Center(
                      child: box.maxWidth < width ? FittedBox(fit: BoxFit.fitWidth, child: framed) : framed,
                    );
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
