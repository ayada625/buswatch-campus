import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Logo de bus (vue de face) dessiné en code : corps, pare-brise, phares,
/// calandre, rétroviseurs et roues.
class BusMark extends StatelessWidget {
  const BusMark({
    super.key,
    this.size = 40,
    this.body = Colors.white,
    this.glass = const Color(0xFF123A9E),
  });

  final double size;
  final Color body;
  final Color glass;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _BusPainter(body: body, glass: glass),
    );
  }
}

class _BusPainter extends CustomPainter {
  const _BusPainter({required this.body, required this.glass});

  final Color body;
  final Color glass;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    RRect box(double l, double t, double bw, double bh, double r) =>
        RRect.fromRectAndRadius(
          Rect.fromLTWH(l * w, t * h, bw * w, bh * h),
          Radius.circular(r * w),
        );

    final paint = Paint()..isAntiAlias = true;

    // Roues.
    paint.color = const Color(0xFF0A1450);
    canvas.drawRRect(box(0.16, 0.80, 0.16, 0.18, 0.05), paint);
    canvas.drawRRect(box(0.68, 0.80, 0.16, 0.18, 0.05), paint);

    // Rétroviseurs.
    paint.color = body;
    canvas.drawCircle(Offset(0.02 * w, 0.34 * h), 0.045 * w, paint);
    canvas.drawCircle(Offset(0.98 * w, 0.34 * h), 0.045 * w, paint);

    // Carrosserie.
    canvas.drawRRect(box(0.06, 0.04, 0.88, 0.80, 0.16), paint);

    // Pare-brise.
    final glassRect = Rect.fromLTWH(0.14 * w, 0.14 * h, 0.72 * w, 0.36 * h);
    paint.shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [glass, Color.lerp(glass, AppColors.navy, 0.5)!],
    ).createShader(glassRect);
    canvas.drawRRect(box(0.14, 0.14, 0.72, 0.36, 0.08), paint);
    paint.shader = null;

    // Panneau de destination.
    paint.color = AppColors.amber;
    canvas.drawRRect(box(0.35, 0.18, 0.30, 0.07, 0.03), paint);

    // Calandre et phares.
    paint.color = glass.withValues(alpha: 0.55);
    canvas.drawRRect(box(0.38, 0.63, 0.24, 0.08, 0.03), paint);
    paint.color = AppColors.amber;
    canvas.drawCircle(Offset(0.27 * w, 0.67 * h), 0.06 * w, paint);
    canvas.drawCircle(Offset(0.73 * w, 0.67 * h), 0.06 * w, paint);
  }

  @override
  bool shouldRepaint(_BusPainter old) =>
      old.body != body || old.glass != glass;
}

/// Pastille brillante façon « icône 3D » contenant le logo de bus.
class BusLogoTile extends StatelessWidget {
  const BusLogoTile({
    super.key,
    this.size = 56,
    this.color = AppColors.electric,
    this.glow = true,
  });

  final double size;
  final Color color;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.3);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(color, Colors.white, 0.35)!,
            color,
            Color.lerp(color, AppColors.navy, 0.35)!,
          ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.55),
                  blurRadius: size * 0.5,
                  offset: Offset(0, size * 0.12),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Reflet brillant sur la moitié haute.
            Align(
              alignment: Alignment.topCenter,
              child: FractionallySizedBox(
                heightFactor: 0.5,
                widthFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.30),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(size * 0.17),
              child: const FittedBox(child: BusMark(size: 40)),
            ),
          ],
        ),
      ),
    );
  }
}
