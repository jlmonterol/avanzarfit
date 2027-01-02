import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Color de la franja de abajo, donde van los botones o la barra del sistema.
/// La app la deja libre en todas las pantallas ([EdgeBand]); null = el color de
/// fondo normal.
final _edge = ValueNotifier<({Object owner, Color color})?>(null);

/// Íconos del sistema que se ven sobre [color]. Los de arriba solo cuentan en las
/// pantallas sin AppBar, que trae los suyos.
SystemUiOverlayStyle edgeStyle(Color color) {
  final brightness = ThemeData.estimateBrightnessForColor(color);
  final icons = brightness == Brightness.dark ? Brightness.light : Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: icons,
    statusBarBrightness: brightness,
    systemNavigationBarColor: color,
    systemNavigationBarIconBrightness: icons,
    // Sin el velo oscuro de Android detrás de los tres botones.
    systemNavigationBarContrastEnforced: false,
  );
}

/// Una pantalla con fondo propio, como la de un temporizador en marcha, lo
/// extiende hasta el borde mientras está abierta.
class EdgeColor extends StatefulWidget {
  const EdgeColor({super.key, required this.color, required this.child});
  final Color? color;
  final Widget child;

  @override
  State<EdgeColor> createState() => _EdgeColorState();
}

class _EdgeColorState extends State<EdgeColor> {
  @override
  void initState() {
    super.initState();
    _apply();
  }

  @override
  void didUpdateWidget(EdgeColor old) {
    super.didUpdateWidget(old);
    if (old.color != widget.color) _apply();
  }

  /// Al terminar el cuadro: la franja está más arriba en el árbol y no se puede
  /// cambiar mientras se dibuja esta pantalla.
  void _apply() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (widget.color case final color?) {
          _edge.value = (owner: this, color: color);
        } else {
          _release();
        }
      });

  void _release() {
    if (_edge.value?.owner == this) _edge.value = null;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _release());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Deja libre la franja del sistema, con el color que pida la pantalla abierta
/// y los íconos del sistema claros u oscuros para que se vean encima.
class EdgeBand extends StatelessWidget {
  const EdgeBand({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: _edge,
        child: SafeArea(top: false, child: child),
        builder: (context, edge, child) {
          final color = edge?.color ?? Theme.of(context).colorScheme.surface;
          return AnnotatedRegion(
            value: edgeStyle(color),
            child: ColoredBox(key: const Key('app.edge'), color: color, child: child),
          );
        },
      );
}
