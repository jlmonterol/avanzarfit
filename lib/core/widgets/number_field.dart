import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../units.dart';

/// Campo numérico que acepta coma o punto decimal y valida el formato.
class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.controller,
    required this.label,
    this.decimal = true,
    this.required = false,
    this.autofocus = false,
    this.max,
    this.validator,
  });

  final TextEditingController controller;
  /// Valor máximo permitido (opcional).
  final double? max;
  /// Validación extra, después de comprobar que es un número.
  final FormFieldValidator<String>? validator;
  final String label;
  final bool decimal;
  final bool required;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      decoration: InputDecoration(labelText: label),
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(decimal ? r'[0-9.,]' : r'[0-9]')),
      ],
      validator: (v) {
        final text = v?.trim() ?? '';
        if (text.isEmpty) return required ? l.requiredField : null;
        final n = Units.parse(text);
        if (n == null || n < 0 || (max != null && n > max!)) return l.invalidNumber;
        return validator?.call(text);
      },
    );
  }
}

/// Texto inicial para un campo a partir de un número opcional.
String numberText(num? value) =>
    value == null ? '' : Units.format(value.toDouble());

int? parseInt(String text) => Units.parse(text)?.round();

/// "1:30" → 90; "90" → 90; vacío o inválido → null.
int? parseMinSec(String text) {
  final t = text.trim();
  if (t.isEmpty) return null;
  final parts = t.split(':');
  if (parts.length > 3 || parts.any((p) => int.tryParse(p) == null)) return null;
  return parts.fold<int>(0, (a, p) => a * 60 + int.parse(p));
}

/// 90 → "1:30"; null → "".
String clockText(int? seconds) {
  if (seconds == null) return '';
  final m = seconds ~/ 60, s = seconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}

/// Campo de tiempo "m:ss" (también acepta solo segundos).
class ClockField extends StatelessWidget {
  const ClockField({super.key, required this.controller, required this.label, this.required = false});

  final TextEditingController controller;
  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label, hintText: 'm:ss'),
      keyboardType: TextInputType.datetime,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9:]'))],
      validator: (v) {
        final text = v?.trim() ?? '';
        if (text.isEmpty) return required ? l.requiredField : null;
        return parseMinSec(text) == null ? l.invalidNumber : null;
      },
    );
  }
}
