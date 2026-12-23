import 'package:avanzarfit/data/db/enums.dart';
import 'package:avanzarfit/features/progress/domain/progress_math.dart';
import 'package:avanzarfit/features/timer/domain/timer_config.dart';
import 'package:avanzarfit/features/timer/presentation/quick_timers.dart';
import 'package:avanzarfit/features/timer/presentation/timer_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(400, 860);

void main() {
  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key)).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  test('períodos de 1 semana, 15 días y personalizado', () {
    final today = DateTime(2026, 12, 21, 18);
    const week = ChartPeriod(ChartRange.week);
    expect(week.contains(DateTime(2026, 12, 14, 9), today), isTrue);
    expect(week.contains(DateTime(2026, 12, 13, 23), today), isFalse);
    const fortnight = ChartPeriod(ChartRange.fortnight);
    expect(fortnight.contains(DateTime(2026, 12, 6), today), isTrue);
    expect(fortnight.contains(DateTime(2026, 12, 5, 23), today), isFalse);
    // Personalizado: ambas fechas incluidas, todo el día.
    final custom = ChartPeriod(ChartRange.custom, from: DateTime(2026, 11, 1), to: DateTime(2026, 11, 30));
    expect(custom.contains(DateTime(2026, 11, 1), today), isTrue);
    expect(custom.contains(DateTime(2026, 11, 30, 22), today), isTrue);
    expect(custom.contains(DateTime(2026, 12, 1), today), isFalse);
    expect(custom.contains(DateTime(2026, 10, 31, 23), today), isFalse);
  });

  test('Tabata guardado se abre como Tabata HIIT con sus tiempos', () {
    final old = TimerConfig.fromJson({'methodology': 'tabata', 'workS': 20, 'restS': 10, 'rounds': 8});
    expect(old.methodology, TimerMethodology.hiit);
    expect((old.workS, old.restS, old.rounds), (20, 10, 8));
    expect(offeredMethodologies, isNot(contains(TimerMethodology.tabata)));
    final d = TimerConfig.defaults(TimerMethodology.hiit);
    expect((d.workS, d.restS, d.rounds), (20, 10, 8));
  });

  test('niveles de fatiga del descanso', () {
    expect(restLevel(0), RestLevel.high);
    expect(restLevel(0.49), RestLevel.high);
    expect(restLevel(0.5), RestLevel.medium);
    expect(restLevel(0.84), RestLevel.medium);
    expect(restLevel(0.85), RestLevel.recovered);
  });

  testWidgets('el Timer ofrece Tabata HIIT y no Tabata', (tester) async {
    await pumpApp(tester, phone);
    await tester.tap(find.text('Timer').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('timer.method.tabata')), findsNothing);
    expect(find.text('Tabata HIIT'), findsOneWidget);
    expect(find.text('HIIT'), findsNothing);
  });

  testWidgets('Descanso cambia de rojo a naranja y a verde, sin textos de fatiga', (tester) async {
    final clock = FakeClock();
    await pumpApp(tester, phone, clock: clock);
    await tester.tap(find.text('Timer').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'timer.quickRest');
    await tester.tap(find.byKey(const Key('restq.preset.60')));
    await tester.pump();

    Color background() => tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor!;
    Future<void> advance(int s) async {
      clock.advance(Duration(seconds: s));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
    }

    final brightness = Theme.of(tester.element(find.byType(Scaffold).last)).brightness;
    Color level(RestLevel l) => timerSchemes.first.of(restTone(l), brightness).background;
    expect(find.textContaining('Fatiga'), findsNothing);
    expect(find.byKey(const Key('restq.bar')), findsOneWidget);
    expect(background(), level(RestLevel.high));
    await advance(30); // 50 %
    expect(background(), level(RestLevel.medium));
    await advance(21); // 85 %
    expect(background(), level(RestLevel.recovered));
    await advance(10);
    expect(find.byKey(const Key('restq.repeat')), findsOneWidget);
  });

  testWidgets('Guardar del perfil queda al final, después del peso corporal', (tester) async {
    await pumpApp(tester, phone);
    await tester.tap(find.text('Ajustes').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('settings.profile')), 200,
        scrollable: find.byType(Scrollable).last);
    await tapKey(tester, 'settings.profile');
    final save = find.byKey(const Key('profile.save'));
    final photos = find.text('Fotos de progreso');
    await tester.scrollUntilVisible(save, 300, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(photos, findsWidgets);
    expect(tester.getTopLeft(save).dy > tester.getTopLeft(photos.first).dy, isTrue);
  });

  testWidgets('los botones de Android no tapan la app', (tester) async {
    tester.view.padding = const FakeViewPadding(bottom: 48);
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    await pumpApp(tester, phone);
    final nav = tester.getBottomLeft(find.byType(NavigationBar));
    expect(nav.dy, lessThanOrEqualTo(860 - 48));
  });
}
