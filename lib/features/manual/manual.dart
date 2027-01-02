import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../catalog/domain/exercise_search.dart';

/// Un bloque del manual: párrafo, título, lista, tabla, capturas, etc.
/// `assets/manual/<idioma>.json` sale de la misma fuente que el manual en HTML;
/// `<idioma>_ios.json` es la versión de iPhone, que no nombra otras plataformas.
typedef ManualBlock = Map<String, dynamic>;

class ManualSection {
  ManualSection(this.id, this.title, this.blocks);
  final String id;
  final String title;
  final List<ManualBlock> blocks;
}

/// Un resultado de la búsqueda. [anchor] es el subtítulo o la pregunta donde
/// está; null si es el comienzo de la sección.
class ManualHit {
  ManualHit(this.section, this.anchor, this.title, this.snippet);
  final ManualSection section;
  final String? anchor;
  final String title;
  final String snippet;
}

/// Ancla de la pregunta número [i] (posición del bloque en su sección).
String faqAnchor(int i) => 'faq-$i';

/// Quita `<b>`, `<code>` y enlaces, y resuelve las entidades.
String manualPlain(String s) => manualUnescape(s.replaceAll(RegExp(r'<[^>]+>'), ''));

String manualUnescape(String s) =>
    s.replaceAll('&lt;', '<').replaceAll('&gt;', '>').replaceAll('&quot;', '"').replaceAll('&amp;', '&');

class Manual {
  Manual(this.sections);
  final List<ManualSection> sections;

  static final _cache = <String, Manual>{};

  static Future<Manual> load(String lang) async {
    final name = defaultTargetPlatform == TargetPlatform.iOS ? '${lang}_ios' : lang;
    if (_cache[name] case final manual?) return manual;
    final data = await rootBundle.load('assets/manual/$name.json');
    return _cache[name] = Manual.parse(utf8.decode(Uint8List.sublistView(data)));
  }

  factory Manual.parse(String source) => Manual([
        for (final s in jsonDecode(source) as List)
          ManualSection(s['id'] as String, s['title'] as String, (s['blocks'] as List).cast<ManualBlock>()),
      ]);

  /// Sección que contiene [id], que puede ser suyo o de uno de sus subtítulos.
  ManualSection? sectionOf(String id) {
    for (final s in sections) {
      if (s.id == id || s.blocks.any((b) => b['t'] == 'h' && b['id'] == id)) return s;
    }
    return null;
  }

  late final List<({ManualSection section, String? anchor, String title, String text})> _parts = [
    for (final s in sections) ..._split(s),
  ];

  static Iterable<({ManualSection section, String? anchor, String title, String text})> _split(
      ManualSection s) sync* {
    String? anchor;
    var title = s.title;
    var text = <String>[];
    for (final (i, b) in s.blocks.indexed) {
      if (b['t'] == 'faq') {
        yield (section: s, anchor: faqAnchor(i), title: manualPlain(b['q'] as String), text: _text(b['x']));
      } else if (b['t'] == 'h') {
        yield (section: s, anchor: anchor, title: title, text: text.join(' '));
        anchor = b['id'] as String;
        title = manualPlain(b['x'] as String);
        text = [];
      } else if (b['t'] != 'shots') {
        text.add(_text([b['x'], b['head'], b['rows'], b['items']]));
      }
    }
    yield (section: s, anchor: anchor, title: title, text: text.join(' '));
  }

  static String _text(Object? o) => switch (o) {
        final String s => manualPlain(s),
        final List<dynamic> l => l.map(_text).where((s) => s.isNotEmpty).join(' '),
        _ => '',
      };

  /// Partes que tienen todas las palabras; primero las que las tienen en el
  /// título.
  List<ManualHit> search(String query) {
    // "medallas" también encuentra "medalla".
    final tokens = [
      for (final t in searchTokens(query)) t.length > 4 && t.endsWith('s') ? t.substring(0, t.length - 1) : t,
    ];
    if (tokens.isEmpty) return const [];
    bool has(String text, String token) =>
        normalizeSearch(text).split(' ').any((w) => w.startsWith(token));
    final inTitle = <ManualHit>[], inText = <ManualHit>[];
    for (final p in _parts) {
      final all = '${p.title} ${p.text}';
      if (!tokens.every((t) => has(all, t))) continue;
      final words = p.text.split(' ');
      final at = words.indexWhere((w) => tokens.any((t) => has(w, t)));
      final from = at < 6 ? 0 : at - 5;
      final snippet = '${from > 0 ? '… ' : ''}${words.skip(from).take(22).join(' ')}'
          '${words.length > from + 22 ? ' …' : ''}';
      (tokens.every((t) => has(p.title, t)) ? inTitle : inText)
          .add(ManualHit(p.section, p.anchor, p.title, snippet));
    }
    return [...inTitle, ...inText];
  }
}
