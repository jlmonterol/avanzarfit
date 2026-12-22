import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/discipline_icon.dart';
import '../../../l10n/app_localizations.dart';
import '../data/catalog_repository.dart';
import '../data/technique_repository.dart';
import 'muscle_figure.dart';

/// Cómo se hace un ejercicio: músculos, pasos, errores comunes y un consejo
/// de seguridad.
class TechniqueScreen extends ConsumerWidget {
  const TechniqueScreen({super.key, required this.builtinKey});

  /// Clave del ejercicio en el catálogo base.
  final String builtinKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final names = ref.watch(catalogNamesProvider);
    final seed = ref.watch(seedCatalogProvider).value;
    final technique = ref.watch(techniqueProvider).of(builtinKey, lang);
    final exercise = seed?.exercises.where((e) => e.key == builtinKey).firstOrNull;
    if (technique == null || exercise == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }

    Widget card(IconData icon, String title, List<Widget> children, {Color? color}) => Card(
          color: color,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(icon, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
                  ],
                ),
                const SizedBox(height: 8),
                ...children,
              ],
            ),
          ),
        );

    Widget line(Widget lead, String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              lead,
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.techniqueTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(names.lookup(builtinKey, lang) ?? '',
                      textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 12),
                  if (exercise.groups.isEmpty)
                    Center(
                        child: DisciplineIcon(exercise.discipline, size: 56, color: theme.colorScheme.primary))
                  else
                    MuscleSummary(groups: exercise.groups, nameOf: (g) => names.lookup(g, lang) ?? g),
                  const SizedBox(height: 12),
                  card(Icons.format_list_numbered, l.techniqueSteps, [
                    for (final (i, s) in technique.steps.indexed)
                      line(
                        CircleAvatar(
                          radius: 13,
                          backgroundColor: theme.colorScheme.primary,
                          child: Text('${i + 1}',
                              textScaler: TextScaler.noScaling,
                              style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onPrimary)),
                        ),
                        s,
                      ),
                  ]),
                  card(Icons.report_gmailerrorred, l.techniqueErrors, [
                    for (final e in technique.errors)
                      line(Icon(Icons.close, size: 20, color: theme.colorScheme.error), e),
                  ]),
                  card(Icons.health_and_safety_outlined, l.techniqueTip, [
                    Text(technique.tip, key: const Key('technique.tip'), style: theme.textTheme.bodyLarge),
                  ], color: theme.colorScheme.secondaryContainer),
                  const SizedBox(height: 8),
                  Text(l.techniqueNote, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
