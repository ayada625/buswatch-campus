import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../data/bus_repository.dart';
import '../l10n/app_strings.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/report_freshness.dart';
import '../theme/app_palette.dart';
import '../theme/app_theme.dart';
import '../widgets/app_background.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_route.dart';
import '../widgets/bus_mark.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/glow_button.dart';
import '../widgets/line_card.dart';
import '../widgets/report_tile.dart';
import '../widgets/route_animation.dart';
import '../widgets/ui_utils.dart';
import 'add_report_screen.dart';
import 'history_screen.dart';
import 'line_detail_screen.dart';
import 'map_screen.dart';
import 'statistics_screen.dart';

class _HomeData {
  final List<BusLine> lines;
  final Map<int, List<BusStop>> stopsByLine;
  final List<Report> reports;
  final Set<int> favorites;
  _HomeData(this.lines, this.stopsByLine, this.reports, this.favorites);
}

class HomeScreen extends StatefulWidget {
  /// [repository] est injectable pour les tests ; par défaut, le vrai
  /// [BusRepository] (SQLite).
  const HomeScreen({super.key, this.repository});

  final BusRepository? repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _headerHeight = 236;

  late final BusRepository _repo = widget.repository ?? BusRepository();
  final _searchCtrl = TextEditingController();
  late Future<_HomeData> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = _loadData();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<_HomeData> _loadData() async {
    final lines = await _repo.searchLines('');
    final stops = <int, List<BusStop>>{};
    for (final l in lines) {
      stops[l.id!] = await _repo.getStopsByLine(l.id!);
    }
    final reports = await _repo.getLatestReports(limit: 5);
    final favorites = await _repo.getFavoriteLineIds();
    // Les signalements périmés restent dans l'historique, pas ici.
    return _HomeData(
      lines,
      stops,
      reports.where(isReportRecent).toList(),
      {...favorites},
    );
  }

  Future<void> _refresh() async {
    final f = _loadData();
    setState(() {
      _future = f;
    });
    try {
      await f;
    } catch (_) {}
  }

  /// Lignes à afficher : les favorites d'abord, puis les autres.
  List<BusLine> _visibleLines(_HomeData d) {
    final found = _filter(d);
    return [
      ...found.where((l) => d.favorites.contains(l.id)),
      ...found.where((l) => !d.favorites.contains(l.id)),
    ];
  }

  Future<void> _toggleFavorite(_HomeData d, BusLine line) async {
    final id = line.id!;
    final favorite = !d.favorites.contains(id);

    void apply(bool value) => setState(() {
      if (value) {
        d.favorites.add(id);
      } else {
        d.favorites.remove(id);
      }
    });

    apply(favorite);
    try {
      await _repo.setFavorite(id, favorite);
    } catch (_) {
      if (!mounted) return;
      apply(!favorite);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr.favoriteError)),
      );
    }
  }

  /// Recherche par code/nom de ligne OU nom d'arrêt.
  List<BusLine> _filter(_HomeData d) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return d.lines;
    return d.lines.where((l) {
      // Cherche dans le nom français et dans le nom affiché (arabe).
      bool matches(String text) => text.toLowerCase().contains(q);
      final inLine =
          matches(l.code) ||
          matches(l.name) ||
          matches(context.tr.lineName(l.name));
      final inStops = (d.stopsByLine[l.id] ?? []).any(
        (s) => matches(s.name) || matches(context.tr.stopName(s.name)),
      );
      return inLine || inStops;
    }).toList();
  }

  Future<void> _openLine(BusLine line) async {
    await Navigator.push(
      context,
      appRoute<void>(LineDetailScreen(line: line, repository: _repo)),
    );
    _refresh();
  }

  Future<void> _openReportForm() async {
    await Navigator.push(context, appRoute<bool>(const AddReportScreen()));
    _refresh();
  }

  Future<void> _openHistory() async {
    await Navigator.push(
      context,
      appRoute<void>(HistoryScreen(repository: _repo)),
    );
  }

  Future<void> _openMap() async {
    await Navigator.push(context, appRoute<void>(MapScreen(repository: _repo)));
  }

  Future<void> _openStatistics() async {
    await Navigator.push(
      context,
      appRoute<void>(StatisticsScreen(repository: _repo)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      extendBodyBehindAppBar: true,
      drawer: AppMenuDrawer(
        onReport: _openReportForm,
        onHistory: _openHistory,
        onStatistics: _openStatistics,
        onMap: _openMap,
      ),
      floatingActionButton: GlowButton(
        label: context.tr.reportBus,
        icon: Icons.add_location_alt_rounded,
        pulse: true,
        onPressed: _openReportForm,
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        edgeOffset: _headerHeight,
        color: context.palette.accent,
        backgroundColor: context.palette.menu,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: _headerHeight,
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              actions: [
                IconButton(
                  tooltip: context.tr.history,
                  icon: const Icon(Icons.history_rounded),
                  onPressed: _openHistory,
                ),
                const SizedBox(width: 4),
              ],
              flexibleSpace: const _HomeHeader(expandedHeight: _headerHeight),
            ),
            SliverToBoxAdapter(child: FadeSlideIn(child: _buildSearchField())),
            FutureBuilder<_HomeData>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snap.hasError) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildError(),
                  );
                }
                return _buildContent(snap.data!);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    OutlineInputBorder pill(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide(color: color, width: width),
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (v) => setState(() => _query = v),
        cursorColor: context.palette.accent,
        decoration: InputDecoration(
          hintText: context.tr.searchHint,
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() => _query = '');
                  },
                ),
          enabledBorder: pill(context.palette.glassBorder),
          focusedBorder: pill(context.palette.accent, 1.6),
          border: pill(context.palette.glassBorder),
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 48,
            color: context.palette.danger,
          ),
          const SizedBox(height: 8),
          Text(context.tr.loadDataError),
          TextButton(onPressed: _refresh, child: Text(context.tr.retry)),
        ],
      ),
    );
  }

  Widget _buildContent(_HomeData data) {
    final lines = _visibleLines(data);

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: _SectionTitle(
            context.tr.busLines,
            trailing: '${lines.length}',
          ),
        ),
        if (lines.isEmpty)
          SliverToBoxAdapter(
            child: _EmptyMessage(
              icon: Icons.search_off_rounded,
              text: context.tr.noResult,
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.builder(
              itemCount: lines.length,
              itemBuilder: (context, i) => FadeSlideIn(
                index: i,
                child: LineCard(
                  line: lines[i],
                  stopCount: data.stopsByLine[lines[i].id]?.length,
                  onTap: () => _openLine(lines[i]),
                  isFavorite: data.favorites.contains(lines[i].id),
                  onToggleFavorite: () => _toggleFavorite(data, lines[i]),
                ),
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: _SectionTitle(
            context.tr.latestReports,
            actionLabel: context.tr.seeAll,
            onAction: _openHistory,
          ),
        ),
        if (data.reports.isEmpty)
          SliverToBoxAdapter(
            child: _EmptyMessage(
              icon: Icons.inbox_outlined,
              text: context.tr.noRecentReport,
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.builder(
              itemCount: data.reports.length,
              itemBuilder: (context, i) => FadeSlideIn(
                index: i,
                child: _buildReportTile(data, data.reports[i]),
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 110)),
      ],
    );
  }

  Widget _buildReportTile(_HomeData d, Report r) {
    final line = d.lines.where((l) => l.id == r.lineId).firstOrNull;
    final stop = (d.stopsByLine[r.lineId] ?? [])
        .where((s) => s.id == r.stopId)
        .firstOrNull;
    return ReportTile(
      report: r,
      lineCode: line?.code ?? '?',
      stopName: stop?.name ?? context.tr.unknownStop,
      lineColorHex: line?.colorHex,
      onTap: line == null ? null : () => _openLine(line),
    );
  }
}

/// En-tête de l'accueil : logo, titre et trajet animé quand il est déployé ;
/// il se réduit en barre de verre dépoli quand on fait défiler la page.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.expandedHeight});

  final double expandedHeight;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final collapsedHeight = kToolbarHeight;

    return LayoutBuilder(
      builder: (context, constraints) {
        // 1 = déployé, 0 = réduit.
        final t =
            ((constraints.maxHeight - top - collapsedHeight) /
                    (expandedHeight - collapsedHeight))
                .clamp(0.0, 1.0);

        return Stack(
          fit: StackFit.expand,
          children: [
            // Barre en verre dépoli qui apparaît en réduisant.
            Opacity(
              opacity: 1 - t,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: context.palette.background.first.withValues(
                        alpha: 0.78,
                      ),
                      border: Border(
                        bottom: BorderSide(color: context.palette.glassBorder),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Titre compact (réduit).
            Positioned(
              left: 60,
              right: 60,
              top: top,
              height: collapsedHeight,
              child: Opacity(
                opacity: 1 - t,
                child: const Row(
                  children: [
                    BusLogoTile(size: 30, glow: false),
                    SizedBox(width: 10),
                    Text(
                      'BusWatch Campus',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Contenu déployé, avec un léger effet de parallaxe.
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.15,
              child: Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, -(1 - t) * 28),
                  child: Transform.scale(
                    scale: 0.94 + 0.06 * t,
                    alignment: AlignmentDirectional.topStart,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        top + collapsedHeight + 4,
                        20,
                        14,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const BusLogoTile(size: 56),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'BusWatch Campus',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      context.tr.tagline,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: context.palette.textMid,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          const RouteAnimation(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  final String? trailing;
  final String? actionLabel;
  final VoidCallback? onAction;
  const _SectionTitle(
    this.text, {
    this.trailing,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 20, 12, 8),
    child: Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.electric.withValues(alpha: 0.30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    trailing!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              actionLabel!,
              style: TextStyle(color: context.palette.accent),
            ),
          ),
      ],
    ),
  );
}

class _EmptyMessage extends StatelessWidget {
  final IconData icon;
  final String text;
  const _EmptyMessage({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      children: [
        Icon(icon, size: 40, color: context.palette.textLow),
        const SizedBox(height: 8),
        Text(text, style: TextStyle(color: context.palette.textLow)),
      ],
    ),
  );
}
