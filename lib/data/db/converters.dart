import 'package:drift/drift.dart';

import 'enums.dart';

/// Guarda un conjunto de disciplinas como texto separado por comas,
/// ej. "gym,running". Los nombres desconocidos se ignoran al leer.
class DisciplineSetConverter extends TypeConverter<Set<Discipline>, String> {
  const DisciplineSetConverter();

  @override
  Set<Discipline> fromSql(String fromDb) {
    if (fromDb.isEmpty) return {};
    final byName = {for (final d in Discipline.values) d.name: d};
    return fromDb
        .split(',')
        .map((s) => byName[s.trim()])
        .whereType<Discipline>()
        .toSet();
  }

  @override
  String toSql(Set<Discipline> value) {
    final sorted = value.toList()..sort((a, b) => a.index.compareTo(b.index));
    return sorted.map((d) => d.name).join(',');
  }
}
