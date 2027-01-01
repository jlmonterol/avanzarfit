import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/achievements/domain/achievements.dart';
import 'package:avanzarfit/features/achievements/presentation/achievement_texts.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/welcome/welcome_art.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:avanzarfit/l10n/app_localizations_es.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Logros por sexo, niveles, historial con hora y dibujo de Inicio.
void main() {
  final l = AppLocalizationsEs();
  final day = DateTime(2026, 12, 1);

  List<Achievement> lifts(Sex? sex, double kg, {DateTime? at}) => computeAchievements(
        sex: sex,
        sessions: [
          SessionFacts(day, at: at, best: {
            for (final f in AchievementFamily.values) if (f.isLift) f: kg,
          }),
        ],
      );
  bool has(List<Achievement> a, String key) => a.any((x) => x.key == key && x.earned);

  test('los pesos y nombres dependen del sexo', () {
    final woman = lifts(Sex.female, 85), man = lifts(Sex.male, 150);
    final queen = woman.singleWhere((a) => a.key == 'bench.85');
    expect((queen.earned, queen.isCrown), (true, true));
    expect(l.achCrownBench('female'), 'Reina del press de banca');
    expect(has(man, 'bench.140') && has(man, 'squat.150'), isTrue);
    expect(l.achCrownSquat('male'), 'Rey de la sentadilla');
    expect(man.where((a) => a.isCrown), hasLength(4));
    for (final (sex, f, top) in [
      (Sex.male, AchievementFamily.bench, 140.0),
      (Sex.male, AchievementFamily.squat, 150.0),
      (Sex.female, AchievementFamily.bench, 85.0),
      (Sex.female, AchievementFamily.deadlift, 155.0),
    ]) {
      expect(f.tiersFor(sex).last, top);
    }
    expect(AchievementFamily.bench.tiersFor(null), AchievementFamily.bench.tiersFor(Sex.female));
  });

  test('la hora es la de terminar el entrenamiento', () {
    final at = DateTime(2026, 12, 1, 18, 45);
    final a = lifts(Sex.male, 50, at: at);
    expect(a.where((x) => x.earned).map((x) => x.earnedOn).toSet(), {at});
  });

  test('niveles: por proporción, sin contar las extra; el último pide todas', () {
    List<Achievement> won(int n, {bool extras = false}) {
      var left = n;
      return [
        for (final a in computeAchievements(sessions: const [], sex: Sex.male))
          Achievement(a.family, a.tier, 0, (a.isExtra ? extras : left-- > 0) ? day : null, sex: Sex.male),
      ];
    }

    final total = AchievementLevel.of(won(0)).total;
    expect(AchievementLevel.of(won(0)).number, 1);
    expect(AchievementLevel.of(won(0, extras: true)).number, 1);
    expect(AchievementLevel.of(won(total - 1)).number, 5);
    expect(AchievementLevel.of(won(total - 1)).missing, 1);
    final last = AchievementLevel.of(won(total));
    expect((last.number, last.missing, last.fraction), (6, 0, 1));
    var previous = 1;
    for (var n = 0; n <= total; n++) {
      final level = AchievementLevel.of(won(n));
      expect(level.number, inInclusiveRange(previous, previous + 1));
      expect(level.fraction, inInclusiveRange(0, 1));
      previous = level.number;
    }
    expect(achievementLevelName(l, 6, Sex.male), 'Guerrero Legendario');
    expect(achievementLevelName(l, 6, Sex.female), 'Guerrera Legendaria');
    expect(achievementLevelName(l, 1, null), 'Promesa de los hierros');
  });

  Future<AppDatabase> open(WidgetTester tester, Sex? sex, {Size size = const Size(400, 800), String lang = 'es'}) async {
    final db = await pumpApp(tester, size);
    await inApp(tester, () async {
      if (lang != 'es') await db.updateSettings(AppSettingsCompanion(language: Value(lang)));
      await db.into(db.profiles).insert(ProfilesCompanion.insert(sex: Value(sex)));
      final sessions = SessionRepository(db, ProfileRepository(db));
      for (final (ago, h) in [(40, 7), (3, 18)]) {
        final now = DateTime.now();
        final at = DateTime(now.year, now.month, now.day - ago, h);
        final id = await sessions.startSession(startedAt: at);
        await (db.update(db.sessions)..where((s) => s.id.equals(id)))
            .write(SessionsCompanion(endedAt: Value(at.add(const Duration(minutes: 45)).toUtc())));
        final e = await (db.select(db.exercises)..where((x) => x.builtinKey.equals('gym_bench_press'))).getSingle();
        final row = await db.into(db.sessionExercises).insertReturning(
            SessionExercisesCompanion.insert(sessionId: id, exerciseId: e.id, position: 0));
        await db.into(db.workoutSets).insert(WorkoutSetsCompanion.insert(
            sessionExerciseId: row.id, position: 0, weightKg: Value(h == 7 ? 40 : 80), reps: const Value(5),
            completed: const Value(true)));
      }
    });
    await tester.pumpAndSettle();
    return db;
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key)).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  testWidgets('el historial ordena las medallas con día y hora', (tester) async {
    await open(tester, Sex.male);
    await tapKey(tester, 'home.achievements');
    expect(find.text('Novato de los hierros'), findsOneWidget);
    await tapKey(tester, 'achievements.level');
    expect(find.text('Guerrero Legendario'), findsOneWidget);
    await tester.tapAt(const Offset(200, 10));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial').last);
    await tester.pumpAndSettle();
    final newest = find.byKey(const Key('achievements.history.bench.75'));
    final oldest = find.byKey(const Key('achievements.history.days.1'));
    expect(tester.getTopLeft(newest).dy, lessThan(tester.getTopLeft(oldest).dy));
    expect(find.descendant(of: newest, matching: find.textContaining('18:45')), findsOneWidget);
    await tapKey(tester, 'achievements.history.bench.75');
    expect(tester.widget<Text>(find.byKey(const Key('achievement.earnedOn'))).data, contains('18:45'));
  });

  testWidgets('niveles e historial caben en 320 px con letra grande, en inglés', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await open(tester, null, size: const Size(320, 640), lang: 'en');
    await tapKey(tester, 'home.achievements');
    await tapKey(tester, 'achievements.level');
    expect(tester.takeException(), isNull);
    await tester.tapAt(const Offset(160, 5));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('History').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('History').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('el dibujo de Inicio sigue el sexo del perfil', (tester) async {
    final db = await open(tester, Sex.male);
    Sex? drawn() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((w) => w.painter)
        .whereType<DisciplineArt>()
        .single
        .sex;
    expect(drawn(), Sex.male);
    await inApp(tester, () => db.update(db.profiles).write(const ProfilesCompanion(sex: Value(Sex.female))));
    await tester.pumpAndSettle();
    expect(drawn(), Sex.female);
  });

  testWidgets('la leche se elige en mililitros', (tester) async {
    await pumpApp(tester, const Size(400, 900));
    await tapKey(tester, 'home.tools');
    await tapKey(tester, 'tools.nutrition');
    await tester.enterText(find.byKey(const Key('nutri.search')), 'leche entera');
    await tester.pumpAndSettle();
    await tapKey(tester, 'nutri.food.6');
    expect(find.text('ml (mililitros)'), findsOneWidget);
    expect(find.text('= 206,2 g'), findsOneWidget);
  });
}
