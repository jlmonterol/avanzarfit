import 'package:flutter/gestures.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../l10n/app_localizations.dart';
import 'manual.dart';

/// Texto de una sección, con sus capturas, tablas y enlaces.
class ManualSectionBody extends StatefulWidget {
  const ManualSectionBody({super.key, required this.manual, required this.section, this.anchor});
  final Manual manual;
  final ManualSection section;
  final String? anchor;

  @override
  State<ManualSectionBody> createState() => _ManualSectionBodyState();
}

class _ManualSectionBodyState extends State<ManualSectionBody> {
  final _anchors = <String, GlobalKey>{};

  @override
  void initState() {
    super.initState();
    final anchor = widget.anchor;
    if (anchor != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _show(anchor, Duration.zero));
    }
  }

  void _show(String anchor, Duration duration) {
    final target = _anchors[anchor]?.currentContext;
    if (target != null && target.mounted) Scrollable.ensureVisible(target, duration: duration);
  }

  void _open(String id) {
    if (_anchors.containsKey(id)) {
      _show(id, const Duration(milliseconds: 300));
      return;
    }
    final section = widget.manual.sectionOf(id);
    if (section == null) return;
    context.push(Routes.manualSection(section.id, section.id == id ? null : id));
  }

  Widget _text(String s, [TextStyle? style]) => _RichText(s, style: style, onLink: _open);

  Widget _bullet(String mark, String s, TextStyle? style, {double left = 4}) => Padding(
        padding: EdgeInsets.only(left: left, bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 22),
              child: Text(mark, style: style),
            ),
            const SizedBox(width: 4),
            Expanded(child: _text(s, style)),
          ],
        ),
      );

  Widget _list(List<dynamic> items, bool numbered, TextStyle? style) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, item) in items.indexed) ...[
            _bullet(numbered ? '${i + 1}.' : '•', (item is List ? item.first : item) as String, style),
            if (item is List)
              for (final sub in item.skip(1)) _bullet('–', sub as String, style, left: 30),
          ],
        ],
      );

  Widget _table(ManualBlock b, ThemeData theme, TextStyle? style) {
    final rows = [for (final r in b['rows'] as List) (r as List).cast<String>()];
    final bold = style?.copyWith(fontWeight: FontWeight.w600);
    return LayoutBuilder(builder: (context, box) {
      if (box.maxWidth < 560 || MediaQuery.textScalerOf(context).scale(1) > 1.3) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final r in rows) ...[
              const SizedBox(height: 8),
              for (final (i, cell) in r.indexed) _text(cell, i == 0 ? bold : style),
              const SizedBox(height: 8),
              const Divider(height: 1),
            ],
          ],
        );
      }
      Widget cell(String s, TextStyle? style) =>
          Padding(padding: const EdgeInsets.fromLTRB(0, 10, 14, 10), child: _text(s, style));
      return Table(
        columnWidths: {0: const FlexColumnWidth(2), rows.first.length - 1: const FlexColumnWidth(3)},
        defaultColumnWidth: const FlexColumnWidth(2),
        border: TableBorder(
          horizontalInside: BorderSide(color: theme.colorScheme.outlineVariant),
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        children: [
          TableRow(children: [
            for (final h in b['head'] as List)
              cell(h as String, theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ]),
          for (final r in rows)
            TableRow(children: [for (final (i, c) in r.indexed) cell(c, i == 0 ? bold : style)]),
        ],
      );
    });
  }

  Widget _shots(ManualBlock b, ThemeData theme) {
    final wide = b['wide'] == true;
    final lang = Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'es';
    return LayoutBuilder(builder: (context, box) {
      final width = wide ? box.maxWidth : ((box.maxWidth - 12) / 2).clamp(0.0, 200.0);
      return Wrap(
        spacing: 12,
        runSpacing: 16,
        children: [
          for (final item in b['items'] as List)
            SizedBox(
              width: width,
              child: _Shot(
                asset: 'assets/manual/$lang/${item[0]}.webp',
                caption: item[1] as String,
                ratio: wide ? 1400 / 887 : 0.5,
                width: width,
              ),
            ),
        ],
      );
    });
  }

  Widget _block(int i, ManualBlock b, ThemeData theme) {
    final cs = theme.colorScheme;
    final style = theme.textTheme.bodyLarge?.copyWith(height: 1.45);
    final x = b['x'] as String?;
    switch (b['t']) {
      case 'h':
        return Padding(
          key: _anchors.putIfAbsent(b['id'] as String, GlobalKey.new),
          padding: const EdgeInsets.only(top: 16),
          child: Semantics(
            header: true,
            child: _text(x!, theme.textTheme.titleLarge?.copyWith(color: cs.primary)),
          ),
        );
      case 'note' || 'warn':
        final warn = b['t'] == 'warn';
        return DecoratedBox(
          decoration: BoxDecoration(
            color: warn ? cs.errorContainer : cs.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: _text(x!, style?.copyWith(color: warn ? cs.onErrorContainer : cs.onPrimaryContainer)),
          ),
        );
      case 'ul' || 'ol':
        return _list(b['items'] as List, b['t'] == 'ol', style);
      case 'table':
        return _table(b, theme, style);
      case 'shots':
        return _shots(b, theme);
      case 'faq':
        final anchor = faqAnchor(i);
        return ExpansionTile(
          key: _anchors.putIfAbsent(anchor, GlobalKey.new),
          initiallyExpanded: widget.anchor == anchor,
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          title: Text(manualPlain(b['q'] as String), style: style?.copyWith(fontWeight: FontWeight.w600)),
          children: [_text(x!, style)],
        );
      case 'dl':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final d in b['items'] as List) ...[
              _text(d[0] as String, style?.copyWith(fontWeight: FontWeight.w600)),
              _text(d[1] as String, style),
              const SizedBox(height: 10),
            ],
          ],
        );
      case 'rest':
        // Los tres colores de la barra de descanso, con su duración.
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, s) in (b['items'] as List).indexed)
                ColoredBox(
                  color: const [Color(0xFFEF9A9A), Color(0xFFFFB877), Color(0xFF8FD694)][i],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Text(s as String,
                        style: style?.copyWith(color: const Color(0xFF1A1F18), fontWeight: FontWeight.w600)),
                  ),
                ),
            ],
          ),
        );
      default:
        return _text(x!, style);
    }
  }

  Widget _neighbor(ManualSection s, bool next, AppLocalizations l) => OutlinedButton.icon(
        key: Key(next ? 'manual.next' : 'manual.previous'),
        icon: Icon(next ? Icons.arrow_forward : Icons.arrow_back),
        iconAlignment: next ? IconAlignment.end : IconAlignment.start,
        label: Text(s.title),
        onPressed: () => context.pushReplacement(Routes.manualSection(s.id)),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final sections = widget.manual.sections;
    final at = sections.indexOf(widget.section);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, b) in widget.section.blocks.indexed) ...[
                _block(i, b, theme),
                if (b['t'] != 'faq') const SizedBox(height: 12),
              ],
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                runSpacing: 8,
                children: [
                  if (at > 0) _neighbor(sections[at - 1], false, l),
                  if (at < sections.length - 1) _neighbor(sections[at + 1], true, l),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Los símbolos de los botones se dibujan como iconos: no todas las letras de
/// los equipos los traen.
const _symbols = {
  '⋮': Icons.more_vert,
  '▾': Icons.arrow_drop_down,
  '✓': Icons.check,
  '✕': Icons.close,
  'ⓘ': Icons.info_outline,
};

/// Texto con `<b>`, `<code>` y `<a href="#id">`.
class _RichText extends StatefulWidget {
  const _RichText(this.source, {this.style, required this.onLink});
  final String source;
  final TextStyle? style;
  final void Function(String id) onLink;

  @override
  State<_RichText> createState() => _RichTextState();
}

class _RichTextState extends State<_RichText> {
  final _taps = <String, TapGestureRecognizer>{};

  @override
  void dispose() {
    for (final t in _taps.values) {
      t.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.style?.color;
    var bold = false, code = false;
    String? link;
    final spans = <InlineSpan>[];
    for (final m in RegExp(r'<(/?)(\w+)(?: href="#([^"]+)")?>|[⋮▾✓✕ⓘ]|[^<⋮▾✓✕ⓘ]+').allMatches(widget.source)) {
      if (m[2] != null) {
        final open = m[1]!.isEmpty;
        if (m[2] == 'b') bold = open;
        if (m[2] == 'code') code = open;
        if (m[2] == 'a') link = open ? m[3] : null;
        continue;
      }
      final id = link;
      if (_symbols.containsKey(m[0])) {
        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Icon(_symbols[m[0]], size: widget.style?.fontSize, color: base),
        ));
        continue;
      }
      spans.add(TextSpan(
        text: manualUnescape(m[0]!),
        recognizer: id == null
            ? null
            : _taps.putIfAbsent(id, () => TapGestureRecognizer()..onTap = () => widget.onLink(id)),
        style: TextStyle(
          fontWeight: bold ? FontWeight.w700 : null,
          fontFamily: code ? 'monospace' : null,
          fontFamilyFallback: code ? const ['Consolas', 'DejaVu Sans Mono'] : null,
          color: id == null ? base : Theme.of(context).colorScheme.primary,
          decoration: id == null ? null : TextDecoration.underline,
        ),
      ));
    }
    return Text.rich(TextSpan(children: spans), style: widget.style);
  }
}

/// Captura con su descripción. Al tocarla se amplía.
class _Shot extends StatelessWidget {
  const _Shot({required this.asset, required this.caption, required this.ratio, required this.width});
  final String asset;
  final String caption;
  final double ratio;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          label: '${l.manualZoom}: $caption',
          excludeSemantics: true,
          onTap: () => _zoom(context),
          child: Material(
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            child: AspectRatio(
              aspectRatio: ratio,
              child: Ink.image(
                image: ResizeImage(AssetImage(asset),
                    width: (width * MediaQuery.devicePixelRatioOf(context)).round(),
                    policy: ResizeImagePolicy.fit),
                fit: BoxFit.cover,
                child: InkWell(key: Key('manual.shot.$asset'), onTap: () => _zoom(context)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: Text(caption,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ),
      ],
    );
  }

  void _zoom(BuildContext context) => showDialog<void>(
        context: context,
        builder: (context) => Dialog.fullscreen(
          key: const Key('manual.zoom'),
          backgroundColor: Colors.black,
          child: SafeArea(
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      key: const Key('manual.zoom.close'),
                      color: Colors.white,
                      tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(caption, style: const TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: InteractiveViewer(
                    maxScale: 5,
                    child: Center(
                      child: Image.asset(asset, fit: BoxFit.contain, semanticLabel: caption),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
