import 'dart:async' show unawaited;
import 'dart:io';

import 'package:avanzarfit/app/intro.dart' show introBackground;
import 'package:avanzarfit/app/router.dart';
import 'package:avanzarfit/app/theme.dart';
import 'package:avanzarfit/core/workout_notification.dart';
import 'package:avanzarfit/features/backup/data/backup_targets.dart';
import 'package:avanzarfit/features/backup/domain/backup_plan.dart';
import 'package:avanzarfit/features/manual/manual.dart';
import 'package:avanzarfit/features/profile/data/profile_repository.dart';
import 'package:avanzarfit/features/settings/domain/privacy_policy.dart';
import 'package:avanzarfit/features/settings/presentation/settings_screen.dart' show SettingsGroup;
import 'package:avanzarfit/features/workout/data/session_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Versión de iPhone: lo que cambia respecto a Android.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('avisos en iOS', () {
    const channel = MethodChannel('dexterous.com/flutter/local_notifications');
    final calls = <MethodCall>[];
    var allowed = true;
    // Lo que tarda en responder la persona; sin pregunta es inmediato.
    var answerDelay = Duration.zero;

    setUp(() {
      calls.clear();
      allowed = true;
      answerDelay = Duration.zero;
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      IOSFlutterLocalNotificationsPlugin.registerWith();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (c) async {
        calls.add(c);
        if (c.method == 'requestPermissions') await Future<void>.delayed(answerDelay);
        return switch (c.method) {
          'initialize' => true,
          'requestPermissions' => allowed,
          'checkPermissions' => {'isEnabled': allowed},
          'openAppNotificationSettings' => true,
          _ => null,
        };
      });
    });
    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
      debugDefaultTargetPlatformOverride = null;
    });

    Future<IosWorkoutNotifier> ready() async {
      final n = IosWorkoutNotifier();
      await n.init(onOpen: (_) {});
      return n;
    }

    Iterable<String> methods() => calls.map((c) => c.method);
    Future<RestAlertMode> rest(WorkoutNotifier n, {String? voice}) => n.scheduleRestEnd(
          slot: 1,
          endsAt: DateTime.now().add(const Duration(minutes: 2)),
          title: 'Descanso terminado',
          body: 'b',
          channelName: 'c',
          voiceLanguage: voice,
        );

    test('al abrir la app no pide permiso', () async {
      await ready();
      final args = calls.single.arguments as Map;
      expect(calls.single.method, 'initialize');
      for (final k in ['requestAlertPermission', 'requestSoundPermission', 'requestBadgePermission']) {
        expect(args[k], isFalse, reason: k);
      }
    });

    test('el descanso suena con la voz o con el pitido, y se puede quitar', () async {
      final n = await ready();
      expect(await rest(n, voice: 'es'), RestAlertMode.exact);
      expect(await rest(n), RestAlertMode.exact);
      final sounds = [
        for (final c in calls)
          if (c.method == 'zonedSchedule') ((c.arguments as Map)['platformSpecifics'] as Map)['sound'],
      ];
      expect(sounds, ['rest_over_es.wav', 'rest_over.wav']);
      await n.cancelRestEnd(1);
      expect(methods().last, 'cancel');
    });

    test('los sonidos están en el proyecto de iOS y son los de Android', () {
      final project = File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();
      for (final f in ['rest_over.wav', 'rest_over_es.wav', 'rest_over_en.wav']) {
        expect(project, contains('$f in Resources'));
        expect(File('ios/Runner/$f').readAsBytesSync(), File('android/app/src/main/res/raw/$f').readAsBytesSync());
      }
    });

    test('sin permiso no programa y lo dice, para que avise la app', () async {
      allowed = false;
      final n = await ready();
      expect(await rest(n), RestAlertMode.none);
      expect(await n.restAlertsBlocked(), isTrue);
      expect(methods(), isNot(contains('zonedSchedule')));
    });

    test('si ya se había negado, abre los ajustes; si acaba de responder, no', () async {
      allowed = false;
      final n = await ready();
      await n.allowNotifications();
      expect(methods().last, 'openAppNotificationSettings');
      calls.clear();
      answerDelay = const Duration(milliseconds: 600);
      await n.allowNotifications();
      expect(methods(), isNot(contains('openAppNotificationSettings')));
    });

    test('recordatorios: cambia los anteriores por los nuevos', () async {
      final n = await ready();
      final at = DateTime.now().add(const Duration(days: 1));
      expect(await n.setReminders([(at: at, title: 'Hoy: Torso', body: 'b')], channelName: 'c'), isTrue);
      expect(methods().where((m) => m == 'cancel'), hasLength(14));
      expect(methods().where((m) => m == 'zonedSchedule'), hasLength(1));
    });
  });

  testWidgets('sin copia automática quedan la manual y el aviso', (tester) async {
    await pumpApp(tester, const Size(390, 844),
        overrides: [backupTargetsProvider.overrideWithValue(const NoBackupTargets())]);
    GoRouter.of(tester.element(find.byType(Scaffold).last)).go(Routes.settingsGroup(SettingsGroup.backup));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings.backup.auto')), findsNothing);
    expect(find.byKey(const Key('settings.backup.export')), findsOneWidget);
    expect(find.text('Tus datos solo están en este equipo.'), findsOneWidget);
    await expectLater(
        const NoBackupTargets().write(const BackupPlan(), 'a.zip', Uint8List(0)), throwsA(isA<BackupTargetException>()));
  });

  testWidgets('los títulos van a la izquierda, también en iOS', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(Brightness.light, AppColor.values.first).copyWith(platform: TargetPlatform.iOS),
      home: Scaffold(appBar: AppBar(title: const Text('Rutinas'))),
    ));
    expect(tester.getTopLeft(find.text('Rutinas')).dx, 16);
  });

  // Norma 2.3.10 de Apple: la app no nombra otras plataformas.
  test('el manual y la política de iPhone no nombran Android ni otros sistemas', () {
    final others = RegExp('android|google|drive|windows|linux|apk', caseSensitive: false);
    for (final lang in ['es', 'en']) {
      expect(others.allMatches(privacyPolicy(lang, ios: true)).map((m) => m[0]), isEmpty, reason: lang);
      final manual = File('assets/manual/${lang}_ios.json').readAsStringSync();
      expect(others.allMatches(manual).map((m) => m[0]), isEmpty, reason: lang);
      expect(manual, isNot(contains('#copia-automatica')));
    }
  });

  testWidgets('en iPhone se abren el manual y la política de iPhone', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await pumpApp(tester, const Size(400, 800));
      final manual = await tester.runAsync(() => Manual.load('es'));
      expect(manual!.sectionOf('copia-automatica'), isNull);
      expect(manual.sectionOf('copia'), isNotNull);
      unawaited(GoRouter.of(tester.element(find.byType(Scaffold).last)).push(Routes.privacy));
      await tester.pumpAndSettle();
      expect(find.textContaining('para iPhone y iPad'), findsOneWidget);
      expect(find.textContaining('Android'), findsNothing);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('sin copia automática, Inicio ofrece exportar', (tester) async {
    final db = await pumpApp(tester, const Size(400, 1600),
        overrides: [backupTargetsProvider.overrideWithValue(const NoBackupTargets())]);
    await inApp(tester, () async {
      final sessions = SessionRepository(db, ProfileRepository(db));
      final at = DateTime.now().subtract(const Duration(days: 40));
      final id = await sessions.startSession(startedAt: at);
      await sessions.finishSession(id, keepUnmarked: true, endedAt: at.add(const Duration(hours: 1)));
    });
    await tester.pumpAndSettle();
    final button = find.byKey(const Key('home.backup.open'));
    expect(find.descendant(of: button, matching: find.text('Exportar copia de seguridad')), findsOneWidget);
    expect(find.text('Activar copia automática'), findsNothing);
  });

  testWidgets('el color del temporizador llega hasta el borde de abajo', (tester) async {
    await pumpApp(tester, const Size(400, 800));
    tester.view.padding = const FakeViewPadding(bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(bottom: 34);
    await tester.pumpAndSettle();
    Color band() => tester.widget<ColoredBox>(find.byKey(const Key('app.edge'))).color;
    final normal = band();
    GoRouter.of(tester.element(find.byType(Scaffold).last)).go(Routes.timer);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('timer.method.hiit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('timer.method.hiit')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('timer.start')));
    await tester.tap(find.byKey(const Key('timer.start')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final screen = tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor;
    expect(screen, isNot(normal));
    expect(band(), screen);
    // Al salir vuelve al color normal.
    await tester.tap(find.byKey(const Key('timer.stop')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('timer.stopConfirm')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('timer.discard')));
    await tester.pumpAndSettle();
    expect(band(), normal);
  });

  testWidgets('en tema oscuro, el color de la bienvenida llega hasta el borde de abajo', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpApp(tester, const Size(400, 800), welcome: true);
    await tester.pumpAndSettle();
    final screen = find.byKey(const Key('welcome'));
    final color = Theme.of(tester.element(screen)).scaffoldBackgroundColor;
    expect(tester.widget<Scaffold>(screen).backgroundColor, isNull);
    expect(tester.widget<ColoredBox>(find.byKey(const Key('app.edge'))).color, color);
    expect(color, introBackground);
  });

  test('el manifiesto de privacidad dice que no se recopila nada y va en la app', () {
    final manifest = File('ios/Runner/PrivacyInfo.xcprivacy').readAsStringSync().replaceAll(RegExp(r'\s'), '');
    expect(manifest, contains('<key>NSPrivacyTracking</key><false/>'));
    expect(manifest, contains('<key>NSPrivacyCollectedDataTypes</key><array/>'));
    expect(File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync(), contains('PrivacyInfo.xcprivacy in Resources'));
  });

  test('el ícono de iOS es cuadrado y sin transparencia', () {
    final png = File('ios/Runner/Assets.xcassets/AppIcon.appiconset/AppIcon.png').readAsBytesSync();
    final header = ByteData.sublistView(png, 16, 26);
    expect([header.getUint32(0), header.getUint32(4)], [1024, 1024]);
    expect(header.getUint8(9), 2, reason: 'RGB, sin canal alfa');
  });
}
