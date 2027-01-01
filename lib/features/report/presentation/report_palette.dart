import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import 'report_views.dart';

/// Colores del informe que siguen el tema de color de la app. No dependen del
/// modo claro u oscuro: la hoja siempre es blanca y la tarjeta, oscura. Los
/// que indican algo (en la meta, bajo, alto; mejoraste, bajaste) no cambian.
class ReportPalette {
  const ReportPalette({required this.main, required this.header, required this.figure, required this.accent});

  /// Verde de siempre: el informe se ve igual que antes.
  static const green = ReportPalette(
    main: ReportColors.green,
    header: ReportColors.greenLight,
    figure: ReportColors.greenBar,
    accent: ReportColors.accent,
  );

  factory ReportPalette.from(AppColor color) {
    if (color == AppColor.green) return green;
    final light = color.scheme(Brightness.light);
    return ReportPalette(
      main: light.primary,
      header: Color.lerp(light.primaryContainer, Colors.white, 0.35)!,
      figure: light.primary,
      accent: color.scheme(Brightness.dark).primary,
    );
  }

  /// Títulos sobre blanco, fondo del encabezado, íconos y texto destacado
  /// sobre la tarjeta oscura.
  final Color main, header, figure, accent;

  static ReportPalette of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ReportPaletteScope>()?.palette ?? green;
}

class ReportPaletteScope extends InheritedWidget {
  const ReportPaletteScope({super.key, required this.palette, required super.child});
  final ReportPalette palette;

  @override
  bool updateShouldNotify(ReportPaletteScope old) => old.palette.main != palette.main;
}
