import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/bus_repository.dart';
import '../data/stop_locations.dart';
import '../l10n/app_strings.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../services/maps_config.dart';
import '../theme/app_palette.dart';
import '../widgets/app_background.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/glass_card.dart';
import '../widgets/ui_utils.dart';

class _MapData {
  final List<BusLine> lines;
  final Map<int, List<BusStop>> stopsByLine;
  final bool hasKey;
  _MapData(this.lines, this.stopsByLine, this.hasKey);
}

/// Arrêts d'une ligne sur Google Maps. Sans clé API, la carte intégrée est
/// remplacée par une explication et les arrêts s'ouvrent dans Google Maps.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key, this.repository, this.lineId, this.openUrl});

  final BusRepository? repository;

  /// Ligne affichée à l'ouverture (la première par défaut).
  final int? lineId;

  /// Ouverture d'un lien externe (injectable pour les tests).
  final Future<bool> Function(Uri uri)? openUrl;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final BusRepository _repo = widget.repository ?? BusRepository();
  late final Future<_MapData> _future = _load();
  int? _selected;

  Future<_MapData> _load() async {
    final lines = await _repo.getAllLines();
    final stops = <int, List<BusStop>>{};
    for (final line in lines) {
      stops[line.id!] = await _repo.getStopsByLine(line.id!);
    }
    return _MapData(lines, stops, await MapsConfig.hasKey());
  }

  Future<void> _open(Uri uri) async {
    final message = context.tr.mapOpenError;
    var opened = false;
    try {
      opened = await (widget.openUrl ?? _launch)(uri);
    } catch (_) {}
    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  static Future<bool> _launch(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(title: Text(context.tr.map)),
      body: FutureBuilder<_MapData>(
        future: _future,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text(context.tr.loadError));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return _content(context, snap.data!);
        },
      ),
    );
  }

  Widget _content(BuildContext context, _MapData data) {
    final tr = context.tr;
    final palette = context.palette;
    if (data.lines.isEmpty) return Center(child: Text(tr.noResult));

    final wanted = _selected ?? widget.lineId;
    final line =
        data.lines.where((l) => l.id == wanted).firstOrNull ?? data.lines.first;
    final stops = data.stopsByLine[line.id] ?? const <BusStop>[];

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              for (final l in data.lines)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(tr.lineTitle(l.code)),
                    selected: l.id == line.id,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _selected = l.id),
                  ),
                ),
            ],
          ),
        ),
        if (data.hasKey)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(
                height: 280,
                child: _LineMap(key: ValueKey(line.id), line: line, stops: stops),
              ),
            ),
          ),
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              if (!data.hasKey) ...[
                FadeSlideIn(
                  child: GlassCard(
                    child: Row(
                      children: [
                        Icon(Icons.map_outlined, size: 36, color: palette.accent),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr.mapKeyMissingTitle,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                tr.mapKeyMissingText,
                                style: TextStyle(color: palette.textMid),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (stops.isNotEmpty)
                FilledButton.icon(
                  onPressed: () => _open(
                    mapsRouteUri([for (final s in stops) s.name]),
                  ),
                  icon: const Icon(Icons.directions_rounded),
                  label: Text(tr.openRoute),
                ),
              const SizedBox(height: 12),
              for (final stop in stops)
                _StopRow(
                  stop: stop,
                  color: lineColor(line.colorHex),
                  onOpen: () => _open(mapsStopUri(stop.name)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Carte intégrée : un repère par arrêt connu, reliés dans l'ordre.
class _LineMap extends StatelessWidget {
  const _LineMap({super.key, required this.line, required this.stops});

  final BusLine line;
  final List<BusStop> stops;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final located = [
      for (final stop in stops)
        if (kStopLocations[stop.name] case final location?)
          (stop, LatLng(location.lat, location.lng)),
    ];
    final center = located.isEmpty
        ? const LatLng(35.1681, -2.9335) // Nador
        : located[located.length ~/ 2].$2;

    return GoogleMap(
      initialCameraPosition: CameraPosition(target: center, zoom: 11.5),
      markers: {
        for (final (stop, position) in located)
          Marker(
            markerId: MarkerId('${stop.id}'),
            position: position,
            infoWindow: InfoWindow(title: tr.stopName(stop.name)),
          ),
      },
      polylines: {
        Polyline(
          polylineId: PolylineId('line-${line.id}'),
          points: [for (final (_, position) in located) position],
          color: lineColor(line.colorHex),
          width: 4,
        ),
      },
    );
  }
}

class _StopRow extends StatelessWidget {
  const _StopRow({
    required this.stop,
    required this.color,
    required this.onOpen,
  });

  final BusStop stop;
  final Color color;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final location = kStopLocations[stop.name];
    final note = location == null
        ? tr.positionToComplete
        : (location.approximate ? tr.approximatePosition : null);

    return GlassCard(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      radius: 20,
      glow: color,
      child: Row(
        children: [
          Icon(Icons.location_on_rounded, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr.stopName(stop.name),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (note != null)
                  Text(
                    note,
                    style: TextStyle(
                      fontSize: 12,
                      color: context.palette.textLow,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: tr.openStop,
            onPressed: onOpen,
            icon: Icon(
              Icons.open_in_new_rounded,
              color: context.palette.accent,
            ),
          ),
        ],
      ),
    );
  }
}
