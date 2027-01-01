import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/export/xlsx.dart';
import '../../../core/feedback.dart' show clockProvider;
import '../../../core/file_io.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../profile/data/profile_repository.dart';
import '../../report/presentation/report_palette.dart';
import '../../report/presentation/report_brand.dart';
import '../../report/presentation/report_views.dart' show ReportColors, reportSheetWidth;
import '../data/food_log_repository.dart';
import '../domain/food_log.dart';
import '../domain/nutrition.dart';
import 'food_widgets.dart';
import 'nutrition_screen.dart' show foodDbProvider, mealTimeName;

/// Con más días que estos, la imagen lleva solo los totales.
const _detailDays = 7;

/// Enviar el registro al entrenador o nutricionista: 1, 7 o 30 días hasta
/// [day], como imagen o en Excel.
class FoodShareScreen extends ConsumerStatefulWidget {
  const FoodShareScreen({super.key, required this.day});
  final DateTime day;

  @override
  ConsumerState<FoodShareScreen> createState() => _FoodShareScreenState();
}

class _FoodShareScreenState extends ConsumerState<FoodShareScreen> {
  final _boundary = GlobalKey();
  int _days = 1;
  bool _busy = false;

  Future<void> _send(String extension, Future<Uint8List> Function() bytes) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    String? text;
    try {
      final from = addDays(widget.day, 1 - _days);
      final name = _days == 1 ? dayKey(widget.day) : '${dayKey(from)}_${dayKey(widget.day)}';
      final result = await ref.read(fileIoProvider).shareBytes('comida_$name.$extension', await bytes());
      text = switch (result) {
        Saved() => l.reportSaved,
        SavedAt(:final path) => l.fileSavedAt(path),
        Cancelled() => null,
      };
    } catch (_) {
      text = l.fileErrorSave;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (text != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    }
  }

  /// La hoja a 1080 px de ancho, en PNG.
  Future<Uint8List> _png() async {
    final boundary = await brandedBoundary(_boundary);
    final image = await boundary.toImage(pixelRatio: 1080 / reportSheetWidth);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final from = addDays(widget.day, 1 - _days);
    final entries = ref.watch(foodRangeProvider((dayKey(from), dayKey(widget.day)))).value;
    final foods = ref.watch(foodDbProvider).value;
    final profile = ref.watch(profileProvider).value;
    final goal = ref.watch(dayGoalProvider);
    final palette = ReportPalette.from(AppColor.byName(ref.watch(settingsProvider).value?.appColor));
    final ready = entries != null && entries.isNotEmpty && foods != null && !_busy;
    final english = isEnglish(context);
    final today = dayKey(ref.watch(clockProvider)());
    return Scaffold(
      appBar: AppBar(title: Text(l.foodShareTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<int>(
                    key: const Key('food.share.days'),
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: 1, label: Text(l.foodShareDay)),
                      ButtonSegment(value: 7, label: Text(l.foodShareWeek)),
                      ButtonSegment(value: 30, label: Text(l.foodShareMonth)),
                    ],
                    selected: {_days},
                    onSelectionChanged: (v) => setState(() => _days = v.single),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          key: const Key('food.share.png'),
                          onPressed: ready ? () => _send('png', _png) : null,
                          icon: const Icon(Icons.image_outlined),
                          label: Text(l.foodShareImage),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('food.share.xlsx'),
                          onPressed: ready
                              ? () => _send(
                                  'xlsx',
                                  () async =>
                                      buildFoodXlsx(l, entries, foods, goal, english,
                                      headerColor: palette.header, today: today))
                              : null,
                          icon: const Icon(Icons.table_chart_outlined),
                          label: Text(l.foodShareExcel),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(l.foodSharePrivacy, style: theme.textTheme.bodySmall),
                  if (_days > _detailDays) Text(l.foodShareMonthNote, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 16),
                  if (entries == null || foods == null)
                    const Center(child: CircularProgressIndicator())
                  else if (entries.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(l.foodShareEmpty,
                          key: const Key('food.share.empty'), textAlign: TextAlign.center),
                    )
                  else
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: DecoratedBox(
                        decoration: BoxDecoration(boxShadow: [
                          BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15), blurRadius: 10, offset: const Offset(0, 2)),
                        ]),
                        child: RepaintBoundary(
                          key: _boundary,
                          child: FoodSheet(
                            name: [profile?.firstName, profile?.lastName].nonNulls.join(' ').trim(),
                            from: from,
                            to: widget.day,
                            entries: entries,
                            foods: foods,
                            goal: goal,
                            palette: palette,
                            today: today,
                          ),
                        ),
                      ),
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

Map<String, List<FoodEntry>> _byDay(List<FoodEntry> entries) {
  final out = <String, List<FoodEntry>>{};
  for (final e in entries) {
    (out[e.day] ??= []).add(e);
  }
  return out;
}

/// Promedio de los días anotados. Hoy va a medias: si hay otros días, no
/// cuenta (y se avisa).
(FoodMacros, bool) _mean(Map<String, List<FoodEntry>> days, String today) {
  final noToday = days.length > 1 && days.containsKey(today);
  final mean = dailyMean([for (final d in days.entries) if (!noToday || d.key != today) sumEntries(d.value)]);
  return (mean!.mean, noToday);
}

/// Excel con dos hojas: los totales de cada día y cada alimento.
Uint8List buildFoodXlsx(
    AppLocalizations l, List<FoodEntry> entries, FoodDb foods, DayGoal? goal, bool english,
    {required Color headerColor, required String today}) {
  double r(double v) => (v * 10).round() / 10;
  List<Object?> values(FoodMacros m) => [r(m.kcal), r(m.protein), r(m.carbs), r(m.fat)];
  final head = ['kcal', '${l.foodProtein} (g)', '${l.foodCarbs} (g)', '${l.foodFat} (g)'];
  final days = _byDay(entries);
  final (mean, noToday) = _mean(days, today);
  final rgb = (headerColor.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();
  return buildXlsx([
    XlsxSheet(l.foodSheetSummary, [
      [l.foodColDay, ...head],
      for (final d in days.entries) [d.key, ...values(sumEntries(d.value))],
      [noToday ? l.foodDayMeanNoToday : l.foodDayMean, ...values(mean)],
      if (goal != null)
        [l.foodDayGoalShort, ...values(FoodMacros(goal.kcal, goal.protein, goal.carbs, goal.fat))],
    ]),
    XlsxSheet(l.foodSheetDetail, [
      [l.foodColDay, l.foodMeal, l.foodColFood, l.foodColQty, l.foodColGrams, ...head],
      for (final d in days.entries)
        for (final m in MealTime.values)
          for (final e in d.value)
            if (e.meal == m)
              [
                d.key,
                mealTimeName(l, m),
                entryName(e, foods, english),
                entryPortion(e, foods, english),
                r(e.grams),
                ...values(e.macros),
              ],
    ]),
  ], headerRgb: rgb);
}

/// Hoja blanca con el registro, igual en tema claro u oscuro.
class FoodSheet extends StatelessWidget {
  const FoodSheet({
    super.key,
    required this.name,
    required this.from,
    required this.to,
    required this.entries,
    required this.foods,
    required this.goal,
    required this.palette,
    required this.today,
  });
  final String name;
  final DateTime from, to;
  final List<FoodEntry> entries;
  final FoodDb foods;
  final DayGoal? goal;
  final ReportPalette palette;
  final String today;

  static const _text = TextStyle(fontSize: 14, height: 1.3, color: ReportColors.ink, fontWeight: FontWeight.w400);
  static final _bold = _text.copyWith(fontWeight: FontWeight.w700);
  static final _soft = _text.copyWith(color: ReportColors.muted, fontSize: 12.5);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final long = DateFormat.yMMMMd(locale);
    final days = _byDay(entries);
    final single = from == to;
    final detail = to.difference(from).inDays < _detailDays;
    final g = goal;
    final (mean, noToday) = _mean(days, today);
    String n(double v) => wholeText(context, v);

    Widget row(List<String> cells, TextStyle style) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Expanded(flex: 5, child: Text(cells.first, style: style)),
              for (final c in cells.skip(1))
                Expanded(flex: 3, child: Text(c, style: style, textAlign: TextAlign.right)),
            ],
          ),
        );
    List<String> values(String label, FoodMacros m) =>
        [label, n(m.kcal), '${n(m.protein)} g', '${n(m.carbs)} g', '${n(m.fat)} g'];
    const line = Divider(height: 1, thickness: 1, color: ReportColors.line);

    Widget day(String key, List<FoodEntry> items) {
      final t = sumEntries(items);
      final english = isEnglish(context);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!single) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(foodDayText(context, DateTime.parse(key)),
                      style: _bold.copyWith(fontSize: 16, color: palette.main)),
                ),
                Text(l.foodMealLine(n(t.kcal), n(t.protein)), style: _bold),
              ],
            ),
          ],
          for (final m in MealTime.values)
            if (items.any((e) => e.meal == m)) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(mealIcon(m), size: 18, color: palette.main),
                  const SizedBox(width: 6),
                  Expanded(child: Text(mealTimeName(l, m), style: _bold)),
                  Text(
                    () {
                      final s = sumEntries(items.where((e) => e.meal == m));
                      return l.foodMealLine(n(s.kcal), n(s.protein));
                    }(),
                    style: _soft,
                  ),
                ],
              ),
              for (final e in items)
                if (e.meal == m)
                  Padding(
                    padding: const EdgeInsets.only(left: 24, top: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text.rich(TextSpan(children: [
                            TextSpan(text: entryName(e, foods, english)),
                            TextSpan(text: '  ${entryPortion(e, foods, english)}', style: _soft),
                          ]), style: _text),
                        ),
                        const SizedBox(width: 12),
                        Text(l.foodMealLine(n(e.kcal), wholeGrams(e.proteinG)), style: _soft),
                      ],
                    ),
                  ),
            ],
        ],
      );
    }

    return MediaQuery.withNoTextScaling(
      child: Container(
        width: reportSheetWidth,
        color: Colors.white,
        child: ReportWatermark(
          top: reportHeaderHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: palette.header,
                padding: const EdgeInsets.all(20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.foodTitle, style: _bold.copyWith(fontSize: 22, color: palette.main)),
                          if (name.isNotEmpty) Text(name, style: _bold.copyWith(fontSize: 16)),
                          Text(single ? long.format(to) : '${long.format(from)} – ${long.format(to)}', style: _text),
                          if (g != null) Text(l.foodDayGoal(n(g.kcal), n(g.protein)), style: _text),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    const ReportLogo(),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    row([single ? '' : l.foodColDay, 'kcal', l.foodProtein, l.foodCarbs, l.foodFat],
                        _soft.copyWith(fontSize: 12)),
                    line,
                    if (!single)
                      for (final d in days.entries) ...[
                        row(values(foodDayText(context, DateTime.parse(d.key)), sumEntries(d.value)), _text),
                        line,
                      ],
                    row(values(
                        single
                            ? l.foodColTotal
                            : noToday
                                ? l.foodDayMeanNoToday
                                : l.foodDayMean,
                        mean), _bold),
                    if (g != null)
                      row(values(l.foodDayGoalShort, FoodMacros(g.kcal, g.protein, g.carbs, g.fat)), _soft),
                    if (detail) ...[
                      line,
                      for (final d in days.entries) day(d.key, d.value),
                    ],
                    const SizedBox(height: 18),
                    Text('AvanzarFIT', textAlign: TextAlign.right, style: _soft),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
