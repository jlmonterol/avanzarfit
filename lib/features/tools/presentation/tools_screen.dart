import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../l10n/app_localizations.dart';

/// Lista de herramientas. Por ahora la calculadora de calorías y proteína;
/// aquí irán también los consejos de gimnasio.
class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  Widget _tool(BuildContext context, String key, IconData icon, String title, String hint, String route) =>
      Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          key: Key(key),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(child: Icon(icon)),
          title: Text(title),
          subtitle: Text(hint),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(route),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.toolsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                children: [
                  _tool(context, 'tools.energy', Icons.local_fire_department_outlined, l.toolEnergy,
                      l.toolEnergyHint, Routes.toolEnergy),
                  _tool(context, 'tools.food', Icons.restaurant_menu, l.foodTitle, l.foodHint, Routes.food),
                  _tool(context, 'tools.nutrition', Icons.restaurant_outlined, l.nutriTitle, l.nutriHint,
                      Routes.toolNutrition),
                  _tool(context, 'tools.creatine', Icons.science_outlined, l.creatineTitle, l.creatineHint,
                      Routes.toolCreatine),
                  _tool(context, 'tools.ffmi', Icons.accessibility_new, l.ffmiTitle, l.ffmiHint, Routes.toolFfmi),
                  _tool(context, 'tools.oneRm', Icons.fitness_center, l.toolOneRm, l.toolOneRmHint,
                      Routes.toolOneRm),
                  _tool(context, 'tools.report', Icons.summarize_outlined, l.toolReport, l.toolReportHint,
                      Routes.report),
                  _tool(context, 'tools.concepts', Icons.menu_book_outlined, l.toolConcepts,
                      l.toolConceptsHint, Routes.toolConcepts),
                  _tool(context, 'tools.bilbo', Icons.bolt, l.toolBilbo, l.toolBilboHint, Routes.bilbo),
                  _tool(context, 'tools.css', Icons.pool, l.cssTitle, l.cssSubtitle, Routes.toolCss),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
