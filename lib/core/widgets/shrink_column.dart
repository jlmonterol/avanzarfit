import 'package:material_ui/material_ui.dart';

/// Columna centrada que se reduce en bloque si no cabe en el alto
/// disponible (pantallas bajas o el teléfono acostado).
class ShrinkColumn extends StatelessWidget {
  const ShrinkColumn({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) => FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: box.maxWidth,
            child: Column(mainAxisSize: MainAxisSize.min, children: children),
          ),
        ),
      );
}
