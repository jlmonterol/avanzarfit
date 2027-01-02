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

/// Frases grabadas; [file] es el nombre del audio en `assets/voice/<idioma>`.
enum Voice {
  three('tres'),
  two('dos'),
  one('uno'),
  prepare('preparacion'),
  work('trabajo'),
  rest('descanso'),
  longRest('descanso_bloque'),
  finalRest('descanso_final'),
  nextExercise('siguiente_ejercicio'),
  nextPart('siguiente_parte'),
  newRepetition('nueva_repeticion'),
  restOver('descanso_terminado'),
  finished('terminado'),
  lastRound('ultima_ronda'),
  tenSeconds('diez_segundos'),
  halfway('mitad_del_tiempo'),
  paused('pausa'),
  resumed('continuamos');

  const Voice(this.file);
  final String file;
}

/// Idiomas con voz grabada.
const voiceLanguages = ['es', 'en'];

/// Sonido, voz, vibración y pantalla encendida. Si algo falla (ej. Linux sin
/// los complementos de GStreamer) se ignora: el temporizador sigue con su
/// alerta visual.
class AppFeedback {
  final Map<Cue, AudioPlayer> _players = {};
  int _wakeHolders = 0;

  /// Idioma de la voz (el de la app), o null si está desactivada en Ajustes:
  /// entonces solo suenan los pitidos.
  String? voiceLanguage;
  AudioPlayer? _voicePlayer;

  /// Última frase pedida: una más nueva reemplaza a la que esperaba su turno.
  int _voiceRequest = 0;

  /// Suena el pitido y, enseguida, la frase (si la voz está activada).
  void play(Cue cue, {Voice? voice}) {
    beep(cue);
    if (voice == null) return;
    // La voz entra cuando el pitido está acabando, para que se entienda.
    say(voice,
        after: switch (cue) {
          Cue.tick => const Duration(milliseconds: 100),
          Cue.phase => const Duration(milliseconds: 380),
          Cue.finish => const Duration(milliseconds: 700),
        });
  }

  /// Solo la frase, sin pitido.
  void say(Voice voice, {Duration after = Duration.zero}) {
    final language = voiceLanguage;
    if (voiceLanguages.contains(language)) speak(language!, voice, after);
  }

  Future<void> speak(String language, Voice voice, Duration after) async {
    final request = ++_voiceRequest;
    try {
      if (after > Duration.zero) await Future<void>.delayed(after);
      if (request != _voiceRequest) return;
      final player = _voicePlayer ??= await _newPlayer();
      await player.stop();
      if (request != _voiceRequest) return;
      await player.play(AssetSource('voice/$language/${voice.file}.wav'));
    } catch (e) {
      debugPrint('Voz no disponible: $e');
    }
  }

  /// Deja las frases listas para que la cuenta regresiva no llegue tarde.
  Future<void> prepareVoice() async {
    final language = voiceLanguage;
    if (!voiceLanguages.contains(language)) return;
    try {
      await AudioCache.instance.loadAll([for (final v in Voice.values) 'voice/$language/${v.file}.wav']);
    } catch (e) {
      debugPrint('Voz no disponible: $e');
    }
  }

  Future<void> beep(Cue cue) async {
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
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return;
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
  /// Frases dichas, como 'es/trabajo'.
  final said = <String>[];
  int wakeRequests = 0;

  @override
  Future<void> beep(Cue cue) async => played.add(cue);

  @override
  Future<void> speak(String language, Voice voice, Duration after) async => said.add('$language/${voice.file}');

  @override
  Future<void> prepareVoice() async {}

  @override
  Future<void> keepScreenOn(bool on) async => wakeRequests += on ? 1 : -1;
}

final feedbackProvider = Provider<AppFeedback>((ref) => AppFeedback());

/// Reloj de la app; las pruebas lo reemplazan para simular el paso del tiempo.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
