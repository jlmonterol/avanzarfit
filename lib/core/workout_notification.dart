import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

/// Cómo quedó programado el aviso de fin de descanso: [exact] suena a la hora
/// justa; [approximate], cuando Android quiera (falta el permiso de alarmas).
enum RestAlertMode { none, approximate, exact }

/// Un recordatorio para entrenar, con el texto ya escrito.
typedef TrainingReminder = ({DateTime at, String title, String body});

/// Avisos del sistema: entrenamiento en curso (solo Android), fin del descanso
/// y recordatorios (Android e iOS). En computador y en las pruebas no hace nada.
class WorkoutNotifier {
  Future<void> init({required void Function(String sessionId) onOpen}) async {}
  Future<void> requestPermission() async {}
  Future<void> show({
    required String sessionId,
    required String title,
    required String body,
    required DateTime startedAt,
    required String channelName,
    String icon = 'ic_stat_workout',
  }) async {}
  Future<void> cancel() async {}

  /// Si este dispositivo puede avisar el fin del descanso con la app en
  /// segundo plano.
  bool get supportsRestAlerts => false;

  /// Si falta algún permiso para avisar a tiempo.
  Future<bool> restAlertsBlocked() async => false;
  Future<void> allowRestAlerts() async {}

  /// Deja programado el aviso número [slot] para [endsAt]. Con
  /// [voiceLanguage] suena la frase grabada; sin él, solo el pitido.
  Future<RestAlertMode> scheduleRestEnd({
    required int slot,
    required DateTime endsAt,
    required String title,
    required String body,
    required String channelName,
    String? voiceLanguage,
  }) async =>
      RestAlertMode.none;
  Future<void> cancelRestEnd(int slot) async {}

  /// Si este dispositivo puede recordar los días de entrenamiento.
  bool get supportsReminders => false;
  Future<bool> notificationsAllowed() async => false;
  Future<void> allowNotifications() async {}

  /// Cambia los recordatorios programados por [reminders] (hasta 14).
  /// Devuelve si se pudo.
  Future<bool> setReminders(List<TrainingReminder> reminders, {required String channelName}) async => false;
}

class AndroidWorkoutNotifier extends WorkoutNotifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  static const _id = 1;
  static const _restId = 2;
  static const _reminderId = 100, _maxReminders = 14;
  bool _ready = false;
  Future<void>? _init;
  bool _asked = false;

  @override
  Future<void> init({required void Function(String sessionId) onOpen}) => _init = _start(onOpen);

  Future<void> _start(void Function(String sessionId) onOpen) async {
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(android: AndroidInitializationSettings('ic_stat_workout')),
        onDidReceiveNotificationResponse: (r) {
          final id = r.payload;
          if (id != null && id.isNotEmpty) onOpen(id);
        },
      );
      _ready = true;
    } catch (e) {
      debugPrint('Notificaciones no disponibles: $e');
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  /// Android 13+ pide permiso para notificar; se pregunta una vez por
  /// arranque, al empezar un entrenamiento.
  @override
  Future<void> requestPermission() async {
    if (!_ready || _asked) return;
    _asked = true;
    try {
      await _android?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('Permiso de notificaciones: $e');
    }
  }

  @override
  Future<void> show({
    required String sessionId,
    required String title,
    required String body,
    required DateTime startedAt,
    required String channelName,
    String icon = 'ic_stat_workout',
  }) async {
    if (!_ready) return;
    try {
      await _plugin.show(
        id: _id,
        title: title,
        body: body,
        payload: sessionId,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'workout_in_progress',
            channelName,
            importance: Importance.low,
            priority: Priority.low,
            ongoing: true,
            autoCancel: false,
            onlyAlertOnce: true,
            showWhen: true,
            usesChronometer: true,
            when: startedAt.millisecondsSinceEpoch,
            category: AndroidNotificationCategory.workout,
            icon: icon,
          ),
        ),
      );
    } catch (e) {
      debugPrint('No se pudo mostrar la notificación: $e');
    }
  }

  @override
  Future<void> cancel() async {
    if (!_ready) return;
    try {
      await _plugin.cancel(id: _id);
    } catch (_) {}
  }

  @override
  bool get supportsRestAlerts => true;

  @override
  Future<bool> restAlertsBlocked() async {
    try {
      return !(await _android?.areNotificationsEnabled() ?? false) ||
          !(await _android?.canScheduleExactNotifications() ?? false);
    } catch (e) {
      debugPrint('Permisos del aviso de descanso: $e');
      return false;
    }
  }

  @override
  Future<void> allowRestAlerts() async {
    try {
      if (!(await _android?.areNotificationsEnabled() ?? false)) {
        await _android?.requestNotificationsPermission();
      }
      if (!(await _android?.canScheduleExactNotifications() ?? false)) {
        await _android?.requestExactAlarmsPermission();
      }
    } catch (e) {
      debugPrint('Permisos del aviso de descanso: $e');
    }
  }

  @override
  Future<RestAlertMode> scheduleRestEnd({
    required int slot,
    required DateTime endsAt,
    required String title,
    required String body,
    required String channelName,
    String? voiceLanguage,
  }) async {
    if (!_ready) return RestAlertMode.none;
    try {
      if (!(await _android?.areNotificationsEnabled() ?? false)) return RestAlertMode.none;
      final exact = await _android?.canScheduleExactNotifications() ?? false;
      // El sonido de un canal de Android no se puede cambiar: hay un canal
      // por cada sonido.
      final sound = voiceLanguage == null ? 'rest_over' : 'rest_over_$voiceLanguage';
      await _plugin.zonedSchedule(
        id: _restId + slot,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(endsAt, tz.UTC),
        androidScheduleMode:
            exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            sound,
            channelName,
            importance: Importance.max,
            priority: Priority.max,
            category: AndroidNotificationCategory.alarm,
            // Como alarma, se oye aunque el teléfono esté en silencio.
            audioAttributesUsage: AudioAttributesUsage.alarm,
            sound: RawResourceAndroidNotificationSound(sound),
            enableVibration: true,
            vibrationPattern: Int64List.fromList([0, 400, 200, 400]),
            visibility: NotificationVisibility.public,
            icon: 'ic_stat_workout',
          ),
        ),
      );
      return exact ? RestAlertMode.exact : RestAlertMode.approximate;
    } catch (e) {
      debugPrint('No se pudo programar el aviso de descanso: $e');
      return RestAlertMode.none;
    }
  }

  @override
  Future<void> cancelRestEnd(int slot) async {
    if (!_ready) return;
    try {
      await _plugin.cancel(id: _restId + slot);
    } catch (_) {}
  }

  @override
  bool get supportsReminders => true;

  @override
  Future<bool> notificationsAllowed() async {
    try {
      return await _android?.areNotificationsEnabled() ?? false;
    } catch (e) {
      debugPrint('Permiso de notificaciones: $e');
      return true;
    }
  }

  @override
  Future<void> allowNotifications() async {
    try {
      await _init;
      await _android?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('Permiso de notificaciones: $e');
    }
  }

  @override
  Future<bool> setReminders(List<TrainingReminder> reminders, {required String channelName}) async {
    await _init;
    if (!_ready) return false;
    try {
      for (var i = 0; i < _maxReminders; i++) {
        await _plugin.cancel(id: _reminderId + i);
      }
      if (reminders.isEmpty) return true;
      // Sin el permiso de alarmas puede llegar hasta una hora después; para
      // esto basta y no se pide.
      final exact = await _android?.canScheduleExactNotifications() ?? false;
      for (final (i, r) in reminders.take(_maxReminders).indexed) {
        await _plugin.zonedSchedule(
          id: _reminderId + i,
          title: r.title,
          body: r.body,
          scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
          androidScheduleMode:
              exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              'training_reminder',
              channelName,
              category: AndroidNotificationCategory.reminder,
              icon: 'ic_stat_workout',
            ),
          ),
        );
      }
      return true;
    } catch (e) {
      debugPrint('No se pudieron programar los recordatorios: $e');
      return false;
    }
  }
}

/// iOS: fin del descanso y recordatorios. No hay aviso de entrenamiento en
/// curso, porque iOS no permite notificaciones fijas. Siempre llegan a la hora
/// justa, pero respetan el interruptor de silencio: para saltárselo, Apple pide
/// un permiso especial.
class IosWorkoutNotifier extends WorkoutNotifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  static const _restId = 2;
  static const _reminderId = 100, _maxReminders = 14;
  bool _ready = false;
  Future<void>? _init;
  bool _asked = false;

  @override
  Future<void> init({required void Function(String sessionId) onOpen}) => _init = _start();

  Future<void> _start() async {
    try {
      // El permiso se pide al empezar un entrenamiento, no al abrir la app.
      await _plugin.initialize(
        settings: const InitializationSettings(
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestSoundPermission: false,
            requestBadgePermission: false,
          ),
        ),
      );
      _ready = true;
    } catch (e) {
      debugPrint('Notificaciones no disponibles: $e');
    }
  }

  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

  Future<bool> _ask() async => await _ios?.requestPermissions(alert: true, sound: true) ?? false;

  @override
  Future<void> requestPermission() async {
    if (!_ready || _asked) return;
    _asked = true;
    try {
      await _ask();
    } catch (e) {
      debugPrint('Permiso de notificaciones: $e');
    }
  }

  @override
  bool get supportsRestAlerts => true;

  @override
  Future<bool> restAlertsBlocked() async => !await notificationsAllowed();

  @override
  Future<void> allowRestAlerts() => allowNotifications();

  @override
  Future<RestAlertMode> scheduleRestEnd({
    required int slot,
    required DateTime endsAt,
    required String title,
    required String body,
    required String channelName,
    String? voiceLanguage,
  }) async {
    if (!_ready || !await notificationsAllowed()) return RestAlertMode.none;
    try {
      await _plugin.zonedSchedule(
        id: _restId + slot,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(endsAt, tz.UTC),
        // Solo lo usa Android, pero el complemento lo exige.
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        notificationDetails: NotificationDetails(
          iOS: DarwinNotificationDetails(
            // Archivos de ios/Runner, los mismos de Android.
            sound: voiceLanguage == null ? 'rest_over.wav' : 'rest_over_$voiceLanguage.wav',
          ),
        ),
      );
      return RestAlertMode.exact;
    } catch (e) {
      debugPrint('No se pudo programar el aviso de descanso: $e');
      return RestAlertMode.none;
    }
  }

  @override
  Future<void> cancelRestEnd(int slot) async {
    if (!_ready) return;
    try {
      await _plugin.cancel(id: _restId + slot);
    } catch (_) {}
  }

  @override
  bool get supportsReminders => true;

  @override
  Future<bool> notificationsAllowed() async {
    try {
      await _init;
      final p = await _ios?.checkPermissions();
      return p != null && (p.isEnabled || p.isProvisionalEnabled);
    } catch (e) {
      debugPrint('Permiso de notificaciones: $e');
      return true;
    }
  }

  /// iOS pregunta una sola vez. Si ya se había negado, responde al instante sin
  /// mostrar nada: ahí se abren los ajustes, donde se puede cambiar.
  @override
  Future<void> allowNotifications() async {
    try {
      await _init;
      final watch = Stopwatch()..start();
      if (await _ask() || watch.elapsed > const Duration(milliseconds: 400)) return;
      await _ios?.openAppNotificationSettings();
    } catch (e) {
      debugPrint('Permiso de notificaciones: $e');
    }
  }

  @override
  Future<bool> setReminders(List<TrainingReminder> reminders, {required String channelName}) async {
    await _init;
    if (!_ready) return false;
    try {
      for (var i = 0; i < _maxReminders; i++) {
        await _plugin.cancel(id: _reminderId + i);
      }
      for (final (i, r) in reminders.take(_maxReminders).indexed) {
        await _plugin.zonedSchedule(
          id: _reminderId + i,
          title: r.title,
          body: r.body,
          scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          notificationDetails: const NotificationDetails(iOS: DarwinNotificationDetails()),
        );
      }
      return true;
    } catch (e) {
      debugPrint('No se pudieron programar los recordatorios: $e');
      return false;
    }
  }
}

final workoutNotifierProvider = Provider<WorkoutNotifier>((ref) => kIsWeb
    ? WorkoutNotifier()
    : Platform.isAndroid
        ? AndroidWorkoutNotifier()
        : Platform.isIOS
            ? IosWorkoutNotifier()
            : WorkoutNotifier());
