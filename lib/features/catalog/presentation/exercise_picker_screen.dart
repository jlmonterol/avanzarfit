import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../l10n/app_localizations.dart';
import 'exercise_list.dart';

/// Elegir un ejercicio del catálogo. Devuelve su id con `context.pop(id)`.
class ExercisePickerScreen extends StatelessWidget {
  const ExercisePickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.routinePickExercise),
        actions: [
          IconButton(
            tooltip: l.exerciseNew,
            icon: const Icon(Icons.add),
            onPressed: () => context.push(Routes.exerciseNew),
          ),
        ],
      ),
      body: ExerciseList(
        bottomPadding: 16,
        onTap: (e) => context.pop(e.id),
      ),
    );
  }
}
