import 'package:material_ui/material_ui.dart';

/// Apparition en fondu + glissement vers le haut, décalée selon [index]
/// (effet « cascade » dans les listes). Une seule animation par widget, sans
/// minuteur : le décalage est obtenu avec un `Interval`.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.index = 0,
    this.offset = 24,
    this.step = const Duration(milliseconds: 70),
    this.base = const Duration(milliseconds: 450),
    this.maxIndex = 10,
  });

  final Widget child;

  /// Rang dans la liste : plus il est grand, plus l'apparition est retardée.
  final int index;

  /// Distance verticale (en pixels) parcourue pendant l'apparition.
  final double offset;
  final Duration step;
  final Duration base;

  /// Au-delà de ce rang, plus de retard supplémentaire.
  final int maxIndex;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    final i = index.clamp(0, maxIndex);
    final total = base + step * i;
    final delayFraction = (step * i).inMilliseconds / total.inMilliseconds;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(delayFraction, 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * offset),
          child: child,
        ),
      ),
    );
  }
}
