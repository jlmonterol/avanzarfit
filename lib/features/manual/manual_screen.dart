import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../l10n/app_localizations.dart';
import 'manual.dart';
import 'manual_blocks.dart';

const _icons = <String, IconData>{
  'inicio-rapido': Icons.rocket_launch_outlined,
  'inicio': Icons.home_outlined,
  'rutinas': Icons.list_alt,
  'programacion': Icons.calendar_month_outlined,
  'ejercicios': Icons.fitness_center,
  'entrenar': Icons.check_circle_outline,
  'timer': Icons.timer_outlined,
  'progreso': Icons.show_chart,
  'metas': Icons.flag_outlined,
  'logros': Icons.emoji_events_outlined,
  'cuerpo': Icons.accessibility_new,
  'informe': Icons.summarize_outlined,
  'herramientas': Icons.handyman_outlined,
  'ajustes': Icons.settings_outlined,
  'preguntas': Icons.help_outline,
};

String _lang(BuildContext context) => Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'es';

/// Carga el manual en el idioma de la app y lo entrega a [builder].
class _WithManual extends StatefulWidget {
  const _WithManual({required this.builder});
  final Widget Function(BuildContext context, Manual manual) builder;

  @override
  State<_WithManual> createState() => _WithManualState();
}

class _WithManualState extends State<_WithManual> {
  String? _loaded;
  late Future<Manual> _manual;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = _lang(context);
    if (lang != _loaded) {
      _loaded = lang;
      _manual = Manual.load(lang);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: _manual,
        builder: (context, snap) => snap.hasData ? widget.builder(context, snap.data!) : const SizedBox.shrink(),
      );
}

/// Índice del manual, con buscador.
class ManualScreen extends StatefulWidget {
  const ManualScreen({super.key});

  @override
  State<ManualScreen> createState() => _ManualScreenState();
}

class _ManualScreenState extends State<ManualScreen> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.manualTitle)),
      body: _WithManual(builder: (context, manual) {
        final searching = _query.text.trim().isNotEmpty;
        final hits = searching ? manual.search(_query.text) : const <ManualHit>[];
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: TextField(
                    key: const Key('manual.search'),
                    controller: _query,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: l.manualSearch,
                      prefixIcon: const Icon(Icons.search),
                      border: const OutlineInputBorder(),
                      suffixIcon: _query.text.isEmpty
                          ? null
                          : IconButton(
                              key: const Key('manual.search.clear'),
                              tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                              icon: const Icon(Icons.close),
                              onPressed: () => setState(_query.clear),
                            ),
                    ),
                  ),
                ),
                Expanded(
                  child: searching && hits.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(l.manualNoResults, textAlign: TextAlign.center),
                        )
                      : ListView(
                          key: ValueKey(searching),
                          padding: const EdgeInsets.only(bottom: 24),
                          children: [
                            if (searching)
                              for (final h in hits)
                                ListTile(
                                  key: Key('manual.hit.${h.section.id}.${h.anchor ?? ''}'),
                                  leading: Icon(_icons[h.section.id]),
                                  title: Text(h.title),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (h.title != h.section.title)
                                        Text(h.section.title,
                                            style: theme.textTheme.labelMedium
                                                ?.copyWith(color: theme.colorScheme.primary)),
                                      if (h.snippet.isNotEmpty)
                                        Text(h.snippet, maxLines: 2, overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                  onTap: () => context.push(Routes.manualSection(h.section.id, h.anchor)),
                                )
                            else
                              for (final s in manual.sections)
                                ListTile(
                                  key: Key('manual.section.${s.id}'),
                                  leading: Icon(_icons[s.id], color: theme.colorScheme.primary),
                                  title: Text(s.title),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () => context.push(Routes.manualSection(s.id)),
                                ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

/// Una sección del manual. Si trae [anchor], se abre en ese subtítulo.
class ManualSectionScreen extends StatelessWidget {
  const ManualSectionScreen({super.key, required this.sectionId, this.anchor});
  final String sectionId;
  final String? anchor;

  @override
  Widget build(BuildContext context) {
    return _WithManual(builder: (context, manual) {
      final i = manual.sections.indexWhere((s) => s.id == sectionId);
      final section = manual.sections[i < 0 ? 0 : i];
      return Scaffold(
        appBar: AppBar(title: Text(section.title)),
        body: ManualSectionBody(
          key: ValueKey('${_lang(context)}.${section.id}.$anchor'),
          manual: manual,
          section: section,
          anchor: anchor,
        ),
      );
    });
  }
}
