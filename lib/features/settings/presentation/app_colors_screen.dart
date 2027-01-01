import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';

String appColorName(AppLocalizations l, AppColor c) => switch (c) {
      AppColor.green => l.appColorGreen,
      AppColor.ocean => l.appColorOcean,
      AppColor.turquoise => l.appColorTurquoise,
      AppColor.lavender => l.appColorLavender,
      AppColor.raspberry => l.appColorRaspberry,
      AppColor.red => l.appColorRed,
      AppColor.sunset => l.appColorSunset,
      AppColor.amber => l.appColorAmber,
      AppColor.graphite => l.appColorGraphite,
    };

/// Elegir el tema de colores de toda la app. Se aplica al tocarlo.
class AppColorsScreen extends ConsumerWidget {
  const AppColorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final selected = AppColor.byName(ref.watch(settingsProvider).value?.appColor);
    final db = ref.read(databaseProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.appColorsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.appColorsHint, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  LayoutBuilder(builder: (context, box) {
                    // Dos columnas en el celular, tres si hay espacio.
                    final columns = box.maxWidth >= 480 ? 3 : 2;
                    final width = ((box.maxWidth - 12 * (columns - 1)) / columns).floorToDouble();
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final c in AppColor.values)
                          SizedBox(
                            width: width,
                            child: _ColorCard(
                              color: c,
                              selected: c == selected,
                              onTap: () => db.updateSettings(AppSettingsCompanion(appColor: Value(c.name))),
                            ),
                          ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorCard extends StatelessWidget {
  const _ColorCard({required this.color, required this.selected, required this.onTap});
  final AppColor color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final s = color.scheme(theme.brightness);
    return Semantics(
      selected: selected,
      button: true,
      child: Card(
        key: Key('appColor.${color.name}'),
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: selected ? cs.primary : cs.outlineVariant, width: selected ? 3 : 1),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 44,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (c, flex) in [
                          (s.primary, 2),
                          (s.primaryContainer, 1),
                          (s.secondaryContainer, 1),
                          (s.tertiaryContainer, 1),
                        ])
                          Expanded(flex: flex, child: ColoredBox(color: c)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: Text(appColorName(AppLocalizations.of(context), color), style: theme.textTheme.titleSmall)),
                    Icon(selected ? Icons.check_circle : Icons.circle_outlined,
                        size: 20, color: selected ? cs.primary : cs.outline),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
