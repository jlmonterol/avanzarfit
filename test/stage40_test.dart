import 'dart:typed_data';

import 'package:avanzarfit/app/router.dart';
import 'package:avanzarfit/core/feedback.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/features/timer/domain/timer_config.dart';
import 'package:avanzarfit/features/timer/domain/timer_engine.dart';
import 'package:avanzarfit/features/timer/domain/timer_voice.dart';
import 'package:avanzarfit/features/tools/domain/creatine.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 860);

void main() {
  Future<void> open(WidgetTester tester, String route, {Object? extra}) async {
    GoRouter.of(tester.element(find.byType(Scaffold).last)).push(route, extra: extra);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Avanza el reloj segundo a segundo.
  Future<void> run(WidgetTester tester, FakeClock clock, int seconds) async {
    for (var i = 0; i < seconds; i++) {
      clock.advance(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key));
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  group('voz', () {
    testWidgets('están todos los audios, en los dos idiomas', (tester) async {
      await tester.runAsync(() async {
        for (final lang in voiceLanguages) {
          for (final v in Voice.values) {
            final wav = await rootBundle.load('assets/voice/$lang/${v.file}.wav');
            expect(wav.getUint16(22, Endian.little), 1, reason: 'mono: $lang/${v.file}');
            final seconds = (wav.lengthInBytes - 44) / 88200;
            // Los números tienen que caber en su segundo.
            expect(seconds, lessThan(countdown.contains(v) ? 0.8 : 2.5), reason: '$lang/${v.file}');
          }
        }
      });
    });

    List<Voice> voices(TimerConfig c) {
      final p = buildPhases(c);
      return [for (var i = 0; i < p.length; i++) voiceForPhase(p, i, c.methodology)];
    }

    test('nombre de cada fase y última ronda', () {
      expect(
        voices(const TimerConfig(methodology: TimerMethodology.hiit, rounds: 2, cycles: 2)),
        [
          Voice.prepare, Voice.work, Voice.rest, Voice.work, Voice.longRest, //
          Voice.work, Voice.rest, Voice.lastRound,
        ],
      );
      const e = TimerExercise(exerciseId: 'x');
      expect(
        voices(const TimerConfig(methodology: TimerMethodology.circuit, rounds: 2, prepareS: 0, exercises: [e, e])),
        [Voice.work, Voice.rest, Voice.work, Voice.longRest, Voice.lastRound, Voice.rest, Voice.work],
      );
      expect(voices(const TimerConfig(methodology: TimerMethodology.emom, rounds: 3, prepareS: 0)),
          [Voice.work, Voice.work, Voice.lastRound]);
      expect(voices(const TimerConfig(methodology: TimerMethodology.deathBy, rounds: 2, prepareS: 0)),
          [Voice.work, Voice.work]);
      expect(voices(const TimerConfig(methodology: TimerMethodology.amrap, timeCapS: 60, prepareS: 0)), [Voice.work]);
    });

    test('avisos', () {
      expect(noticeVoice(remainingS: 10, totalS: 30), isNull);
      expect(noticeVoice(remainingS: 10, totalS: 60), Voice.tenSeconds);
      expect(noticeVoice(remainingS: 60, totalS: 120, halfway: true), Voice.halfway);
      expect(noticeVoice(remainingS: 60, totalS: 120), isNull);
      expect(noticeVoice(remainingS: 30, totalS: 60, halfway: true), isNull);
    });

    testWidgets('secuencia completa: pitidos y voz, con partes y repetición', (tester) async {
      final clock = FakeClock(), feedback = SilentFeedback();
      await pumpApp(tester, phone, clock: clock, feedback: feedback);
      await open(
        tester,
        Routes.timerRun,
        extra: const TimerConfig(
          methodology: TimerMethodology.amrap,
          prepareS: 6,
          timeCapS: 120,
          finalRestS: 5,
          repeat: 2,
          then: [TimerConfig(methodology: TimerMethodology.emom, prepareS: 6, rounds: 1, intervalS: 20)],
        ),
      );
      expect(feedback.said, ['es/preparacion']);
      expect(feedback.played, isEmpty);
      const count = ['es/tres', 'es/dos', 'es/uno'];
      await run(tester, clock, 6 + 120 + 5 + 6 + 20);
      expect(feedback.said, [
        'es/preparacion', ...count, 'es/trabajo', 'es/mitad_del_tiempo', 'es/diez_segundos', ...count, //
        'es/descanso_final', ...count, 'es/siguiente_parte', ...count, 'es/trabajo', ...count,
        'es/nueva_repeticion',
      ]);
      // Los pitidos suenan igual que siempre: 3 por cuenta y uno por cambio.
      expect(feedback.played.where((c) => c == Cue.tick).length, 15);
      expect(feedback.played.where((c) => c == Cue.phase).length, 5);

      feedback.said.clear();
      await tester.tap(find.byKey(const Key('timer.ring')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('timer.ring')));
      await tester.pump();
      expect(feedback.said, ['es/pausa', 'es/continuamos']);
      await run(tester, clock, 6 + 120 + 5 + 6 + 20);
      expect(feedback.said.last, 'es/terminado');
      expect(feedback.played.last, Cue.finish);
    });

    testWidgets('sin preparación o con una corta no se cruza con la cuenta', (tester) async {
      final clock = FakeClock(), feedback = SilentFeedback();
      await pumpApp(tester, phone, clock: clock, feedback: feedback);
      await open(
        tester,
        Routes.timerRun,
        extra: const TimerConfig(
          methodology: TimerMethodology.emom,
          prepareS: 0,
          rounds: 1,
          intervalS: 5,
          then: [TimerConfig(methodology: TimerMethodology.emom, prepareS: 5, rounds: 1, intervalS: 5)],
        ),
      );
      await run(tester, clock, 5);
      expect(feedback.said, ['es/trabajo', 'es/tres', 'es/dos', 'es/uno', 'es/preparacion']);
    });

    testWidgets('se desactiva en Ajustes y sigue el idioma de la app', (tester) async {
      final clock = FakeClock(), feedback = SilentFeedback();
      final db = await pumpApp(tester, phone, clock: clock, feedback: feedback);
      expect(feedback.voiceLanguage, 'es');
      await inApp(tester, () => db.updateSettings(const AppSettingsCompanion(language: Value('en'))));
      await tester.pumpAndSettle();
      expect(feedback.voiceLanguage, 'en');

      await open(tester, Routes.quickRest);
      await tester.tap(find.byKey(const Key('restq.preset.60')));
      await tester.pump();
      await run(tester, clock, 60);
      expect(feedback.said,
          ['en/descanso', 'en/diez_segundos', 'en/tres', 'en/dos', 'en/uno', 'en/descanso_terminado']);
      feedback.said.clear();
      feedback.played.clear();
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Settings').last);
      await tester.pumpAndSettle();
      await tapKeyIn(tester, 'settings.group.timer');
      await tapKey(tester, 'settings.timerVoice');
      await tester.pump(const Duration(milliseconds: 200));
      expect(feedback.voiceLanguage, isNull);
      await open(tester, Routes.timerRun,
          extra: const TimerConfig(methodology: TimerMethodology.emom, prepareS: 5, rounds: 1, intervalS: 5));
      await run(tester, clock, 10);
      expect(feedback.said, isEmpty);
      expect(feedback.played, [Cue.tick, Cue.tick, Cue.tick, Cue.phase, Cue.tick, Cue.tick, Cue.tick, Cue.finish]);
    });
  });

  group('creatina', () {
    test('dosis', () {
      var p = creatinePlan(70);
      expect((p.dailyG, p.loadingDoseG, p.loadingDayG), (5, 5, 20));
      p = creatinePlan(42);
      expect((p.dailyG, p.loadingDoseG, p.loadingDayG), (4, 3, 12));
      expect(creatinePlan(30).dailyG, 3);
      // Tope de la carga y del mantenimiento.
      p = creatinePlan(150);
      expect((p.dailyG, p.loadingDayG), (5, 24));
      expect(creatinePlan(90, largeAthlete: true).dailyG, 9);
      expect(creatinePlan(150, largeAthlete: true).dailyG, 10);
      for (var kg = 30.0; kg <= 300; kg++) {
        final p = creatinePlan(kg);
        expect(p.loadingDayG, lessThanOrEqualTo(kg * 0.3 + 1e-9));
        expect(p.dailyG, inInclusiveRange(3, 5));
      }
    });

    testWidgets('calculadora en el celular', (tester) async {
      await pumpApp(tester, phone);
      await open(tester, Routes.toolCreatine);
      String text(String key) => tester.widget<Text>(find.byKey(Key(key))).data!;
      expect(find.byKey(const Key('creatine.daily')), findsNothing);
      await tester.enterText(find.byKey(const Key('creatine.weight')), '90');
      await tester.pumpAndSettle();
      expect(text('creatine.daily'), '5 g al día');
      await tapKey(tester, 'creatine.large');
      expect(text('creatine.daily'), '9 g al día');
      await tester.ensureVisible(find.text('Con carga'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Con carga'));
      await tester.pumpAndSettle();
      expect(text('creatine.loading'), '24 g al día');
      // Con una precaución marcada no se da ninguna dosis.
      await tapKey(tester, 'creatine.kidney');
      expect(find.byKey(const Key('creatine.daily')), findsNothing);
      expect(find.byKey(const Key('creatine.loading')), findsNothing);
      expect(find.byKey(const Key('creatine.caution')), findsOneWidget);
      await tapKey(tester, 'creatine.kidney');
      await tester.enterText(find.byKey(const Key('creatine.weight')), '10');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('creatine.error')), findsOneWidget);
    });

    testWidgets('toma el peso y la edad del perfil, en libras', (tester) async {
      final db = await pumpApp(tester, phone);
      await inApp(tester, () async {
        await db.updateSettings(const AppSettingsCompanion(weightUnit: Value(WeightUnit.lb)));
        await db.into(db.profiles).insertOnConflictUpdate(
            ProfilesCompanion.insert(birthDate: Value(DateTime(DateTime.now().year - 16))));
        await db.into(db.bodyWeightEntries).insert(
            BodyWeightEntriesCompanion.insert(date: DateTime(2026), weightKg: 60));
      });
      await tester.pumpAndSettle();
      await open(tester, Routes.toolCreatine);
      await tester.pumpAndSettle();
      expect(find.textContaining('(lb)'), findsOneWidget);
      expect(find.text('132,28'), findsOneWidget);
      expect(find.byKey(const Key('creatine.caution')), findsOneWidget);
      await tapKey(tester, 'creatine.minor');
      expect(find.text('5 g al día'), findsOneWidget);
    });
  });
}

const countdown = [Voice.three, Voice.two, Voice.one];
