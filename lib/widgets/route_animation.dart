import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import 'bus_mark.dart';

/// Petit trajet animé : un bus roule le long d'une route en pointillés et
/// « allume » chaque arrêt à son passage. Statique si les animations sont
/// réduites dans les réglages du téléphone.
class RouteAnimation extends StatefulWidget {
  const RouteAnimation({super.key, this.height = 56, this.stops = 5});

  final double height;
  final int stops;

  @override
  State<RouteAnimation> createState() => _RouteAnimationState();
}

class _RouteAnimationState extends State<RouteAnimation>
    with SingleTickerProviderStateMixin {
  static const double _busSize = 40;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        height: widget.height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final travel = width - _busSize;
            final dotY = widget.height / 2;

            final palette = context.palette;

            return AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = Curves.easeInOutSine.transform(_controller.value);
                final busCenter = _busSize / 2 + travel * t;
                // Le bus apparaît et disparaît en douceur aux extrémités.
                final fade = (math.min(t, 1 - t) * 8).clamp(0.0, 1.0);

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _RoadPainter(
                          color: palette.text.withValues(alpha: 0.28),
                        ),
                      ),
                    ),
                    for (var i = 0; i < widget.stops; i++)
                      _stopDot(
                        x: _busSize / 2 + travel * i / (widget.stops - 1),
                        y: dotY,
                        busCenter: busCenter,
                        palette: palette,
                      ),
                    Positioned(
                      left: busCenter - _busSize / 2,
                      top: (widget.height - _busSize) / 2 - 6,
                      child: Opacity(
                        opacity: fade,
                        child: const BusLogoTile(size: _busSize),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _stopDot({
    required double x,
    required double y,
    required double busCenter,
    required AppPalette palette,
  }) {
    // 1 quand le bus est pile sur l'arrêt, 0 quand il est à plus de 48 px.
    final near = (1 - (busCenter - x).abs() / 48).clamp(0.0, 1.0);
    final size = 10 + 6 * near;
    return Positioned(
      left: x - size / 2,
      top: y - size / 2 + 12,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color.lerp(
            palette.text.withValues(alpha: 0.4),
            palette.accent,
            near,
          ),
          boxShadow: [
            BoxShadow(
              color: palette.accent.withValues(alpha: 0.7 * near),
              blurRadius: 14 * near,
              spreadRadius: 2 * near,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoadPainter extends CustomPainter {
  const _RoadPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final y = size.height / 2 + 12;
    for (double x = 0; x < size.width; x += 14) {
      canvas.drawLine(Offset(x, y), Offset(x + 7, y), paint);
    }
  }

  @override
  bool shouldRepaint(_RoadPainter old) => old.color != color;
}
