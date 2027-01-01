import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Punto de la gráfica.
class ChartPoint {
  const ChartPoint(this.date, this.value, {this.series = 0});
  final DateTime date;
  final double value;

  /// Serie a la que pertenece (ej. el ciclo): cada serie va en su color y
  /// la línea no une puntos de series distintas.
  final int series;
}

/// Gráfica de líneas simple en el tiempo. Al tocar o pasar el puntero se
/// muestra el valor del punto más cercano.
class LineChart extends StatefulWidget {
  const LineChart({
    super.key,
    required this.points,
    required this.formatValue,
    this.height = 220,
    this.invertY = false,
    this.seriesColors,
  });

  final List<ChartPoint> points;
  final String Function(double) formatValue;
  final double height;

  /// Para el ritmo: menos es mejor, así que lo bajo queda arriba.
  final bool invertY;

  /// Colores de las series; sin ellos todo va en el color principal.
  final List<Color>? seriesColors;

  @override
  State<LineChart> createState() => _LineChartState();
}

class _LineChartState extends State<LineChart> {
  int? _selected;

  static const _left = 52.0, _right = 12.0, _top = 28.0, _bottom = 24.0;

  int? _nearest(Offset pos, Size size) {
    final pts = widget.points;
    if (pts.isEmpty) return null;
    final xs = _xPositions(size);
    var best = 0;
    for (var i = 1; i < xs.length; i++) {
      if ((xs[i] - pos.dx).abs() < (xs[best] - pos.dx).abs()) best = i;
    }
    return best;
  }

  List<double> _xPositions(Size size) {
    final pts = widget.points;
    final w = size.width - _left - _right;
    if (pts.length == 1) return [_left + w / 2];
    final t0 = pts.first.date.millisecondsSinceEpoch.toDouble();
    final t1 = pts.last.date.millisecondsSinceEpoch.toDouble();
    final span = math.max(1.0, t1 - t0);
    return [for (final p in pts) _left + (p.date.millisecondsSinceEpoch - t0) / span * w];
  }

  @override
  void didUpdateWidget(LineChart old) {
    super.didUpdateWidget(old);
    if (_selected != null && _selected! >= widget.points.length) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ml = MaterialLocalizations.of(context);
    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(builder: (context, constraints) {
        final size = Size(constraints.maxWidth, widget.height);
        void select(Offset p) => setState(() => _selected = _nearest(p, size));
        return MouseRegion(
          onHover: (e) => select(e.localPosition),
          onExit: (_) => setState(() => _selected = null),
          child: GestureDetector(
            onTapDown: (d) => select(d.localPosition),
            onHorizontalDragUpdate: (d) => select(d.localPosition),
            child: CustomPaint(
              size: size,
              painter: _ChartPainter(
                points: widget.points,
                xs: _xPositions(size),
                selected: _selected,
                invertY: widget.invertY,
                formatValue: widget.formatValue,
                formatDate: (d) => ml.formatShortDate(d.toLocal()),
                line: theme.colorScheme.primary,
                seriesColors: widget.seriesColors,
                grid: theme.colorScheme.outlineVariant,
                text: theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onSurfaceVariant),
                tooltipBg: theme.colorScheme.inverseSurface,
                tooltipText: theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onInverseSurface),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.points,
    required this.xs,
    required this.selected,
    required this.invertY,
    required this.formatValue,
    required this.formatDate,
    required this.line,
    this.seriesColors,
    required this.grid,
    required this.text,
    required this.tooltipBg,
    required this.tooltipText,
  });

  final List<ChartPoint> points;
  final List<double> xs;
  final int? selected;
  final bool invertY;
  final String Function(double) formatValue;
  final String Function(DateTime) formatDate;
  final Color line, grid, tooltipBg;
  final List<Color>? seriesColors;

  Color _colorOf(int series) {
    final c = seriesColors;
    return c == null || c.isEmpty ? line : c[series % c.length];
  }
  final TextStyle text, tooltipText;

  void _text(Canvas c, String s, Offset at, TextStyle style, {TextAlign align = TextAlign.left}) {
    final tp = TextPainter(text: TextSpan(text: s, style: style), textDirection: TextDirection.ltr)
      ..layout();
    final dx = switch (align) {
      TextAlign.right => at.dx - tp.width,
      TextAlign.center => at.dx - tp.width / 2,
      _ => at.dx,
    };
    tp.paint(c, Offset(dx, at.dy - tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    const left = _LineChartState._left, right = _LineChartState._right;
    const top = _LineChartState._top, bottom = _LineChartState._bottom;
    final h = size.height - top - bottom;
    if (points.isEmpty) return;

    var minV = points.map((p) => p.value).reduce(math.min);
    var maxV = points.map((p) => p.value).reduce(math.max);
    if (maxV - minV < 1e-9) {
      final pad = maxV == 0 ? 1.0 : maxV.abs() * 0.1;
      minV -= pad;
      maxV += pad;
    } else {
      final pad = (maxV - minV) * 0.1;
      minV -= pad;
      maxV += pad;
    }
    double y(double v) {
      final t = (v - minV) / (maxV - minV);
      return top + (invertY ? t : 1 - t) * h;
    }

    // Rejilla y etiquetas del eje Y.
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final v = minV + (maxV - minV) * i / 3;
      final yy = y(v);
      canvas.drawLine(Offset(left, yy), Offset(size.width - right, yy), gridPaint);
      _text(canvas, formatValue(v), Offset(left - 6, yy), text, align: TextAlign.right);
    }

    // Fechas extremas en el eje X.
    _text(canvas, formatDate(points.first.date), Offset(xs.first, size.height - bottom / 2), text,
        align: points.length == 1 ? TextAlign.center : TextAlign.left);
    if (points.length > 1) {
      _text(canvas, formatDate(points.last.date), Offset(xs.last, size.height - bottom / 2), text,
          align: TextAlign.right);
    }

    // Línea y puntos; la línea solo une puntos de la misma serie.
    for (var i = 1; i < points.length; i++) {
      if (points[i].series != points[i - 1].series) continue;
      canvas.drawLine(
        Offset(xs[i - 1], y(points[i - 1].value)),
        Offset(xs[i], y(points[i].value)),
        Paint()
          ..color = _colorOf(points[i].series)
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
    }
    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(Offset(xs[i], y(points[i].value)), i == selected ? 6 : 3.5,
          Paint()..color = _colorOf(points[i].series));
    }

    // Valor del punto elegido.
    if (selected != null) {
      final p = points[selected!];
      final label = '${formatValue(p.value)} · ${formatDate(p.date)}';
      final tp = TextPainter(text: TextSpan(text: label, style: tooltipText), textDirection: TextDirection.ltr)
        ..layout();
      final x = (xs[selected!] - tp.width / 2 - 8).clamp(0.0, size.width - tp.width - 16);
      final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 2, tp.width + 16, tp.height + 8), const Radius.circular(6));
      canvas.drawRRect(rect, Paint()..color = tooltipBg);
      tp.paint(canvas, Offset(x + 8, 6));
      canvas.drawLine(Offset(xs[selected!], top), Offset(xs[selected!], size.height - bottom),
          gridPaint..color = line.withValues(alpha: 0.4));
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.points != points || old.selected != selected || old.xs.length != xs.length || old.line != line;
}
