import 'dart:io';

import 'package:avanzarfit/core/workout_notification.dart';
import 'package:avanzarfit/data/db/database.dart';
import 'package:avanzarfit/data/seed/catalog_seed.dart';
import 'package:avanzarfit/features/catalog/data/technique_repository.dart';
import 'package:avanzarfit/features/reminder/reminder_plan.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Recordatorio para entrenar y fichas de técnica nuevas.
class ReminderNotifier extends WorkoutNotifier {
  ReminderNotifier({this.allowed = true, this.grants = true});
  bool allowed;
  final bool grants;
  int asked = 0, calls = 0;
  bool alarmsBlocked = false;

  @override
  Future<bool> restAlertsBlocked() async => alarmsBlocked;
  List<TrainingReminder> reminders = const [];

  @override
  bool get supportsReminders => true;
  @override
  Future<bool> notificationsAllowed() async => allowed;
  @override
  Future<void> allowNotifications() async {
    asked++;
    if (grants) allowed = true;
  }

  @override
  Future<bool> setReminders(List<TrainingReminder> reminders, {required String channelName}) async {
    calls++;
    this.reminders = reminders;
    return true;
  }
}

void main() {
  // Lunes 21 de diciembre de 2026, 18:00.
  final now = DateTime(2026, 12, 21, 18);

  group('cálculo', () {
    List<Reminder> next(ReminderPlan p, {DateTime? at, bool trained = false}) => upcomingReminders(p, at ?? now,
        trainedToday: trained, routineOn: (d) => d.weekday == 1 ? 'Torso' : null);

    test('dos semanas, solo los días elegidos y a la hora elegida', () {
      const plan = ReminderPlan(enabled: true, minutes: 19 * 60 + 30, days: {1, 4});
      final r = next(plan);
      expect([for (final x in r) x.at], [
        DateTime(2026, 12, 21, 19, 30),
        DateTime(2026, 12, 24, 19, 30),
        DateTime(2026, 12, 28, 19, 30),
        DateTime(2026, 12, 31, 19, 30),
      ]);
      expect([for (final x in r) x.routine], ['Torso', null, 'Torso', null]);
      // Si ya entrenó hoy, o ya pasó la hora, empieza en el siguiente.
      expect(next(plan, trained: true).first.at, DateTime(2026, 12, 24, 19, 30));
      expect(next(plan, at: DateTime(2026, 12, 21, 19, 30)).first.at, DateTime(2026, 12, 24, 19, 30));
      expect(next(plan.copyWith(enabled: false)), isEmpty);
      // Todos los días: caben en los 14 avisos que se reservan.
      expect(next(plan.copyWith(days: {1, 2, 3, 4, 5, 6, 7})), hasLength(ReminderPlan.horizonDays));
    });

    test('se guarda y se lee igual; un texto dañado lo deja apagado', () {
      final p = ReminderPlan.decode(const ReminderPlan(enabled: true, minutes: 375, days: {6, 2}).encode());
      expect((p.enabled, p.minutes), (true, 375));
      expect(p.days, {2, 6});
      for (final bad in [null, '', '{', '[]', '{"enabled":true}']) {
        expect(ReminderPlan.decode(bad).enabled, isFalse, reason: '$bad');
      }
    });

    test('días propuestos: la programación o los que no son de descanso', () {
      expect(suggestedReminderDays([1, 3, 5], {7}), {1, 3, 5});
      expect(suggestedReminderDays(const [], {6, 7}), {1, 2, 3, 4, 5});
    });
  });

  group('en la app', () {
    Future<void> openTraining(WidgetTester tester) async {
      await tester.tap(find.text('Ajustes').last);
      await tester.pumpAndSettle();
      await tapKeyIn(tester, 'settings.group.training');
    }

    Future<ReminderPlan> plan(WidgetTester tester, AppDatabase db) async => ReminderPlan.decode(
        (await inApp(tester, () => db.select(db.appSettings).getSingle())).reminderJson);

    testWidgets('sin notificaciones (computador) no aparece', (tester) async {
      await pumpApp(tester, const Size(1200, 900));
      await openTraining(tester);
      expect(find.byKey(const Key('settings.reminder')), findsNothing);
    });

    testWidgets('apagado por defecto; al activarlo usa la programación', (tester) async {
      final notifier = ReminderNotifier(allowed: false);
      final clock = FakeClock();
      final db = await pumpApp(tester, const Size(400, 1400),
          clock: clock, overrides: [workoutNotifierProvider.overrideWithValue(notifier)]);
      await inApp(tester, () async {
        final id = await db
            .into(db.routines)
            .insertReturning(RoutinesCompanion.insert(name: 'Pierna A'))
            .then((r) => r.id);
        await db.into(db.routineWeekdays).insert(RoutineWeekdaysCompanion.insert(routineId: id, weekday: 2));
      });
      await tester.pumpAndSettle();
      expect(notifier.reminders, isEmpty);
      expect(notifier.asked, 0, reason: 'el permiso solo se pide al activarlo');

      await openTraining(tester);
      await tapKeyIn(tester, 'settings.reminder');
      expect((await plan(tester, db)).days, {2});
      expect(notifier.asked, 1);
      expect(find.byKey(const Key('settings.reminder.blocked')), findsNothing);
      expect([for (final r in notifier.reminders) (r.at, r.title)], [
        (DateTime(2026, 12, 22, 17), 'Hoy toca Pierna A'),
        (DateTime(2026, 12, 29, 17), 'Hoy toca Pierna A'),
      ]);

      // Otro día: sin rutina ese día, el texto es general.
      await tapKeyIn(tester, 'settings.reminder.day3');
      expect(notifier.reminders[1].title, 'Hoy es día de entrenar');
      await tapKeyIn(tester, 'settings.reminder.mine');
      expect((await plan(tester, db)).days, {2});
      // Siempre queda al menos un día.
      await tapKeyIn(tester, 'settings.reminder.day2');
      expect((await plan(tester, db)).days, {2});

      // Al entrenar el martes, el aviso de ese día se quita.
      clock.now = DateTime(2026, 12, 22, 10);
      await inApp(
          tester,
          () => db.into(db.sessions).insert(SessionsCompanion.insert(
              startedAt: clock.now, endedAt: Value(clock.now.add(const Duration(hours: 1))))));
      await tester.pumpAndSettle();
      expect([for (final r in notifier.reminders) r.at],
          [DateTime(2026, 12, 29, 17)]);

      await tapKeyIn(tester, 'settings.reminder');
      expect(notifier.reminders, isEmpty);
      expect((await plan(tester, db)).days, {2}, reason: 'recuerda los días para la próxima vez');
    });

    testWidgets('no se reprograma si nada cambió, y sigue el idioma', (tester) async {
      final notifier = ReminderNotifier();
      final db = await pumpApp(tester, const Size(400, 900),
          clock: FakeClock(), overrides: [workoutNotifierProvider.overrideWithValue(notifier)]);
      await inApp(
          tester,
          () => db.updateSettings(AppSettingsCompanion(
              reminderJson: Value(const ReminderPlan(enabled: true, days: {5}).encode()))));
      await tester.pumpAndSettle();
      final calls = notifier.calls;
      expect(notifier.reminders, hasLength(2));
      await inApp(tester, () => db.updateSettings(const AppSettingsCompanion(rirEnabled: Value(true))));
      await tester.pumpAndSettle();
      expect(notifier.calls, calls);
      await inApp(tester, () => db.updateSettings(const AppSettingsCompanion(language: Value('en'))));
      await tester.pumpAndSettle();
      expect(notifier.reminders.first.title, 'Today is a training day');
    });

    testWidgets('sin alarmas avisa del retraso; al permitirlas, reprograma', (tester) async {
      final notifier = ReminderNotifier()..alarmsBlocked = true;
      await pumpApp(tester, const Size(400, 1400),
          clock: FakeClock(), overrides: [workoutNotifierProvider.overrideWithValue(notifier)]);
      await openTraining(tester);
      await tapKeyIn(tester, 'settings.reminder');
      expect(find.textContaining('hasta una hora después'), findsOneWidget);
      final calls = notifier.calls;
      // Va a los ajustes de Android, da el permiso y vuelve.
      notifier.alarmsBlocked = false;
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await tester.pumpAndSettle();
      expect(find.textContaining('hasta una hora después'), findsNothing);
      expect(notifier.calls, calls + 1);
    });

    testWidgets('sin permiso lo dice y deja intentarlo', (tester) async {
      final notifier = ReminderNotifier(allowed: false, grants: false);
      await pumpApp(tester, const Size(320, 900),
          clock: FakeClock(), overrides: [workoutNotifierProvider.overrideWithValue(notifier)]);
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      await openTraining(tester);
      await tapKeyIn(tester, 'settings.reminder');
      expect(find.byKey(const Key('settings.reminder.blocked')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('settings.reminder.day7')));
      expect(tester.takeException(), isNull);
    });
  });

  test('Android: el aviso sobrevive a un reinicio', () {
    final m = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(m, contains('android.permission.RECEIVE_BOOT_COMPLETED'));
    expect(m, contains('ScheduledNotificationBootReceiver'));
  });

  test('fichas: 320, y los ejercicios más populares tienen la suya', () {
    final t = TechniqueCatalog.parse(File(TechniqueCatalog.assetPath).readAsStringSync());
    final catalog = SeedCatalog.parse(File(SeedCatalog.assetPath).readAsStringSync());
    int of(Discipline d) => catalog.exercises.where((e) => e.discipline == d && t.has(e.key)).length;
    expect((of(Discipline.gym), of(Discipline.calisthenics), of(Discipline.bands)), (147, 104, 51));
    expect(t.keys, hasLength(320));
    // Ningún texto repetido entre pasos y errores de una misma ficha.
    for (final k in t.keys) {
      for (final lang in ['es', 'en']) {
        final c = t.of(k, lang)!;
        final all = [...c.steps, ...c.errors, c.tip];
        expect(all.toSet(), hasLength(all.length), reason: '$k $lang');
      }
    }
  });
}
