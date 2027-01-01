// Genera docs/catalogo.md a partir de assets/seed/catalog.json, para revisar
// el catálogo inicial sin leer JSON.
//
// Uso: dart run tool/catalog_to_md.dart
import 'dart:convert';
import 'dart:io';

void main() {
  final data = jsonDecode(File('assets/seed/catalog.json').readAsStringSync())
      as Map<String, dynamic>;
  final groups = {
    for (final g in (data['muscleGroups'] as List).cast<Map<String, dynamic>>())
      g['key'] as String: g,
  };
  final exercises = (data['exercises'] as List).cast<Map<String, dynamic>>();

  const disciplines = {
    'calisthenics': 'Calistenia',
    'gym': 'Gimnasio',
    'bands': 'Bandas',
    'running': 'Running',
    'cycling': 'Ciclismo',
    'swimming': 'Natación',
  };
  const measures = {
    'weightReps': 'peso y reps',
    'bodyweightReps': 'reps (peso corporal)',
    'holdTime': 'tiempo sostenido',
    'distanceTime': 'distancia y tiempo',
    'swim': 'repeticiones × distancia',
  };

  final out = StringBuffer()
    ..writeln('# Catálogo inicial de ejercicios')
    ..writeln()
    ..writeln('Generado desde `assets/seed/catalog.json` con '
        '`dart run tool/catalog_to_md.dart`. No editar a mano: '
        'los cambios se hacen en el JSON.')
    ..writeln()
    ..writeln('${exercises.length} ejercicios y ${groups.length} grupos musculares.')
    ..writeln();

  for (final d in disciplines.entries) {
    final list = exercises.where((e) => e['discipline'] == d.key).toList();
    out
      ..writeln('## ${d.value} (${list.length})')
      ..writeln();

    if (d.key == 'running' || d.key == 'cycling') {
      out
        ..writeln('| Español | English |')
        ..writeln('| --- | --- |');
      for (final e in list) {
        out.writeln('| ${e['es']} | ${e['en']} |');
      }
      out.writeln();
      continue;
    }

    // Agrupar por grupo muscular principal, en el orden del JSON.
    for (final g in groups.values) {
      final inGroup = list.where((e) => (e['groups'] as List).first == g['key']).toList();
      if (inGroup.isEmpty) continue;
      out
        ..writeln('### ${g['es']}')
        ..writeln()
        ..writeln('| Español | English | Se mide por | Otros grupos |')
        ..writeln('| --- | --- | --- | --- |');
      for (final e in inGroup) {
        final others = (e['groups'] as List)
            .skip(1)
            .map((k) => groups[k]!['es'])
            .join(', ');
        out.writeln('| ${e['es']} | ${e['en']} | ${measures[e['measure']]} | $others |');
      }
      out.writeln();
    }
  }

  File('docs/catalogo.md').writeAsStringSync(out.toString());
  stdout.writeln('docs/catalogo.md: ${exercises.length} ejercicios');
}
