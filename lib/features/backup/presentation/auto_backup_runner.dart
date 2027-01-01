import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/feedback.dart' show clockProvider;
import '../../workout/data/session_repository.dart';
import '../data/auto_backup.dart';

/// Hace la copia automática cuando toca: al abrir la app, al volver a ella o al
/// terminar un entrenamiento. Con uno en curso, espera.
class AutoBackupRunner extends ConsumerStatefulWidget {
  const AutoBackupRunner({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<AutoBackupRunner> createState() => _AutoBackupRunnerState();
}

class _AutoBackupRunnerState extends ConsumerState<AutoBackupRunner> {
  /// Para no competir con el arranque de la app.
  static const _delay = Duration(seconds: 6);

  /// Si falló, no insistir cada vez que se vuelve a la app.
  static const _retry = Duration(hours: 1);

  /// Un entrenamiento que quedó abierto por olvido no detiene las copias.
  static const _longestWorkout = Duration(hours: 12);

  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  DateTime? _lastTry;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _plan);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _timer?.cancel();
    super.dispose();
  }

  bool get _ready {
    final now = ref.read(clockProvider)();
    final active = ref.read(activeSessionProvider);
    final tried = _lastTry;
    return (ref.read(backupPlanProvider)?.due(now) ?? false) &&
        active.hasValue &&
        (active.value == null ||
            now.difference(active.value!.startedAt).abs() >= _longestWorkout) &&
        (tried == null || now.difference(tried).abs() >= _retry);
  }

  void _plan() {
    if (!mounted || _timer != null || !_ready) return;
    _timer = Timer(_delay, () async {
      _timer = null;
      if (!mounted || !_ready) return;
      _lastTry = ref.read(clockProvider)();
      await ref.read(autoBackupProvider).run();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(backupPlanProvider, (_, _) => _plan());
    ref.listen(activeSessionProvider, (_, _) => _plan());
    return widget.child;
  }
}
