import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/units.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../data/food_log_repository.dart';
import '../domain/energy.dart';
import '../domain/nutrition.dart';
import 'energy_screen.dart' show EnergyInputs;
import 'nutrition_screen.dart' show mealTimeName;

/// Meta del día según Calorías y proteína, y el gasto que calculó su fórmula.
typedef DayGoal = ({double kcal, double protein, double carbs, double fat, double tdee});

/// null si no se han llenado los datos o no son válidos.
DayGoal? dayGoal(String? energyJson) {
  if (energyJson == null) return null;
  try {
    final inputs = EnergyInputs.fromJson((jsonDecode(energyJson) as Map).cast<String, Object?>());
    final p = inputs.person;
    if (p == null || validateEnergy(p) != null) return null;
    final plan = energyPlan(p, inputs.goal, inputs.proteinLevel, inputs.vegetarian, inputs.meals);
    return (
      kcal: plan.kcal,
      protein: plan.protein.mid,
      carbs: plan.macros.carbG,
      fat: plan.macros.fatG,
      tdee: tdee(p),
    );
  } on Object {
    return null;
  }
}

final dayGoalProvider = Provider<DayGoal?>(
    (ref) => dayGoal(ref.watch(settingsProvider.select((s) => s.value?.energyJson))));

/// Color de cada macronutriente, legible en claro y oscuro.
({Color protein, Color carbs, Color fat}) macroColors(Brightness b) => b == Brightness.dark
    ? (protein: const Color(0xFF6CC5B0), carbs: const Color(0xFFF2B45C), fat: const Color(0xFFB79DE8))
    : (protein: const Color(0xFF2E7D6B), carbs: const Color(0xFFC77700), fat: const Color(0xFF7A5BB5));

IconData mealIcon(MealTime m) => switch (m) {
      MealTime.breakfast => Icons.free_breakfast_outlined,
      MealTime.midMorning => Icons.bakery_dining_outlined,
      MealTime.brunch => Icons.brunch_dining_outlined,
      MealTime.lunch => Icons.lunch_dining_outlined,
      MealTime.afternoon => Icons.local_cafe_outlined,
      MealTime.dinner => Icons.dinner_dining_outlined,
    };

/// Número entero con separador de miles: "1.444".
String wholeText(BuildContext context, double v) =>
    NumberFormat('#,##0', Localizations.localeOf(context).toLanguageTag()).format(v.round());

/// Día corto: "jue, 31 dic".
String foodDayText(BuildContext context, DateTime d) =>
    DateFormat.MMMEd(Localizations.localeOf(context).toLanguageTag()).format(d);

bool isEnglish(BuildContext context) => Localizations.localeOf(context).languageCode == 'en';

/// Nombre en el idioma actual; los propios y los que ya no están, como se
/// anotaron.
String entryName(FoodEntry e, FoodDb? foods, bool english) => foods?.byId[e.foodId]?.name(english) ?? e.name;

/// Cantidad como se dice: "150 g", "200 ml", "1 taza · 240 g" o
/// "2 × 1 taza · 480 g".
String entryPortion(FoodEntry e, FoodDb? foods, bool english) {
  final measures = [...weightMeasures, ...?foods?.byId[e.foodId]?.measures];
  final label = measures
          .where((m) => m.labelEn == e.measure)
          .firstOrNull
          ?.label(english) ??
      e.measure;
  final grams = '${wholeGrams(e.grams)} g';
  final cut = label.indexOf(' (');
  final unit = !label.startsWith(RegExp(r'\d')) && cut > 0 ? label.substring(0, cut) : null;
  if (unit == 'g') return '${Units.format(e.qty)} g';
  if (unit != null) return '${Units.format(e.qty)} $unit · $grams';
  return e.qty == 1 ? '$label · $grams' : '${Units.format(e.qty)} × $label · $grams';
}

String wholeGrams(double g) => Units.format(g, decimals: g < 10 ? 1 : 0);

/// Aviso corto con "Deshacer".
void showUndo(BuildContext context, String text, Future<void> Function() undo) {
  final l = AppLocalizations.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(text),
      persist: false,
      action: SnackBarAction(label: l.undo, onPressed: undo),
    ));
}

/// "Cena: Huevo cocido" con la opción de deshacer lo recién anotado.
void showAdded(BuildContext context, WidgetRef ref, MealTime meal, String what, List<String> ids) {
  final l = AppLocalizations.of(context);
  final repo = ref.read(foodLogRepositoryProvider);
  showUndo(context, l.foodAdded(mealTimeName(l, meal), what), () => repo.delete(ids));
}

/// Barra de avance redondeada.
class FoodBar extends StatelessWidget {
  const FoodBar({super.key, required this.value, required this.color, required this.track});
  final double value;
  final Color color, track;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: value.isFinite ? value.clamp(0, 1).toDouble() : 0,
            minHeight: 9,
            color: color,
            backgroundColor: track,
          ),
        ),
      );
}

/// Anillo de avance con algo en el centro.
class FoodRing extends StatelessWidget {
  const FoodRing({
    super.key,
    required this.value,
    required this.size,
    required this.stroke,
    required this.color,
    required this.child,
  });
  final double value, size, stroke;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _RingPainter(
            value.isFinite ? value.clamp(0, 1).toDouble() : 0,
            stroke,
            color,
            Theme.of(context).colorScheme.outlineVariant,
          ),
          child: Padding(
            padding: EdgeInsets.all(stroke + size * 0.06),
            child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: child)),
          ),
        ),
      );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.stroke, this.color, this.track);
  final double value, stroke;
  final Color color, track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset(stroke / 2, stroke / 2) & Size(size.width - stroke, size.height - stroke);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, paint..color = track);
    if (value > 0) canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * value, false, paint..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value || old.color != color || old.track != track;
}
