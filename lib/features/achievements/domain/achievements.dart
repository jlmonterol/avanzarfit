import 'dart:math' as math;

import '../../../data/db/enums.dart';

enum AchievementGroup { constancy, strength, improvement, calisthenics, distance }

/// Familias de logros. El nombre y el nivel forman la clave que se guarda
/// (`bench.100`): no se renombran. Donde hay dos listas, la segunda es la de
/// mujeres, que también se usa si el perfil no dice el sexo.
enum AchievementFamily {
  /// Semanas seguidas con [streakDaysPerWeek] días o más.
  streak(AchievementGroup.constancy, [2, 4, 8, 12, 26]),

  /// Semanas con tantos días entrenados como programados.
  calendar(AchievementGroup.constancy, [1, 4, 12, 26, 52]),
  days(AchievementGroup.constancy, [1, 10, 25, 50, 100, 200, 365]),

  // Kilos: solo los cuatro básicos con barra, donde el número significa lo
  // mismo en cualquier gimnasio. Topes alcanzables con constancia: no deben
  // empujar a nadie a lesionarse. El último lleva corona y nombre propio.
  bench(AchievementGroup.strength, [25, 50, 75, 100, 120, 140], women: [20, 40, 60, 80, 85]),
  squat(AchievementGroup.strength, [25, 50, 75, 100, 120, 150], women: [25, 50, 75, 90, 100]),
  deadlift(AchievementGroup.strength, [50, 100, 150, 180], women: [40, 70, 100, 125, 150, 155]),
  hipThrust(AchievementGroup.strength, [50, 100, 150, 180], women: [40, 80, 100, 120, 140]),

  /// Toneladas acumuladas (peso × repeticiones).
  volume(AchievementGroup.strength, [10, 50, 100, 500], women: [10, 50, 100, 250]),

  /// Veces que se superó la mejor marca de cualquier ejercicio.
  records(AchievementGroup.improvement, [1, 10, 25, 50]),
  goals(AchievementGroup.improvement, [1, 5, 10]),

  /// Repeticiones en una serie.
  pullUps(AchievementGroup.calisthenics, [1, 5, 10, 15], women: [1, 3, 5, 8], discipline: Discipline.calisthenics),
  pushUps(AchievementGroup.calisthenics, [10, 25, 50], women: [5, 10, 25], discipline: Discipline.calisthenics),
  muscleUps(AchievementGroup.calisthenics, [1, 3, 5], women: [1], discipline: Discipline.calisthenics),
  oneArmPullUps(AchievementGroup.calisthenics, [1], discipline: Discipline.calisthenics),

  /// Minutos en una serie.
  plank(AchievementGroup.calisthenics, [1, 2, 3], discipline: Discipline.calisthenics),

  // Figuras que se aguantan: una sola medalla por conseguirlas.
  handstand(AchievementGroup.calisthenics, [1], discipline: Discipline.calisthenics),
  frontLever(AchievementGroup.calisthenics, [1], discipline: Discipline.calisthenics),
  planche(AchievementGroup.calisthenics, [1], discipline: Discipline.calisthenics),

  // Kilómetros (o metros, en natación) en un entrenamiento.
  run(AchievementGroup.distance, [5, 10, 21.1, 42.2], discipline: Discipline.running),
  ride(AchievementGroup.distance, [20, 50, 100], discipline: Discipline.cycling),
  swim(AchievementGroup.distance, [500, 1000, 2000], discipline: Discipline.swimming);

  const AchievementFamily(this.group, this._tiers, {this.women, this.discipline});
  final AchievementGroup group;
  final List<double> _tiers;
  final List<double>? women;

  List<double> tiersFor(Sex? sex) => sex == Sex.male ? _tiers : women ?? _tiers;

  /// Solo interesa a quien practica esta disciplina; null: a todos.
  final Discipline? discipline;

  /// Figura que se consigue o no, sin niveles.
  bool get isSkill => const {handstand, frontLever, planche}.contains(this);

  /// Las que dependen mucho del cuerpo o piden años de práctica: se pueden
  /// ganar, pero no hacen falta para subir de nivel.
  bool isExtra(double tier) => isSkill || this == muscleUps || this == oneArmPullUps || (this == run && tier > 40);

  bool get isLift => const {bench, squat, deadlift, hipThrust}.contains(this);

  /// Tolerancia por redondeos: 220 lb valen por 100 kg y 3,1 mi por 5 km.
  double get tolerance => isLift ? 0.9975 : (group == AchievementGroup.distance ? 0.995 : 1);
}

/// Ejercicios del catálogo que cuentan en cada familia.
const achievementExercises = {
  'gym_bench_press': AchievementFamily.bench,
  'gym_back_squat': AchievementFamily.squat,
  'gym_deadlift': AchievementFamily.deadlift,
  'gym_sumo_deadlift': AchievementFamily.deadlift,
  'gym_hip_thrust': AchievementFamily.hipThrust,
  // Dominadas estrictas y sin ayuda.
  'cal_pull_up': AchievementFamily.pullUps,
  'cal_chin_up': AchievementFamily.pullUps,
  'cal_neutral_pull_up': AchievementFamily.pullUps,
  'cal_wide_pull_up': AchievementFamily.pullUps,
  'cal_ring_pull_up': AchievementFamily.pullUps,
  'gym_weighted_pull_up': AchievementFamily.pullUps,
  'gym_weighted_chin_up': AchievementFamily.pullUps,
  // Flexiones completas.
  'cal_push_up': AchievementFamily.pushUps,
  'cal_decline_push_up': AchievementFamily.pushUps,
  'cal_diamond_push_up': AchievementFamily.pushUps,
  'cal_wide_push_up': AchievementFamily.pushUps,
  'cal_ring_push_up': AchievementFamily.pushUps,
  'gym_weighted_push_up': AchievementFamily.pushUps,
  'cal_bar_muscle_up': AchievementFamily.muscleUps,
  'cal_ring_muscle_up': AchievementFamily.muscleUps,
  'cal_one_arm_pull_up': AchievementFamily.oneArmPullUps,
  // Las versiones completas; las progresiones (tuck, straddle, con pared) no.
  'cal_handstand': AchievementFamily.handstand,
  'cal_front_lever': AchievementFamily.frontLever,
  'cal_full_planche': AchievementFamily.planche,
  'cal_plank': AchievementFamily.plank,
  'gym_weighted_plank': AchievementFamily.plank,
};

/// Son de running en el catálogo, pero no son correr.
const notRunning = {'run_walk', 'run_hike'};

const streakDaysPerWeek = 2;

/// Lo que aporta un entrenamiento terminado. [day] es el día local, sin hora,
/// y [at], el momento en que terminó.
class SessionFacts {
  SessionFacts(this.day, {DateTime? at, this.trained = true, this.volumeKg = 0, this.records = 0, Map<AchievementFamily, double>? best})
      : at = at ?? day,
        best = best ?? {};
  final DateTime day, at;

  /// Si se hizo algo; un entrenamiento vacío no cuenta como día.
  bool trained;
  double volumeKg;
  int records;

  /// Mejor valor en las familias que se miden en una serie o en un
  /// entrenamiento, en la unidad de sus niveles.
  final Map<AchievementFamily, double> best;

  void offer(AchievementFamily f, double v) {
    if (v > (best[f] ?? 0)) best[f] = v;
  }
}

class Achievement {
  const Achievement(this.family, this.tier, this.current, this.earnedOn, {this.sex});
  final AchievementFamily family;

  /// El del perfil: decide los niveles y los nombres.
  final Sex? sex;

  /// Nivel que hay que alcanzar, en la unidad de la familia.
  final double tier;

  /// Mejor valor hasta hoy.
  final double current;

  /// Cuándo se ganó (al terminar el entrenamiento); null si falta. A las 0:00
  /// si solo se sabe el día.
  final DateTime? earnedOn;

  bool get earned => earnedOn != null;
  String get key => achievementKey(family, tier);

  /// De 0 a 1; sin ganarlo nunca se muestra completo.
  double get fraction => earned ? 1 : (current / tier).clamp(0.0, 0.99);

  /// Altura dentro de su familia, de 0 a 1.
  double get height {
    final tiers = family.tiersFor(sex);
    return tiers.length == 1 ? 1 : tiers.indexOf(tier) / (tiers.length - 1);
  }

  bool get isExtra => family.isExtra(tier);

  /// El último peso de cada ejercicio con barra, con nombre propio.
  bool get isCrown => family.isLift && height == 1;

  /// Metal de la medalla, de 0 (bronce) a 4 (el más alto).
  int get rank => (height * 4).round();
}

String achievementKey(AchievementFamily f, double tier) =>
    '${f.name}.${tier == tier.roundToDouble() ? tier.round() : tier}';

DateTime mondayOf(DateTime d) => DateTime(d.year, d.month, d.day - (d.weekday - 1));
DateTime _nextWeek(DateTime monday) => DateTime(monday.year, monday.month, monday.day + 7);

/// Días entrenados de cada semana (por su lunes), en orden.
Map<DateTime, List<DateTime>> trainedDaysByWeek(Iterable<SessionFacts> sessions) {
  final days = {for (final s in sessions) if (s.trained) s.day}.toList()..sort();
  final weeks = <DateTime, List<DateTime>>{};
  for (final d in days) {
    (weeks[mondayOf(d)] ??= []).add(d);
  }
  return weeks;
}

/// Semanas seguidas hasta hoy. La semana en curso suma al cumplirse, pero no
/// corta la racha.
int currentStreak(Map<DateTime, List<DateTime>> weeks, DateTime today) {
  bool ok(DateTime w) => (weeks[w]?.length ?? 0) >= streakDaysPerWeek;
  var w = mondayOf(today), n = 0;
  if (ok(w)) n++;
  w = DateTime(w.year, w.month, w.day - 7);
  while (ok(w)) {
    n++;
    w = DateTime(w.year, w.month, w.day - 7);
  }
  return n;
}

/// Todos los logros, con su avance. [sessions] en orden cronológico;
/// [plannedDays], cuántos días se programaron en cada semana (por su lunes);
/// [goalDays], los días en que se cumplieron metas. [kept] son logros que se
/// conservan aunque ya no haya datos (metas cumplidas que se borraron).
List<Achievement> computeAchievements({
  required List<SessionFacts> sessions,
  Map<DateTime, int> plannedDays = const {},
  List<DateTime> goalDays = const [],
  Map<String, DateTime> kept = const {},
  Sex? sex,
}) {
  final weeks = trainedDaysByWeek(sessions);
  // Un día cuenta desde que termina su primer entrenamiento.
  final endOf = <DateTime, DateTime>{};
  for (final s in sessions) {
    if (s.trained) endOf.putIfAbsent(s.day, () => s.at);
  }
  DateTime at(DateTime day) => endOf[day] ?? day;
  // Valor acumulado o alcanzado de cada familia, en orden cronológico.
  final points = {for (final f in AchievementFamily.values) f: <(DateTime, double)>[]};
  void count(AchievementFamily f, Iterable<DateTime> days) {
    var n = 0;
    for (final d in days) {
      points[f]!.add((d, (++n).toDouble()));
    }
  }

  var run = 0;
  DateTime? previous;
  for (final MapEntry(key: monday, value: days) in weeks.entries) {
    if (days.length < streakDaysPerWeek) continue;
    run = previous != null && _nextWeek(previous) == monday ? run + 1 : 1;
    previous = monday;
    points[AchievementFamily.streak]!.add((at(days[streakDaysPerWeek - 1]), run.toDouble()));
  }
  count(AchievementFamily.calendar, [
    for (final MapEntry(key: monday, value: days) in weeks.entries)
      if (plannedDays[monday] case final n? when n > 0 && days.length >= n) at(days[n - 1]),
  ]);
  count(AchievementFamily.days, weeks.values.expand((d) => d).map(at));
  count(AchievementFamily.goals, [...goalDays]..sort());

  var tons = 0.0, records = 0;
  for (final s in sessions) {
    if (s.volumeKg > 0) points[AchievementFamily.volume]!.add((s.at, tons += s.volumeKg / 1000));
    if (s.records > 0) points[AchievementFamily.records]!.add((s.at, (records += s.records).toDouble()));
    s.best.forEach((f, v) => points[f]!.add((s.at, v)));
  }

  return [
    for (final f in AchievementFamily.values)
      for (final tier in f.tiersFor(sex))
        () {
          final p = points[f]!;
          final earned = p.where((x) => x.$2 >= tier * f.tolerance - 1e-9).firstOrNull?.$1 ??
              kept[achievementKey(f, tier)];
          final best = p.fold(0.0, (a, x) => math.max(a, x.$2));
          return Achievement(f, tier, best, earned, sex: sex);
        }(),
  ];
}

/// Los que le sirven a la persona: los generales y los de sus disciplinas.
/// Si no eligió ninguna, todos; uno con algún avance siempre se muestra.
List<Achievement> visibleAchievements(List<Achievement> all, Set<Discipline> disciplines) => [
      for (final a in all)
        if (a.family.discipline == null ||
            disciplines.isEmpty ||
            disciplines.contains(a.family.discipline) ||
            a.current > 0 ||
            a.earned)
          a,
    ];

/// Nivel de la persona, de 1 a [maxLevel], según cuántas medallas lleva de las
/// que cuentan (las extra no). Va en proporción al total, que cambia con las
/// disciplinas; el último pide todas.
class AchievementLevel {
  const AchievementLevel._(this.number, this.earned, this.total);

  factory AchievementLevel.of(Iterable<Achievement> visible) {
    final needed = visible.where((a) => !a.isExtra);
    final total = needed.length, earned = needed.where((a) => a.earned).length;
    var n = 1;
    while (n < maxLevel && total > 0 && earned >= _need(n + 1, total)) {
      n++;
    }
    return AchievementLevel._(n, earned, total);
  }

  static const _percents = [0, 15, 35, 55, 75, 100];
  static const maxLevel = 6;
  static int _need(int level, int total) => (total * _percents[level - 1] / 100).ceil();

  final int number, earned, total;
  bool get isLast => number == maxLevel;

  /// Medallas que pide un nivel.
  int needed(int level) => _need(level, total);
  int get missing => isLast ? 0 : needed(number + 1) - earned;

  /// Avance dentro del nivel, de 0 a 1.
  double get fraction => isLast ? 1 : (earned - needed(number)) / (needed(number + 1) - needed(number));
}

/// Las ganadas, de la más reciente a la más antigua.
List<Achievement> achievementHistory(Iterable<Achievement> items) => [for (final a in items) if (a.earned) a]
  ..sort((a, b) {
    final byDate = b.earnedOn!.compareTo(a.earnedOn!);
    return byDate != 0 ? byDate : b.height.compareTo(a.height);
  });

/// El más cercano de los que ya tienen avance, para Inicio.
Achievement? nextAchievement(List<Achievement> items) {
  Achievement? next;
  for (final a in items) {
    if (!a.earned && a.current > 0 && a.fraction > (next?.fraction ?? 0)) next = a;
  }
  return next;
}
