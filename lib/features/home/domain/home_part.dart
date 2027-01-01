/// Apartados de Inicio que se pueden mostrar o quitar, en el orden en que se
/// eligen. La rutina de hoy y los accesos rápidos se ven siempre.
enum HomePart {
  week,
  next,
  goals,
  food,
  last,
  tip;

  /// Lo que no se reconoce se ignora.
  static Set<HomePart> decode(String text) =>
      {for (final name in text.split(',')) ?HomePart.values.asNameMap()[name]};

  static String encode(Set<HomePart> parts) => [
        for (final p in HomePart.values)
          if (parts.contains(p)) p.name,
      ].join(',');
}
