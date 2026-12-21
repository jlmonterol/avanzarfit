import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// Campo de tiempo en números enteros, en segundos o en minutos. Guarda
/// siempre segundos. Cambiar la unidad no convierte el número: 20 seg pasa
/// a ser 20 min. Con [optional], vacío = null.
class TimeField extends StatefulWidget {
  const TimeField({
    super.key,
    required this.label,
    required this.seconds,
    required this.onChanged,
    this.min = 0,
    this.optional = false,
    this.startInSeconds = false,
  });

  final String label;
  final int? seconds;
  final ValueChanged<int?> onChanged;
  final int min;
  final bool optional;

  /// Empezar en segundos (la preparación). Los demás empiezan en minutos
  /// cuando el valor es de minutos enteros (60 s → 1 min) y si no, en
  /// segundos (20 s).
  final bool startInSeconds;

  static bool startsInMinutes(int? seconds, {bool startInSeconds = false}) =>
      !startInSeconds && (seconds == null || seconds % 60 == 0);

  @override
  State<TimeField> createState() => _TimeFieldState();
}

class _TimeFieldState extends State<TimeField> {
  late bool _minutes = TimeField.startsInMinutes(widget.seconds, startInSeconds: widget.startInSeconds);
  late final _c = TextEditingController(text: _text(widget.seconds));
  final _focus = FocusNode();

  int get _unit => _minutes ? 60 : 1;

  String _text(int? s) => s == null ? '' : '${s ~/ _unit}';

  int? _parse(String t) {
    final v = int.tryParse(t.trim());
    return v == null ? null : v * _unit;
  }

  @override
  void didUpdateWidget(TimeField old) {
    super.didUpdateWidget(old);
    final s = widget.seconds;
    if (_focus.hasFocus || _parse(_c.text) == s) return;
    // Un valor que no son minutos enteros se muestra en segundos.
    if (_minutes && s != null && s % 60 != 0) _minutes = false;
    _c.text = _text(s);
  }

  @override
  void dispose() {
    _c.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _set(int v) {
    final clamped = v < widget.min ? widget.min : v;
    _c.text = _text(clamped);
    widget.onChanged(clamped);
  }

  /// Cambia la unidad y deja el mismo número: 20 seg → 20 min.
  void _toggleUnit() {
    setState(() => _minutes = !_minutes);
    final v = _parse(_c.text);
    if (v == null) {
      if (!widget.optional) _set(widget.min);
      return;
    }
    if (v < widget.min) {
      _set(widget.min);
    } else {
      widget.onChanged(widget.optional && v == 0 ? null : v);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final value = widget.seconds ?? 0;
    // Los botones suben o bajan de a 1 (segundo o minuto).
    final step = _unit;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _c,
            focusNode: _focus,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: widget.label,
              // La unidad va dentro del campo: un toque la cambia.
              suffixIcon: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: ActionChip(
                  key: widget.key == null ? null : Key('${(widget.key! as ValueKey<String>).value}.unit'),
                  label: Text(_minutes ? l.unitMinutes : l.unitSeconds),
                  avatar: const Icon(Icons.swap_horiz, size: 16),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  tooltip: l.timeUnitSwitch,
                  onPressed: _toggleUnit,
                ),
              ),
              suffixIconConstraints: const BoxConstraints(minHeight: 32),
            ),
            onChanged: (t) {
              final v = _parse(t);
              if (v == null) {
                if (widget.optional && t.trim().isEmpty) widget.onChanged(null);
                return;
              }
              if (widget.optional && v == 0) {
                widget.onChanged(null);
              } else if (v >= widget.min) {
                widget.onChanged(v);
              }
            },
          ),
        ),
        IconButton(
          tooltip: '−',
          icon: const Icon(Icons.remove),
          onPressed: () => _set(value - step),
        ),
        IconButton(
          tooltip: '+',
          icon: const Icon(Icons.add),
          onPressed: () => _set(value + step),
        ),
      ],
    );
  }
}
