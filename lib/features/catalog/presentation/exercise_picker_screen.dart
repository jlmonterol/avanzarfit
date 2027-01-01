import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../data/db/enums.dart';
import '../../../l10n/app_localizations.dart';
import 'exercise_list.dart';

/// Elegir un ejercicio del catálogo. Devuelve su id con `context.pop(id)`.
class ExercisePickerScreen extends StatelessWidget {
  const ExercisePickerScreen({super.key, this.replacing, this.measure});

  /// Ejercicio que se va a reemplazar: no se ofrece a sí mismo.
  final String? replacing;

  /// Si se da, solo los ejercicios que se miden así.
  final MeasureType? measure;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(replacing == null ? l.routinePickExercise : l.exerciseReplacePick),
        actions: [
          if (replacing == null)
            IconButton(
            tooltip: l.exerciseNew,
            icon: const Icon(Icons.add),
            onPressed: () => context.push(Routes.exerciseNew),
          ),
        ],
      ),
      body: ExerciseList(
        bottomPadding: 16,
        where: (e) => e.id != replacing && (measure == null || e.exercise.measureType == measure),
        onTap: (e) => context.pop(e.id),
      ),
    );
  }
}
