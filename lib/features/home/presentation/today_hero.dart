import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/labels.dart';
import '../../../data/db/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../profile/data/profile_repository.dart';
import '../../routines/data/routine_repository.dart';
import '../../routines/data/split_repository.dart';
import '../../welcome/welcome_art.dart';
import '../../workout/data/session_repository.dart';
import '../../workout/presentation/workout_format.dart';
import '../../workout/presentation/workout_screen.dart';

/// Lo de hoy, en grande: el entrenamiento en curso, la rutina que toca, el
/// descanso o, si no hay nada programado, elegir o crear una rutina.
class TodayHero extends ConsumerWidget {
  const TodayHero({super.key, required this.onChoose});

  /// Abre la lista de rutinas.
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final active = ref.watch(activeSessionProvider).value;
    final routines = ref.watch(routinesProvider).value;
    final suggestion = ref.watch(todaySuggestionProvider);
    final today = DateTime.now().weekday;
    final mine = ref.watch(profileProvider).value?.disciplines ?? const {};
    final usual = Discipline.values.where(mine.contains).firstOrNull ?? Discipline.gym;

    if (active != null) {
      final detail = ref.watch(sessionDetailProvider(active.id)).value;
      final sets = [for (final e in detail?.exercises ?? const <SessionExerciseDetail>[]) ...e.sets];
      return _Hero(
        discipline: detail == null || detail.exercises.isEmpty ? usual : detail.discipline,
        eyebrow: l.workoutActiveTitle,
        title: sessionTitle(l, active, detail?.routineName),
        text: [
          l.homeStartedAt(MaterialLocalizations.of(context).formatTimeOfDay(
            TimeOfDay.fromDateTime(active.startedAt.toLocal()),
            alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
          )),
          if (sets.isNotEmpty) l.homeSetsDone(sets.where((s) => s.completed).length, sets.length),
        ].join(' '),
        button: _HeroButton(
          key: const Key('home.continue'),
          icon: Icons.play_arrow,
          label: l.workoutContinue,
          onPressed: () => context.push(Routes.session(active.id)),
        ),
      );
    }

    if (routines == null || suggestion.isLoading) {
      return _Hero(discipline: usual, eyebrow: l.homeTodayTitle, title: '', text: '');
    }

    if (routines.isEmpty) {
      return _Hero(
        discipline: usual,
        eyebrow: l.homeTodayTitle,
        title: l.homeFirstRoutine,
        text: l.homeFirstRoutineHint,
        button: _HeroButton(
          key: const Key('home.create'),
          icon: Icons.add,
          label: l.homeCreateRoutine,
          onPressed: () => context.push(Routes.routineNew),
        ),
      );
    }

    final s = suggestion.value;
    if (s != null) {
      final last = ref.watch(routineLastDurationProvider(s.routine.id)).value;
      return _Hero(
        discipline: s.routine.discipline,
        eyebrow: s.reason == SuggestionReason.scheduled ? l.homeScheduled : l.homeSuggested(s.split!.split.name),
        title: s.routine.routine.name,
        text: [
          '${l.routineExerciseCount(s.routine.itemCount)}.',
          if (last != null && last.inMinutes > 0) l.homeLastTook(formatMinutes(last.inSeconds).replaceAll(' ', '\u00A0')),
        ].join(' '),
        button: _HeroButton(
          key: const Key('home.start'),
          icon: Icons.play_arrow,
          label: l.homeStart,
          onPressed: () => startWorkout(context, ref, routineId: s.routine.id),
        ),
        onOther: onChoose,
        other: l.homeChooseRoutine,
      );
    }

    if (ref.watch(todayIsRestProvider)) {
      final next = nextScheduled(ref.watch(scheduleProvider).value ?? const {}, routines, today);
      return _Hero(
        key: const Key('home.restDay'),
        discipline: usual,
        resting: true,
        eyebrow: l.homeRestDay,
        title: next == null
            ? l.homeRestTitle
            : next.days == 1
                ? l.homeBackTomorrow
                : l.homeBackOn(l.weekdayLong((today + next.days - 1) % 7 + 1)),
        text: [if (next != null) l.homeNextIs(next.routine.routine.name), l.homeRestWhy].join(' '),
        button: _HeroButton(
          key: const Key('home.choose'),
          icon: Icons.list,
          label: l.homeTrainAnyway,
          onPressed: onChoose,
        ),
      );
    }

    return _Hero(
      discipline: usual,
      eyebrow: '${l.homeTodayTitle} · ${l.weekdayLong(today)}',
      title: l.homeChooseTitle,
      text: l.homeNothingPlanned,
      button: _HeroButton(
        key: const Key('home.choose'),
        icon: Icons.list,
        label: l.homeChooseButton,
        onPressed: onChoose,
      ),
    );
  }
}

/// La próxima rutina programada después de [today] (1 = lunes) y en cuántos
/// días, sin contar hoy; null si no hay ninguna.
({int days, RoutineSummary routine})? nextScheduled(
    Map<int, String> schedule, List<RoutineSummary> routines, int today) {
  for (var days = 1; days < 7; days++) {
    final id = schedule[(today + days - 1) % 7 + 1];
    final routine = routines.where((r) => r.id == id).firstOrNull;
    if (routine != null) return (days: days, routine: routine);
  }
  return null;
}

class _Hero extends ConsumerWidget {
  const _Hero({
    super.key,
    required this.discipline,
    required this.eyebrow,
    required this.title,
    required this.text,
    this.button,
    this.resting = false,
    this.other,
    this.onOther,
  });

  final Discipline discipline;
  final bool resting;
  final String eyebrow, title, text;
  final Widget? button;
  final String? other;
  final VoidCallback? onOther;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final (background, ink) = heroColors(theme.colorScheme);
    final sex = ref.watch(profileProvider).value?.sex;
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(builder: (context, box) {
        // Con letra grande en un celular angosto, el dibujo le quita sitio al
        // texto: se omite.
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final wide = box.maxWidth >= 480;
        final art = box.maxWidth / scale < 270 ? 0.0 : wide ? 220.0 : (box.maxWidth * 0.43).clamp(0.0, 170.0);
        return Padding(
          padding: EdgeInsets.all(wide ? 28 : 20).copyWith(bottom: other == null ? null : 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(eyebrow, style: theme.textTheme.labelLarge?.copyWith(color: ink)),
                        const SizedBox(height: 4),
                        Text(
                          title,
                          style: (title.length > 14 && !wide
                                  ? theme.textTheme.headlineSmall
                                  : theme.textTheme.headlineLarge)
                              ?.copyWith(color: ink, fontWeight: FontWeight.w700, height: 1.15),
                        ),
                        const SizedBox(height: 8),
                        Text(text, style: theme.textTheme.bodyMedium?.copyWith(color: ink)),
                      ],
                    ),
                  ),
                  if (art > 0) ...[
                    const SizedBox(width: 8),
                    ExcludeSemantics(
                      child: CustomPaint(
                        size: Size.square(art),
                        painter: DisciplineArt(discipline, sex: sex, resting: resting, disc: ink.withValues(alpha: 0.14)),
                      ),
                    ),
                  ],
                ],
              ),
              if (button != null) ...[const SizedBox(height: 16), button!],
              if (other != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: TextButton(
                    key: const Key('home.choose'),
                    style: TextButton.styleFrom(foregroundColor: ink),
                    onPressed: onOther,
                    child: Text(other!),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}

/// Fondo y texto del recuadro principal, con el color de la app.
(Color, Color) heroColors(ColorScheme cs) => cs.brightness == Brightness.dark
    ? (cs.primaryContainer, cs.onPrimaryContainer)
    : (Color.lerp(cs.primary, Colors.black, 0.18)!, cs.onPrimary);

class _HeroButton extends StatelessWidget {
  const _HeroButton({super.key, required this.icon, required this.label, required this.onPressed});
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final (background, ink) = heroColors(Theme.of(context).colorScheme);
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: ink,
        foregroundColor: background,
        minimumSize: const Size.fromHeight(52),
        textStyle: Theme.of(context).textTheme.titleMedium,
      ),
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label, textAlign: TextAlign.center),
    );
  }
}
