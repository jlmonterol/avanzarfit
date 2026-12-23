import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/db/database_provider.dart';
import '../domain/timer_engine.dart';

/// Qué se está coloreando: una fase, el cronómetro o el avance de un descanso
/// (recién empezado, a la mitad y casi listo).
enum TimerTone { prepare, work, rest, cycleRest, finalRest, stopwatch, restHigh, restMedium, restReady }

TimerTone toneOf(PhaseKind k) => switch (k) {
      PhaseKind.prepare => TimerTone.prepare,
      PhaseKind.work => TimerTone.work,
      PhaseKind.rest => TimerTone.rest,
      PhaseKind.cycleRest => TimerTone.cycleRest,
      PhaseKind.finalRest => TimerTone.finalRest,
    };

/// Fondo, texto y color marcado (círculo y botones) de un tono.
class ToneColors {
  const ToneColors(this.background, this.text, this.accent);
  final Color background, text, accent;
}

enum TimerSchemeId {
  classic, ocean, sunset, forest, lavender, //
  traffic, neon, blackWhite, yellowBlack, colorBlind,
}

/// Esquema de colores de todos los temporizadores. Los normales siguen el
/// modo claro u oscuro; los de máxima visibilidad se ven igual en los dos.
class TimerScheme {
  const TimerScheme._soft(this.id, this._pairs) : _fixed = const {};
  const TimerScheme._high(this.id, this._fixed) : _pairs = const {};

  final TimerSchemeId id;

  /// Color claro y oscuro de cada tono. En modo claro el claro es el fondo y
  /// el oscuro el marcado; en modo oscuro, al revés.
  final Map<TimerTone, (int, int)> _pairs;
  final Map<TimerTone, (int, int, int)> _fixed;

  bool get highVisibility => _fixed.isNotEmpty;
  bool get isClassic => id == TimerSchemeId.classic;

  ToneColors of(TimerTone tone, Brightness brightness) {
    if (_fixed[tone] case (final bg, final text, final accent)) {
      return ToneColors(Color(bg), Color(text), Color(accent));
    }
    final (light, dark) = _pairs[tone]!;
    return brightness == Brightness.dark
        ? ToneColors(Color(dark), const Color(0xFFFFFFFF), Color(light))
        : ToneColors(Color(light), const Color(0xFF171C16), Color(dark));
  }

  /// En pausa: gris, para que se note que no corre.
  ToneColors paused(ColorScheme cs) => highVisibility
      ? const ToneColors(Color(0xFF424242), Color(0xFFFFFFFF), Color(0xFFFFFFFF))
      : ToneColors(cs.surfaceContainerHigh, cs.onSurface, cs.onSurface.withValues(alpha: 0.5));

  static TimerScheme byName(String? name) =>
      timerSchemes.where((s) => s.id.name == name).firstOrNull ?? timerSchemes.first;
}

const timerSchemes = [
  // El de siempre.
  TimerScheme._soft(TimerSchemeId.classic, {
    TimerTone.prepare: (0xFFFFE082, 0xFF5C4A00),
    TimerTone.work: (0xFFA5D6A7, 0xFF1B5E20),
    TimerTone.rest: (0xFF90CAF9, 0xFF0D47A1),
    TimerTone.cycleRest: (0xFFB39DDB, 0xFF311B92),
    TimerTone.finalRest: (0xFF80CBC4, 0xFF004D40),
    TimerTone.stopwatch: (0xFFA5D6A7, 0xFF1B5E20),
    TimerTone.restHigh: (0xFFEF9A9A, 0xFFB71C1C),
    TimerTone.restMedium: (0xFFFFCC80, 0xFFE65100),
    TimerTone.restReady: (0xFFA5D6A7, 0xFF1B5E20),
  }),
  TimerScheme._soft(TimerSchemeId.ocean, {
    TimerTone.prepare: (0xFFFFECB3, 0xFF5A4300),
    TimerTone.work: (0xFF7FDDE8, 0xFF004F5A),
    TimerTone.rest: (0xFFA9C7FF, 0xFF123C86),
    TimerTone.cycleRest: (0xFFC5CAF5, 0xFF2B3182),
    TimerTone.finalRest: (0xFFC3D3DC, 0xFF2C4551),
    TimerTone.stopwatch: (0xFF7FDDE8, 0xFF004F5A),
    TimerTone.restHigh: (0xFFA9C7FF, 0xFF123C86),
    TimerTone.restMedium: (0xFF9AD8F5, 0xFF004C6B),
    TimerTone.restReady: (0xFF86E3CE, 0xFF005143),
  }),
  TimerScheme._soft(TimerSchemeId.sunset, {
    TimerTone.prepare: (0xFFFFE08A, 0xFF5C4300),
    TimerTone.work: (0xFFFFB38A, 0xFF7A2C00),
    TimerTone.rest: (0xFFF6B0CB, 0xFF7A1746),
    TimerTone.cycleRest: (0xFFD7B5F0, 0xFF4F2477),
    TimerTone.finalRest: (0xFFBFC3F2, 0xFF2F3477),
    TimerTone.stopwatch: (0xFFFFB38A, 0xFF7A2C00),
    TimerTone.restHigh: (0xFFF6A9A9, 0xFF7E1D1D),
    TimerTone.restMedium: (0xFFFFC078, 0xFF6E3B00),
    TimerTone.restReady: (0xFFFFE08A, 0xFF5C4300),
  }),
  TimerScheme._soft(TimerSchemeId.forest, {
    TimerTone.prepare: (0xFFE6DC9A, 0xFF504700),
    TimerTone.work: (0xFFB9D67A, 0xFF35510A),
    TimerTone.rest: (0xFFDCC1A0, 0xFF5B3A15),
    TimerTone.cycleRest: (0xFFE3B79B, 0xFF6B2F12),
    TimerTone.finalRest: (0xFFA3CDB8, 0xFF1D4C38),
    TimerTone.stopwatch: (0xFFB9D67A, 0xFF35510A),
    TimerTone.restHigh: (0xFFE3B79B, 0xFF6B2F12),
    TimerTone.restMedium: (0xFFE6DC9A, 0xFF504700),
    TimerTone.restReady: (0xFFB9D67A, 0xFF35510A),
  }),
  TimerScheme._soft(TimerSchemeId.lavender, {
    TimerTone.prepare: (0xFFF7DDA4, 0xFF573F00),
    TimerTone.work: (0xFFD0B8FA, 0xFF45258A),
    TimerTone.rest: (0xFFB4D4F4, 0xFF17446E),
    TimerTone.cycleRest: (0xFFF1B8D8, 0xFF6F1F50),
    TimerTone.finalRest: (0xFFB5DDD3, 0xFF1C4F44),
    TimerTone.stopwatch: (0xFFD0B8FA, 0xFF45258A),
    TimerTone.restHigh: (0xFFF1B8D8, 0xFF6F1F50),
    TimerTone.restMedium: (0xFFD0B8FA, 0xFF45258A),
    TimerTone.restReady: (0xFFB5DDD3, 0xFF1C4F44),
  }),
  // Máxima visibilidad: colores llenos con texto negro o blanco.
  TimerScheme._high(TimerSchemeId.traffic, {
    TimerTone.prepare: (0xFFFFEB00, 0xFF000000, 0xFF000000),
    TimerTone.work: (0xFF00E676, 0xFF000000, 0xFF000000),
    TimerTone.rest: (0xFFB00000, 0xFFFFFFFF, 0xFFFFFFFF),
    TimerTone.cycleRest: (0xFF6A0DAD, 0xFFFFFFFF, 0xFFFFFFFF),
    TimerTone.finalRest: (0xFF003C9E, 0xFFFFFFFF, 0xFFFFFFFF),
    TimerTone.stopwatch: (0xFF00E676, 0xFF000000, 0xFF000000),
    TimerTone.restHigh: (0xFFB00000, 0xFFFFFFFF, 0xFFFFFFFF),
    TimerTone.restMedium: (0xFFFF9100, 0xFF000000, 0xFF000000),
    TimerTone.restReady: (0xFF00E676, 0xFF000000, 0xFF000000),
  }),
  TimerScheme._high(TimerSchemeId.neon, {
    TimerTone.prepare: (0xFF000000, 0xFFFFF200, 0xFFFFF200),
    TimerTone.work: (0xFF000000, 0xFF39FF14, 0xFF39FF14),
    TimerTone.rest: (0xFF000000, 0xFF00E5FF, 0xFF00E5FF),
    TimerTone.cycleRest: (0xFF000000, 0xFFFF7BFF, 0xFFFF7BFF),
    TimerTone.finalRest: (0xFF000000, 0xFFFFFFFF, 0xFFFFFFFF),
    TimerTone.stopwatch: (0xFF000000, 0xFF39FF14, 0xFF39FF14),
    TimerTone.restHigh: (0xFF000000, 0xFFFF7A7A, 0xFFFF7A7A),
    TimerTone.restMedium: (0xFF000000, 0xFFFFB300, 0xFFFFB300),
    TimerTone.restReady: (0xFF000000, 0xFF39FF14, 0xFF39FF14),
  }),
  TimerScheme._high(TimerSchemeId.blackWhite, {
    TimerTone.prepare: (0xFFBDBDBD, 0xFF000000, 0xFF000000),
    TimerTone.work: (0xFFFFFFFF, 0xFF000000, 0xFF000000),
    TimerTone.rest: (0xFF000000, 0xFFFFFFFF, 0xFFFFFFFF),
    TimerTone.cycleRest: (0xFF000000, 0xFFFFFFFF, 0xFFFFFFFF),
    TimerTone.finalRest: (0xFF000000, 0xFFFFFFFF, 0xFFFFFFFF),
    TimerTone.stopwatch: (0xFFFFFFFF, 0xFF000000, 0xFF000000),
    TimerTone.restHigh: (0xFF000000, 0xFFFFFFFF, 0xFFFFFFFF),
    TimerTone.restMedium: (0xFFBDBDBD, 0xFF000000, 0xFF000000),
    TimerTone.restReady: (0xFFFFFFFF, 0xFF000000, 0xFF000000),
  }),
  TimerScheme._high(TimerSchemeId.yellowBlack, {
    TimerTone.prepare: (0xFFFFFFFF, 0xFF000000, 0xFF000000),
    TimerTone.work: (0xFFFFEB00, 0xFF000000, 0xFF000000),
    TimerTone.rest: (0xFF000000, 0xFFFFEB00, 0xFFFFEB00),
    TimerTone.cycleRest: (0xFF000000, 0xFFFFEB00, 0xFFFFEB00),
    TimerTone.finalRest: (0xFF000000, 0xFFFFFFFF, 0xFFFFFFFF),
    TimerTone.stopwatch: (0xFFFFEB00, 0xFF000000, 0xFF000000),
    TimerTone.restHigh: (0xFF000000, 0xFFFFEB00, 0xFFFFEB00),
    TimerTone.restMedium: (0xFFFFFFFF, 0xFF000000, 0xFF000000),
    TimerTone.restReady: (0xFFFFEB00, 0xFF000000, 0xFF000000),
  }),
  // Azul y naranja: se distinguen sin depender del rojo y el verde.
  TimerScheme._high(TimerSchemeId.colorBlind, {
    TimerTone.prepare: (0xFFFFFFFF, 0xFF000000, 0xFF000000),
    TimerTone.work: (0xFFFFA000, 0xFF000000, 0xFF000000),
    TimerTone.rest: (0xFF00357F, 0xFFFFFFFF, 0xFFFFFFFF),
    TimerTone.cycleRest: (0xFF000000, 0xFFFFFFFF, 0xFFFFFFFF),
    TimerTone.finalRest: (0xFF7CC8F5, 0xFF000000, 0xFF000000),
    TimerTone.stopwatch: (0xFFFFA000, 0xFF000000, 0xFF000000),
    TimerTone.restHigh: (0xFF00357F, 0xFFFFFFFF, 0xFFFFFFFF),
    TimerTone.restMedium: (0xFF7CC8F5, 0xFF000000, 0xFF000000),
    TimerTone.restReady: (0xFFFFA000, 0xFF000000, 0xFF000000),
  }),
];

/// Esquema elegido en Ajustes o en la pestaña Timer.
final timerSchemeProvider =
    Provider<TimerScheme>((ref) => TimerScheme.byName(ref.watch(settingsProvider).value?.timerColors));

/// Pone los textos y botones de [child] en los colores de un tono. Sin
/// [colors] (el esquema de siempre) deja el tema de la app.
class ToneTheme extends StatelessWidget {
  const ToneTheme({super.key, required this.colors, required this.child});
  final ToneColors? colors;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    if (c == null) return child;
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        colorScheme: theme.colorScheme.copyWith(
          primary: c.accent,
          onPrimary: c.background,
          secondaryContainer: Color.alphaBlend(c.text.withValues(alpha: 0.16), c.background),
          onSecondaryContainer: c.text,
          onSurface: c.text,
          onSurfaceVariant: c.text,
          outline: c.text,
        ),
        textTheme: theme.textTheme.apply(bodyColor: c.text, displayColor: c.text),
        iconTheme: theme.iconTheme.copyWith(color: c.text),
      ),
      child: DefaultTextStyle.merge(style: TextStyle(color: c.text), child: child),
    );
  }
}
