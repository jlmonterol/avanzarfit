import 'package:material_ui/material_ui.dart';

import '../../data/db/enums.dart';

/// Ícono de la notificación de Android (`res/drawable/ic_stat_<disciplina>`).
String disciplineNotificationIcon(Discipline d) => 'ic_stat_${d.name}';

/// Ícono de cada disciplina: mancuerna (gimnasio), persona colgada de una
/// barra (calistenia), banda elástica con agarres (bandas), persona
/// corriendo, ciclista y nadador. Toma el tamaño y el color del [IconTheme]
/// si no se indican.
class DisciplineIcon extends StatelessWidget {
  const DisciplineIcon(this.discipline, {super.key, this.size, this.color});
  final Discipline discipline;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final data = switch (discipline) {
      Discipline.gym => Icons.fitness_center,
      Discipline.running => Icons.directions_run,
      Discipline.cycling => Icons.directions_bike,
      Discipline.swimming => Icons.pool,
      Discipline.calisthenics || Discipline.bands => null,
    };
    final key = Key('discipline.${discipline.name}');
    if (data != null) return Icon(data, key: key, size: size, color: color);
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    final c = color ?? theme.color ?? const Color(0xFF000000);
    return SizedBox(
      key: key,
      width: s,
      height: s,
      child: CustomPaint(
        painter: discipline == Discipline.bands ? _BandPainter(c) : _PullUpPainter(c),
      ),
    );
  }
}

/// Persona colgada de una barra (dominada), en una vista de 24 × 24.
class _PullUpPainter extends CustomPainter {
  _PullUpPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawLine(const Offset(3, 3.5), const Offset(21, 3.5), stroke); // barra
    canvas.drawPath(
      Path()
        ..moveTo(8, 3.5)
        ..lineTo(9.6, 10)
        ..lineTo(14.4, 10)
        ..lineTo(16, 3.5), // brazos y hombros
      stroke,
    );
    canvas.drawPath(
      Path()
        ..moveTo(12, 10)
        ..lineTo(12, 16)
        ..lineTo(10, 21.5)
        ..moveTo(12, 16)
        ..lineTo(14, 21.5), // tronco y piernas
      stroke,
    );
    canvas.drawCircle(const Offset(12, 7.2), 1.9, Paint()..color = color); // cabeza
  }

  @override
  bool shouldRepaint(_PullUpPainter old) => old.color != color;
}

/// Banda elástica con dos agarres en una vista de 24 × 24.
class _BandPainter extends CustomPainter {
  _BandPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // Agarres izquierdo y derecho.
    canvas.drawPath(
      Path()
        ..moveTo(2.5, 4.5)
        ..lineTo(8.5, 4.5)
        ..moveTo(3.5, 4.5)
        ..lineTo(5.5, 8.5)
        ..lineTo(7.5, 4.5)
        ..moveTo(15.5, 4.5)
        ..lineTo(21.5, 4.5)
        ..moveTo(16.5, 4.5)
        ..lineTo(18.5, 8.5)
        ..lineTo(20.5, 4.5),
      stroke,
    );
    // Banda elástica en arco entre ambos agarres.
    canvas.drawPath(
      Path()
        ..moveTo(5.5, 8.5)
        ..cubicTo(5.5, 21.5, 18.5, 21.5, 18.5, 8.5),
      stroke,
    );
  }

  @override
  bool shouldRepaint(_BandPainter old) => old.color != color;
}
