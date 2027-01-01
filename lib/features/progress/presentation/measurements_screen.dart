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
    final profile = ref.watch(profileProvider).value;
    final height = profile?.heightCm;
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
                        sex: profile?.sex,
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
  const BodyMap({super.key, required this.selected, required this.values, required this.onSelected, this.sex});
  final BodySite selected;
  final Map<BodySite, String> values;
  final ValueChanged<BodySite> onSelected;

  /// La silueta cambia con el género del perfil.
  final Sex? sex;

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
                    sex: sex,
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
  _BodyMapPainter({required this.selected, required this.measured, required this.scheme, required this.sex});
  final BodySite selected;
  final Set<BodySite> measured;
  final ColorScheme scheme;
  final Sex? sex;

  @override
  void paint(Canvas canvas, Size size) {
    final figure = sex == Sex.male ? _Silhouette.man : _Silhouette.woman;
    // Ancho 92: de mano a mano.
    final k = math.min(size.height / 226, (size.width - 16) / 92);
    final origin = Offset(size.width / 2, (size.height - 218 * k) / 2);
    Offset at(Offset o) => origin + o * k;

    final fill = Color.lerp(scheme.surfaceContainerHighest, scheme.primary, 0.08)!;
    final hair = Color.lerp(fill, scheme.onSurface, 0.45)!;
    final edge = Paint()
      ..color = scheme.outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeJoin = StrokeJoin.round;
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(k);
    void shape(Path p, Color c) {
      canvas.drawPath(p, edge);
      canvas.drawPath(p, Paint()..color = c);
    }

    if (figure.hairBack case final p?) canvas.drawPath(p, Paint()..color = hair);
    shape(figure.body, fill);
    if (figure.ears) {
      for (final x in const [-9.6, 9.6]) {
        shape(Path()..addOval(Rect.fromCenter(center: Offset(x, 16.5), width: 3.4, height: 6)), fill);
      }
    }
    shape(figure.head, fill);
    canvas.drawPath(figure.hair, Paint()..color = hair);
    canvas.restore();

    for (final (sites, left) in [(BodyMap._left, true), (BodyMap._right, false)]) {
      for (final (i, s) in sites.indexed) {
        final on = s == selected;
        final (a, b) = figure.tape(s);
        canvas.drawLine(
            Offset(left ? 0 : size.width, size.height * (i + 0.5) / sites.length),
            at(left ? a : b),
            Paint()
              ..color = on ? scheme.primary : scheme.outlineVariant
              ..strokeWidth = on ? 2 : 1);
      }
    }
    // La elegida va de última, encima de las demás.
    for (final s in [...BodySite.values.where((s) => s != selected), selected]) {
      final (a, b) = figure.tape(s);
      final (p, q) = (at(a), at(b));
      // Un poco curva, como una cinta que rodea el cuerpo.
      final mid = Offset((p.dx + q.dx) / 2, (p.dy + q.dy) / 2 + (q.dx - p.dx) * 0.13);
      final tape = Path()
        ..moveTo(p.dx, p.dy)
        ..quadraticBezierTo(mid.dx, mid.dy, q.dx, q.dy);
      Paint line(Color c, double w) => Paint()
        ..color = c
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..strokeCap = StrokeCap.round;
      if (s != selected) {
        canvas.drawPath(
            tape,
            line(measured.contains(s) ? scheme.primary.withValues(alpha: 0.6) : scheme.outline.withValues(alpha: 0.5),
                4));
        continue;
      }
      const dark = Color(0xFF6B4E00);
      canvas.drawPath(tape, line(dark, 9));
      canvas.drawPath(tape, line(const Color(0xFFFFD166), 6.6));
      for (final m in tape.computeMetrics()) {
        for (var d = 2.0; d < m.length; d += 4) {
          final t = m.getTangentForOffset(d)!;
          final n = Offset(-t.vector.dy, t.vector.dx);
          canvas.drawLine(t.position - n * 1.8, t.position + n * 1.8, Paint()..color = dark);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_BodyMapPainter old) =>
      old.selected != selected ||
      old.scheme != scheme ||
      old.sex != sex ||
      old.measured.length != measured.length;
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

/// Curva suave que pasa por los puntos (Catmull-Rom), cerrada.
Path _smooth(List<(double, double)> p) {
  final n = p.length;
  final path = Path()..moveTo(p[0].$1, p[0].$2);
  for (var i = 0; i < n; i++) {
    final (a, b, c, d) = (p[(i - 1 + n) % n], p[i], p[(i + 1) % n], p[(i + 2) % n]);
    path.cubicTo(b.$1 + (c.$1 - a.$1) / 6, b.$2 + (c.$2 - a.$2) / 6, c.$1 - (d.$1 - b.$1) / 6,
        c.$2 - (d.$2 - b.$2) / 6, c.$1, c.$2);
  }
  return path..close();
}

/// [half] es la mitad derecha, de arriba abajo, con el eje del cuerpo en x=0.
Path _mirrored(List<(double, double)> half) => _smooth([
      ...half,
      for (final (x, y) in half.reversed)
        if (x > 0) (-x, y),
    ]);

/// Silueta de frente y dónde va cada cinta. El eje del cuerpo está en x=0 y
/// los pies en y=219.
class _Silhouette {
  _Silhouette({
    required List<(double, double)> trunk,
    required List<(double, double)> arm,
    required List<(double, double)> face,
    required this.hair,
    required this.tapes,
    this.hairBack,
    this.ears = false,
  })  : body = Path.combine(
            PathOperation.union,
            _mirrored(trunk),
            Path.combine(PathOperation.union, _smooth(arm), _smooth([for (final (x, y) in arm) (-x, y)]))),
        head = _mirrored(face);

  /// Cuerpo con brazos, cara y pelo (el de atrás se dibuja primero).
  final Path body, head, hair;
  final Path? hairBack;
  final bool ears;

  /// Extremos de cada cinta; los del lado derecho de la persona (izquierda
  /// del dibujo) son los del izquierdo en espejo.
  final Map<BodySite, (Offset, Offset)> tapes;

  (Offset, Offset) tape(BodySite s) {
    if (tapes[s] case final t?) return t;
    final (a, b) = tapes[otherSide(s)!]!;
    return (Offset(-b.dx, b.dy), Offset(-a.dx, a.dy));
  }

  static final woman = _Silhouette(
    trunk: const [
      (0, 25), (4.6, 27), (5, 36), (12, 41), (20, 45), (20.5, 56), (18.5, 68), (14.8, 84), (17, 97), //
      (21.5, 111), (22, 124), (19.5, 142), (15.5, 160), (15.8, 172), (16.2, 182), (13, 198), (10, 209),
      (13, 216), (11, 219), (5, 218), (4.6, 208), (4, 196), (4.6, 182), (4, 168), (3.2, 152), (1.6, 134), (0, 125),
    ],
    arm: const [
      (15, 46), (21.5, 47), (25.8, 55), (27.5, 68), (29.5, 84), (32.5, 98), (35, 112), (38, 121), //
      (37.5, 131), (34.5, 134), (32, 127), (31, 115), (27, 100), (23.5, 86), (21, 70), (18, 56),
    ],
    face: const [(0, 3), (6, 5), (8.6, 11), (8.3, 18), (5.8, 24.5), (2.4, 28.4), (0, 29)],
    // Pelo a la altura de los hombros, con raya al lado.
    hairBack: _mirrored(const [
      (0, 0), (6.5, 1.2), (10.4, 6.5), (11.2, 15), (11.4, 25), (12.4, 34), (10.5, 38.5), (6, 37), (0, 35), //
    ]),
    hair: Path()
      ..moveTo(-9.4, 17)
      ..cubicTo(-11.4, 5, -6.5, -0.2, 0, -0.2)
      ..cubicTo(6.5, -0.2, 11.4, 5, 9.4, 17)
      ..cubicTo(8.6, 11.5, 3, 9.5, -2.6, 4.6)
      ..cubicTo(-4, 9, -8, 11.5, -9.4, 17)
      ..close(),
    tapes: const {
      BodySite.neck: (Offset(-4.9, 33), Offset(4.9, 33)),
      BodySite.chest: (Offset(-19.4, 61), Offset(19.4, 61)),
      BodySite.waist: (Offset(-14.8, 84), Offset(14.8, 84)),
      BodySite.hip: (Offset(-21.9, 114), Offset(21.9, 114)),
      BodySite.armLeft: (Offset(20.9, 69), Offset(27.6, 68)),
      BodySite.thighLeft: (Offset(2.2, 140), Offset(19.9, 140)),
      BodySite.calfLeft: (Offset(4.6, 180), Offset(16.2, 180)),
    },
  );

  static final man = _Silhouette(
    trunk: const [
      (0, 25), (6.4, 27), (6.8, 36), (15, 40), (26, 45), (26, 58), (23.5, 72), (19.5, 88), (19, 100), //
      (20.5, 112), (21, 124), (20, 142), (16.5, 160), (17, 172), (17.6, 182), (14, 198), (11, 209),
      (14.5, 216), (12, 219), (5, 218), (4.8, 208), (4.2, 196), (4.8, 182), (4.4, 168), (3.4, 152), (1.6, 136), (0, 127),
    ],
    arm: const [
      (21, 45), (27.5, 46), (33, 55), (35.5, 68), (37, 84), (40, 98), (42, 112), (44.5, 121), //
      (44, 132), (40.5, 135), (37.5, 128), (36.5, 115), (31.5, 100), (28.5, 86), (26, 71), (22, 56),
    ],
    face: const [(0, 2), (7, 4), (9.4, 11), (9.1, 19), (7.4, 25), (3.6, 29.4), (0, 30)],
    ears: true,
    hair: Path()
      ..moveTo(-9.7, 14.5)
      ..cubicTo(-12, 3.5, -7, -1.2, 0.5, -1.2)
      ..cubicTo(8, -1.2, 12, 4, 9.7, 14.5)
      ..cubicTo(9.3, 11, 8.6, 9, 7, 7.2)
      ..cubicTo(2, 8.6, -4, 7.8, -6.4, 6)
      ..cubicTo(-8.4, 8.4, -9.3, 11, -9.7, 14.5)
      ..close(),
    tapes: const {
      BodySite.neck: (Offset(-6.7, 34), Offset(6.7, 34)),
      BodySite.chest: (Offset(-25.6, 60), Offset(25.6, 60)),
      BodySite.waist: (Offset(-19.3, 90), Offset(19.3, 90)),
      BodySite.hip: (Offset(-20.8, 114), Offset(20.8, 114)),
      BodySite.armLeft: (Offset(25.9, 69), Offset(35.6, 68)),
      BodySite.thighLeft: (Offset(2.2, 140), Offset(20.1, 140)),
      BodySite.calfLeft: (Offset(4.8, 180), Offset(17.6, 180)),
    },
  );
}
