import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ficha de técnica de un ejercicio, en un idioma.
class Technique {
  const Technique({required this.steps, required this.errors, required this.tip});
  final List<String> steps;
  final List<String> errors;
  final String tip;
}

/// Fichas del catálogo base (assets/technique/technique.json), por la clave
/// del ejercicio. No todos los ejercicios tienen ficha.
class TechniqueCatalog {
  const TechniqueCatalog(this._byKey);
  static const empty = TechniqueCatalog({});
  static const assetPath = 'assets/technique/technique.json';

  final Map<String, Map<String, Technique>> _byKey;

  factory TechniqueCatalog.parse(String text) {
    Technique one(Map<String, dynamic> m) => Technique(
          steps: (m['steps'] as List).cast<String>(),
          errors: (m['errors'] as List).cast<String>(),
          tip: m['tip'] as String,
        );
    final data = jsonDecode(text) as Map<String, dynamic>;
    return TechniqueCatalog({
      for (final e in data.entries)
        e.key: {
          for (final t in (e.value as Map<String, dynamic>).entries) t.key: one(t.value as Map<String, dynamic>),
        },
    });
  }

  Iterable<String> get keys => _byKey.keys;

  /// Los ejercicios propios no tienen clave ni ficha.
  bool has(String? builtinKey) => _byKey.containsKey(builtinKey);

  Technique? of(String? builtinKey, String languageCode) {
    final t = _byKey[builtinKey];
    return t == null ? null : t[languageCode] ?? t['es'];
  }
}

final _techniqueFileProvider = FutureProvider<TechniqueCatalog>((ref) async {
  // Con bytes y no con loadString, que para archivos grandes usa otro isolate.
  final bytes = await rootBundle.load(TechniqueCatalog.assetPath);
  return TechniqueCatalog.parse(utf8.decode(Uint8List.sublistView(bytes)));
});

/// Fichas de técnica (vacío mientras carga).
final techniqueProvider = Provider<TechniqueCatalog>(
    (ref) => ref.watch(_techniqueFileProvider).value ?? TechniqueCatalog.empty);
