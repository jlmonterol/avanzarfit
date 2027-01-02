import 'dart:io';

import 'package:avanzarfit/app/router.dart';
import 'package:avanzarfit/app/theme.dart';
import 'package:avanzarfit/core/workout_notification.dart';
import 'package:avanzarfit/features/backup/data/backup_targets.dart';
import 'package:avanzarfit/features/backup/domain/backup_plan.dart';
import 'package:avanzarfit/features/settings/presentation/settings_screen.dart' show SettingsGroup;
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
