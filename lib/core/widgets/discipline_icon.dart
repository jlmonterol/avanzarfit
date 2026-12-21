import 'package:material_ui/material_ui.dart';

import '../../data/db/enums.dart';

/// Ícono de la notificación de Android (`res/drawable/ic_stat_<disciplina>`).
String disciplineNotificationIcon(Discipline d) => 'ic_stat_${d.name}';

/// Ícono de cada disciplina: mancuerna (gimnasio), persona colgada de una
/// barra (calistenia), persona corriendo, ciclista y nadador. Toma el
/// tamaño y el color del [IconTheme] si no se indican.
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
      Discipline.calisthenics => null,
    };
    final key = Key('discipline.${discipline.name}');
    if (data != null) return Icon(data, key: key, size: size, color: color);
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    return SizedBox(
      key: key,
      width: s,
      height: s,
      child: CustomPaint(painter: _PullUpPainter(color ?? theme.color ?? const Color(0xFF000000))),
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
