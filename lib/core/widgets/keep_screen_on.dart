import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../feedback.dart';

/// Mantiene la pantalla encendida mientras este widget esté montado.
class KeepScreenOn extends ConsumerStatefulWidget {
  const KeepScreenOn({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<KeepScreenOn> createState() => _KeepScreenOnState();
}

class _KeepScreenOnState extends ConsumerState<KeepScreenOn> {
  late final AppFeedback _feedback = ref.read(feedbackProvider);

  @override
  void initState() {
    super.initState();
    _feedback.keepScreenOn(true);
  }

  @override
  void dispose() {
    _feedback.keepScreenOn(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
