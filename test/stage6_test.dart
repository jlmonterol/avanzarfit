import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  Future<void> logBench(WidgetTester tester, AppDatabase db, DateTime at) => inApp(tester, () async {
        final sessions = SessionRepository(db, ProfileRepository(db));
        final bench = await (db.select(db.exercises)..where((t) => t.builtinKey.equals('gym_bench_press')))
            .getSingle();
        final id = await sessions.startSession(startedAt: at, finished: true);
        await sessions.addExercise(id, bench.id);
      });

  Future<int> count(WidgetTester tester, AppDatabase db, String table) async {
    late int n;
    await inApp(tester, () async {
      n = (await db.customSelect('SELECT COUNT(*) AS n FROM $table').getSingle()).read<int>('n');
    });
    return n;
  }

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.text('Ajustes').last);
    await tester.pumpAndSettle();
    await tapKeyIn(tester, 'settings.group.backup');
  }

  /// Toca un elemento de Ajustes tras desplazarlo a la vista.
  Future<void> tapSetting(WidgetTester tester, String key) async {
    // La lista de Ajustes se construye a medida que se desplaza.
    await tester.scrollUntilVisible(find.byKey(Key(key)), 200, scrollable: find.byType(Scrollable).first);
    // El aviso anterior puede tapar el elemento.
    ScaffoldMessenger.of(tester.element(find.byKey(Key(key)))).removeCurrentSnackBar();
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('exportar, y luego reemplazar con esa copia', (tester) async {
    final files = FakeFileIo();
    final db = await pumpApp(tester, const Size(400, 860), files: files);
    await logBench(tester, db, DateTime.utc(2026, 12, 1, 23));
    await openSettings(tester);

    await tapSetting(tester, 'settings.backup.export');
    expect(find.text('Copia de seguridad guardada.'), findsOneWidget);
    final name = files.saved.keys.single;
    expect(name, matches(RegExp(r'^avanzarfit-\d{4}-\d\d-\d\d\.zip$')));

    // Después se registra otra sesión y se restaura la copia.
    await logBench(tester, db, DateTime.utc(2026, 12, 5, 23));
    expect(await count(tester, db, 'sessions'), 2);
    files.toOpen = files.saved[name];
    await tapSetting(tester, 'settings.backup.import');
    expect(find.textContaining('1 sesión'), findsOneWidget);
    await tester.tap(find.byKey(const Key('backup.mode.replace')));
    await tester.pumpAndSettle();
    expect(find.textContaining('No se puede deshacer'), findsOneWidget);
    await tester.tap(find.byKey(const Key('backup.replace.confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Copia importada.'), findsOneWidget);
    expect(await count(tester, db, 'sessions'), 1);
  });

  testWidgets('combinar no borra nada; un archivo ajeno muestra error', (tester) async {
    final files = FakeFileIo();
    final db = await pumpApp(tester, const Size(400, 860), files: files);
    await logBench(tester, db, DateTime.utc(2026, 12, 1, 23));
    await openSettings(tester);
    await tapSetting(tester, 'settings.backup.export');
    await logBench(tester, db, DateTime.utc(2026, 12, 5, 23));

    files.toOpen = files.saved.values.single;
    await tapSetting(tester, 'settings.backup.import');
    await tester.tap(find.byKey(const Key('backup.mode.merge')));
    await tester.pumpAndSettle();
    expect(find.text('Copia importada.'), findsOneWidget);
    expect(await count(tester, db, 'sessions'), 2);

    files.toOpen = '{"format":"otra"}';
    await tapSetting(tester, 'settings.backup.import');
    expect(find.text('El archivo no es una copia de seguridad de AvanzarFIT.'), findsOneWidget);
  });

  testWidgets('compartir una rutina e importarla como copia', (tester) async {
    final files = FakeFileIo();
    final db = await pumpApp(tester, const Size(400, 860), files: files);
    await inApp(tester, () async {
      final bench = await (db.select(db.exercises)..where((t) => t.builtinKey.equals('gym_bench_press')))
          .getSingle();
      await RoutineRepository(db).saveRoutine(
          name: 'Torso A', items: [RoutineItemDraft(exerciseId: bench.id, targetSets: 3)]);
    });
    await tester.tap(find.text('Rutinas').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compartir'));
    await tester.pumpAndSettle();
    expect(files.saved.keys.single, 'torso-a.avanzarfit.json');
    expect(find.text('Rutina lista para compartir.'), findsOneWidget);

    files.toOpen = files.saved.values.single;
    await tester.tap(find.byKey(const Key('routines.import')));
    await tester.pumpAndSettle();
    expect(find.text('Rutinas: Torso A'), findsOneWidget);
    await tester.tap(find.byKey(const Key('routines.import.confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Se importó 1 rutina.'), findsOneWidget);
    expect(find.text('Torso A'), findsNWidgets(2));
  });
}
