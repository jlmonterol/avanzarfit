import 'package:material_ui/material_ui.dart';

/// Un apartado de Inicio: sin tarjeta, separado del anterior por una línea.
class HomeSection extends StatelessWidget {
  const HomeSection({super.key, this.onTap, required this.child});
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(height: 1),
          InkWell(
            onTap: onTap,
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 16), child: child),
          ),
        ],
      );
}
