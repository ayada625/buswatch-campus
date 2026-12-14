import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'bus_mark.dart';
import 'fade_slide_in.dart';
import 'pressable.dart';

/// Menu latéral en verre dépoli : accueil, nouveau signalement, historique.
class AppMenuDrawer extends StatelessWidget {
  const AppMenuDrawer({super.key, required this.onReport, required this.onHistory});

  final VoidCallback onReport;
  final VoidCallback onHistory;

  void _then(BuildContext context, VoidCallback action) {
    Navigator.of(context).pop(); // ferme le menu
    action();
  }

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.horizontal(right: Radius.circular(32));

    return Drawer(
      backgroundColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: radius),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.navy.withValues(alpha: 0.94),
                  AppColors.deep.withValues(alpha: 0.94),
                ],
              ),
              border: Border(
                right: BorderSide(color: AppColors.glassBorder),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FadeSlideIn(
                      child: Row(
                        children: [
                          const BusLogoTile(size: 60),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'BusWatch Campus',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Signalez, suivez, arrivez à l\'heure.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMid,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    FadeSlideIn(
                      index: 1,
                      child: _MenuItem(
                        icon: Icons.home_rounded,
                        label: 'Accueil',
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ),
                    FadeSlideIn(
                      index: 2,
                      child: _MenuItem(
                        icon: Icons.add_location_alt_rounded,
                        label: 'Signaler un bus',
                        onTap: () => _then(context, onReport),
                      ),
                    ),
                    FadeSlideIn(
                      index: 3,
                      child: _MenuItem(
                        icon: Icons.history_rounded,
                        label: 'Historique des signalements',
                        onTap: () => _then(context, onHistory),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Campus de Nador',
                      style: TextStyle(fontSize: 12, color: AppColors.textLow),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Pressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.glass,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.sky),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.textLow),
            ],
          ),
        ),
      ),
    );
  }
}
