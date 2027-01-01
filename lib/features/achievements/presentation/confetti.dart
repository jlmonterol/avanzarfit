import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

const _colors = [
  Color(0xFFFFC107),
  Color(0xFFE53935),
  Color(0xFF1E88E5),
  Color(0xFF43A047),
  Color(0xFF8E24AA),
  Color(0xFFFF7043),
];

/// Explosión de serpentinas y papelitos desde los dos lados. Dura unos
/// segundos y se detiene sola; con las animaciones del sistema reducidas no
/// aparece.
class Confetti extends StatefulWidget {
  const Confetti({super.key});

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 4500));
  late final _pieces = _makePieces(math.Random());
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!MediaQuery.disableAnimationsOf(context)) _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ExcludeSemantics(
          child: RepaintBoundary(
            child: CustomPaint(painter: _ConfettiPainter(_controller, _pieces), size: Size.infinite),
          ),
        ),
      );
}

class _Piece {
  const _Piece(this.left, this.angle, this.speed, this.fall, this.phase, this.size, this.color, this.ribbon);
  final bool left, ribbon;

  /// Dirección y fuerza de salida (en altos de pantalla por segundo).
  final double angle, speed, fall, phase, size;
  final Color color;
}

List<_Piece> _makePieces(math.Random r) => [
      for (var i = 0; i < 140; i++)
        _Piece(
          i.isEven,
          math.pi * (0.25 + r.nextDouble() * 0.22),
          1.1 + r.nextDouble() * 1.9,
          0.16 + r.nextDouble() * 0.16,
          r.nextDouble() * math.pi * 2,
          5 + r.nextDouble() * 6,
          _colors[i % _colors.length],
          i % 4 == 0,
        ),
    ];

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.animation, this.pieces) : super(repaint: animation);
  final Animation<double> animation;
  final List<_Piece> pieces;

  @override
  void paint(Canvas canvas, Size size) {
    if (animation.value == 0 || animation.value == 1) return;
    final t = animation.value * 4.5;
    final opacity = ((4.5 - t) / 0.9).clamp(0.0, 1.0);
    // Sale con fuerza, el aire la frena y luego cae despacio.
    const drag = 2.4;
    final push = (1 - math.exp(-drag * t)) / drag;
    for (final p in pieces) {
      final reach = p.speed * push * size.height;
      final dx = math.cos(p.angle) * reach * math.min(1, size.width / size.height + 0.25);
      final x = (p.left ? dx : size.width - dx) + math.sin(t * 2.2 + p.phase) * 12;
      final y = size.height * 0.72 - math.sin(p.angle) * reach + p.fall * size.height * t * t * 0.42;
      if (y > size.height + 80) continue;
      final paint = Paint()..color = p.color.withValues(alpha: opacity);
      final spin = p.phase + t * 5;
      if (p.ribbon) {
        final path = Path();
        for (var j = 0; j < 26; j++) {
          final o = Offset(x + math.sin(j * 0.75 + spin) * 7, y - j * 2.6);
          j == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
        }
        canvas.drawPath(
            path,
            paint
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.5
              ..strokeCap = StrokeCap.round);
      } else {
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(spin * 0.6);
        canvas.scale(1, math.cos(spin * 1.4));
        canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 1.7), paint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.pieces != pieces;
}
