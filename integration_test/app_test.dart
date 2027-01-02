// Abre la app real, con su base de datos y sus complementos, en un simulador o
// emulador. Recorre las pantallas, guarda capturas y prueba lo que depende del
// sistema. La usa .github/workflows/ios.yml.
//
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/app_test.dart -d <dispositivo>
//
// Crea datos de ejemplo: no la ejecutes en un equipo con datos reales. En
// Windows y Linux se niega a empezar.
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:avanzarfit/app/app.dart';
import 'package:avanzarfit/app/router.dart';
import 'package:avanzarfit/core/data_dir.dart';
import 'package:avanzarfit/core/photos/photo_picker.dart';
import 'package:avanzarfit/core/photos/photo_store.dart';
import 'package:avanzarfit/core/workout_notification.dart';
import 'package:avanzarfit/data/backup/backup_service.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/data/db/database_provider.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/routines/data/routine_repository.dart';
import 'package:avanzarfit/features/settings/presentation/settings_screen.dart' show SettingsGroup;
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:avanzarfit/main.dart' as app;
import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('recorrido completo', (tester) async {
    if (!Platform.isIOS && !Platform.isAndroid) {
      fail('Solo en un simulador o emulador: aquí usaría los datos reales.');
    }

    // Cada paso se prueba aunque falle otro: así una sola ejecución dice todo.
    final problems = <String>[];
    Future<void> step(String name, Future<void> Function() body) async {
      try {
        await body().timeout(const Duration(seconds: 90));
        final e = tester.takeException();
        if (e != null) throw e as Object;
        debugPrint('BIEN  $name');
      } catch (e) {
        tester.takeException();
        problems.add('$name: $e');
        debugPrint('FALLA $name: $e');
      }
    }

    Future<void> wait([int ms = 1200]) => tester.pump(Duration(milliseconds: ms));
    Future<void> waitFor(Finder f) async {
      for (var i = 0; i < 240 && f.evaluate().isEmpty; i++) {
        await wait(250);
      }
      expect(f, findsWidgets);
    }

    var shots = 0;
    Future<void> shot(String name) async {
      await wait();
      await binding.takeScreenshot('${'${++shots}'.padLeft(2, '0')}_$name');
    }

    await app.main();
    await wait(1500);
    if (Platform.isAndroid) await binding.convertFlutterSurfaceToImage();

    final container = ProviderScope.containerOf(tester.element(find.byType(AvanzarFitApp)));
    final db = container.read(databaseProvider);
    void open(String route) => GoRouter.of(tester.element(find.byType(Scaffold).last)).go(route);

    await step('arranque', () async {
      // Sin la ventana de logros, que taparía las capturas.
      await db.updateSettings(const AppSettingsCompanion(language: Value('es'), celebrations: Value(false)));
      await shot('arranque');
      await waitFor(find.byKey(const Key('welcome.skip')));
      await wait(3000);
      await shot('bienvenida');
      await tester.tap(find.byKey(const Key('welcome.skip')));
      await wait(2000);
    });

    await step('base de datos en su carpeta', () async {
      final dir = await appDataDirectory();
      expect(File(p.join(dir.path, 'avanzarfit.sqlite')).existsSync(), isTrue);
      expect((await db.select(db.exercises).get()).length, greaterThanOrEqualTo(520));
    });

    late String routineId;
    await step('datos de ejemplo', () async {
      final now = DateTime.now();
      DateTime ago(int d) => DateTime(now.year, now.month, now.day - d, 18);
      final profile = container.read(profileRepositoryProvider);
      await profile.saveProfile(
          firstName: 'Camila', lastName: 'Rojas', heightCm: 168, sex: Sex.female, disciplines: {Discipline.gym});
      await profile.addBodyWeight(ago(30), 63.4);
      await profile.addBodyWeight(ago(2), 62.3);
      final ids = {for (final e in await db.select(db.exercises).get()) e.builtinKey: e.id};
      routineId = await container.read(routineRepositoryProvider).saveRoutine(name: 'Torso', items: [
        for (final k in ['gym_bench_press', 'gym_machine_row', 'gym_lateral_raise'])
          RoutineItemDraft(
              exerciseId: ids[k]!, targetSets: 3, targetRepsMin: 8, targetRepsMax: 10, targetWeightKg: 30, restS: 90),
      ]);
      final sessions = container.read(sessionRepositoryProvider);
      for (final d in [10, 6, 3]) {
        final id = await sessions.startSession(routineId: routineId, startedAt: ago(d), finished: true);
        for (final e in (await sessions.getSession(id))!.exercises) {
          for (final s in e.sets) {
            await sessions.setReps(s.id, 10);
          }
        }
      }
    });

    for (final (name, route) in [
      ('inicio', Routes.home),
      ('rutinas', Routes.routines),
      ('timer', Routes.timer),
      ('progreso', Routes.progress),
      ('ajustes', Routes.settings),
      ('tecnica', Routes.technique('gym_bench_press')),
      ('conceptos', Routes.toolConcepts),
      ('nutricion', Routes.toolNutrition),
      ('comida', Routes.food),
      ('manual', Routes.manual),
      ('manual_copia', Routes.manualSection('ajustes', 'copia')),
      ('politica', Routes.privacy),
      ('ajustes_entrenamiento', Routes.settingsGroup(SettingsGroup.training)),
      ('ajustes_copia', Routes.settingsGroup(SettingsGroup.backup)),
    ]) {
      await step('pantalla $name', () async {
        open(route);
        await shot(name);
      });
    }

    await step('copia automática solo donde se puede', () async {
      expect(find.byKey(const Key('settings.backup.auto')), Platform.isIOS ? findsNothing : findsOneWidget);
      expect(find.byKey(const Key('settings.backup.export')), findsOneWidget);
    });

    await step('fotos', () async {
      final raw = Uint8List.fromList(img.encodePng(img.Image(width: 2000, height: 900)));
      final jpeg = await container.read(photoPickerProvider).process(raw);
      final store = container.read(photoStoreProvider);
      final name = await store.add(jpeg);
      expect((await store.read(name))!.length, jpeg.length);
      await store.delete(name);
    });

    await step('copia de seguridad', () async {
      final backup = container.read(backupServiceProvider);
      final parsed = backup.parseBytes(await backup.exportZip(background: true));
      expect(parsed.summary.sessions, 3);
      expect(parsed.summary.routines, 1);
      await backup.import(parsed, ImportMode.merge);
      expect((await db.select(db.sessions).get()).length, 3);
    });

    await step('sonidos y voz', () async {
      final player = AudioPlayer();
      for (final file in ['sounds/phase.wav', 'voice/es/descanso.wav']) {
        await player.setSource(AssetSource(file));
        expect(await player.getDuration(), isNotNull, reason: file);
      }
      await player.dispose();
    });

    await step('aviso de fin de descanso', () async {
      final plugin = FlutterLocalNotificationsPlugin();
      // Permiso provisional: iOS lo da sin mostrar la pregunta, que aquí nadie
      // podría responder.
      await plugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, sound: true, provisional: true);
      final notifier = container.read(workoutNotifierProvider);
      expect(notifier.supportsRestAlerts, isTrue);
      final mode = await notifier.scheduleRestEnd(
        slot: 0,
        endsAt: DateTime.now().add(const Duration(minutes: 5)),
        title: 'Prueba',
        body: 'Prueba',
        channelName: 'Prueba',
        voiceLanguage: 'es',
      );
      expect(mode, isNot(RestAlertMode.none));
      expect((await plugin.pendingNotificationRequests()).length, 1);
      await notifier.cancelRestEnd(0);
      expect(await plugin.pendingNotificationRequests(), isEmpty);
    });

    await step('entrenamiento', () async {
      final sessions = container.read(sessionRepositoryProvider);
      final id = await sessions.startSession(routineId: routineId);
      open(Routes.home);
      await wait(2000);
      await shot('entrenando_inicio');
      open(Routes.session(id));
      await shot('entrenamiento');
      final sets = (await sessions.getSession(id))!.exercises.first.sets;
      for (final s in sets) {
        await sessions.setReps(s.id, 10);
        await sessions.setCompleted(s.id, true);
      }
      await shot('entrenamiento_series');
      await sessions.finishSession(id, keepUnmarked: false);
      open(Routes.sessionSummary(id));
      await shot('resumen');
      expect((await db.select(db.sessions).get()).length, 4);
    });

    expect(problems, isEmpty, reason: problems.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 15)));
}
