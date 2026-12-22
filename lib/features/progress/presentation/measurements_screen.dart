import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/dates.dart';
import '../../../core/units.dart';
import '../../../core/widgets/line_chart.dart';
import '../../../core/widgets/number_field.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../goals/presentation/goal_widgets.dart';
import '../../profile/data/profile_repository.dart';
import '../domain/progress_math.dart';
import 'progress_widgets.dart';

/// "82,5 cm" o "32,5 in", según la unidad de Ajustes (la misma que la
/// estatura).
String formatLength(double cm, AppSetting s) =>
    '${Units.format(Units.cmToDisplay(cm, s.weightUnit), decimals: 1)} ${Units.heightLabel(s.weightUnit)}';

/// Fecha sin hora guardada como medianoche UTC: se muestra tal cual.
DateTime _day(BodyMeasurement m) => DateTime(m.date.year, m.date.month, m.date.day);

/// El mismo contorno del otro lado, si tiene.
BodySite? otherSide(BodySite s) => switch (s) {
      BodySite.armLeft => BodySite.armRight,
      BodySite.armRight => BodySite.armLeft,
      BodySite.thighLeft => BodySite.thighRight,
      BodySite.thighRight => BodySite.thighLeft,
      BodySite.calfLeft => BodySite.calfRight,
      BodySite.calfRight => BodySite.calfLeft,
      _ => null,
    };

/// Acceso a las medidas desde Cuerpo.
class MeasurementsCard extends ConsumerWidget {
  const MeasurementsCard({super.key, required this.settings});
  final AppSetting settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final all = ref.watch(measurementsProvider).value ?? const [];
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        key: const Key('body.measurements'),
        leading: const Icon(Icons.straighten),
        title: Text(l.measuresTitle),
        subtitle: Text(all.isEmpty ? l.measuresHint : l.measuresLast(formatDay(context, _day(all.last)))),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(Routes.measurements),
      ),
    );
  }
}

/// Medidas corporales: silueta para elegir el contorno, su gráfica, el cambio
/// y el historial.
class MeasurementsScreen extends ConsumerStatefulWidget {
  const MeasurementsScreen({super.key});

  @override
  ConsumerState<MeasurementsScreen> createState() => _MeasurementsScreenState();
}

class _MeasurementsScreenState extends ConsumerState<MeasurementsScreen> {
  BodySite _site = BodySite.waist;
  ChartPeriod _range = const ChartPeriod(ChartRange.all);

  Future<void> _record(AppSetting settings, Map<BodySite, BodyMeasurement> latest) async {
    final r = await showDialog<_Reading>(
      context: context,
      builder: (_) => _MeasurementsDialog(settings: settings, latest: latest),
    );
    if (r == null || !mounted) return;
    final repo = ref.read(profileRepositoryProvider);
    await withGoalNotice(context, ref, () => repo.saveMeasurements(r.date, r.valuesCm));
    if (mounted && !r.valuesCm.containsKey(_site)) setState(() => _site = r.valuesCm.keys.first);
  }

  Future<void> _delete(BodyMeasurement m) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(profileRepositoryProvider);
    await repo.deleteMeasurement(m.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(l.measuresDeleted),
        duration: const Duration(seconds: 5),
        persist: false,
        action: SnackBarAction(label: l.undo, onPressed: () => repo.restoreMeasurement(m)),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider).value;
    final all = ref.watch(measurementsProvider).value;
    final height = ref.watch(profileProvider).value?.heightCm;
    if (settings == null || all == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.measuresTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final latest = {for (final m in all) m.site: m};
    final waist = latest[BodySite.waist];

    return Scaffold(
      appBar: AppBar(title: Text(l.measuresTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('measures.add'),
        onPressed: () => _record(settings, latest),
        icon: const Icon(Icons.add),
        label: Text(l.measuresAdd),
      ),
      body: ListView(
        key: const Key('measures.list'),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.measuresPick, style: theme.textTheme.titleSmall, textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: BodyMap(
                        selected: _site,
                        values: {for (final m in latest.values) m.site: formatLength(m.valueCm, settings)},
                        onSelected: (s) => setState(() => _site = s),
                      ),
                    ),
                  ),
                  Text(l.measuresFront, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  _SiteDetail(
                    site: _site,
                    items: [for (final m in all) if (m.site == _site) m],
                    other: latest[otherSide(_site)],
                    settings: settings,
                    range: _range,
                    onRange: (r) => setState(() => _range = r),
                    onDelete: _delete,
                  ),
                  if (waist != null) ...[
                    const SizedBox(height: 8),
                    _WaistHeightCard(waistCm: waist.valueCm, heightCm: height),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SiteDetail extends StatelessWidget {
  const _SiteDetail({
    required this.site,
    required this.items,
    required this.other,
    required this.settings,
    required this.range,
    required this.onRange,
    required this.onDelete,
  });

  final BodySite site;

  /// De la más antigua a la más reciente.
  final List<BodyMeasurement> items;

  /// Última medida del otro lado.
  final BodyMeasurement? other;
  final AppSetting settings;
  final ChartPeriod range;
  final ValueChanged<ChartPeriod> onRange;
  final ValueChanged<BodyMeasurement> onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = DateTime.now();
    final last = items.lastOrNull;
    final first = items.firstOrNull;
    final points = [
      for (final m in items)
        if (range.contains(_day(m), now))
          ChartPoint(_day(m), Units.cmToDisplay(m.valueCm, settings.weightUnit)),
    ];
    String signed(double cm) => '${cm >= 0 ? '+' : '−'}${formatLength(cm.abs(), settings)}';

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(l.measureSite(site.name), style: theme.textTheme.titleMedium)),
                if (last != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(formatLength(last.valueCm, settings),
                        key: const Key('measures.latest'), style: theme.textTheme.titleMedium),
                  ),
              ],
            ),
            Text(l.measureHow(site.name), style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            if (last == null)
              Text(l.measuresNone, key: const Key('measures.none'))
            else ...[
              if (items.length > 1)
                Text(
                  (last.valueCm - first!.valueCm).abs() < 0.05
                      ? l.measuresNoChange(formatDay(context, _day(first)))
                      : l.measuresChange(
                          signed(last.valueCm - first.valueCm), formatDay(context, _day(first))),
                  key: const Key('measures.change'),
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              if (other != null)
                Text(l.measuresSides(formatLength((last.valueCm - other!.valueCm).abs(), settings)),
                    key: const Key('measures.sides')),
              if (items.length > 1) ...[
                const SizedBox(height: 8),
                points.isEmpty
                    ? SizedBox(height: 120, child: Center(child: Text(l.chartNoData)))
                    : LineChart(
                        points: points,
                        height: 200,
                        formatValue: (v) => Units.format(v, decimals: 1),
                      ),
                const SizedBox(height: 8),
                RangeChips(value: range, onChanged: onRange),
              ],
              const SizedBox(height: 12),
              Text(l.measuresHistory, style: theme.textTheme.titleSmall),
              for (final m in items.reversed)
                Row(
                  children: [
                    Expanded(child: Text(formatDay(context, _day(m)))),
                    Text(formatLength(m.valueCm, settings)),
                    IconButton(
                      key: Key('measures.delete.${m.id}'),
                      tooltip: l.delete,
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => onDelete(m),
                    ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Relación cintura-estatura: solo una referencia general.
class _WaistHeightCard extends StatelessWidget {
  const _WaistHeightCard({required this.waistCm, required this.heightCm});
  final double waistCm;
  final double? heightCm;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final h = heightCm;
    final ratio = h == null || h <= 0 ? null : waistCm / h;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(l.whtrTitle, style: theme.textTheme.titleMedium)),
                if (ratio != null)
                  Text(Units.fixed(ratio, 2),
                      key: const Key('measures.whtr'), style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 4),
            if (ratio == null) ...[
              Text(l.whtrNeeds),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => context.push(Routes.profile),
                  child: Text(l.bodyAssessmentOpenProfile),
                ),
              ),
            ] else ...[
              Text(ratio < 0.5 ? l.whtrBelow : l.whtrAbove),
              const SizedBox(height: 6),
              Text(l.whtrNote, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

/// Silueta de frente con los contornos y su última medida a los lados.
class BodyMap extends StatelessWidget {
  const BodyMap({super.key, required this.selected, required this.values, required this.onSelected});
  final BodySite selected;
  final Map<BodySite, String> values;
  final ValueChanged<BodySite> onSelected;

  static const _height = 340.0;

  // De frente, el lado derecho de la persona queda a la izquierda.
  static const _left = [
    BodySite.chest,
    BodySite.armRight,
    BodySite.waist,
    BodySite.thighRight,
    BodySite.calfRight,
  ];
  static const _right = [
    BodySite.neck,
    BodySite.armLeft,
    BodySite.hip,
    BodySite.thighLeft,
    BodySite.calfLeft,
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    Widget label(BodySite s, CrossAxisAlignment align) {
      final on = s == selected;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          child: InkWell(
            key: Key('measures.site.${s.name}'),
            borderRadius: BorderRadius.circular(10),
            onTap: () => onSelected(s),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 3),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: on ? scheme.primaryContainer : null,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: align == CrossAxisAlignment.end ? Alignment.centerRight : Alignment.centerLeft,
              // Se encoge si no cabe (pantalla angosta o letra grande).
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: align,
                  children: [
                    // "Brazo derecho" en dos líneas.
                    Text(l.measureSite(s.name).replaceFirst(' ', '\n'),
                        textAlign: align == CrossAxisAlignment.end ? TextAlign.right : TextAlign.left,
                        style: text.bodySmall?.copyWith(color: on ? scheme.onPrimaryContainer : null)),
                    Text(values[s] ?? '–',
                        style: text.titleSmall?.copyWith(color: on ? scheme.onPrimaryContainer : null)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: _height,
      child: LayoutBuilder(builder: (context, box) {
        final side = math.min(130.0, (box.maxWidth - 130) / 2);
        return Row(
          children: [
            SizedBox(
              width: side,
              child: Column(children: [for (final s in _left) label(s, CrossAxisAlignment.end)]),
            ),
            Expanded(
              child: ExcludeSemantics(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _BodyMapPainter(
                    selected: selected,
                    measured: values.keys.toSet(),
                    scheme: scheme,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: side,
              child: Column(children: [for (final s in _right) label(s, CrossAxisAlignment.start)]),
            ),
          ],
        );
      }),
    );
  }
}

class _BodyMapPainter extends CustomPainter {
  _BodyMapPainter({required this.selected, required this.measured, required this.scheme});
  final BodySite selected;
  final Set<BodySite> measured;
  final ColorScheme scheme;

  static final _body = _bodySilhouette();

  /// Dónde va la cinta en la silueta (100×220).
  static Rect _tape(BodySite s) => switch (s) {
        BodySite.neck => const Rect.fromLTRB(43, 28, 57, 33),
        BodySite.chest => const Rect.fromLTRB(27.5, 53, 72.5, 58),
        BodySite.waist => const Rect.fromLTRB(31, 88, 69, 93),
        BodySite.hip => const Rect.fromLTRB(31.5, 115, 68.5, 120),
        BodySite.armRight => const Rect.fromLTRB(14.5, 64, 29, 69),
        BodySite.armLeft => const Rect.fromLTRB(71, 64, 85.5, 69),
        BodySite.thighRight => const Rect.fromLTRB(32, 142, 49.8, 147),
        BodySite.thighLeft => const Rect.fromLTRB(50.2, 142, 68, 147),
        BodySite.calfRight => const Rect.fromLTRB(34, 185, 49.4, 190),
        BodySite.calfLeft => const Rect.fromLTRB(50.6, 185, 66, 190),
      };

  @override
  void paint(Canvas canvas, Size size) {
    final k = math.min(size.height / 224, (size.width - 16) / 100);
    final dx = (size.width - 100 * k) / 2, dy = (size.height - 220 * k) / 2;
    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(k);
    // Primero el borde y encima el relleno: así no se ven las uniones.
    canvas.drawPath(
        _body,
        Paint()
          ..color = scheme.outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4);
    canvas.drawPath(_body, Paint()..color = scheme.surfaceContainerHighest);
    canvas.restore();

    // Línea del rótulo a la cinta y la cinta encima.
    for (final (sites, left) in [(BodyMap._left, true), (BodyMap._right, false)]) {
      for (final (i, s) in sites.indexed) {
        final on = s == selected;
        final t = _tape(s);
        final from = Offset(left ? 0 : size.width, size.height * (i + 0.5) / sites.length);
        final to = Offset(dx + (left ? t.left : t.right) * k, dy + t.center.dy * k);
        canvas.drawLine(
            from,
            to,
            Paint()
              ..color = on ? scheme.primary : scheme.outlineVariant
              ..strokeWidth = on ? 2 : 1);
      }
    }
    for (final s in BodySite.values) {
      final t = _tape(s);
      final r = Rect.fromLTRB(dx + t.left * k, dy + t.top * k, dx + t.right * k, dy + t.bottom * k);
      canvas.drawRRect(
          RRect.fromRectAndRadius(r, const Radius.circular(3)),
          Paint()
            ..color = s == selected
                ? scheme.primary
                : measured.contains(s)
                    ? scheme.primary.withValues(alpha: 0.45)
                    : scheme.outline.withValues(alpha: 0.5));
    }
  }

  @override
  bool shouldRepaint(_BodyMapPainter old) =>
      old.selected != selected || old.scheme != scheme || old.measured.length != measured.length;
}

typedef _Reading = ({DateTime date, Map<BodySite, double> valuesCm});

/// Formulario con todos los contornos; se llenan solo los que se midieron.
class _MeasurementsDialog extends StatefulWidget {
  const _MeasurementsDialog({required this.settings, required this.latest});
  final AppSetting settings;
  final Map<BodySite, BodyMeasurement> latest;

  @override
  State<_MeasurementsDialog> createState() => _MeasurementsDialogState();
}

class _MeasurementsDialogState extends State<_MeasurementsDialog> {
  final _form = GlobalKey<FormState>();
  final _fields = {for (final s in BodySite.values) s: TextEditingController()};
  DateTime _date = DateTime.now();
  bool _empty = false;

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final values = <BodySite, double>{
      for (final MapEntry(key: site, value: c) in _fields.entries)
        if (Units.parse(c.text) case final v?) site: Units.displayToCm(v, widget.settings.weightUnit),
    };
    if (values.isEmpty) {
      setState(() => _empty = true);
      return;
    }
    Navigator.pop<_Reading>(context, (date: _date, valuesCm: values));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final unit = widget.settings.weightUnit;
    return AlertDialog(
      key: const Key('measures.dialog'),
      title: Text(l.measuresAdd),
      scrollable: true,
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.measuresTip, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (picked != null) setState(() => _date = picked);
              },
              child: InputDecorator(
                decoration: InputDecoration(labelText: l.date),
                child: Text(formatDay(context, _date)),
              ),
            ),
            for (final s in BodySite.values) ...[
              const SizedBox(height: 12),
              NumberField(
                key: Key('measures.field.${s.name}'),
                controller: _fields[s]!,
                label: l.measuresField(l.measureSite(s.name), Units.heightLabel(unit)),
                // De 10 a 250 cm: fuera de eso es un error al escribir.
                validator: (t) {
                  final cm = Units.displayToCm(Units.parse(t ?? '') ?? 0, unit);
                  return cm < 10 || cm > 250 ? l.invalidNumber : null;
                },
              ),
              const SizedBox(height: 4),
              Text(
                [
                  l.measureHow(s.name),
                  if (widget.latest[s] case final m?) l.measuresPrevious(formatLength(m.valueCm, widget.settings)),
                ].join(' '),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
      actions: [
        if (_empty)
          Text(l.measuresNeedOne,
              key: const Key('measures.needOne'), style: TextStyle(color: theme.colorScheme.error)),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(key: const Key('measures.save'), onPressed: _save, child: Text(l.save)),
      ],
    );
  }
}

/// Silueta de una vista (100×220).
Path _bodySilhouette() {
  final p = Path()
    ..addOval(Rect.fromCircle(center: const Offset(50, 16), radius: 11))
    ..addRect(const Rect.fromLTRB(45, 25, 55, 36))
    // Torso.
    ..moveTo(26, 40)
    ..quadraticBezierTo(50, 32, 74, 40)
    ..lineTo(67, 112)
    ..lineTo(33, 112)
    ..close()
    // Cadera.
    ..addRRect(RRect.fromLTRBR(33, 106, 67, 130, const Radius.circular(8)));
  for (final m in [false, true]) {
    double x(double v) => m ? 100 - v : v;
    void box(double l, double t, double r, double b, double rad) {
      final a = x(l), c = x(r);
      p.addRRect(RRect.fromLTRBR(a < c ? a : c, t, a < c ? c : a, b, Radius.circular(rad)));
    }

    box(16, 40, 27.5, 88, 6); // brazo
    box(12.5, 86, 24, 128, 5); // antebrazo
    p.addOval(Rect.fromCircle(center: Offset(x(18), 134), radius: 5)); // mano
    box(33.5, 120, 49.6, 176, 7); // muslo
    box(35.5, 172, 48, 212, 5); // pierna
    box(35, 210, 48, 217, 3); // pie
  }
  return p;
}
