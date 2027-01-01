import '../../catalog/domain/exercise_search.dart';
import 'concepts_part1.dart';
import 'concepts_part2.dart';
import 'concepts_part3.dart';

/// Área temática de un concepto, para el filtro rápido opcional.
enum ConceptTopic { strength, progression, timerCardio, nutritionBody }

/// Dibujo de un concepto: `assets/concepts/<idioma>/<file>.svg`. Se generan con
/// `tool/concept_art/generar.py`.
enum ConceptArtId {
  oneRm('one_rm'),
  strengthHypertrophyEndurance('strength_hypertrophy_endurance'),
  amrap('amrap'),
  emomEtot('emom_etot'),
  hiitTabata('hiit_tabata'),
  tempo('tempo'),
  movementPhases('movement_phases'),
  muscularFailure('muscular_failure'),
  technicalFailure('technical_failure'),
  rir('rir'),
  rom('rom'),
  doubleProgression('double_progression'),
  progressiveOverload('progressive_overload'),
  deload('deload'),
  caloricBalance('caloric_balance'),
  creatine('creatine'),
  bmiFfmi('bmi_ffmi'),
  healthyPlate('healthy_plate'),
  mobilityVsStretching('mobility_vs_stretching'),
  warmupSets('warmup_sets'),
  weeklyVolume('weekly_volume'),
  supersets('supersets');

  const ConceptArtId(this.file);
  final String file;
}

/// Pantalla o herramienta de AvanzarFIT con la que conecta directamente.
enum ConceptAppTarget {
  oneRm,
  creatine,
  energy,
  nutrition,
  bilbo,
  css,
  timer,
  body,
  measurements,
  goals,
  routines,
  settings,
}

/// Contenido completo de un concepto en un idioma ('es' o 'en').
class ConceptText {
  const ConceptText({
    required this.title,
    required this.summary,
    required this.body,
    required this.example,
    required this.inApp,
    this.aliases = const [],
    this.caution,
  });

  final String title;
  final List<String> aliases;

  /// Definición directa (1–2 frases) para la lista y el encabezado de la ficha.
  final String summary;

  /// Párrafos y puntos clave explicados en lenguaje claro.
  final List<String> body;

  /// Caso real con números fáciles de imaginar.
  final String example;

  /// Cómo aprovecharlo dentro de AvanzarFIT.
  final String inApp;

  /// Nota orientativa de salud o seguridad cuando aplica.
  final String? caution;
}

class TrainingConcept {
  const TrainingConcept({
    required this.key,
    required this.topic,
    required this.es,
    required this.en,
    this.art,
    this.target,
    this.related = const [],
  });

  final String key;
  final ConceptTopic topic;
  final ConceptArtId? art;
  final ConceptAppTarget? target;
  final List<String> related;
  final ConceptText es;
  final ConceptText en;

  ConceptText text(String lang) => lang == 'en' ? en : es;
}

/// Los 60 conceptos del glosario de entrenamiento de AvanzarFIT.
const List<TrainingConcept> trainingConcepts = [
  ...conceptsPart1,
  ...conceptsPart2,
  ...conceptsPart3,
];

final Map<String, TrainingConcept> conceptByKey = {
  for (final c in trainingConcepts) c.key: c,
};

/// Inicial alfabética sin tildes (ej. "Déficit" → "D", "1RM" → "1").
String conceptLetter(TrainingConcept c, String lang) {
  final norm = normalizeSearch(c.text(lang).title);
  return norm.isEmpty ? '#' : norm[0].toUpperCase();
}

/// Clave de ordenamiento alfabético sin tildes ni mayúsculas.
String conceptSortKey(TrainingConcept c, String lang) => normalizeSearch(c.text(lang).title);

/// Conceptos ordenados de la A a la Z en el idioma dado.
List<TrainingConcept> sortedConcepts(String lang, {ConceptTopic? topic}) {
  final list = [
    for (final c in trainingConcepts)
      if (topic == null || c.topic == topic) c,
  ];
  list.sort((a, b) => conceptSortKey(a, lang).compareTo(conceptSortKey(b, lang)));
  return list;
}

/// Puntaje de coincidencia con [query] (0 = no coincide). Prioriza título y
/// sinónimos, pero también encuentra palabras dentro de la explicación.
int conceptSearchScore(List<String> tokens, TrainingConcept c, String lang) {
  if (tokens.isEmpty) return 1;
  final t = c.text(lang);
  final primary = searchScore(tokens, t.title, t.aliases);
  if (primary > 0) return primary * 10;
  final fullText = normalizeSearch([
    t.title,
    ...t.aliases,
    t.summary,
    ...t.body,
    t.example,
    t.inApp,
  ].join(' '));
  final words = fullText.split(' ');
  final allMatch = tokens.every((tok) => words.any((w) => w.startsWith(tok)));
  if (!allMatch) return 0;
  final summaryWords = normalizeSearch(t.summary).split(' ');
  return tokens.every((tok) => summaryWords.any((w) => w.startsWith(tok))) ? 5 : 2;
}
