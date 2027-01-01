import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import 'muscle_figure_data.dart';

/// Verde y azul del logo: músculo principal y músculos que también trabajan.
({Color main, Color also}) muscleColors(Brightness b) => b == Brightness.dark
    ? (main: const Color(0xFF22D884), also: const Color(0xFF2AA5DE))
    : (main: const Color(0xFF1FAE6B), also: const Color(0xFF35B6EA));

/// Figura del cuerpo de frente y de espalda (y de lado, si se pide) con los
/// músculos que se trabajan resaltados. Para grupos propios (sin clave)
/// muestra un ícono.
class MuscleFigure extends StatelessWidget {
  const MuscleFigure({
    super.key,
    required this.groupKey,
    this.also = const [],
    this.height = 56,
    this.side = false,
    this.body,
    this.outline,
    this.active,
    this.activeAlso,
  });

  /// `builtinKey` del grupo muscular principal (chest, lats…), o null.
  final String? groupKey;

  /// Claves de los otros grupos que trabaja.
  final Iterable<String> also;
  final double height;

  /// Agrega la vista de lado.
  final bool side;

  /// Colores fijos (p. ej. en el informe, que no sigue el tema); si faltan,
  /// los del tema.
  final Color? body, outline, active, activeAlso;

  static const _gap = 0.02;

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
    final views = [_front, _back, if (side) _side];
    final colors = muscleColors(scheme.brightness);
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(
          height * (views.fold(0.0, (w, v) => w + v.data.w / v.data.h) + _gap * (views.length - 1)),
          height,
        ),
        painter: _FigurePainter(
          views: views,
          main: key,
          also: {...also},
          body: body ?? scheme.surfaceContainerHighest,
          // En pequeño las líneas ocupan mucho: más suaves, para que resalte
          // el músculo.
          outline: outline ?? (height < 80 ? scheme.outlineVariant : scheme.outline),
          active: active ?? colors.main,
          activeAlso: activeAlso ?? colors.also,
        ),
      ),
    );
  }
}

/// Figura grande con las tres vistas y, debajo, qué trabaja un ejercicio.
class MuscleSummary extends StatelessWidget {
  const MuscleSummary({super.key, required this.groups, required this.nameOf, this.height = 210});

  /// Claves de los grupos; el primero es el principal.
  final List<String> groups;
  final String Function(String key) nameOf;
  final double height;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = muscleColors(Theme.of(context).brightness);
    final names = [for (final g in groups) nameOf(g).toLowerCase()];
    Widget line(Key key, Color color, String s, TextStyle? style) => Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
              ),
              const SizedBox(width: 8),
              Flexible(child: Text(s, key: key, style: style)),
            ],
          ),
        );
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: MuscleFigure(groupKey: groups.first, also: groups.skip(1), height: height, side: true),
        ),
        const SizedBox(height: 6),
        line(const Key('muscles.main'), colors.main, l.techniqueMain(names.first), text.bodyLarge),
        if (names.length > 1)
          line(const Key('muscles.also'), colors.also, l.techniqueAlso(names.skip(1).join(', ')), text.bodyMedium),
      ],
    );
  }
}

const _known = {
  'chest', 'lats', 'upper_back', 'lower_back', 'shoulders', 'biceps', 'triceps', 'forearms', //
  'abs', 'obliques', 'quads', 'hamstrings', 'glutes', 'adductors', 'abductors', 'calves', 'full_body',
};

final _front = _View(figureFront), _back = _View(figureBack), _side = _View(figureSide);

/// Una vista con sus trazos ya convertidos; se hace una sola vez.
class _View {
  _View(this.data);
  final FigureData data;
  late final Path body = parseFigurePath(data.body);
  late final Path lines = parseFigurePath(data.lines);
  late final Path joints = parseFigurePath(data.joints);
  late final Map<String, Path> muscles = data.muscles.map((k, d) => MapEntry(k, parseFigurePath(d)));
}

final _token = RegExp(r'[MLCZ]|-?\d*\.?\d+');

/// Convierte los trazos de las figuras, que solo usan M, L, C y Z absolutos.
Path parseFigurePath(String d) {
  final path = Path();
  var command = '';
  final n = <double>[];
  for (final m in _token.allMatches(d)) {
    final t = m[0]!;
    switch (t) {
      case 'Z':
        path.close();
      case 'M' || 'L' || 'C':
        command = t;
      default:
        n.add(double.parse(t));
        if (n.length < (command == 'C' ? 6 : 2)) continue;
        switch (command) {
          case 'M':
            path.moveTo(n[0], n[1]);
            // Más puntos después de un M son líneas.
            command = 'L';
          case 'L':
            path.lineTo(n[0], n[1]);
          case 'C':
            path.cubicTo(n[0], n[1], n[2], n[3], n[4], n[5]);
        }
        n.clear();
    }
  }
  return path;
}

class _FigurePainter extends CustomPainter {
  _FigurePainter({
    required this.views,
    required this.main,
    required this.also,
    required this.body,
    required this.outline,
    required this.active,
    required this.activeAlso,
  });

  final List<_View> views;
  final String main;
  final Set<String> also;
  final Color body, outline, active, activeAlso;

  @override
  void paint(Canvas canvas, Size size) {
    var x = 0.0;
    for (final v in views) {
      final scale = size.height / v.data.h;
      canvas.save();
      canvas.translate(x, 0);
      canvas.scale(scale);
      canvas.drawPath(v.body, Paint()..color = body);
      for (final MapEntry(:key, value: path) in v.muscles.entries) {
        if (key == main || main == 'full_body') {
          canvas.drawPath(path, Paint()..color = active);
        } else if (also.contains(key) || also.contains('full_body')) {
          canvas.drawPath(path, Paint()..color = activeAlso);
        }
      }
      canvas.drawPath(v.joints, Paint()..color = outline);
      canvas.drawPath(
        v.lines,
        Paint()
          ..color = outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 26.4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.restore();
      x += v.data.w * scale + MuscleFigure._gap * size.height;
    }
  }

  @override
  bool shouldRepaint(_FigurePainter old) =>
      old.main != main ||
      !(old.also.length == also.length && old.also.containsAll(also)) ||
      old.views.length != views.length ||
      old.body != body ||
      old.outline != outline ||
      old.active != active ||
      old.activeAlso != activeAlso;
}
