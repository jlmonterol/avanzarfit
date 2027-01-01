import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/progress/domain/progress_math.dart';
import 'package:avanzarfit/features/progress/presentation/progress_widgets.dart';
import 'package:avanzarfit/features/report/domain/report.dart';
import 'package:avanzarfit/features/report/domain/report_detail.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 860);

void main() {
  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key)).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<String> exId(AppDatabase db, String key) async =>
      (await (db.select(db.exercises)..where((t) => t.builtinKey.equals(key))).getSingle()).id;

  test('período "Hoy" y opciones de los resúmenes iniciales', () {
    final today = DateTime(2026, 12, 21);
    final p = reportPeriod(const ChartPeriod(ChartRange.today), today);
    expect((p.from, p.to), (DateTime(2026, 12, 21), DateTime(2026, 12, 22)));
    expect(const ChartPeriod(ChartRange.today).contains(DateTime(2026, 12, 21, 8), today), isTrue);
    expect(const ChartPeriod(ChartRange.today).contains(DateTime(2026, 12, 20, 23), today), isFalse);

    const o = ReportOptions(generalSummary: false);
    final back = ReportOptions.fromJson(o.toJson());
    expect((back.generalSummary, back.distanceSummary), (false, true));
    expect(ReportOptions.fromJson('{"rest": false}').generalSummary, isTrue);
  });

  testWidgets('Progreso: una rutina de running se compara por tiempo, distancia y velocidad', (tester) async {
    // Alta para que se arme toda la pestaña sin desplazarse.
    final db = await pumpApp(tester, const Size(500, 3000));
    final run = await inApp(tester, () => exId(db, 'run_outdoor'));
    await inApp(tester, () async {
      final routine = await RoutineRepository(db)
          .saveRoutine(name: 'Running Suave', items: [RoutineItemDraft(exerciseId: run)]);
      final repo = SessionRepository(db, ProfileRepository(db));
      final now = DateTime.now().toUtc();
      for (final (daysAgo, meters) in [(2, 4000.0), (0, 5000.0)]) {
        final start = now.subtract(Duration(days: daysAgo, hours: 1));
        final s = await repo.startSession(routineId: routine, startedAt: start);
        final entry =
            (await (db.select(db.sessionExercises)..where((t) => t.sessionId.equals(s))).getSingle()).id;
        await repo.confirmRoute(entry, distanceM: meters, durationS: 1800);
        await repo.finishSession(s, keepUnmarked: false, endedAt: start.add(const Duration(minutes: 30)));
      }
    });
    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sesiones').last);
    await tester.pumpAndSettle();

    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(find.text('Comparación con tu última sesión'), findsOneWidget);
    Finder inTable(String t) =>
        find.descendant(of: find.byType(ComparisonTable<SessionSummary>), matching: find.text(t));
    expect(inTable('Volumen'), findsNothing);
    expect(inTable('Velocidad promedio'), findsOneWidget);
    expect(inTable('30:00'), findsWidgets);
    expect(inTable('5 km'), findsWidgets);
    expect(inTable('10 km/h'), findsWidgets);
  });

  testWidgets('informe: "Hoy" en el combo y sin resumen general', (tester) async {
    final db = await pumpApp(tester, phone);
    final bench = await inApp(tester, () => exId(db, 'gym_bench_press'));
    await inApp(tester, () async {
      final repo = SessionRepository(db, ProfileRepository(db));
      final s = await repo.startSession();
      await repo.addExercise(s, bench);
      await (db.update(db.workoutSets)).write(const WorkoutSetsCompanion(completed: Value(true)));
      await repo.finishSession(s, keepUnmarked: false);
    });
    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'progress.report');
    await tapKey(tester, 'report.period');
    await tester.tap(find.byKey(const Key('report.period.today')).last);
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(find.textContaining('Informe · Hoy'), findsOneWidget);
    expect(find.text('RESUMEN'), findsOneWidget);

    await tapKey(tester, 'report.customize');
    await tapKey(tester, 'report.opt.generalSummary');
    Navigator.of(tester.element(find.byKey(const Key('report.opt.generalSummary')))).pop();
    await tester.pumpAndSettle();
    expect(find.text('RESUMEN'), findsNothing);
  });
}
