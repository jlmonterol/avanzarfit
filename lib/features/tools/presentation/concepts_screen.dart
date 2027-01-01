import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/domain/exercise_search.dart';
import '../domain/concepts.dart';
import 'concept_art.dart';

String _topicLabel(AppLocalizations l, ConceptTopic? t) => switch (t) {
      null => l.conceptsTopicAll,
      ConceptTopic.strength => l.conceptsTopicStrength,
      ConceptTopic.progression => l.conceptsTopicProgression,
      ConceptTopic.timerCardio => l.conceptsTopicTimer,
      ConceptTopic.nutritionBody => l.conceptsTopicNutrition,
    };

String _routeForTarget(ConceptAppTarget t) => switch (t) {
      ConceptAppTarget.oneRm => Routes.toolOneRm,
      ConceptAppTarget.creatine => Routes.toolCreatine,
      ConceptAppTarget.energy => Routes.toolEnergy,
      ConceptAppTarget.nutrition => Routes.toolNutrition,
      ConceptAppTarget.bilbo => Routes.bilbo,
      ConceptAppTarget.css => Routes.toolCss,
      ConceptAppTarget.timer => Routes.timer,
      ConceptAppTarget.body => Routes.body,
      ConceptAppTarget.measurements => Routes.measurements,
      ConceptAppTarget.goals => Routes.goals,
      ConceptAppTarget.routines => Routes.routines,
      ConceptAppTarget.settings => Routes.settings,
    };

bool _isShellRoute(ConceptAppTarget t) =>
    t == ConceptAppTarget.timer || t == ConceptAppTarget.routines || t == ConceptAppTarget.settings;

/// Herramientas → Conceptos de entrenamiento: buscador, filtros por área e
/// índice alfabético A–Z. En pantallas anchas muestra maestro-detalle.
class ConceptsScreen extends StatefulWidget {
  const ConceptsScreen({super.key});

  @override
  State<ConceptsScreen> createState() => _ConceptsScreenState();
}

class _ConceptsScreenState extends State<ConceptsScreen> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  final _letterKeys = <String, GlobalKey>{};
  String _query = '';
  ConceptTopic? _topic;
  String? _selectedKey;

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  GlobalKey _keyForLetter(String letter) => _letterKeys.putIfAbsent(letter, GlobalKey.new);

  Future<void> _jumpToLetter(String letter) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final ctx = _letterKeys[letter]?.currentContext;
    if (ctx == null) return;
    await Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final wide = MediaQuery.sizeOf(context).width >= 920;

    final base = sortedConcepts(lang, topic: _topic);
    final tokens = searchTokens(_query);
    final List<TrainingConcept> visible;
    if (tokens.isEmpty) {
      visible = base;
    } else {
      final scored = [
        for (final c in base)
          if (conceptSearchScore(tokens, c, lang) case final s when s > 0) (c, s),
      ]..sort((a, b) {
          final cmp = b.$2.compareTo(a.$2);
          return cmp != 0 ? cmp : conceptSortKey(a.$1, lang).compareTo(conceptSortKey(b.$1, lang));
        });
      visible = [for (final (c, _) in scored) c];
    }

    final letters = <String>[];
    if (tokens.isEmpty) {
      for (final c in visible) {
        final lt = conceptLetter(c, lang);
        if (letters.isEmpty || letters.last != lt) letters.add(lt);
      }
    }

    final activeKey = wide
        ? (visible.any((c) => c.key == _selectedKey)
            ? _selectedKey
            : (visible.isEmpty ? null : visible.first.key))
        : null;

    void openConcept(TrainingConcept c) {
      if (wide) {
        setState(() => _selectedKey = c.key);
      } else {
        context.push(Routes.toolConcept(c.key));
      }
    }

    final rows = <Widget>[];
    String? currentLetter;
    for (final c in visible) {
      final t = c.text(lang);
      if (tokens.isEmpty) {
        final lt = conceptLetter(c, lang);
        if (lt != currentLetter) {
          currentLetter = lt;
          rows.add(Padding(
            key: _keyForLetter(lt),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Row(
              children: [
                Container(
                  key: Key('concepts.section.$lt'),
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    lt,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: cs.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: Divider(color: cs.outlineVariant)),
              ],
            ),
          ));
        }
      }
      final selected = wide && c.key == activeKey;
      rows.add(ListTile(
        key: Key('concept.tile.${c.key}'),
        selected: selected,
        selectedTileColor: cs.secondaryContainer.withValues(alpha: 0.45),
        title: Text(t.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text(t.summary, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (c.art != null) ...[
              Icon(Icons.auto_graph_outlined, size: 18, color: cs.primary),
              const SizedBox(width: 4),
            ],
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: () => openConcept(c),
      ));
    }

    final listPane = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: TextField(
            key: const Key('concepts.search'),
            controller: _search,
            decoration: InputDecoration(
              hintText: l.conceptsSearch,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      key: const Key('concepts.search.clear'),
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _search.clear();
                        setState(() => _query = '');
                      },
                    ),
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              for (final topic in <ConceptTopic?>[null, ...ConceptTopic.values])
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    key: Key('concepts.topic.${topic?.name ?? 'all'}'),
                    label: Text(_topicLabel(l, topic)),
                    selected: _topic == topic,
                    onSelected: (_) => setState(() => _topic = topic),
                  ),
                ),
            ],
          ),
        ),
        if (letters.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: SingleChildScrollView(
              key: const Key('concepts.indexBar'),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  for (final lt in letters)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: ActionChip(
                        key: Key('concepts.index.$lt'),
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        label: Text(lt, style: const TextStyle(fontWeight: FontWeight.w700)),
                        onPressed: () => _jumpToLetter(lt),
                      ),
                    ),
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
          child: Text(
            l.conceptsCount(visible.length),
            key: const Key('concepts.count'),
            style: theme.textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
        Expanded(
          child: rows.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(l.conceptsEmpty, textAlign: TextAlign.center),
                  ),
                )
              : SingleChildScrollView(
                  key: const Key('concepts.list'),
                  controller: _scroll,
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: rows,
                  ),
                ),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.toolConcepts)),
      body: wide
          ? Row(
              children: [
                SizedBox(width: 400, child: listPane),
                const VerticalDivider(width: 1),
                Expanded(
                  child: activeKey == null
                      ? const SizedBox.shrink()
                      : ConceptDetailView(
                          key: ValueKey(activeKey),
                          conceptKey: activeKey,
                          showHeaderTitle: true,
                          onSelectRelated: (k) => setState(() {
                            _topic = null;
                            _query = '';
                            _search.clear();
                            _selectedKey = k;
                          }),
                        ),
                ),
              ],
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: listPane,
              ),
            ),
    );
  }
}

/// Pantalla individual de un concepto en celulares y pantallas estrechas.
class ConceptDetailScreen extends StatelessWidget {
  const ConceptDetailScreen({super.key, required this.conceptKey});
  final String conceptKey;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final c = conceptByKey[conceptKey];
    return Scaffold(
      appBar: AppBar(title: Text(c?.text(lang).title ?? '')),
      body: c == null
          ? const SizedBox.shrink()
          : ConceptDetailView(
              conceptKey: conceptKey,
              onSelectRelated: (k) => context.push(Routes.toolConcept(k)),
            ),
    );
  }
}

/// Vista completa de la ficha de un concepto.
class ConceptDetailView extends StatelessWidget {
  const ConceptDetailView({
    super.key,
    required this.conceptKey,
    this.showHeaderTitle = false,
    required this.onSelectRelated,
  });

  final String conceptKey;
  final bool showHeaderTitle;
  final ValueChanged<String> onSelectRelated;

  @override
  Widget build(BuildContext context) {
    final c = conceptByKey[conceptKey];
    if (c == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final t = c.text(lang);

    Widget sectionCard({
      required IconData icon,
      required String title,
      required List<Widget> children,
      Color? background,
      Color? foreground,
      Key? cardKey,
    }) =>
        Card(
          key: cardKey,
          color: background,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 20, color: foreground ?? cs.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...children,
              ],
            ),
          ),
        );

    return ListView(
      key: Key('concept.detail.${c.key}'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showHeaderTitle) ...[
                  Text(t.title, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text(_topicLabel(l, c.topic)),
                  ),
                ),
                const SizedBox(height: 8),
                sectionCard(
                  icon: Icons.lightbulb_outline,
                  title: l.conceptSummaryTitle,
                  background: cs.primaryContainer.withValues(alpha: 0.55),
                  children: [
                    Text(t.summary, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500)),
                  ],
                ),
                if (c.art != null) ...[
                  const SizedBox(height: 8),
                  ConceptArtCard(art: c.art!),
                ],
                const SizedBox(height: 8),
                sectionCard(
                  icon: Icons.menu_book_outlined,
                  title: l.conceptDetailTitle,
                  children: [
                    for (var i = 0; i < t.body.length; i++) ...[
                      if (i > 0) const SizedBox(height: 10),
                      Text(t.body[i], style: theme.textTheme.bodyLarge),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                sectionCard(
                  icon: Icons.bolt_outlined,
                  title: l.conceptExampleTitle,
                  children: [
                    Text(t.example, style: theme.textTheme.bodyLarge),
                  ],
                ),
                const SizedBox(height: 8),
                sectionCard(
                  cardKey: const Key('concept.inApp'),
                  icon: Icons.phone_android_outlined,
                  title: l.conceptInAppTitle,
                  background: cs.secondaryContainer.withValues(alpha: 0.65),
                  children: [
                    Text(t.inApp, style: theme.textTheme.bodyLarge),
                    if (c.target != null) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilledButton.tonalIcon(
                          key: Key('concept.open.${c.target!.name}'),
                          icon: const Icon(Icons.open_in_new, size: 18),
                          label: Text(l.conceptOpenTool(c.target!.name)),
                          onPressed: () {
                            final route = _routeForTarget(c.target!);
                            _isShellRoute(c.target!) ? context.go(route) : context.push(route);
                          },
                        ),
                      ),
                    ],
                  ],
                ),
                if (t.caution != null) ...[
                  const SizedBox(height: 8),
                  sectionCard(
                    cardKey: const Key('concept.caution'),
                    icon: Icons.health_and_safety_outlined,
                    title: l.techniqueTip,
                    background: cs.tertiaryContainer.withValues(alpha: 0.6),
                    foreground: cs.onTertiaryContainer,
                    children: [
                      Text(t.caution!, style: theme.textTheme.bodyMedium?.copyWith(color: cs.onTertiaryContainer)),
                    ],
                  ),
                ],
                if (c.related.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(l.conceptRelatedTitle, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final relKey in c.related)
                        if (conceptByKey[relKey] case final rel?)
                          ActionChip(
                            key: Key('concept.related.$relKey'),
                            label: Text(rel.text(lang).title),
                            onPressed: () => onSelectRelated(relKey),
                          ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                Text(l.conceptDisclaimer, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
