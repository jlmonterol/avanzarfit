import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Descanso para mostrar: "45 s", "1:30 min", "4 min".
String formatRest(int seconds) {
  if (seconds < 60) return '$seconds s';
  final m = seconds ~/ 60, s = seconds % 60;
  return s == 0 ? '$m min' : '$m:${s.toString().padLeft(2, '0')} min';
}

/// Tiempos de descanso más comunes, en segundos.
const restPresets = [30, 45, 60, 90, 120, 180, 240, 300];

/// Hoja para elegir un descanso: botones rápidos o un tiempo propio en
/// segundos o minutos. Devuelve los segundos, 0 si se elige "Sin descanso"
/// (solo con [allowNone]) o null si se cancela.
///
/// Con [confirm], tocar un tiempo solo lo selecciona ([current] viene ya
/// seleccionado) y el botón "Empezar descanso" lo confirma.
Future<int?> pickRest(BuildContext context, {int? current, bool allowNone = true, bool confirm = false}) async {
  final r = await _showRestSheet(context, current: current, allowNone: allowNone, confirm: confirm);
  return r is (int, bool) ? r.$1 : r as int?;
}

/// Descanso del botón Descansar: el tiempo elegido ([current] ya marcado) y
/// si la cuenta atrás debe empezar sola al terminar cada serie
/// ([afterSet], casilla "Comenzar al finalizar la serie").
Future<({int seconds, bool afterSet})?> pickRestChoice(BuildContext context,
    {int? current, required bool afterSet}) async {
  final r = await _showRestSheet(context,
      current: current, allowNone: false, confirm: true, afterSet: afterSet);
  return r is (int, bool) ? (seconds: r.$1, afterSet: r.$2) : null;
}

Future<Object?> _showRestSheet(BuildContext context,
    {int? current, required bool allowNone, required bool confirm, bool? afterSet}) {
  // Al cerrarse, la hoja devolvería el foco al último campo editado (peso,
  // repeticiones…) y Android abriría el teclado numérico sin pedirlo.
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<Object>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _RestSheet(current: current, allowNone: allowNone, confirm: confirm, afterSet: afterSet),
  );
}

class _RestSheet extends StatefulWidget {
  const _RestSheet({required this.current, required this.allowNone, required this.confirm, this.afterSet});
  final int? current;
  final bool allowNone;
  final bool confirm;

  /// Con valor, muestra la casilla "Comenzar al finalizar la serie" y la
  /// hoja devuelve (segundos, casilla).
  final bool? afterSet;

  @override
  State<_RestSheet> createState() => _RestSheetState();
}

class _RestSheetState extends State<_RestSheet> {
  late bool _minutes = (widget.current ?? 0) >= 60 && widget.current! % 30 == 0;
  late final _custom = TextEditingController(text: _initialText());
  /// Tiempo elegido en modo [_RestSheet.confirm].
  late int? _selected = widget.current == 0 ? null : widget.current;
  late bool _afterSet = widget.afterSet ?? false;

  void _done(int seconds) =>
      Navigator.pop<Object>(context, widget.afterSet == null ? seconds : (seconds, _afterSet));

  String _initialText() {
    final c = widget.current;
    if (c == null || c == 0 || restPresets.contains(c)) return '';
    return _minutes ? _trim(c / 60) : '$c';
  }

  static String _trim(double v) => v == v.roundToDouble() ? '${v.round()}' : '$v';

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  int? get _customSeconds {
    final v = double.tryParse(_custom.text.replaceAll(',', '.'));
    if (v == null || v <= 0) return null;
    return (_minutes ? v * 60 : v).round();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.restPickTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in restPresets)
                  ChoiceChip(
                    key: Key('rest.preset.$s'),
                    label: Text(formatRest(s)),
                    selected: widget.confirm ? _selected == s && _customSeconds == null : widget.current == s,
                    onSelected: (_) {
                      if (!widget.confirm) {
                        Navigator.pop(context, s);
                        return;
                      }
                      _custom.clear();
                      setState(() => _selected = s);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('rest.custom'),
                    controller: _custom,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                    decoration: InputDecoration(labelText: l.restCustom),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                SegmentedButton<bool>(
                  key: const Key('rest.unit'),
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: false, label: Text(l.unitSeconds)),
                    ButtonSegment(value: true, label: Text(l.unitMinutes)),
                  ],
                  selected: {_minutes},
                  onSelectionChanged: (v) => setState(() => _minutes = v.first),
                ),
              ],
            ),
            if (widget.afterSet != null)
              CheckboxListTile(
                key: const Key('rest.afterSet'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _afterSet,
                onChanged: (v) => setState(() => _afterSet = v ?? false),
                title: Text(l.restAfterSet),
                subtitle: Text(l.restAfterSetHint),
              )
            else
              const SizedBox(height: 16),
            Row(
              children: [
                if (widget.allowNone)
                  TextButton(
                    key: const Key('rest.none'),
                    onPressed: () => Navigator.pop(context, 0),
                    child: Text(l.restNone),
                  ),
                const Spacer(),
                if (widget.confirm)
                  FilledButton.icon(
                    key: const Key('rest.ok'),
                    icon: Icon(_afterSet ? Icons.check : Icons.timer_outlined),
                    onPressed: (_customSeconds ?? _selected) == null ? null : () => _done(_customSeconds ?? _selected!),
                    // Con la casilla, no empieza ahora: queda para cada serie.
                    label: Text(_afterSet ? l.restApply : l.restStartButton),
                  )
                else
                  FilledButton(
                    key: const Key('rest.ok'),
                    onPressed: _customSeconds == null ? null : () => Navigator.pop(context, _customSeconds),
                    child: Text(l.ok),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
