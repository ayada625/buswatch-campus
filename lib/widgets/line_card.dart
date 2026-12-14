import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/bus_line.dart';
import '../theme/app_palette.dart';
import 'glass_card.dart';
import 'ui_utils.dart';

/// Carte d'une ligne de bus (écran d'accueil).
class LineCard extends StatelessWidget {
  final BusLine line;
  final int? stopCount;
  final VoidCallback onTap;
  final bool isFavorite;

  /// Si fourni, une étoile permet d'ajouter la ligne aux favoris.
  final VoidCallback? onToggleFavorite;

  const LineCard({
    super.key,
    required this.line,
    required this.onTap,
    this.stopCount,
    this.isFavorite = false,
    this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
      glow: lineColor(line.colorHex),
      onTap: onTap,
      child: Row(
        children: [
          LineBadge(
            code: line.code,
            color: lineColor(line.colorHex),
            heroTag: 'line-badge-${line.id}',
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr.lineName(line.name),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                if (stopCount != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.pin_drop_outlined, size: 15, color: context.palette.accent),
                      const SizedBox(width: 4),
                      Text(
                        context.tr.stopCount(stopCount!),
                        style: TextStyle(fontSize: 13, color: context.palette.textMid),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (onToggleFavorite != null)
            IconButton(
              tooltip: isFavorite
                  ? context.tr.removeFavorite
                  : context.tr.addFavorite,
              visualDensity: VisualDensity.compact,
              onPressed: onToggleFavorite,
              icon: Icon(
                isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                color: isFavorite
                    ? context.palette.amber
                    : context.palette.textLow,
              ),
            ),
          const SizedBox(width: 4),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.palette.text.withValues(alpha: 0.09),
            ),
            child: const Icon(Icons.chevron_right_rounded, size: 22),
          ),
        ],
      ),
    );
  }
}

/// Pastille colorée avec le numéro de la ligne. Si [heroTag] est fourni, elle
/// « vole » vers l'écran de détail pendant la transition de page.
class LineBadge extends StatelessWidget {
  const LineBadge({
    super.key,
    required this.code,
    required this.color,
    this.size = 52,
    this.heroTag,
  });

  final String code;
  final Color color;
  final double size;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.34),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(color, Colors.white, 0.3)!, color],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.55),
            blurRadius: size * 0.4,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: Text(
        code,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.42,
          fontWeight: FontWeight.w900,
        ),
      ),
    );

    if (heroTag == null) return badge;
    return Hero(
      tag: heroTag!,
      child: Material(type: MaterialType.transparency, child: badge),
    );
  }
}
