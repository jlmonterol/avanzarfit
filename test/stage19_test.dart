import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 860);

void main() {
  /// Perfil y dos períodos: el anterior (octubre) y el del informe
  /// (diciembre). Press de banca sube y sentadilla baja.
  Future<void> seed(AppDatabase db) async {
    await ProfileRepository(db).saveProfile(
      firstName: 'Ana',
      lastName: 'Ruiz',
      birthDate: DateTime(1990, 5, 3),
      heightCm: 168,
      goal: Goal.muscleGain,
      disciplines: {Discipline.gym},
    );
    await ProfileRepository(db).addBodyWeight(DateTime(2026, 12, 5), 62.5);
    Future<String> ex(String key) async =>
        (await (db.select(db.exercises)..where((t) => t.builtinKey.equals(key))).getSingle()).id;
    final bench = await ex('gym_bench_press'), squat = await ex('gym_back_squat');
    for (final (day, benchKg, squatKg) in [(DateTime(2026, 10, 30, 18), 80.0, 100.0), (DateTime(2026, 12, 10, 18), 90.0, 95.0)]) {
      final s = await db.into(db.sessions).insertReturning(SessionsCompanion.insert(
          startedAt: day.toUtc(), endedAt: Value(day.add(const Duration(hours: 1)).toUtc())));
      for (final (i, (id, kg, reps)) in [(bench, benchKg, 8), (squat, squatKg, 5)].indexed) {
        final se = await db.into(db.sessionExercises).insertReturning(
            SessionExercisesCompanion.insert(sessionId: s.id, exerciseId: id, position: i));
        await db.into(db.workoutSets).insert(WorkoutSetsCompanion.insert(
            sessionExerciseId: se.id, position: 0, reps: Value(reps), weightKg: Value(kg),
            completed: const Value(true)));
      }
    }
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key)).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  testWidgets('informe del mes: datos, mejoras, tarjeta y exportar a Excel e imagen', (tester) async {
    final files = FakeFileIo();
    final db = await pumpApp(tester, phone, clock: FakeClock(), files: files);
    await inApp(tester, () => seed(db));
    await tester.pumpAndSettle();

    await tapKey(tester, 'home.tools');
    await tapKey(tester, 'tools.report');
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();

    // Informe completo (A).
    expect(find.text('Ana Ruiz'), findsOneWidget);
    expect(find.text('36 años'), findsOneWidget);
    expect(find.text('1,68 m'), findsOneWidget);
    expect(find.text('Objetivo: Ganancia de masa muscular'), findsOneWidget);
    expect(find.text('1 h 00 min'), findsOneWidget);
    expect(find.text('1195'), findsOneWidget);
    expect(find.text('+4,8 % vs período anterior'), findsOneWidget);
    expect(find.text('Press de banca con barra'), findsWidgets);
    expect(find.text('▲ 12,5 %'), findsOneWidget);
    expect(find.text('▼ 5,0 %'), findsOneWidget);

    // Excel: cinco hojas con los datos.
    await tapKey(tester, 'report.xlsx');
    final name = files.saved.keys.single;
    expect(name, 'AvanzarFIT_informe_2026-11-22_2026-12-21.xlsx');
    final zip = ZipDecoder().decodeBytes(files.saved[name]!);
    final workbook = utf8.decode(zip.findFile('xl/workbook.xml')!.content);
    for (final sheet in ['Resumen', 'Series por grupo', 'Ejercicios', 'Sesiones', 'Peso corporal']) {
      expect(workbook, contains('name="$sheet"'));
    }
    final exercises = utf8.decode(zip.findFile('xl/worksheets/sheet3.xml')!.content);
    expect(exercises, contains('Press de banca con barra'));
    expect(exercises, contains('Mejoraste'));
    expect(exercises, contains('<v>12.5</v>'));
    expect(utf8.decode(zip.findFile('xl/worksheets/sheet6.xml')!.content), contains('<v>62.5</v>'));

    // Que se cierre el aviso del Excel antes de seguir.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Tarjeta (B) y su imagen.
    await tapKey(tester, 'report.view.card');
    expect(find.text('MEJORASTE'), findsOneWidget);
    expect(find.text('+12,5 %'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('report.png')));
      for (var i = 0; i < 50 && files.saved.length < 2; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await tester.pump();
      }
      // El aviso de "Informe guardado" se programó con reloj real: esperar a
      // que se cierre antes de terminar.
      await Future<void>.delayed(const Duration(milliseconds: 4500));
      await tester.pump();
    });
    await tester.pumpAndSettle();
    final png = files.saved['AvanzarFIT_tarjeta_2026-11-22_2026-12-21.png']!;
    expect(png.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
    expect(hasReportLogo(png), isTrue);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('período sin entrenamientos y acceso desde Progreso', (tester) async {
    await pumpApp(tester, phone, clock: FakeClock());
    await tester.tap(find.text('Progreso').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'progress.report');
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('report.empty')), findsOneWidget);
    await tapKey(tester, 'report.period');
    await tester.tap(find.byKey(const Key('report.period.week')).last);
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(find.textContaining('Informe · 1 semana'), findsOneWidget);
    expect(find.byKey(const Key('range.all')), findsNothing);
  });
}
