import 'package:material_ui/material_ui.dart';

/// Transition de page de l'application : fondu + léger glissement vers le haut
/// + très léger zoom. Compatible avec les animations `Hero`. Instantanée si les
/// animations sont réduites dans les réglages du téléphone.
Route<T> appRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 420),
    reverseTransitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;

      final curved = animation.drive(CurveTween(curve: Curves.easeOutCubic));
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: curved.drive(
            Tween(begin: const Offset(0, 0.06), end: Offset.zero),
          ),
          child: ScaleTransition(
            scale: curved.drive(Tween(begin: 0.98, end: 1.0)),
            child: child,
          ),
        ),
      );
    },
  );
}
