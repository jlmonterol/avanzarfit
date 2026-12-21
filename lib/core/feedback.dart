import 'dart:io' show Platform;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

enum Cue {
  /// Pitido corto: últimos 3 segundos de una fase.
  tick,

  /// Pitido largo: cambio de fase.
  phase,

  /// Melodía de fin.
  finish,
}

/// Sonido, vibración y pantalla encendida. Si algo falla (ej. Linux sin
/// los complementos de GStreamer) se ignora: el temporizador sigue con su
/// alerta visual.
class AppFeedback {
  final Map<Cue, AudioPlayer> _players = {};
  int _wakeHolders = 0;

  Future<void> play(Cue cue) async {
    _vibrate(cue);
    try {
      final player = _players[cue] ??= await _newPlayer();
      await player.stop();
      await player.play(AssetSource('sounds/${cue.name}.wav'));
    } catch (e) {
      debugPrint('Sonido no disponible: $e');
    }
  }

  /// Las alertas se mezclan con la música de otras apps (Spotify, Tidal,
  /// YouTube…). Por defecto Android le daría a la app el foco de audio
  /// completo y esas apps pausarían la música.
  static final _mixWithOthers = AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build();

  Future<AudioPlayer> _newPlayer() async {
    final player = AudioPlayer();
    await player.setReleaseMode(ReleaseMode.stop);
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      await player.setAudioContext(_mixWithOthers);
    }
    return player;
  }

  void _vibrate(Cue cue) {
    if (kIsWeb || !Platform.isAndroid) return;
    switch (cue) {
      case Cue.tick:
        HapticFeedback.lightImpact();
      case Cue.phase:
        HapticFeedback.heavyImpact();
      case Cue.finish:
        HapticFeedback.vibrate();
    }
  }

  /// Mantiene la pantalla encendida mientras haya al menos un pedido activo
  /// (el temporizador y un entrenamiento pueden pedirla a la vez).
  Future<void> keepScreenOn(bool on) async {
    _wakeHolders = (on ? _wakeHolders + 1 : _wakeHolders - 1).clamp(0, 99);
    try {
      await WakelockPlus.toggle(enable: _wakeHolders > 0);
    } catch (e) {
      debugPrint('Pantalla encendida no disponible: $e');
    }
  }
}

/// Feedback silencioso para las pruebas (sin complementos nativos).
class SilentFeedback extends AppFeedback {
  final played = <Cue>[];
  int wakeRequests = 0;

  @override
  Future<void> play(Cue cue) async => played.add(cue);

  @override
  Future<void> keepScreenOn(bool on) async => wakeRequests += on ? 1 : -1;
}

final feedbackProvider = Provider<AppFeedback>((ref) => AppFeedback());

/// Reloj de la app; las pruebas lo reemplazan para simular el paso del tiempo.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
