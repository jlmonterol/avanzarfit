import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

/// Silueta del cuerpo de frente y de espalda con un grupo muscular del
/// catálogo base resaltado. Dibujo propio y vectorial: se ve igual en todas
/// las plataformas. Para grupos propios (sin clave) muestra un ícono.
class MuscleFigure extends StatelessWidget {
  const MuscleFigure({
    super.key,
    required this.groupKey,
    this.height = 56,
    this.body,
    this.outline,
    this.active,
  });

  /// `builtinKey` del grupo muscular (chest, lats…), o null.
  final String? groupKey;
  final double height;

  /// Colores fijos (p. ej. en el informe, que no sigue el tema); si faltan,
  /// los del tema.
  final Color? body, outline, active;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final key = groupKey;
    if (key == null || !_known.contains(key)) {
      return SizedBox(
        width: height,
        height: height,
        child: Icon(Icons.fitness_center, size: height * 0.5, color: outline ?? scheme.onSurfaceVariant),
      );
    }
    return ExcludeSemantics(
      child: SizedBox(
        // Dos vistas de proporción 100×220 una al lado de la otra.
        width: height * 200 / 220,
        height: height,
        child: CustomPaint(
          painter: _FigurePainter(
            highlight: key,
            body: body ?? scheme.surfaceContainerHighest,
            outline: outline ?? scheme.outlineVariant,
            muscle: (outline ?? scheme.outlineVariant).withValues(alpha: 0.6),
            active: active ?? scheme.primary,
          ),
        ),
      ),
    );
  }
}

const _known = {
  'chest', 'lats', 'upper_back', 'lower_back', 'shoulders', 'biceps', 'triceps', 'forearms', //
  'abs', 'obliques', 'quads', 'hamstrings', 'glutes', 'adductors', 'abductors', 'calves', 'full_body',
};

/// Región de un músculo: forma en coordenadas de una vista (100×220) que se
/// dibuja también en espejo.
class _Region {
  const _Region(this.group, this.shape, {this.mirror = true});
  final String group;
  final Path Function() shape;
  final bool mirror;
}

Path _oval(double cx, double cy, double rx, double ry) =>
    Path()..addOval(Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2));

Path _box(double l, double t, double r, double b, double radius) =>
    Path()..addRRect(RRect.fromLTRBR(l, t, r, b, Radius.circular(radius)));

final _front = <_Region>[
  _Region('shoulders', () => _oval(27, 45, 8, 7)),
  _Region('chest', () => _box(33, 44, 49.2, 63, 7)),
  _Region('biceps', () => _oval(21.5, 64, 4.8, 13)),
  _Region('forearms', () => _oval(18, 105, 4.6, 15)),
  _Region('abs', () => _box(42.5, 67, 57.5, 106, 5), mirror: false),
  _Region('obliques', () => _box(34.5, 69, 41.2, 104, 4)),
  _Region('abductors', () => _oval(35, 128, 3.2, 8)),
  _Region('quads', () => _oval(42.3, 150, 6.6, 21)),
  _Region('adductors', () => _oval(48, 140, 2.4, 11)),
  _Region('calves', () => _oval(41.5, 192, 4, 13)),
];

final _back = <_Region>[
  _Region('upper_back', () => _box(38, 36, 62, 58, 9), mirror: false),
  _Region('shoulders', () => _oval(27, 45, 8, 7)),
  _Region('lats', () => _oval(39, 74, 7, 17)),
  _Region('lower_back', () => _box(42.5, 91, 57.5, 108, 5), mirror: false),
  _Region('triceps', () => _oval(21.5, 64, 4.8, 13)),
  _Region('forearms', () => _oval(18, 105, 4.6, 15)),
  _Region('abductors', () => _oval(35, 116, 3.4, 7)),
  _Region('glutes', () => _oval(42.5, 123, 8, 9)),
  _Region('hamstrings', () => _oval(42.3, 154, 6.2, 18)),
  _Region('calves', () => _oval(42, 190, 5, 13)),
];

/// Silueta de una vista (100×220).
Path bodySilhouette() {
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

class _FigurePainter extends CustomPainter {
  _FigurePainter({
    required this.highlight,
    required this.body,
    required this.outline,
    required this.muscle,
    required this.active,
  });

  final String highlight;
  final Color body;
  final Color outline;
  final Color muscle;
  final Color active;

  static final _bodyPath = bodySilhouette();

  /// Reflejo horizontal sobre el eje central de la vista (x → 100 − x).
  static final _mirror = Float64List.fromList([-1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 100, 0, 0, 1]);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.height / 220;
    for (final (index, regions) in [_front, _back].indexed) {
      canvas.save();
      canvas.translate(index * 100 * scale, 0);
      canvas.scale(scale);
      canvas.drawPath(_bodyPath, Paint()..color = body);
      canvas.drawPath(
        _bodyPath,
        Paint()
          ..color = outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      for (final r in regions) {
        final on = highlight == 'full_body' || r.group == highlight;
        final paint = Paint()..color = on ? active : muscle;
        final shape = r.shape();
        canvas.drawPath(shape, paint);
        if (r.mirror) canvas.drawPath(shape.transform(_mirror), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_FigurePainter old) =>
      old.highlight != highlight || old.body != body || old.active != active || old.muscle != muscle;
}
