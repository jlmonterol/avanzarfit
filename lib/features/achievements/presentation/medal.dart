import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../data/db/database.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/achievements.dart';
import 'achievement_texts.dart';

/// Bronce, plata, oro, turquesa y amatista: claro, oscuro y tinta.
const _metals = [
  (Color(0xFFE9B384), Color(0xFFA8622D), Color(0xFF4F2609)),
  (Color(0xFFEEF2F5), Color(0xFFA3AFB9), Color(0xFF37424C)),
  (Color(0xFFFFE27A), Color(0xFFE0A100), Color(0xFF553900)),
  (Color(0xFFB9F2EE), Color(0xFF2FA7A6), Color(0xFF073B3C)),
  (Color(0xFFE2CCFF), Color(0xFF9A6BE0), Color(0xFF331468)),
];
const _lockedMetal = (Color(0xFFD5D9DC), Color(0xFFA9AFB4), Color(0xFF4B5258));

IconData? _icon(AchievementFamily f) => switch (f) {
      AchievementFamily.streak => Icons.local_fire_department,
      AchievementFamily.calendar => Icons.event_available,
      AchievementFamily.days => Icons.bolt,
      AchievementFamily.volume => Icons.fitness_center,
      AchievementFamily.records => Icons.trending_up,
      AchievementFamily.goals => Icons.flag,
      _ when f.group == AchievementGroup.calisthenics && f != AchievementFamily.plank => Icons.sports_gymnastics,
      AchievementFamily.plank => Icons.timer,
      AchievementFamily.run => Icons.directions_run,
      AchievementFamily.ride => Icons.directions_bike,
      AchievementFamily.swim => Icons.pool,
      _ => null,
    };

/// Medalla dibujada: metal según el nivel, cinta del color de la app y, si
/// falta por ganar, gris. Es decorativa: el nombre va siempre al lado.
class Medal extends StatelessWidget {
  const Medal({super.key, required this.achievement, required this.settings, this.width = 84});
  final Achievement achievement;
  final AppSetting settings;
  final double width;

  @override
  Widget build(BuildContext context) {
    final a = achievement;
    final cs = Theme.of(context).colorScheme;
    final metal = a.earned ? _metals[a.rank] : _lockedMetal;
    final (number, unit) = medalLabel(AppLocalizations.of(context), a, settings);
    final icon = _icon(a.family);
    final ink = metal.$3;
    TextStyle style(double size) =>
        TextStyle(fontSize: size, height: 1, fontWeight: FontWeight.w800, color: ink, letterSpacing: 0);
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: width * 1.15,
        child: FittedBox(
          child: MediaQuery.withNoTextScaling(
            child: SizedBox(
              width: 100,
              height: 115,
              child: CustomPaint(
                painter: _MedalPainter(metal, a.earned ? cs.primary : cs.outline, crown: a.isCrown),
                child: Align(
                  alignment: const Alignment(0, -0.17),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (icon != null) Icon(icon, size: number.isEmpty ? 40 : 24, color: ink),
                          if (number.isNotEmpty) Text(number, style: style(icon == null ? 25 : 16)),
                          if (unit.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(unit, style: style(icon == null ? 11 : 8)),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MedalPainter extends CustomPainter {
  const _MedalPainter(this.metal, this.ribbon, {this.crown = false});

  /// Corona del último peso de un ejercicio con barra.
  final bool crown;
  final (Color, Color, Color) metal;
  final Color ribbon;

  static const _center = Offset(50, 48);

  @override
  void paint(Canvas canvas, Size size) {
    final r = Paint()..color = ribbon;
    Path poly(List<Offset> p) => Path()..addPolygon(p, true);
    canvas.drawPath(
        poly(const [Offset(32, 74), Offset(22, 112), Offset(37, 105), Offset(47, 114), Offset(53, 80)]), r);
    canvas.drawPath(
        poly(const [Offset(68, 74), Offset(78, 112), Offset(63, 105), Offset(53, 114), Offset(47, 80)]),
        Paint()..color = Color.alphaBlend(Colors.black.withValues(alpha: 0.15), ribbon));
    canvas.drawPath(
      poly([
        for (var i = 0; i < 48; i++)
          _center + Offset.fromDirection(i * math.pi / 24, i.isOdd ? 34 : 38),
      ]),
      Paint()..color = metal.$2,
    );
    final disc = Rect.fromCircle(center: _center, radius: 31);
    canvas.drawCircle(
      _center,
      31,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [metal.$1, Color.lerp(metal.$1, metal.$2, 0.7)!],
        ).createShader(disc),
    );
    canvas.drawCircle(
      _center,
      31,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = metal.$3.withValues(alpha: 0.35),
    );
    if (crown) {
      final shape = poly(const [
        Offset(33, 19), Offset(30, 1), Offset(41, 9), Offset(50, -4), Offset(59, 9), Offset(70, 1), Offset(67, 19), //
      ]);
      canvas.drawPath(shape, Paint()..color = metal.$1);
      canvas.drawPath(
          shape,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeJoin = StrokeJoin.round
            ..color = metal.$3);
    }
  }

  @override
  bool shouldRepaint(_MedalPainter old) => old.metal != metal || old.ribbon != ribbon || old.crown != crown;
}
