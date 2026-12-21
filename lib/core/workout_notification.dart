import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Aviso de "entrenamiento en curso" en la barra de notificaciones. Solo en
/// Android; en computador y en las pruebas no hace nada.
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
}

class AndroidWorkoutNotifier extends WorkoutNotifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  static const _id = 1;
  bool _ready = false;
  bool _asked = false;

  @override
  Future<void> init({required void Function(String sessionId) onOpen}) async {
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
}

final workoutNotifierProvider = Provider<WorkoutNotifier>(
    (ref) => !kIsWeb && Platform.isAndroid ? AndroidWorkoutNotifier() : WorkoutNotifier());
