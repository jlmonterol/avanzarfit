/// Búsqueda de ejercicios que no distingue mayúsculas, tildes ni el orden de
/// las palabras: "press banca inclinado" encuentra "Press inclinado con
/// barra" si alguno de sus nombres (o alternativos) tiene todas las palabras.
library;

const _accents = {
  'á': 'a', 'à': 'a', 'ä': 'a', 'â': 'a',
  'é': 'e', 'è': 'e', 'ë': 'e', 'ê': 'e',
  'í': 'i', 'ì': 'i', 'ï': 'i', 'î': 'i',
  'ó': 'o', 'ò': 'o', 'ö': 'o', 'ô': 'o',
  'ú': 'u', 'ù': 'u', 'ü': 'u', 'û': 'u',
  'ñ': 'n', 'ç': 'c',
};

/// Palabras que no ayudan a buscar.
const _stopWords = {'de', 'del', 'la', 'el', 'los', 'las', 'con', 'en', 'a', 'al', 'y', 'the', 'with', 'on'};

/// Minúsculas, sin tildes y con guiones y signos como espacios.
String normalizeSearch(String s) {
  final lower = s.toLowerCase();
  final out = StringBuffer();
  for (final ch in lower.split('')) {
    final c = _accents[ch] ?? ch;
    out.write(RegExp(r'[a-z0-9]').hasMatch(c) ? c : ' ');
  }
  return out.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Palabras de búsqueda de [query], sin las de relleno.
List<String> searchTokens(String query) {
  final words = normalizeSearch(query).split(' ').where((w) => w.isNotEmpty).toList();
  final useful = words.where((w) => !_stopWords.contains(w)).toList();
  return useful.isEmpty ? words : useful;
}

/// Qué tan bien coincide un ejercicio con la búsqueda: 0 = no coincide.
/// De mayor a menor: nombre principal exacto, otro nombre exacto (ej.
/// "dips"), nombre principal que empieza igual, nombre principal con todas
/// las palabras, y otro nombre con todas las palabras.
int searchScore(List<String> tokens, String mainName, Iterable<String> otherNames) {
  if (tokens.isEmpty) return 1;
  bool matches(String name) {
    final words = normalizeSearch(name).split(' ');
    return tokens.every((t) => words.any((w) => w.startsWith(t)) || _plural(t, words));
  }

  final main = normalizeSearch(mainName);
  final query = tokens.join(' ');
  if (searchTokens(mainName).join(' ') == query) return 5;
  if (otherNames.any((n) => searchTokens(n).join(' ') == query)) return 4;
  if (matches(mainName)) return main.startsWith(tokens.first) ? 3 : 2;
  for (final n in otherNames) {
    if (matches(n)) return 1;
  }
  return 0;
}

/// "fondo" coincide con "fondos" y viceversa ("dominada" ↔ "dominadas").
bool _plural(String token, List<String> words) {
  if (token.length < 4) return false;
  final singular = token.endsWith('s') ? token.substring(0, token.length - 1) : token;
  return words.any((w) => w == singular || w == '${singular}s' || w == '${singular}es');
}
