import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/workout/presentation/active_workout.dart';
import '../l10n/app_localizations.dart';

/// Ancho desde el cual se usa la barra lateral (computador o tablet).
const kWideLayoutBreakpoint = 840.0;

/// Ancho desde el cual la barra lateral muestra los nombres completos.
const kExtendedRailBreakpoint = 1200.0;

class _Destination {
  const _Destination(this.icon, this.selectedIcon, this.label);
  final IconData icon;
  final IconData selectedIcon;
  final String Function(AppLocalizations) label;
}

final _destinations = <_Destination>[
  _Destination(Icons.home_outlined, Icons.home, (l) => l.navHome),
  _Destination(Icons.list_alt_outlined, Icons.list_alt, (l) => l.navRoutines),
  _Destination(Icons.timer_outlined, Icons.timer, (l) => l.navTimer),
  _Destination(Icons.insights_outlined, Icons.insights, (l) => l.navProgress),
  _Destination(Icons.settings_outlined, Icons.settings, (l) => l.navSettings),
];

/// Contenedor principal: barra inferior en el celular y barra lateral en
/// pantallas anchas. El orden de [_destinations] coincide con las ramas del
/// router.
class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _onSelect(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final width = MediaQuery.sizeOf(context).width;

    if (width < kWideLayoutBreakpoint) {
      return Scaffold(
        // Si hay un entrenamiento en curso, una barra para volver a él.
        body: Column(children: [Expanded(child: shell), const ActiveWorkoutBar()]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: _onSelect,
          destinations: [
            for (final d in _destinations)
              NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: d.label(l),
              ),
          ],
        ),
      );
    }

    final extended = width >= kExtendedRailBreakpoint;
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: _onSelect,
            extended: extended,
            labelType:
                extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: extended
                  ? Text(l.appTitle,
                      style: Theme.of(context).textTheme.titleLarge)
                  : const Icon(Icons.fitness_center),
            ),
            destinations: [
              for (final d in _destinations)
                NavigationRailDestination(
                  icon: Icon(d.icon),
                  selectedIcon: Icon(d.selectedIcon),
                  label: Text(d.label(l)),
                ),
            ],
          ),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(child: Column(children: [Expanded(child: shell), const ActiveWorkoutBar()])),
        ],
      ),
    );
  }
}
