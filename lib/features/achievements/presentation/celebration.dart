import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../data/achievement_repository.dart';
import '../domain/achievements.dart';
import 'achievement_texts.dart';
import 'confetti.dart';
import 'medal.dart';

/// Si se buscan y celebran logros nuevos. Las pruebas lo apagan.
final celebrationsEnabledProvider = Provider<bool>((ref) => true);

/// Celebra los logros recién ganados, si hay. Con las celebraciones
/// apagadas en Ajustes quedan en la lista sin mostrar la ventana. [then] se
/// ejecuta siempre al terminar, antes de abrir la lista si la piden.
Future<void> celebrateNewAchievements(BuildContext context, WidgetRef ref, {VoidCallback? then}) async {
  final router = GoRouter.of(context);
  var seeList = false;
  try {
    if (!ref.read(celebrationsEnabledProvider)) return;
    final db = ref.read(databaseProvider);
    final news = await ref.read(achievementRepositoryProvider).takeNew();
    if (news.items.isEmpty) return;
    final settings = await db.select(db.appSettings).getSingle();
    if (!settings.celebrations || !context.mounted) return;
    seeList = await showDialog<bool>(
          context: context,
          // Un toque de más al terminar no debe cerrarla sin verla.
          barrierDismissible: false,
          builder: (_) => CelebrationDialog(items: news.items, older: news.older, level: news.level, settings: settings),
        ) ??
        false;
  } finally {
    then?.call();
    if (seeList) router.push(Routes.achievements);
  }
}

/// Ventana de celebración: medalla, serpentina y descripción. Si se ganaron
/// varios a la vez, van todos en la misma.
class CelebrationDialog extends StatelessWidget {
  const CelebrationDialog({super.key, required this.items, required this.older, required this.settings, this.level});
  final List<Achievement> items;
  final bool older;

  /// Nivel al que se subió, si cambió.
  final int? level;
  final AppSetting settings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // La más alta primero.
    final sorted = [...items]..sort((a, b) => b.height.compareTo(a.height));
    final single = sorted.length == 1 || !older;
    final main = sorted.first;
    final rest = single ? sorted.skip(1).toList() : sorted;
    return Stack(
      children: [
        Dialog(
          key: const Key('celebration'),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            older ? l.achOlderTitle(items.length) : l.achNewTitle(items.length),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium
                                ?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 12),
                          if (single) ...[
                            Center(child: _Pop(child: Medal(achievement: main, settings: settings, width: 168))),
                            const SizedBox(height: 8),
                            Text(achievementName(l, main, settings),
                                key: const Key('celebration.name'),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineSmall),
                            const SizedBox(height: 4),
                            Text(achievementDone(l, main),
                                textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
                          ] else
                            Text(l.achOlderHint, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
                          if (level case final n?) ...[
                            const SizedBox(height: 16),
                            Card(
                              key: const Key('celebration.level'),
                              margin: EdgeInsets.zero,
                              color: theme.colorScheme.primaryContainer,
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text(
                                  l.achLevelUp(n, achievementLevelName(l, n, main.sex)),
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleMedium
                                      ?.copyWith(color: theme.colorScheme.onPrimaryContainer),
                                ),
                              ),
                            ),
                          ],
                          if (rest.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            if (single)
                              Text(l.achAlso, textAlign: TextAlign.center, style: theme.textTheme.labelLarge),
                            const SizedBox(height: 8),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 8,
                              runSpacing: 12,
                              children: [
                                for (final a in rest)
                                  SizedBox(
                                    width: 92,
                                    child: Column(
                                      children: [
                                        Medal(achievement: a, settings: settings, width: 60),
                                        const SizedBox(height: 2),
                                        Text(achievementName(l, a, settings),
                                            textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    key: const Key('celebration.close'),
                    onPressed: () => Navigator.pop(context),
                    child: Text(l.achKeepGoing),
                  ),
                  TextButton(
                    key: const Key('celebration.list'),
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(l.achSeeMine),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Positioned.fill(child: Confetti()),
      ],
    );
  }
}

/// La medalla entra creciendo; con las animaciones reducidas, aparece y ya.
class _Pop extends StatelessWidget {
  const _Pop({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0.3, end: 1),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutBack,
        builder: (_, v, child) => Transform.scale(scale: v, child: child),
        child: child,
      );
}
