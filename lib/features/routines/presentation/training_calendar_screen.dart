import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/widgets/discipline_icon.dart';
import '../../../core/labels.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../workout/data/session_repository.dart';
import '../../workout/presentation/workout_format.dart';
import '../data/split_repository.dart';

/// Colores para distinguir las rutinas en el calendario.
const _routineColors = [
  Color(0xFF1E88E5),
  Color(0xFFE53935),
  Color(0xFF43A047),
  Color(0xFFFB8C00),
  Color(0xFF8E24AA),
  Color(0xFF00ACC1),
  Color(0xFF6D4C41),
  Color(0xFFD81B60),
];

/// Calendario de entrenamientos: qué días se entrenó y con qué rutina, mes a
/// mes; los días de descanso de la programación se marcan aparte.
class TrainingCalendarScreen extends ConsumerStatefulWidget {
  const TrainingCalendarScreen({super.key});

  @override
  ConsumerState<TrainingCalendarScreen> createState() => _TrainingCalendarScreenState();
}

class _TrainingCalendarScreenState extends ConsumerState<TrainingCalendarScreen> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? _selected;

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).toLanguageTag();
    final history = ref.watch(historyProvider).value;
    final settings = ref.watch(settingsProvider).value;
    final restDays = ref.watch(restDaysProvider);
    if (history == null || settings == null) {
      return Scaffold(appBar: AppBar(title: Text(l.calendarTitle)), body: const Center(child: CircularProgressIndicator()));
    }

    // Entrenamientos por día (hora local) y un color por rutina.
    final byDay = <DateTime, List<SessionSummary>>{};
    for (final s in history) {
      byDay.putIfAbsent(_day(s.session.startedAt.toLocal()), () => []).add(s);
    }
    final names = <String>[];
    for (final s in history.reversed) {
      final n = sessionTitle(l, s.session, s.routineName);
      if (!names.contains(n)) names.add(n);
    }
    Color colorOf(SessionSummary s) =>
        _routineColors[names.indexOf(sessionTitle(l, s.session, s.routineName)) % _routineColors.length];

    final first = _month;
    final daysInMonth = DateTime(first.year, first.month + 1, 0).day;
    final lead = first.weekday - 1; // lunes primero
    final monthSessions = [
      for (var d = 1; d <= daysInMonth; d++) ...?byDay[DateTime(first.year, first.month, d)],
    ];
    final monthNames = {for (final s in monthSessions) sessionTitle(l, s.session, s.routineName)};
    final today = _day(DateTime.now());
    final selected = _selected;
    final listed = selected == null ? monthSessions.reversed.toList() : (byDay[selected] ?? const []);

    Widget cell(int d) {
      final date = DateTime(first.year, first.month, d);
      final sessions = byDay[date] ?? const <SessionSummary>[];
      final isToday = date == today;
      final isSelected = date == selected;
      final rest = sessions.isEmpty && restDays.contains(date.weekday) && !date.isAfter(today.add(const Duration(days: 60)));
      final color = sessions.isEmpty ? null : colorOf(sessions.first);
      return InkWell(
        key: Key('calendar.day.${DateFormat('yyyy-MM-dd').format(date)}'),
        borderRadius: BorderRadius.circular(8),
        onTap: () => setState(() => _selected = isSelected ? null : date),
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isSelected ? theme.colorScheme.secondaryContainer : null,
            border: isToday ? Border.all(color: theme.colorScheme.primary, width: 2) : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: color == null ? null : BoxDecoration(color: color, shape: BoxShape.circle),
                child: Text(
                  '$d',
                  style: TextStyle(
                    color: color == null ? null : Colors.white,
                    fontWeight: color == null ? null : FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(
                height: 14,
                child: sessions.length > 1
                    ? Text('+${sessions.length - 1}', style: theme.textTheme.labelSmall)
                    : rest
                        ? Icon(Icons.bedtime_outlined, size: 12, color: theme.colorScheme.outline)
                        : null,
              ),
            ],
          ),
        ),
      );
    }

    String monthTitle = DateFormat.yMMMM(lang).format(first);
    monthTitle = monthTitle[0].toUpperCase() + monthTitle.substring(1);

    return Scaffold(
      appBar: AppBar(title: Text(l.calendarTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconButton(
                        key: const Key('calendar.prev'),
                        tooltip: l.calendarPrev,
                        icon: const Icon(Icons.chevron_left),
                        onPressed: () => setState(() {
                          _month = DateTime(first.year, first.month - 1);
                          _selected = null;
                        }),
                      ),
                      Expanded(
                        child: Text(monthTitle,
                            key: const Key('calendar.month'),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium),
                      ),
                      IconButton(
                        key: const Key('calendar.next'),
                        tooltip: l.calendarNext,
                        icon: const Icon(Icons.chevron_right),
                        onPressed: () => setState(() {
                          _month = DateTime(first.year, first.month + 1);
                          _selected = null;
                        }),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      for (var w = 1; w <= 7; w++)
                        Expanded(
                          child: Text(l.weekdayShort(w),
                              textAlign: TextAlign.center, style: theme.textTheme.labelMedium),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  GridView.count(
                    crossAxisCount: 7,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 0.95,
                    children: [
                      for (var i = 0; i < lead; i++) const SizedBox.shrink(),
                      for (var d = 1; d <= daysInMonth; d++) cell(d),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(l.calendarMonthCount(monthSessions.length),
                      key: const Key('calendar.count'), style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      for (final n in names.where(monthNames.contains))
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                                color: _routineColors[names.indexOf(n) % _routineColors.length],
                                shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 4),
                          Text(n, style: theme.textTheme.bodySmall),
                        ]),
                      if (restDays.isNotEmpty)
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.bedtime_outlined, size: 14, color: theme.colorScheme.outline),
                          const SizedBox(width: 4),
                          Text(l.scheduleRestDay, style: theme.textTheme.bodySmall),
                        ]),
                    ],
                  ),
                  const Divider(height: 24),
                  Text(
                    selected == null
                        ? l.calendarMonthList
                        : MaterialLocalizations.of(context).formatFullDate(selected),
                    style: theme.textTheme.titleSmall,
                  ),
                  if (listed.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        selected != null && restDays.contains(selected.weekday)
                            ? l.calendarRestDay
                            : l.calendarNothing,
                        key: const Key('calendar.empty'),
                      ),
                    ),
                  for (final s in listed)
                    ListTile(
                      key: Key('calendar.session.${s.session.id}'),
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        radius: 16,
                        backgroundColor: colorOf(s),
                        child: DisciplineIcon(s.discipline, size: 18, color: Colors.white),
                      ),
                      title: Text(sessionTitle(l, s.session, s.routineName)),
                      subtitle: Text('${formatSessionDate(context, s.session.startedAt)}\n'
                          '${sessionSummaryLine(l, s, settings)}'),
                      isThreeLine: true,
                      onTap: () => context.push(Routes.session(s.session.id)),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
