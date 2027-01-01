import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/feedback.dart';
import '../core/units.dart';
import '../data/db/database_provider.dart';
import '../data/db/enums.dart';
import '../features/backup/presentation/auto_backup_runner.dart';
import '../features/catalog/data/catalog_repository.dart';
import '../features/reminder/reminder.dart';
import '../features/welcome/welcome_screen.dart';
import '../features/workout/presentation/active_workout.dart';
import '../features/workout/presentation/rest_alerts.dart';
import '../l10n/app_localizations.dart';
import 'intro.dart';
import 'router.dart';
import 'theme.dart';

const _supportedLanguages = {'es', 'en'};

/// Idioma del sistema si es español o inglés; si no, español.
Locale resolveLocale(Locale? device, Iterable<Locale> supported) {
  final code = device?.languageCode;
  return Locale(code != null && _supportedLanguages.contains(code) ? code : 'es');
}

class AvanzarFitApp extends ConsumerStatefulWidget {
  const AvanzarFitApp({super.key});

  @override
  ConsumerState<AvanzarFitApp> createState() => _AvanzarFitAppState();
}

class _AvanzarFitAppState extends ConsumerState<AvanzarFitApp> {
  late final GoRouter _router = buildRouter();
  bool _welcomeChecked = false;

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Carga el catálogo inicial y agrega lo que falte (una vez por arranque).
    ref.watch(seedCatalogProvider);
    // Mientras se leen los ajustes se usan los valores por defecto.
    final settings = ref.watch(settingsProvider).value;
    final language = settings?.language;
    final color = AppColor.byName(settings?.appColor);
    // La primera vez se abre la guía, debajo del logo de arranque.
    if (settings != null && !_welcomeChecked) {
      _welcomeChecked = true;
      if (!settings.welcomeDone && ref.read(welcomeEnabledProvider)) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _router.go(Routes.welcome));
      }
    }

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light, color),
      darkTheme: buildTheme(Brightness.dark, color),
      themeMode: toThemeMode(settings?.themeMode ?? AppThemeMode.system),
      locale: language == null ? null : Locale(language),
      localeResolutionCallback: resolveLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: _router,
      // En Android la app se dibuja hasta el borde de la pantalla y los
      // botones del sistema (atrás, inicio, recientes) quedaban encima del
      // contenido. Se deja ese espacio libre abajo en todas las pantallas.
      // Al abrir, el intro cubre toda la pantalla unos segundos.
      builder: (context, child) {
        // Coma decimal en español, punto en inglés.
        final code = Localizations.localeOf(context).languageCode;
        Units.decimalSeparator = code == 'es' ? ',' : '.';
        // Voz de los temporizadores, en el idioma de la app.
        ref.read(feedbackProvider).voiceLanguage = (settings?.timerVoice ?? false) ? code : null;
        return ActiveWorkoutNotification(
          // Tocar la notificación abre el entrenamiento en pantalla completa.
          onOpen: (id) => _router.push(Routes.session(id)),
          child: RestAlertScheduler(
            child: ReminderScheduler(
              child: AutoBackupRunner(
                child: IntroGate(
                  child: ColoredBox(
                    color: Theme.of(context).colorScheme.surface,
                    child: SafeArea(top: false, child: child!),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
