import 'package:avanzarfit/app/router.dart';
import 'package:avanzarfit/core/feedback.dart';
import 'package:avanzarfit/core/workout_notification.dart';
import 'package:avanzarfit/features/workout/presentation/rest_timer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

class FakeNotifier extends WorkoutNotifier {
  FakeNotifier({this.mode = RestAlertMode.exact, this.blocked = false});
  final RestAlertMode mode;
  bool blocked;
  int allowed = 0;
  final pending = <int, DateTime>{};
  final titles = <String>[];
  final voices = <String?>[];

  @override
  bool get supportsRestAlerts => true;
  @override
  Future<bool> restAlertsBlocked() async => blocked;
  @override
  Future<void> allowRestAlerts() async {
    allowed++;
    blocked = false;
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
    pending[slot] = endsAt;
    titles.add(title);
    voices.add(voiceLanguage);
    return mode;
  }

  @override
  Future<void> cancelRestEnd(int slot) async => pending.remove(slot);
}

void main() {
  void lifecycle(WidgetTester tester, List<AppLifecycleState> states) =>
      states.forEach(tester.binding.handleAppLifecycleStateChanged);
  Future<void> hide(WidgetTester tester) async {
    lifecycle(tester, [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]);
    await tester.pump();
  }

  Future<void> show(WidgetTester tester) async {
    lifecycle(tester, [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await tester.pump();
  }

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Scaffold).last));

  Future<void> wait(WidgetTester tester, int ms) async {
    await tester.runAsync(() => Future<void>.delayed(Duration(milliseconds: ms)));
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// La barra del descanso sola, dentro de la app.
  Future<void> openBanner(WidgetTester tester) async {
    Navigator.of(tester.element(find.byType(Scaffold).last), rootNavigator: true)
        .push(MaterialPageRoute<void>(builder: (_) => const Scaffold(bottomNavigationBar: RestBanner())));
    await tester.pumpAndSettle();
  }

  testWidgets('al apagar la pantalla se programa el aviso y al volver se quita', (tester) async {
    final n = FakeNotifier();
    await pumpApp(tester, const Size(400, 860), overrides: [workoutNotifierProvider.overrideWithValue(n)]);
    // Sin descanso no se programa nada.
    await hide(tester);
    expect(n.titles, isEmpty);
    await show(tester);

    final rest = containerOf(tester).read(restTimerProvider.notifier)..start(90);
    final endsAt = containerOf(tester).read(restTimerProvider)!.endsAt;
    await hide(tester);
    expect(n.pending, {0: endsAt});
    expect(n.titles, ['Descanso terminado']);
    await show(tester);
    expect(n.pending, isEmpty);

    // Con el tiempo ajustado se programa el nuevo final.
    rest.add(15);
    await hide(tester);
    expect(n.pending, {0: endsAt.add(const Duration(seconds: 15))});
    await show(tester);
    rest.stop();
    await hide(tester);
    expect(n.pending, isEmpty);
    await show(tester);
  });

  for (final (mode, sounds) in [
    (RestAlertMode.exact, 0),
    (RestAlertMode.none, 1),
    (RestAlertMode.approximate, 1),
  ]) {
    testWidgets('con el aviso ${mode.name} del sistema la app suena $sounds veces', (tester) async {
      final feedback = SilentFeedback();
      final n = FakeNotifier(mode: mode);
      await pumpApp(tester, const Size(400, 860),
          feedback: feedback, overrides: [workoutNotifierProvider.overrideWithValue(n)]);
      await openBanner(tester);
      containerOf(tester).read(restTimerProvider.notifier).start(1);
      await hide(tester);
      await wait(tester, 1200);
      // Si ya sonó la app, no queda otro aviso pendiente.
      expect(n.pending, hasLength(1 - sounds));
      await show(tester);
      await wait(tester, 100);
      expect(feedback.played.where((c) => c == Cue.phase), hasLength(sounds));
      containerOf(tester).read(restTimerProvider.notifier).stop();
      await tester.pumpAndSettle();
    });
  }

  testWidgets('si se vuelve a tiempo, avisa la app', (tester) async {
    final feedback = SilentFeedback();
    await pumpApp(tester, const Size(400, 860),
        feedback: feedback, overrides: [workoutNotifierProvider.overrideWithValue(FakeNotifier())]);
    await openBanner(tester);
    containerOf(tester).read(restTimerProvider.notifier).start(1);
    await hide(tester);
    await show(tester);
    await wait(tester, 1200);
    expect(feedback.played.where((c) => c == Cue.phase), hasLength(1));
    containerOf(tester).read(restTimerProvider.notifier).stop();
    await tester.pumpAndSettle();
  });

  testWidgets('el descanso del Timer también se programa, y en pausa no', (tester) async {
    final n = FakeNotifier();
    final clock = FakeClock()..now = DateTime.now();
    await pumpApp(tester, const Size(400, 860),
        clock: clock, overrides: [workoutNotifierProvider.overrideWithValue(n)]);
    GoRouter.of(tester.element(find.byType(Scaffold).last)).push(Routes.quickRest);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('restq.preset.60')));
    await tester.pump();
    await hide(tester);
    expect(n.pending, {1: clock.now.add(const Duration(seconds: 60))});
    await show(tester);
    await tester.tap(find.byKey(const Key('restq.pause')));
    await tester.pump();
    await hide(tester);
    expect(n.pending, isEmpty);
    await show(tester);
    // Al salir de la pantalla ya no hay nada que avisar.
    await tester.tap(find.byKey(const Key('restq.pause')));
    await tester.pump();
    GoRouter.of(tester.element(find.byType(Scaffold).last)).pop();
    await tester.pumpAndSettle();
    await hide(tester);
    expect(n.pending, isEmpty);
    await show(tester);
  });

  testWidgets('si falta el permiso se pide en el descanso y en Ajustes', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final n = FakeNotifier(blocked: true);
    await pumpApp(tester, const Size(320, 640), overrides: [workoutNotifierProvider.overrideWithValue(n)]);
    await openBanner(tester);
    containerOf(tester).read(restTimerProvider.notifier).start(60);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('rest.alertHint.allow')));
    expect(n.allowed, 1);
    // Al volver de los ajustes del teléfono, desaparece.
    await hide(tester);
    await show(tester);
    await tester.pump();
    expect(find.byKey(const Key('rest.alertHint')), findsNothing);

    n.blocked = true;
    await hide(tester);
    await show(tester);
    await tester.pump();
    await tester.tap(find.byKey(const Key('rest.alertHint.close')));
    await tester.pump();
    expect(find.byKey(const Key('rest.alertHint')), findsNothing);
    containerOf(tester).read(restTimerProvider.notifier).stop();
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold, skipOffstage: false).first)).push('/ajustes/grupo/training');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('settings.restAlert')));
    expect(find.descendant(of: find.byKey(const Key('settings.restAlert')), matching: find.text('Permitir')),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
