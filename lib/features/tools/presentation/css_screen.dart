import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/units.dart';
import '../../../core/widgets/number_field.dart';
import '../../../data/db/database_provider.dart';
import '../../../data/db/enums.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/css.dart';

/// Calculadora de velocidad crítica de nado (CSS) y ritmos por zona.
class CssScreen extends ConsumerStatefulWidget {
  const CssScreen({super.key});

  @override
  ConsumerState<CssScreen> createState() => _CssScreenState();
}

class _CssScreenState extends ConsumerState<CssScreen> {
  final _t400 = TextEditingController();
  final _t200 = TextEditingController();

  @override
  void initState() {
    super.initState();
    // El resultado se recalcula mientras se escribe.
    for (final c in [_t400, _t200]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _t400.dispose();
    _t200.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final unit = Units.poolLabel(ref.watch(settingsProvider).value?.poolUnit ?? PoolUnit.m);
    final a = parseMinSec(_t400.text), b = parseMinSec(_t200.text);
    final css = a == null || b == null ? null : cssPer100(a, b);
    String pace(double s) => '${clockText(s.round())} /100 $unit';
    String range(CssZone z) => '${clockText(z.fromS.round())} – ${clockText(z.toS.round())}';

    return Scaffold(
      // El nombre completo no cabe en la barra del celular: va arriba del
      // contenido, donde puede ocupar dos líneas.
      appBar: AppBar(title: Text(l.cssShortTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.cssTitle, key: const Key('css.title'), style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(l.cssIntro, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(
                      child: ClockField(
                          key: const Key('css.t400'), controller: _t400, label: '${l.css400} (m:ss)'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ClockField(
                          key: const Key('css.t200'), controller: _t200, label: '${l.css200} (m:ss)'),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  if (a != null && b != null && css == null)
                    Text(l.cssInvalid, style: TextStyle(color: theme.colorScheme.error)),
                  if (css != null) ...[
                    Card(
                      color: theme.colorScheme.primaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text(l.cssResult, style: theme.textTheme.titleMedium),
                            Text(pace(css),
                                key: const Key('css.result'),
                                style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text(l.cssSendOff(clockText(cssSendOff(css))), textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(l.cssZones, style: theme.textTheme.titleMedium),
                    Builder(builder: (context) {
                      final z = cssZones(css);
                      return Column(children: [
                        for (final (name, zone) in [
                          (l.cssZoneEasy, z.easy),
                          (l.cssZoneEndurance, z.endurance),
                          (l.cssZoneThreshold, z.threshold),
                          (l.cssZoneVo2, z.vo2),
                        ])
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(name),
                            trailing: Text('${range(zone)} /100 $unit', style: theme.textTheme.titleSmall),
                          ),
                      ]);
                    }),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
