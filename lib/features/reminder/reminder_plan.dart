import 'dart:convert';

/// Recordatorio para entrenar: opcional y apagado hasta que se active.
class ReminderPlan {
  const ReminderPlan({this.enabled = false, this.minutes = 17 * 60, this.days = const {}});

  /// Días que se dejan programados. Si no se abre la app en ese tiempo, deja
  /// de avisar: no insiste a quien ya no la usa.
  static const horizonDays = 14;

  final bool enabled;

  /// Hora del aviso, en minutos desde la medianoche.
  final int minutes;

  /// Días de la semana (1 = lunes … 7 = domingo).
  final Set<int> days;

  ReminderPlan copyWith({bool? enabled, int? minutes, Set<int>? days}) => ReminderPlan(
        enabled: enabled ?? this.enabled,
        minutes: minutes ?? this.minutes,
        days: days ?? this.days,
      );

  String encode() =>
      jsonEncode({'enabled': enabled, 'minutes': minutes, 'days': days.toList()..sort()});

  /// Un texto vacío o dañado deja el recordatorio apagado.
  factory ReminderPlan.decode(String? text) {
    if (text == null) return const ReminderPlan();
    try {
      final j = jsonDecode(text) as Map<String, Object?>;
      return ReminderPlan(
        enabled: j['enabled'] == true,
        minutes: (j['minutes'] as int).clamp(0, 24 * 60 - 1),
        days: {
          for (final d in j['days'] as List)
            if (d is int && d >= 1 && d <= 7) d,
        },
      );
    } catch (_) {
      return const ReminderPlan();
    }
  }
}

/// Días que se proponen: los que tienen rutina en la programación o, si no hay
/// ninguno, todos menos los de descanso.
Set<int> suggestedReminderDays(Iterable<int> scheduled, Set<int> restDays) => scheduled.isNotEmpty
    ? scheduled.toSet()
    : {for (var d = 1; d <= 7; d++) if (!restDays.contains(d)) d};

/// Un aviso: cuándo sale y la rutina de ese día, si se sabe.
typedef Reminder = ({DateTime at, String? routine});

/// Avisos que siguen desde [now]. El de hoy no sale si ya se entrenó
/// ([trainedToday]) o si la hora ya pasó.
List<Reminder> upcomingReminders(
  ReminderPlan plan,
  DateTime now, {
  required bool trainedToday,
  required String? Function(DateTime day) routineOn,
}) {
  if (!plan.enabled) return const [];
  return [
    for (var i = trainedToday ? 1 : 0; i < ReminderPlan.horizonDays; i++)
      if (DateTime(now.year, now.month, now.day + i, plan.minutes ~/ 60, plan.minutes % 60)
          case final at when plan.days.contains(at.weekday) && at.isAfter(now))
        (at: at, routine: routineOn(at)),
  ];
}
