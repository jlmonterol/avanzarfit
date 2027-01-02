import 'package:material_ui/material_ui.dart';

import '../data/db/enums.dart';

/// Temas de color de la app. Se guardan por nombre: no se renombran.
enum AppColor {
  /// El de siempre: verde "avanzar".
  green(Color(0xFF2E7D32), DynamicSchemeVariant.tonalSpot),
  ocean(Color(0xFF1565C0), DynamicSchemeVariant.vibrant),
  turquoise(Color(0xFF00838F), DynamicSchemeVariant.vibrant),
  lavender(Color(0xFF5E35B1), DynamicSchemeVariant.tonalSpot),
  raspberry(Color(0xFFC2185B), DynamicSchemeVariant.vibrant),
  red(Color(0xFFC62828), DynamicSchemeVariant.vibrant),
  sunset(Color(0xFFE65100), DynamicSchemeVariant.vibrant),
  amber(Color(0xFFF9A825), DynamicSchemeVariant.vibrant),
  graphite(Color(0xFF455A64), DynamicSchemeVariant.neutral);

  const AppColor(this._seed, this._variant);
  final Color _seed;
  final DynamicSchemeVariant _variant;

  static final _cache = <(AppColor, Brightness), ColorScheme>{};

  ColorScheme scheme(Brightness brightness) => _cache[(this, brightness)] ??=
      ColorScheme.fromSeed(seedColor: _seed, brightness: brightness, dynamicSchemeVariant: _variant);

  static AppColor byName(String? name) => values.where((c) => c.name == name).firstOrNull ?? green;
}

/// Fondo de una serie marcada como hecha. En los temas rojizos es gris, para
/// no confundirla con una serie al fallo, que siempre va en rojo.
Color doneRowColor(ColorScheme cs) {
  final hue = HSLColor.fromColor(cs.primaryContainer).hue;
  return hue >= 330 || hue <= 25 ? cs.surfaceContainerHighest : cs.primaryContainer.withValues(alpha: 0.5);
}

ThemeData buildTheme(Brightness brightness, [AppColor color = AppColor.green]) {
  final scheme = color.scheme(brightness);
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    // iOS los centra solo en algunas pantallas; así quedan todos iguales.
    appBarTheme: const AppBarTheme(centerTitle: false),
    // Controles cómodos para usar con una mano en el gimnasio.
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
}

ThemeMode toThemeMode(AppThemeMode mode) => switch (mode) {
      AppThemeMode.system => ThemeMode.system,
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
    };
