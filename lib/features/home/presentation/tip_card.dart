import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/tips.dart';
import 'home_section.dart';

/// Azar de los consejos (las pruebas lo fijan con una semilla).
final tipRandomProvider = Provider<Random>((ref) => Random());

/// Consejo a la vista: uno al azar al abrir la app; "Otro" elige otro
/// distinto.
class TipIndex extends Notifier<int> {
  @override
  int build() => ref.read(tipRandomProvider).nextInt(tips.length);

  void next() {
    if (tips.length < 2) return;
    final r = ref.read(tipRandomProvider);
    var i = state;
    while (i == state) {
      i = r.nextInt(tips.length);
    }
    state = i;
  }
}

final tipIndexProvider = NotifierProvider<TipIndex, int>(TipIndex.new);

/// Consejo de Inicio.
class HomeTip extends ConsumerWidget {
  const HomeTip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final tip = tips[ref.watch(tipIndexProvider)].text(lang);
    // La primera frase va en negrita, como título del consejo.
    final cut = tip.indexOf('. ');
    final (head, rest) = cut > 0 && cut < 90 ? (tip.substring(0, cut + 1), tip.substring(cut + 1)) : ('', tip);
    return HomeSection(
      key: const Key('home.tip'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.homeTipTitle, style: theme.textTheme.bodySmall),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text.rich(
                    key: ValueKey(tip),
                    TextSpan(children: [
                      TextSpan(text: head, style: const TextStyle(fontWeight: FontWeight.w700)),
                      TextSpan(text: rest),
                    ]),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            key: const Key('home.tip.next'),
            tooltip: l.homeTipNext,
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(tipIndexProvider.notifier).next(),
          ),
        ],
      ),
    );
  }
}
