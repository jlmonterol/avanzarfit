import 'dart:async';

import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/edge_color.dart';
import '../l10n/app_localizations.dart';

/// Si se muestra el intro al abrir la app. Las pruebas lo apagan.
final introEnabledProvider = Provider<bool>((ref) => true);

/// Si el logo de arranque sigue a la vista (la guía espera para animarse).
final introVisibleProvider = Provider<ValueNotifier<bool>>((ref) {
  final visible = ValueNotifier(ref.read(introEnabledProvider));
  ref.onDispose(visible.dispose);
  return visible;
});

/// Azul del ícono: fondo del intro y de la pantalla de inicio de Android.
const introBackground = Color(0xFF1C2939);
const _introGreen = Color(0xFF7BD88F);

/// Cuánto se ve el intro antes de pasar solo a la app.
const introDuration = Duration(milliseconds: 2200);
const _fadeOut = Duration(milliseconds: 350);

/// Muestra el intro encima de la app al arrancar y lo quita solo, o con un
/// toque.
class IntroGate extends ConsumerStatefulWidget {
  const IntroGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<IntroGate> createState() => _IntroGateState();
}

class _IntroGateState extends ConsumerState<IntroGate> {
  late bool _visible = ref.read(introEnabledProvider);
  bool _closing = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (_visible) _timer = Timer(introDuration, _close);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _close() {
    if (_closing || !mounted) return;
    _timer?.cancel();
    setState(() => _closing = true);
    ref.read(introVisibleProvider).value = false;
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return widget.child;
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: AnimatedOpacity(
            opacity: _closing ? 0 : 1,
            duration: _fadeOut,
            onEnd: () {
              if (_closing && mounted) setState(() => _visible = false);
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _close,
              child: AnnotatedRegion<SystemUiOverlayStyle>(value: edgeStyle(introBackground), child: const IntroScreen()),
            ),
          ),
        ),
      ],
    );
  }
}

/// Logo grande, nombre, frase y el copyright abajo.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Animation<double> _step(double from, double to) =>
      CurvedAnimation(parent: _c, curve: Interval(from, to, curve: Curves.easeOut));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final logo = (size.shortestSide * 0.42).clamp(110.0, 190.0);
    final logoIn = _step(0, 0.7);
    final textIn = _step(0.3, 0.85);
    final copyIn = _step(0.5, 1);

    Widget rise(Animation<double> a, Widget child) => FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.25), end: Offset.zero).animate(a),
            child: child,
          ),
        );

    return Material(
      key: const Key('intro'),
      color: introBackground,
      child: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FadeTransition(
                      opacity: logoIn,
                      child: ScaleTransition(
                        scale: Tween(begin: 0.85, end: 1.0).animate(logoIn),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(logo * 0.28),
                          child: Image.asset('assets/images/icon_512.png', width: logo, height: logo),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    rise(
                      textIn,
                      Text.rich(
                        TextSpan(children: [
                          const TextSpan(text: 'Avanzar'),
                          const TextSpan(text: 'FIT', style: TextStyle(color: _introGreen)),
                        ]),
                        key: const Key('intro.name'),
                        style: theme.textTheme.headlineLarge
                            ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                      ),
                    ),
                    const SizedBox(height: 6),
                    rise(
                      textIn,
                      Text(l.introTagline,
                          style: theme.textTheme.titleSmall?.copyWith(color: const Color(0xFFB9C4CF))),
                    ),
                    const SizedBox(height: 28),
                    FadeTransition(
                      opacity: textIn,
                      child: const SizedBox(
                        width: 120,
                        child: LinearProgressIndicator(
                          minHeight: 4,
                          borderRadius: BorderRadius.all(Radius.circular(2)),
                          color: _introGreen,
                          backgroundColor: Color(0x26FFFFFF),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 20,
              child: FadeTransition(
                opacity: copyIn,
                child: Text(
                  l.introCopyright,
                  key: const Key('intro.copyright'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: const Color(0xFF8E9BAB)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
