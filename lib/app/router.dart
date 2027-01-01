import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/catalog/presentation/exercise_editor_screen.dart';
import '../features/catalog/presentation/exercise_picker_screen.dart';
import '../features/catalog/presentation/technique_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/manual/manual_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/profile/presentation/progress_photos_screen.dart';
import '../features/progress/presentation/exercise_progress.dart';
import '../features/progress/presentation/progress_screen.dart';
import '../features/routines/presentation/routine_editor_screen.dart';
import '../features/routines/presentation/routines_screen.dart';
import '../features/routines/presentation/split_editor_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/timer/domain/timer_config.dart';
import '../features/timer/presentation/timer_colors_screen.dart';
import '../features/timer/presentation/timer_run_screen.dart';
import '../features/timer/presentation/timer_screen.dart';
import '../features/timer/presentation/timer_setup_screen.dart';
import '../features/workout/presentation/history_screen.dart';
import '../features/workout/presentation/workout_screen.dart';
import '../features/achievements/presentation/achievements_screen.dart';
import '../features/settings/presentation/about_screen.dart';
import '../features/settings/presentation/app_colors_screen.dart';
import '../features/settings/presentation/privacy_screen.dart';
import '../features/settings/presentation/archived_screen.dart';
import '../features/timer/presentation/quick_timers.dart';
import '../features/report/presentation/report_screen.dart';
import '../features/goals/presentation/goal_editor_screen.dart';
import '../features/goals/presentation/goals_screen.dart';
import '../features/progress/presentation/body_screen.dart';
import '../features/progress/presentation/measurements_screen.dart';
import '../features/routines/presentation/plan_balance_screen.dart';
import '../features/routines/presentation/routine_presets_screen.dart';
import '../features/tools/presentation/bilbo_screens.dart';
import '../features/tools/presentation/concepts_screen.dart';
import '../features/tools/presentation/creatine_screen.dart';
import '../features/tools/presentation/css_screen.dart';
import '../data/db/database.dart';
import '../features/tools/presentation/custom_food_screen.dart';
import '../features/tools/presentation/ffmi_screen.dart';
import '../features/tools/presentation/food_add_screen.dart';
import '../features/tools/presentation/food_log_screen.dart';
import '../features/tools/presentation/food_share_screen.dart';
import '../features/tools/presentation/food_week_screen.dart';
import '../features/tools/presentation/nutrition_screen.dart';
import '../features/workout/presentation/session_summary_screen.dart';
import '../features/routines/presentation/training_calendar_screen.dart';
import '../features/tools/presentation/energy_screen.dart';
import '../features/tools/presentation/one_rm_screen.dart';
import '../features/tools/presentation/tools_screen.dart';
import '../features/welcome/welcome_screen.dart';
import 'adaptive_scaffold.dart';

abstract final class Routes {
  static const welcome = '/bienvenida';
  static const guide = '/ajustes/guia';
  static const home = '/inicio';
  static const routines = '/rutinas';
  static const timer = '/temporizador';
  static const progress = '/progreso';
  static const settings = '/ajustes';

  // Pantallas completas, fuera de la barra de navegación.
  static String session(String id) => '/sesion/$id';
  static String sessionSummary(String id) => '/sesion/$id/resumen';
  static const history = '/historial';
  static const trainingCalendar = '/rutinas/calendario';
  static const timerSetup = '/temporizador/configurar';
  static const timerRun = '/temporizador/correr';
  static const stopwatch = '/temporizador/cronometro';
  static const quickRest = '/temporizador/descanso';
  static const timerColors = '/temporizador/colores';
  static String progressExercise(String id) => '/progreso/ejercicio/$id';
  static const profile = '/perfil';
  static const achievements = '/progreso/logros';
  static const appColors = '/ajustes/colores';
  static String settingsGroup(SettingsGroup g) => '/ajustes/grupo/${g.name}';
  static const archived = '/ajustes/archivados';
  static const about = '/ajustes/acerca';
  static const manual = '/ajustes/manual';
  static String manualSection(String id, [String? anchor]) =>
      '$manual/$id${anchor == null ? '' : '?ir=$anchor'}';
  static const privacy = '/ajustes/acerca/privacidad';
  static const tools = '/herramientas';
  static const toolEnergy = '/herramientas/calorias';
  static const toolOneRm = '/herramientas/1rm';
  static const toolCreatine = '/herramientas/creatina';
  static const toolFfmi = '/herramientas/ffmi';
  static const food = '/herramientas/comida';
  static String foodAdd(String day, MealTime meal) => '/herramientas/comida/agregar/$day/${meal.name}';
  static const foodOwn = '/herramientas/comida/propio';
  static const foodWeek = '/herramientas/comida/semana';
  static String foodShare(String day) => '/herramientas/comida/compartir/$day';
  static const toolCss = '/herramientas/natacion-css';
  static const toolNutrition = '/herramientas/nutricion';
  static const report = '/herramientas/informe';
  static const toolConcepts = '/herramientas/conceptos';
  static String toolConcept(String key) => '/herramientas/conceptos/$key';
  static const body = '/progreso/cuerpo';
  static String technique(String builtinKey) => '/tecnica/$builtinKey';
  static const goals = '/progreso/metas';
  static const goalNew = '/progreso/metas/nueva';
  static String goal(String id) => '/progreso/metas/$id';
  static const measurements = '/progreso/cuerpo/medidas';
  static const bilbo = '/herramientas/bilbo';
  static const bilboInfo = '/herramientas/bilbo/que-es';
  static const bilboNew = '/herramientas/bilbo/nuevo';
  static String bilboPlan(String id) => '/herramientas/bilbo/plan/$id';
  static const progressPhotos = '/perfil/fotos';
  static const progressPhotoNew = '/perfil/fotos/nueva';
  static String progressPhoto(String id) => '/perfil/fotos/$id';
  static String progressPhotoCompare(String a, String b) => '/perfil/fotos/comparar/$a/$b';
  static const routineNew = '/rutina/nueva';
  static const routinePresets = '/rutinas/preestablecidas';
  static const planBalance = '/rutinas/equilibrio';
  static String routine(String id) => '/rutina/$id';
  static const exerciseNew = '/ejercicio/nuevo';
  static String exercise(String id) => '/ejercicio/$id';
  static const exercisePicker = '/elegir-ejercicio';

  /// Elegir con qué ejercicio reemplazar otro: solo los que se miden igual.
  static String exerciseReplacement(String id, MeasureType measure) =>
      '$exercisePicker?reemplaza=$id&medida=${measure.name}';
  static const splitNew = '/division/nueva';
  static String split(String id) => '/division/$id';
}

GoRouter buildRouter() => GoRouter(
      initialLocation: Routes.home,
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => AdaptiveScaffold(shell: shell),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: Routes.routines, builder: (_, _) => const RoutinesScreen()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: Routes.timer, builder: (_, _) => const TimerScreen()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: Routes.progress, builder: (_, _) => const ProgressScreen()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: Routes.settings, builder: (_, _) => const SettingsScreen()),
            ]),
          ],
        ),
        GoRoute(
          path: '/sesion/:id',
          builder: (_, state) => WorkoutScreen(sessionId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/sesion/:id/resumen',
          builder: (_, state) => SessionSummaryScreen(sessionId: state.pathParameters['id']!),
        ),
        GoRoute(path: Routes.history, builder: (_, _) => const HistoryScreen()),
        GoRoute(path: Routes.trainingCalendar, builder: (_, _) => const TrainingCalendarScreen()),
        GoRoute(
          path: '/progreso/ejercicio/:id',
          builder: (_, state) => ExerciseProgressScreen(exerciseId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: Routes.timerSetup,
          builder: (_, state) => TimerSetupScreen(args: state.extra! as TimerSetupArgs),
        ),
        GoRoute(path: Routes.stopwatch, builder: (_, _) => const StopwatchScreen()),
        GoRoute(path: Routes.timerColors, builder: (_, _) => const TimerColorsScreen()),
        GoRoute(path: Routes.quickRest, builder: (_, _) => const RestCountdownScreen()),
        GoRoute(
          path: Routes.timerRun,
          builder: (_, state) => TimerRunScreen(config: state.extra! as TimerConfig),
        ),
        GoRoute(path: Routes.profile, builder: (_, _) => const ProfileScreen()),
        GoRoute(path: Routes.welcome, builder: (_, _) => const WelcomeScreen()),
        GoRoute(path: Routes.guide, builder: (_, _) => const WelcomeScreen(replay: true)),
        GoRoute(path: Routes.achievements, builder: (_, _) => const AchievementsScreen()),
        GoRoute(
          path: '/ajustes/grupo/:id',
          builder: (_, s) => SettingsGroupScreen(group: SettingsGroup.values.byName(s.pathParameters['id']!)),
        ),
        GoRoute(path: Routes.appColors, builder: (_, _) => const AppColorsScreen()),
        GoRoute(path: Routes.archived, builder: (_, _) => const ArchivedScreen()),
        GoRoute(path: Routes.manual, builder: (_, _) => const ManualScreen()),
        GoRoute(
          path: '${Routes.manual}/:id',
          builder: (_, state) => ManualSectionScreen(
            sectionId: state.pathParameters['id']!,
            anchor: state.uri.queryParameters['ir'],
          ),
        ),
        GoRoute(path: Routes.about, builder: (_, _) => const AboutScreen()),
        GoRoute(path: Routes.privacy, builder: (_, _) => const PrivacyScreen()),
        GoRoute(path: Routes.tools, builder: (_, _) => const ToolsScreen()),
        GoRoute(path: Routes.toolEnergy, builder: (_, _) => const EnergyScreen()),
        GoRoute(path: Routes.toolOneRm, builder: (_, _) => const OneRmScreen()),
        GoRoute(path: Routes.toolCreatine, builder: (_, _) => const CreatineScreen()),
        GoRoute(path: Routes.toolCss, builder: (_, _) => const CssScreen()),
        GoRoute(path: Routes.toolFfmi, builder: (_, _) => const FfmiScreen()),
        GoRoute(path: Routes.food, builder: (_, _) => const FoodLogScreen()),
        GoRoute(
          path: '${Routes.food}/agregar/:day/:meal',
          builder: (_, s) =>
              FoodAddScreen(day: s.pathParameters['day']!, meal: MealTime.values.byName(s.pathParameters['meal']!)),
        ),
        GoRoute(path: Routes.foodOwn, builder: (_, s) => CustomFoodScreen(food: s.extra as CustomFood?)),
        GoRoute(path: Routes.foodWeek, builder: (_, _) => const FoodWeekScreen()),
        GoRoute(
          path: '${Routes.food}/compartir/:day',
          builder: (_, s) => FoodShareScreen(day: DateTime.parse(s.pathParameters['day']!)),
        ),
        GoRoute(path: Routes.toolNutrition, builder: (_, _) => const NutritionScreen()),
        GoRoute(path: Routes.report, builder: (_, _) => const ReportScreen()),
        GoRoute(path: Routes.toolConcepts, builder: (_, _) => const ConceptsScreen()),
        GoRoute(
          path: '/herramientas/conceptos/:key',
          builder: (_, state) => ConceptDetailScreen(conceptKey: state.pathParameters['key']!),
        ),
        GoRoute(
          path: '/tecnica/:key',
          builder: (_, state) => TechniqueScreen(builtinKey: state.pathParameters['key']!),
        ),
        GoRoute(path: Routes.goals, builder: (_, _) => const GoalsScreen()),
        GoRoute(path: Routes.goalNew, builder: (_, _) => const GoalEditorScreen()),
        GoRoute(
          path: '/progreso/metas/:id',
          builder: (_, state) => GoalEditorScreen(goalId: state.pathParameters['id']),
        ),
        GoRoute(path: Routes.measurements, builder: (_, _) => const MeasurementsScreen()),
        GoRoute(path: Routes.body, builder: (_, _) => const BodyScreen()),
        GoRoute(path: Routes.routinePresets, builder: (_, _) => const RoutinePresetsScreen()),
        GoRoute(path: Routes.planBalance, builder: (_, _) => const PlanBalanceScreen()),
        GoRoute(path: Routes.bilbo, builder: (_, _) => const BilboScreen()),
        GoRoute(path: Routes.bilboInfo, builder: (_, _) => const BilboInfoScreen()),
        GoRoute(path: Routes.bilboNew, builder: (_, _) => const BilboNewPlanScreen()),
        GoRoute(
            path: '/herramientas/bilbo/plan/:id',
            builder: (_, state) => BilboPlanScreen(planId: state.pathParameters['id']!)),
        GoRoute(path: Routes.progressPhotos, builder: (_, _) => const ProgressPhotosScreen()),
        GoRoute(
            path: Routes.progressPhotoNew, builder: (_, _) => const ProgressPhotoEditorScreen()),
        GoRoute(
          path: '/perfil/fotos/comparar/:a/:b',
          builder: (_, state) => ProgressPhotoCompareScreen(
            firstId: state.pathParameters['a']!,
            secondId: state.pathParameters['b']!,
          ),
        ),
        GoRoute(
          path: '/perfil/fotos/:id',
          builder: (_, state) => ProgressPhotoEditorScreen(entryId: state.pathParameters['id']),
        ),
        GoRoute(path: Routes.routineNew, builder: (_, _) => const RoutineEditorScreen()),
        GoRoute(
          path: '/rutina/:id',
          builder: (_, state) => RoutineEditorScreen(routineId: state.pathParameters['id']),
        ),
        GoRoute(path: Routes.splitNew, builder: (_, _) => const SplitEditorScreen()),
        GoRoute(
          path: '/division/:id',
          builder: (_, state) => SplitEditorScreen(splitId: state.pathParameters['id']),
        ),
        GoRoute(path: Routes.exerciseNew, builder: (_, _) => const ExerciseEditorScreen()),
        GoRoute(
          path: '/ejercicio/:id',
          builder: (_, state) => ExerciseEditorScreen(exerciseId: state.pathParameters['id']),
        ),
        GoRoute(
          path: Routes.exercisePicker,
          pageBuilder: (_, state) => MaterialPage(
            key: state.pageKey,
            fullscreenDialog: true,
            child: ExercisePickerScreen(
              replacing: state.uri.queryParameters['reemplaza'],
              measure: MeasureType.values.asNameMap()[state.uri.queryParameters['medida']],
            ),
          ),
        ),
      ],
    );
