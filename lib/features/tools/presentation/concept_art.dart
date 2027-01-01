import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../welcome/welcome_art.dart' show parseArtPath;
import '../domain/concepts.dart';

/// Tarjeta con el dibujo de un concepto, en el idioma y con los colores de la
/// app.
class ConceptArtCard extends StatefulWidget {
  const ConceptArtCard({super.key, required this.art});
  final ConceptArtId art;

  @override
  State<ConceptArtCard> createState() => _ConceptArtCardState();
}

class _ConceptArtCardState extends State<ConceptArtCard> {
  static final _cache = <String, ArtDrawing>{};
  String? _asset;
  ArtDrawing? _drawing;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  @override
  void didUpdateWidget(ConceptArtCard old) {
    super.didUpdateWidget(old);
    _load();
  }

  Future<void> _load() async {
    final lang = Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'es';
    final asset = 'assets/concepts/$lang/${widget.art.file}.svg';
    if (asset == _asset) return;
    _asset = asset;
    _drawing = _cache[asset];
    if (_drawing != null) return;
    final drawing = ArtDrawing.parse(await DefaultAssetBundle.of(context).loadString(asset));
    _cache[asset] = drawing;
    if (mounted && _asset == asset) setState(() => _drawing = drawing);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final colors = artColors(cs);
    final drawing = _drawing;
    return Card(
      key: Key('concept.art.${widget.art.name}'),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: colors['bg'],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: AspectRatio(
            aspectRatio: ArtDrawing.width / ArtDrawing.height,
            child: drawing == null
                ? null
                : Semantics(
                    image: true,
                    label: drawing.label,
                    child: CustomPaint(
                      painter: _ArtPainter(drawing, colors, DefaultTextStyle.of(context).style.fontFamily),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Colores del dibujo que siguen el tema de la app; los demás son fijos.
Map<String, Color> artColors(ColorScheme cs) {
  final dark = cs.brightness == Brightness.dark;
  final bg = dark ? cs.surfaceContainerHigh : cs.surfaceContainerLow;
  return {
    'bg': bg,
    'ink': cs.onSurface,
    'soft': cs.onSurfaceVariant,
    'blob': Color.lerp(bg, cs.primaryContainer, dark ? 0.6 : 0.65)!,
    'floor': Color.lerp(bg, dark ? Colors.black : cs.primary, dark ? 0.45 : 0.3)!,
    'line': cs.outlineVariant,
    'acc': cs.primary,
    'onacc': cs.onPrimary,
    'ok': dark ? const Color(0xFF7BD88F) : const Color(0xFF1F7A3A),
  };
}

/// Un SVG sencillo ya leído. Entiende solo lo que usan los dibujos de los
/// conceptos: g, polyline, path, circle, ellipse, rect y text.
class ArtDrawing {
  ArtDrawing._(this.label, this._nodes);
  static const width = 360.0, height = 230.0;

  final String label;
  final List<_Node> _nodes;

  factory ArtDrawing.parse(String svg) {
    final root = <_Node>[];
    final open = [root];
    var label = '';
    for (final m in RegExp(r'<(/?)(\w+)([^>]*?)(/?)>([^<]*)').allMatches(svg)) {
      final name = m[2]!;
      if (m[1]!.isNotEmpty) {
        if (name == 'g') open.removeLast();
        continue;
      }
      final attrs = {for (final a in RegExp(r'([\w-]+)="([^"]*)"').allMatches(m[3]!)) a[1]!: a[2]!};
      if (name == 'svg') {
        label = attrs['aria-label'] ?? '';
        continue;
      }
      final node = _Node(name, attrs, _unescape(m[5]!));
      open.last.add(node);
      if (name == 'g') open.add(node.children);
    }
    return ArtDrawing._(label, root);
  }

  static String _unescape(String s) =>
      s.replaceAll('&lt;', '<').replaceAll('&gt;', '>').replaceAll('&quot;', '"').replaceAll('&amp;', '&');
}

class _Node {
  _Node(this.name, this.attrs, this.text);
  final String name, text;
  final Map<String, String> attrs;
  final children = <_Node>[];

  double n(String key, [double or = 0]) => double.tryParse(attrs[key] ?? '') ?? or;

  static List<double> numbers(String s) =>
      [for (final m in RegExp(r'-?\d+(?:\.\d+)?').allMatches(s)) double.parse(m[0]!)];

  /// Contorno de la figura; null si no es una figura.
  late final Path? path = switch (name) {
    'path' => parseArtPath(attrs['d']!),
    'polyline' => () {
        final p = numbers(attrs['points']!);
        return Path()
          ..addPolygon([for (var i = 0; i + 1 < p.length; i += 2) Offset(p[i], p[i + 1])], false);
      }(),
    'circle' => Path()..addOval(Rect.fromCircle(center: Offset(n('cx'), n('cy')), radius: n('r'))),
    'ellipse' => Path()
      ..addOval(Rect.fromCenter(center: Offset(n('cx'), n('cy')), width: 2 * n('rx'), height: 2 * n('ry'))),
    'rect' => Path()
      ..addRRect(RRect.fromRectAndRadius(
          Rect.fromLTWH(n('x'), n('y'), n('width'), n('height')), Radius.circular(n('rx')))),
    _ => null,
  };

  /// [path] en trazos, si es una línea punteada.
  late final Path? outline = () {
    final dash = attrs['stroke-dasharray'];
    if (dash == null || path == null) return path;
    final steps = numbers(dash);
    final out = Path();
    for (final metric in path!.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += steps[0] + steps[1]) {
        out.addPath(metric.extractPath(at, at + steps[0]), Offset.zero);
      }
    }
    return out;
  }();
}

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.drawing, this.colors, this.fontFamily);
  final ArtDrawing drawing;
  final Map<String, Color> colors;
  final String? fontFamily;

  /// `#rgb`, `#rgba`, `#rrggbb`, `#rrggbbaa` o `var(--nombre)`.
  Color? _color(String? s) {
    if (s == null || s == 'none') return null;
    if (s.startsWith('var(--')) return colors[s.substring(6, s.length - 1)]!;
    var hex = s.substring(1);
    if (hex.length < 6) hex = hex.split('').map((c) => '$c$c').join();
    if (hex.length == 6) hex += 'ff';
    final v = int.parse(hex, radix: 16);
    return Color((v >> 8) | (v & 0xFF) << 24);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / ArtDrawing.width);
    _draw(canvas, drawing._nodes);
    canvas.restore();
  }

  void _draw(Canvas canvas, List<_Node> nodes) {
    for (final node in nodes) {
      final transform = node.attrs['transform'];
      if (transform != null) {
        canvas.save();
        for (final m in RegExp(r'(\w+)\(([^)]*)\)').allMatches(transform)) {
          final v = _Node.numbers(m[2]!);
          switch (m[1]) {
            case 'translate':
              canvas.translate(v[0], v[1]);
            case 'scale':
              canvas.scale(v[0], v.length > 1 ? v[1] : v[0]);
            case 'rotate':
              if (v.length > 1) canvas.translate(v[1], v[2]);
              canvas.rotate(v[0] * math.pi / 180);
              if (v.length > 1) canvas.translate(-v[1], -v[2]);
          }
        }
      }
      final opacity = node.n('opacity', 1);
      if (node.name == 'g') {
        _draw(canvas, node.children);
      } else if (node.name == 'text') {
        _text(canvas, node);
      } else if (node.path case final path?) {
        Color faded(Color c) => opacity == 1 ? c : c.withValues(alpha: c.a * opacity);
        if (_color(node.attrs['fill']) case final fill?) {
          canvas.drawPath(path, Paint()..color = faded(fill));
        }
        final width = node.n('stroke-width');
        if (_color(node.attrs['stroke']) case final stroke? when width > 0 || !node.attrs.containsKey('stroke-width')) {
          canvas.drawPath(
            node.outline!,
            Paint()
              ..color = faded(stroke)
              ..style = PaintingStyle.stroke
              ..strokeWidth = width > 0 ? width : 1
              ..strokeCap = node.attrs['stroke-linecap'] == 'round' ? StrokeCap.round : StrokeCap.butt
              ..strokeJoin = node.attrs['stroke-linejoin'] == 'round' ? StrokeJoin.round : StrokeJoin.miter,
          );
        }
      }
      if (transform != null) canvas.restore();
    }
  }

  void _text(Canvas canvas, _Node node) {
    final tp = TextPainter(
      text: TextSpan(
        text: node.text,
        style: TextStyle(
          fontFamily: fontFamily,
          fontSize: node.n('font-size'),
          color: _color(node.attrs['fill']),
          fontWeight: node.attrs['font-weight'] == '700' ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final left = switch (node.attrs['text-anchor']) { 'middle' => tp.width / 2, 'end' => tp.width, _ => 0.0 };
    tp.paint(
        canvas, Offset(node.n('x') - left, node.n('y') - tp.computeDistanceToActualBaseline(TextBaseline.alphabetic)));
    tp.dispose();
  }

  @override
  bool shouldRepaint(_ArtPainter old) =>
      old.drawing != drawing || old.colors['bg'] != colors['bg'] || old.colors['acc'] != colors['acc'];
}
