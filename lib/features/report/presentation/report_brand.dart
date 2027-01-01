import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:material_ui/material_ui.dart';

const _symbol = AssetImage('assets/images/logo_simbolo.png');
const _onLight = AssetImage('assets/images/logo_claro.png');
const _onDark = AssetImage('assets/images/logo_oscuro.png');

/// Alto aproximado del encabezado de las hojas.
const reportHeaderHeight = 100.0;

/// Alto de hoja que cubre cada marca de agua.
const _every = 620.0;

/// Marca de agua de los reportes: el símbolo de AvanzarFIT, muy transparente y
/// detrás del contenido. En las hojas largas se repite.
class ReportWatermark extends StatelessWidget {
  const ReportWatermark({super.key, this.dark = false, this.top = 0, required this.child});
  final bool dark;

  /// Alto del encabezado, donde no va la marca.
  final double top;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          Positioned.fill(
            top: top,
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (context, box) => Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (var i = 0; i < (box.maxHeight / _every).round().clamp(1, 1000); i++)
                      // Una hoja muy corta la encoge en vez de desbordarse.
                      Flexible(
                        child: Image(
                          image: _symbol,
                          width: box.maxWidth * 0.62,
                          opacity: AlwaysStoppedAnimation(dark ? 0.09 : 0.08),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          child,
        ],
      );
}

/// El logo con el nombre, arriba a la derecha de cada reporte.
class ReportLogo extends StatelessWidget {
  const ReportLogo({super.key, this.dark = false});
  final bool dark;

  @override
  Widget build(BuildContext context) => Image(
        key: const Key('report.logo'),
        image: dark ? _onDark : _onLight,
        width: 72,
        semanticLabel: 'AvanzarFIT',
      );
}

/// Espera a que el logo esté cargado y pintado en [boundary], para que la
/// imagen que se comparte nunca salga sin él.
Future<RenderRepaintBoundary> brandedBoundary(GlobalKey boundary) async {
  final context = boundary.currentContext!;
  await Future.wait([for (final i in const [_symbol, _onLight, _onDark]) precacheImage(i, context)]);
  await WidgetsBinding.instance.endOfFrame;
  return boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
}
