import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Contenido provisional de una sección que se construye en etapas
/// posteriores: ícono, descripción y la marca "Próximamente".
class PlaceholderSection extends StatelessWidget {
  const PlaceholderSection({
    super.key,
    required this.icon,
    required this.description,
  });

  final IconData icon;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 64, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 12),
              Chip(label: Text(AppLocalizations.of(context).comingSoon)),
            ],
          ),
        ),
      ),
    );
  }
}
