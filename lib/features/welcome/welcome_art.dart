import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../data/db/enums.dart';

/// Colores de la guía: azul del logo en modo oscuro, claro de la app en modo
/// claro.
class WelcomePalette {
  const WelcomePalette._({
    required this.background,
    required this.ink,
    required this.soft,
    required this.blob,
    required this.accent,
    required this.onAccent,
    required this.floor,
    required this.line,
    required this.area,
  });

  final Color background, ink, soft, blob, accent, onAccent, floor, line, area;

  static const dark = WelcomePalette._(
    background: Color(0xFF1C2939),
    ink: Color(0xFFFFFFFF),
    soft: Color(0xFFB9C4CF),
    blob: Color(0xFF2B3E55),
    accent: Color(0xFF7BD88F),
    onAccent: Color(0xFF12301C),
    floor: Color(0xFF152030),
    line: Color(0xFF48607C),
    area: Color(0x407BD88F),
  );
  static const light = WelcomePalette._(
    background: Color(0xFFF8FBF2),
    ink: Color(0xFF1A2B1E),
    soft: Color(0xFF52604F),
    blob: Color(0xFFD3EBCC),
    accent: Color(0xFF2F6D38),
    onAccent: Color(0xFFFFFFFF),
    floor: Color(0xFFB4D6AC),
    line: Color(0xFF8FB588),
    area: Color(0x302F6D38),
  );

  static WelcomePalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// Textos que van dentro de los dibujos.
typedef WelcomeArtText = ({
  String set,
  String before,
  String after,
  String last,
  String today,
  String record,
  List<String> measures,
});

enum WelcomeScene { log, improve, disciplines, progress }

const _green = Color(0xFF6FCE84);
const _coral = Color(0xFFFF8A65);
const _yellow = Color(0xFFFFD166);
const _blue = Color(0xFF5AA9E6);
const _white = Color(0xFFFFFFFF);
const _navy = Color(0xFF22344A);
const _steel = Color(0xFFC9D3DC);
const _gold = Color(0xFFE9B43C);
const _darkGreen = Color(0xFF12301C);
const _skin1 = Color(0xFFE8B08A);
const _skin2 = Color(0xFF9A6343);
const _hair1 = Color(0xFF3A2520);
const _hair2 = Color(0xFF1D1413);

/// Dibujo de una lámina, en un lienzo de 360 × 360. [progress] va de 0 a 1:
/// la animación de entrada; en 1 queda el dibujo terminado.
class WelcomeArt extends CustomPainter {
  WelcomeArt({required this.scene, required this.palette, required this.text, required this.progress, this.fontFamily})
      : super(repaint: progress);

  final WelcomeScene scene;
  final WelcomePalette palette;
  final WelcomeArtText text;
  final Animation<double> progress;
  final String? fontFamily;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.shortestSide / 360;
    canvas.save();
    canvas.translate((size.width - 360 * k) / 2, (size.height - 360 * k) / 2);
    canvas.scale(k);
    final p = _Pen(canvas, fontFamily);
    switch (scene) {
      case WelcomeScene.log:
        _log(p);
      case WelcomeScene.improve:
        _improve(p);
      case WelcomeScene.disciplines:
        _disciplines(p);
      case WelcomeScene.progress:
        _progress(p);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(WelcomeArt old) => old.scene != scene || old.palette != palette || old.text != text;

  /// Tramo [from]–[to] de la animación, de 0 a 1.
  double _at(double from, double to, [Curve curve = Curves.easeOutCubic]) =>
      curve.transform(((progress.value - from) / (to - from)).clamp(0.0, 1.0));

  void _blob(_Pen p) =>
      p.path('M38 170 C30 70 110 26 190 32 S338 90 330 190 260 330 170 326 46 270 38 170 Z', palette.blob);

  /// Lámina 1: la barra sube y la serie queda marcada.
  void _log(_Pen p) {
    _blob(p);
    p.oval(180, 322, 92, 7, palette.floor);
    final up = _at(0.05, 0.6, Curves.easeInOutCubic);
    _person(p, 180, 250, skin: _skin1, hair: _hair1, top: _green, shorts: _blue, bun: true, raise: up);
    final y = 250 + _handY(up);
    _bar(p, 180, y, 122, 36, _coral);
    final hand = _handX(up);
    p.circle(180 - hand, y, 8, _skin1);
    p.circle(180 + hand, y, 8, _skin1);
    p.scaled(271, 287, _at(0.6, 0.85, Curves.easeOutBack), () {
      p.rect(196, 262, 150, 50, 14, _white, border: const Color(0x22000000));
      p.write(text.set, 210, 283, 12, const Color(0xFF5B6B7A));
      p.write('${text.before} × 10', 210, 301, 15.5, const Color(0xFF1C2939), bold: true);
      p.circle(324, 287, 13, const Color(0xFF2F9E4F));
      p.line([318, 287, 323, 292, 331, 282], 3.4, _white);
    });
  }

  /// Lámina 2: la última vez y hoy, con más peso.
  void _improve(_Pen p) {
    _blob(p);
    p.rect(36, 286, 130, 52, 10, palette.line);
    p.write(text.before, 101, 318, 16, _white, bold: true, center: true);
    p.write(text.last, 101, 356, 13, palette.soft, center: true);
    p.faded(0.5, () => p.at(101, 232, 0.8, () => _holding(p, 20, _blue)));

    final rise = _at(0.1, 0.6, Curves.easeOutBack);
    final top = 338 - 102 * rise.clamp(0.0, 1.05);
    p.rect(188, top, 140, 338 - top, 10, _green);
    if (rise > 0.6) p.write(text.after, 258, top + 60, 22, _darkGreen, bold: true, center: true);
    p.write(text.today, 258, 356, 13, palette.soft, center: true);
    p.at(258, top - 63, 0.93, () => _holding(p, 30, _coral));

    final arrow = _at(0.55, 0.95);
    p.partial(Path()
      ..moveTo(62, 116)
      ..cubicTo(92, 66, 132, 44, 176, 38), arrow, 7, _green);
    if (arrow > 0.97) p.path('M170 24 L194 35 L173 51 Z', _green, border: 4);
  }

  void _holding(_Pen p, double plates, Color color) {
    _person(p, 0, 0, skin: _skin2, hair: _hair2, top: _yellow, shorts: _coral);
    _bar(p, 0, -28, 76, plates, color);
  }

  /// Lámina 3: cada disciplina con lo que mide.
  void _disciplines(_Pen p) {
    const spots = [(78.0, 64.0), (282.0, 64.0), (180.0, 173.0), (78.0, 281.0), (282.0, 281.0)];
    final draw = [_miniGym, _miniPullUp, _miniRun, _miniBike, _miniSwim];
    for (var i = 0; i < spots.length; i++) {
      final (x, y) = spots[i];
      p.scaled(x, y, _at(i * 0.13, i * 0.13 + 0.4, Curves.easeOutBack), () {
        p.at(x - 62.1, y - 62.1, 1.15, () {
          p.circle(54, 54, 54, palette.blob);
          p.clipCircle(54, 54, 54, () => draw[i](p));
          final w = p.measure(text.measures[i], 13, bold: true) + 24;
          p.rect(54 - w / 2, 96, w, 24, 12, palette.accent);
          p.write(text.measures[i], 54, 112.5, 13, palette.onAccent, bold: true, center: true);
        });
      });
    }
  }

  void _miniGym(_Pen p, {bool man = false}) => p.at(54, 71, 0.35, () {
        _person(p, 0, 0,
            skin: _skin1, hair: man ? _hair2 : _hair1, top: man ? _blue : _green, shorts: man ? _navy : _blue, bun: !man, raise: 1);
        _bar(p, 0, -148, 92, 30, _coral);
      });

  void _miniPullUp(_Pen p, {bool man = true}) {
    p.line([14, 22, 94, 22], 5, _steel);
    p.line([50, 72, 46, 86, 56, 96], 8, _skin2);
    p.line([60, 72, 64, 86, 54, 97], 8, _skin2);
    p.path('M41 47 Q54 42 67 47 L62 74 L46 74 Z', _yellow, border: 3);
    p.line([48, 73, 47, 82], 10, _coral);
    p.line([60, 73, 62, 82], 10, _coral);
    p.line([42, 49, 31, 38, 35, 22], 7, _skin2);
    p.line([66, 49, 77, 38, 73, 22], 7, _skin2);
    p.circle(54, 32, 8.5, _skin2);
    if (!man) p.circle(54, 20, 5, _hair2);
    p.path('M45 32 Q45 22 54 22 T63 32 Q56 27 45 32 Z', _hair2);
  }

  void _miniRun(_Pen p, {bool man = false}) {
    p.line([10, 40, 24, 40], 3, palette.soft);
    p.line([4, 52, 18, 52], 3, palette.soft);
    // Origen en el suelo, bajo la cadera.
    p.at(50, 93, 0.8, () {
      const far = Color(0xFFC98F69);
      p.line([9, -81, 22, -68, 34, -78], 7.5, far);
      p.line([0, -50, -6, -27, -23, -11], 10, far);
      p.line([0, -50, -4, -34], 13, const Color(0xFF182538));
      p.line([-25, -8, -16, 0], 6, _white);
      p.line([0, -50, 21, -44, 19, -21], 10, _skin1);
      p.line([0, -50, 15, -46], 13, _navy);
      p.line([17, -17, 29, -18], 6, _white);
      p.line([9, -81, 0, -50], 16, _blue);
      p.line([9, -81, 16, -99], 7, _skin1);
      p.circle(16, -99, 9.5, _skin1);
      if (!man) p.circle(7, -107, 5, _hair1);
      p.path('M5.5 -97 Q4 -110 17 -110.5 T26 -103 Q18 -106 13 -102 L10 -96 Z', man ? _hair2 : _hair1);
      p.line([9, -81, -7, -68, 3, -55], 7.5, _skin1);
      p.line([9, -81, 1, -74.5], 10, _blue);
    });
  }

  void _miniBike(_Pen p, {bool man = true}) {
    p.ring(27, 78, 16, 4, _steel);
    p.ring(82, 78, 16, 4, _steel);
    p.line([46, 53, 53, 72], 8, _skin2.withValues(alpha: 0.7));
    p.line([27, 78, 50, 78, 43, 55, 72, 54, 50, 78], 3.6, _coral);
    p.line([27, 78, 43, 55], 3.6, _coral);
    p.line([82, 78, 71, 50, 78, 47], 3.6, _coral);
    p.line([38, 53, 47, 53], 5, _navy);
    p.line([45, 49, 64, 33], 15, _green);
    p.line([45, 50, 63, 59, 53, 78], 8, _skin2);
    p.line([45, 50, 57, 56], 10, _navy);
    p.line([53, 80, 61, 80], 6, _white);
    p.line([64, 35, 68, 47, 78, 46], 7, _skin2);
    if (!man) p.line([66, 24, 59, 29, 57, 37], 5, _hair2);
    p.circle(72, 24, 8.5, _skin2);
    p.path('M62 23 Q63 12 73 13 T83 22 Z', _yellow);
  }

  void _miniSwim(_Pen p, {bool man = false}) {
    p.wave(56, _blue);
    p.line([16, 64, 54, 57], 14, man ? _skin1 : _coral);
    if (man) p.line([16, 64, 28, 61.8], 14, _coral);
    p.line([54, 57, 62, 35, 82, 46], 8, _skin1);
    p.circle(72, 57, 9.5, _skin1);
    p.path('M62 57 Q62 46 72 46 T82 55 Z', _yellow);
    p.wave(66, const Color(0xFF3F8FD0));
    p.line([88, 44, 92, 38], 3, _white);
    p.line([94, 50, 100, 47], 3, _white);
  }

  /// Lámina 4: la gráfica sube hasta el récord.
  void _progress(_Pen p) {
    _blob(p);
    for (var i = 0; i < 3; i++) {
      p.line([30, 190.0 + i * 46, 330, 190.0 + i * 46], 1.5, palette.line.withValues(alpha: 0.5));
    }
    const points = [(30.0, 292.0), (88.0, 262.0), (140.0, 272.0), (196.0, 240.0), (250.0, 226.0)];
    final drawn = _at(0, 0.55, Curves.easeInOut);
    final path = Path()..moveTo(points.first.$1, points.first.$2);
    for (final (x, y) in points.skip(1)) {
      path.lineTo(x, y);
    }
    p.canvas.save();
    p.canvas.clipRect(Rect.fromLTRB(0, 0, 30 + 220 * drawn, 360));
    p.path('M30 292 L88 262 L140 272 L196 240 L250 226 L250 330 L30 330 Z', palette.area);
    p.canvas.restore();
    p.partial(path, drawn, 6, palette.accent);
    for (final (x, y) in points) {
      if (x > 30 + 220 * drawn + 0.1) continue;
      p.circle(x, y, 6.5, _white);
      p.ring(x, y, 6.5, 4, palette.accent);
    }
    p.rect(228, 226, 104, 104, 10, _green);
    p.write(text.record, 280, 286, 18, _darkGreen, bold: true, center: true);
    final up = _at(0.45, 0.8, Curves.easeInOutCubic);
    p.at(280, 172, 0.8,
        () => _person(p, 0, 0, skin: _skin1, hair: _hair1, top: _coral, shorts: _navy, bun: true, raise: up));
    // La copa va en las manos: sube con ellas.
    _cup(p, 280, 172 + _handY(up) * 0.8 - 9.6);

    const confetti = [
      (70.0, 90.0, _coral), (112.0, 58.0, _yellow), (160.0, 96.0, _green), (206.0, 52.0, _blue), //
      (92.0, 140.0, _blue), (214.0, 120.0, _yellow), (150.0, 150.0, _coral),
    ];
    final fall = _at(0.7, 1);
    p.faded(fall, () {
      for (var i = 0; i < confetti.length; i++) {
        final (x, y, color) = confetti[i];
        p.canvas.save();
        p.canvas.translate(x, y - 26 * (1 - fall));
        p.canvas.rotate(i * 37 * math.pi / 180);
        p.rect(0, 0, 12, 7, 2, color);
        p.canvas.restore();
      }
    });
  }

  void _cup(_Pen p, double x, double y) => p.at(x, y, 1, () {
        p.line([-15, -27, -25, -25, -20, -12, -9, -9], 4, _gold);
        p.line([15, -27, 25, -25, 20, -12, 9, -9], 4, _gold);
        p.path('M-16 -32 L16 -32 Q16 -6 0 -4 T-16 -32 Z', _yellow);
        p.path('M5 -32 L16 -32 Q16 -6 0 -4 Q8 -14 5 -32 Z', _gold);
        p.rect(-3, -6, 6, 10, 1, _gold);
        p.rect(-11, 3, 22, 6, 3, _yellow);
      });

  /// Barra vista de frente, centrada en [x], con discos de alto [plates].
  void _bar(_Pen p, double x, double y, double half, double plates, Color color) {
    p.line([x - half, y, x + half, y], 6, _steel);
    for (final k in const [-1, 1]) {
      p.rect(x + k * (half - 20) - 7, y - plates, 14, plates * 2, 5, color);
      p.rect(x + k * (half - 7) - 5, y - plates * .72, 10, plates * 1.44, 4, _yellow);
    }
  }

  static double _mix(double a, double b, double t) => a + (b - a) * t;

  /// Manos al subir los brazos: de los hombros (0) a arriba de la cabeza (1).
  static double _handX(double raise) => _mix(43, 40, raise);
  static double _handY(double raise) => _mix(-88, -148, raise);

  /// Persona de frente; (x, y) es el centro de la cadera. Con [raise] null
  /// los brazos cuelgan.
  void _person(
    _Pen p,
    double x,
    double y, {
    required Color skin,
    required Color hair,
    required Color top,
    required Color shorts,
    bool bun = false,
    double? raise,
  }) =>
      p.at(x, y, 1, () {
        for (final k in const [-1, 1]) {
          p.line([k * 10, -22, k * 17, 18, k * 18, 58], 15, skin);
        }
        for (final k in const [-1, 1]) {
          p.line([k * 10, -22, k * 16.3, 12], 20, shorts);
          p.rect(k < 0 ? -32 : 10, 56, 22, 12, 6, _white);
        }
        if (bun) p.circle(0, -141, 9, hair);
        p.line([0, -102, 0, -92], 13, skin);
        p.path('M-27 -90 Q0 -102 27 -90 L20 -22 Q0 -14 -20 -22 Z', top, border: 6);
        p.path('M8 -95 Q18 -94 27 -90 L20 -22 Q14 -18 6 -18 Z', const Color(0x1A000000));
        final elbow = raise == null ? (33.0, -58.0) : (_mix(50, 46, raise), _mix(-62, -112, raise));
        final hand = raise == null ? (32.0, -28.0) : (_handX(raise), _handY(raise));
        for (final k in const [-1, 1]) {
          p.line([k * 23, -88, k * elbow.$1, elbow.$2, k * hand.$1, hand.$2], 13, skin);
          p.line([k * 23, -88, k * (23 + elbow.$1) / 2, (-88 + elbow.$2) / 2], 16, top);
          p.circle(k * hand.$1, hand.$2, 8, skin);
        }
        p.circle(0, -118, 17, skin);
        p.path('M-18 -117 Q-20 -138 0 -138 T18 -117 Q10 -128 -4 -127 T-18 -117 Z', hair);
        p.circle(-6, -116, 1.9, _hair2);
        p.circle(6, -116, 1.9, _hair2);
        p.line([-5, -109, 0, -107, 5, -109], 2, _hair2);
      });
}

/// El dibujo de una disciplina dentro de un círculo, para Inicio. Con
/// [resting], alguien sentado en un banco.
class DisciplineArt extends WelcomeArt {
  DisciplineArt(this.discipline, {this.sex, this.resting = false, required this.disc})
      : super(
          scene: WelcomeScene.disciplines,
          palette: WelcomePalette.dark,
          text: (set: '', before: '', after: '', last: '', today: '', record: '', measures: const []),
          progress: kAlwaysCompleteAnimation,
        );

  final Discipline discipline;

  /// Hombre o mujer, según el perfil; sin ese dato, los de siempre.
  final Sex? sex;
  final bool resting;
  final Color disc;

  @override
  void paint(Canvas canvas, Size size) {
    final p = _Pen(canvas, null);
    bool man({bool unknown = false}) => sex == null ? unknown : sex == Sex.male;
    p.at(0, 0, size.shortestSide / 108, () {
      p.circle(54, 54, 54, disc);
      p.clipCircle(54, 54, 54, () {
        if (resting) return _miniRest(p, man: man());
        switch (discipline) {
          case Discipline.gym:
            _miniGym(p, man: man());
          case Discipline.calisthenics:
            _miniPullUp(p, man: man(unknown: true));
          case Discipline.bands:
            _miniBands(p, man: man());
          case Discipline.running:
            _miniRun(p, man: man());
          case Discipline.cycling:
            _miniBike(p, man: man(unknown: true));
          case Discipline.swimming:
            _miniSwim(p, man: man());
        }
      });
    });
  }

  /// De pie sobre la banda, con las manos a la altura de los hombros.
  void _miniBands(_Pen p, {required bool man}) => p.at(54, 71, 0.35, () {
        for (final k in const [-1, 1]) {
          p.line([k * 18, 66, k * 47, 0, k * 43, -86], 5, _coral);
        }
        _person(p, 0, 0,
            skin: _skin1, hair: man ? _hair2 : _hair1, top: man ? _blue : _green, shorts: man ? _navy : _blue, bun: !man, raise: 0);
        p.line([-26, 68, 26, 68], 5, _coral);
      });

  void _miniRest(_Pen p, {required bool man}) => p.at(48, 95, 0.8, () {
        p.rect(-24, -24, 50, 7, 3, _steel);
        p.line([-17, -17, -17, -1], 4, _steel);
        p.line([18, -17, 18, -1], 4, _steel);
        p.line([0, -33, 22, -29, 23, -5], 10, _skin1);
        p.line([0, -33, 16, -30], 13, man ? _navy : _blue);
        p.line([20, -2, 33, -1], 6, _white);
        p.line([2, -64, 0, -33], 16, man ? _blue : _green);
        p.line([2, -64, 8, -82], 7, _skin1);
        p.circle(8, -82, 9.5, _skin1);
        if (!man) p.circle(-1, -90, 5, _hair1);
        p.path('M-2.5 -80 Q-4 -93 9 -93.5 T18 -86 Q10 -89 5 -85 L2 -79 Z', man ? _hair2 : _hair1);
        p.line([2, -64, 10, -46, 22, -35], 7.5, _skin1);
        p.line([2, -64, 6, -55], 10, man ? _blue : _green);
      });

  @override
  bool shouldRepaint(DisciplineArt old) =>
      old.discipline != discipline || old.sex != sex || old.resting != resting || old.disc != disc;
}

/// Trazos básicos sobre el lienzo.
class _Pen {
  _Pen(this.canvas, this.fontFamily);
  final Canvas canvas;
  final String? fontFamily;

  Paint _stroke(double width, Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void line(List<num> xy, double width, Color color) {
    final path = Path()..moveTo(xy[0].toDouble(), xy[1].toDouble());
    for (var i = 2; i < xy.length; i += 2) {
      path.lineTo(xy[i].toDouble(), xy[i + 1].toDouble());
    }
    canvas.drawPath(path, _stroke(width, color));
  }

  void circle(double x, double y, double r, Color color) =>
      canvas.drawCircle(Offset(x, y), r, Paint()..color = color);

  void ring(double x, double y, double r, double width, Color color) =>
      canvas.drawCircle(Offset(x, y), r, _stroke(width, color));

  void oval(double x, double y, double rx, double ry, Color color) => canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2), Paint()..color = color);

  void rect(double x, double y, double w, double h, double r, Color color, {Color? border}) {
    final rr = RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));
    canvas.drawRRect(rr, Paint()..color = color);
    if (border != null) canvas.drawRRect(rr, _stroke(1, border));
  }

  /// Dibuja [run] con el origen en (x, y) y la escala dada.
  void at(double x, double y, double scale, VoidCallback run) {
    canvas.save();
    canvas.translate(x, y);
    canvas.scale(scale);
    run();
    canvas.restore();
  }

  /// Escala [run] alrededor de (x, y); con 0 no dibuja nada.
  void scaled(double x, double y, double scale, VoidCallback run) {
    if (scale <= 0.01) return;
    at(x, y, scale, () {
      canvas.translate(-x, -y);
      run();
    });
  }

  void faded(double opacity, VoidCallback run) {
    if (opacity <= 0) return;
    canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, opacity));
    run();
    canvas.restore();
  }

  void clipCircle(double x, double y, double r, VoidCallback run) {
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r)));
    run();
    canvas.restore();
  }

  /// La primera parte ([part] de 0 a 1) de un trazo.
  void partial(Path path, double part, double width, Color color) {
    if (part <= 0) return;
    final metric = path.computeMetrics().first;
    canvas.drawPath(metric.extractPath(0, metric.length * part), _stroke(width, color));
  }

  void wave(double y, Color color) {
    final path = Path()..moveTo(-4, y);
    for (var i = 0; i < 6; i++) {
      path.relativeQuadraticBezierTo(10, i.isEven ? -7 : 7, 20, 0);
    }
    path
      ..lineTo(116, 112)
      ..lineTo(-4, 112)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  /// Figura escrita como en SVG, con coordenadas absolutas (M L C S Q T Z).
  void path(String d, Color color, {double border = 0}) {
    final path = parseArtPath(d);
    canvas.drawPath(path, Paint()..color = color);
    if (border > 0) canvas.drawPath(path, _stroke(border, color));
  }

  TextPainter _layout(String s, double size, Color color, bool bold) => TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: size,
            color: color,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  double measure(String s, double size, {bool bold = false}) => _layout(s, size, _white, bold).width;

  /// Texto con la línea base en [y].
  void write(String s, double x, double y, double size, Color color, {bool bold = false, bool center = false}) {
    final tp = _layout(s, size, color, bold);
    final base = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    tp.paint(canvas, Offset(center ? x - tp.width / 2 : x, y - base));
  }
}

/// Convierte un trazo SVG sencillo (M L C S Q T A Z, absolutos) en un [Path].
Path parseArtPath(String d) {
  final path = Path();
  final tokens = RegExp(r'[MLCSQTAZ]|-?\d+(?:\.\d+)?').allMatches(d).map((m) => m[0]!).toList();
  var i = 0;
  var command = '';
  var x = 0.0, y = 0.0; // punto actual
  var cx = 0.0, cy = 0.0; // último punto de control
  double next() => double.parse(tokens[i++]);
  while (i < tokens.length) {
    if (RegExp(r'[A-Z]').hasMatch(tokens[i])) command = tokens[i++];
    switch (command) {
      case 'M':
        x = next();
        y = next();
        path.moveTo(x, y);
      case 'L':
        x = next();
        y = next();
        path.lineTo(x, y);
      case 'C':
      case 'S':
        final x1 = command == 'C' ? next() : 2 * x - cx, y1 = command == 'C' ? next() : 2 * y - cy;
        cx = next();
        cy = next();
        x = next();
        y = next();
        path.cubicTo(x1, y1, cx, cy, x, y);
      case 'Q':
      case 'T':
        final x1 = command == 'Q' ? next() : 2 * x - cx, y1 = command == 'Q' ? next() : 2 * y - cy;
        cx = x1;
        cy = y1;
        x = next();
        y = next();
        path.quadraticBezierTo(cx, cy, x, y);
      case 'A':
        final radius = Radius.elliptical(next(), next()), turn = next(), large = next() == 1, clockwise = next() == 1;
        x = next();
        y = next();
        path.arcToPoint(Offset(x, y), radius: radius, rotation: turn, largeArc: large, clockwise: clockwise);
      case 'Z':
        path.close();
    }
  }
  return path;
}
