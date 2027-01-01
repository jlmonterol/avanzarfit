import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/feedback.dart' show clockProvider;
import '../../../l10n/app_localizations.dart';
import '../../tools/data/food_log_repository.dart';
import '../../tools/domain/food_log.dart';
import '../../tools/presentation/food_widgets.dart';
import 'home_section.dart';

/// Lo que se lleva comido hoy, con un botón para anotar. Se puede quitar de
/// Inicio.
class HomeFood extends ConsumerWidget {
  const HomeFood({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = ref.watch(clockProvider)();
    final day = dayKey(now);
    final t = sumEntries(ref.watch(foodRangeProvider((day, day))).value ?? const []);
    final goal = ref.watch(dayGoalProvider);
    final text = t.kcal == 0
        ? l.foodHomeEmpty
        : goal == null
            ? l.foodMealLine(wholeText(context, t.kcal), wholeText(context, t.protein))
            : l.foodHomeLine(wholeText(context, t.kcal), wholeText(context, goal.kcal),
                wholeText(context, t.protein), wholeText(context, goal.protein));
    return HomeSection(
      key: const Key('home.food'),
      onTap: () => context.push(Routes.food),
      child: Row(
        children: [
          Icon(Icons.restaurant_menu, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.foodHomeTitle, style: theme.textTheme.titleMedium),
                if (goal != null && t.kcal > 0) ...[
                  const SizedBox(height: 6),
                  FoodBar(
                    value: t.kcal / goal.kcal,
                    color: theme.colorScheme.primary,
                    track: theme.colorScheme.outlineVariant,
                  ),
                  const SizedBox(height: 4),
                ],
                Text(text,
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            key: const Key('home.food.add'),
            tooltip: l.foodAdd,
            icon: const Icon(Icons.add),
            onPressed: () => context.push(Routes.foodAdd(day, suggestMeal(now))),
          ),
        ],
      ),
    );
  }
}
