import '../data/db/enums.dart';

/// Superseries: ejercicios seguidos con el mismo número de grupo. Un número
/// que queda solo no cuenta como superserie.

/// Lugar de un ejercicio en su superserie: "A1" es letter 0, index 0.
typedef SupersetSlot = ({int letter, int index, int size});

/// Solo ejercicios con series: running, ciclismo y natación van aparte.
bool canSuperset(MeasureType m) => m != MeasureType.distanceTime && m != MeasureType.swim;

/// "A1", "A2", "B1"…
String supersetLabel(SupersetSlot s) => '${supersetLetter(s.letter)}${s.index + 1}';
String supersetLetter(int letter) => String.fromCharCode(65 + letter % 26);

/// Tramos seguidos con el mismo grupo: (inicio, largo).
List<({int start, int size})> supersetRuns(List<int?> groups) {
  final runs = <({int start, int size})>[];
  for (var i = 0; i < groups.length;) {
    var j = i + 1;
    while (groups[i] != null && j < groups.length && groups[j] == groups[i]) {
      j++;
    }
    runs.add((start: i, size: j - i));
    i = j;
  }
  return runs;
}

/// El lugar de cada ejercicio, o null si va solo.
List<SupersetSlot?> supersetSlots(List<int?> groups) {
  final out = List<SupersetSlot?>.filled(groups.length, null);
  var letter = 0;
  for (final r in supersetRuns(groups)) {
    if (r.size < 2) continue;
    for (var k = 0; k < r.size; k++) {
      out[r.start + k] = (letter: letter, index: k, size: r.size);
    }
    letter++;
  }
  return out;
}

/// Renumera los grupos 1, 2, 3… y quita los que quedaron solos.
List<int?> normalizeSupersets(List<int?> groups) =>
    [for (final s in supersetSlots(groups)) s == null ? null : s.letter + 1];

/// Une (o separa) el ejercicio [i] con el siguiente.
List<int?> linkNext(List<int?> groups, int i, {required bool linked}) {
  // Número propio para cada tramo, también para los sueltos.
  final ids = List<int?>.filled(groups.length, null);
  var n = 0;
  for (final r in supersetRuns(groups)) {
    n++;
    for (var k = 0; k < r.size; k++) {
      ids[r.start + k] = n;
    }
  }
  if (i < 0 || i + 1 >= ids.length) return normalizeSupersets(ids);
  final a = ids[i], b = ids[i + 1];
  if (linked && a != b) {
    for (var k = i + 1; k < ids.length && ids[k] == b; k++) {
      ids[k] = a;
    }
  } else if (!linked && a == b) {
    for (var k = i + 1; k < ids.length && ids[k] == b; k++) {
      ids[k] = n + 1;
    }
  }
  return normalizeSupersets(ids);
}

/// Grupos después de arrastrar un ejercicio a la posición [to]: si cae en
/// medio de una superserie, se une a ella.
List<int?> supersetsAfterDrop(List<int?> groups, int to, {required bool canJoin}) {
  final g = [...groups];
  if (canJoin && to > 0 && to + 1 < g.length && g[to - 1] != null && g[to - 1] == g[to + 1]) g[to] = g[to - 1];
  return normalizeSupersets(g);
}

/// Descanso después de cada ronda: el del último ejercicio o, si no tiene, el
/// más largo de los demás. Null o 0 = sin configurar.
int? roundRest(List<int?> rests) {
  if (rests.isEmpty) return null;
  if (rests.last != null) return rests.last;
  int? best;
  for (final r in rests) {
    if (r != null && r > (best ?? 0)) best = r;
  }
  return best;
}
