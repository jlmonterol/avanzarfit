import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

/// Día en texto corto: "dom, 20 dic"; si es de otro año, "20 dic 2025".
String formatDay(BuildContext context, DateTime date) => date.year == DateTime.now().year
    ? MaterialLocalizations.of(context).formatMediumDate(date)
    : DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(date);
