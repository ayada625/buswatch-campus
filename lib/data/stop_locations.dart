/// Position d'un arrêt (latitude, longitude).
class StopLocation {
  const StopLocation(this.lat, this.lng, {this.approximate = false});

  final double lat;
  final double lng;

  /// Vrai si le point désigne le quartier ou un repère voisin, pas l'arrêt.
  final bool approximate;
}

/// Coordonnées des arrêts, issues d'OpenStreetMap (© contributeurs
/// OpenStreetMap). **À vérifier sur place** avant tout usage réel.
///
/// Arrêts sans coordonnées fiables (Centre-Ville, Bd Mohammed V, EST Nador,
/// Cité Universitaire) : Google Maps les cherche par leur nom. Pour les placer
/// sur la carte, ajoutez une ligne ici.
const Map<String, StopLocation> kStopLocations = {
  'Gare Nador Ville': StopLocation(35.18426, -2.92740),
  'Hôpital Hassani': StopLocation(35.17673, -2.93650),
  'Selouane Centre': StopLocation(35.07284, -2.94172, approximate: true),
  'Bouarg': StopLocation(35.10064, -2.86476, approximate: true),
  'Ihaddaden': StopLocation(35.16331, -2.95925, approximate: true),
  'FPN Nador': StopLocation(35.06456, -2.91254),
  'Beni Ensar': StopLocation(35.25969, -2.93364, approximate: true),
  'Port de Nador': StopLocation(35.26509, -2.93035),
  'Corniche Marchica': StopLocation(35.17465, -2.91987, approximate: true),
  'Lâari Cheikh': StopLocation(35.17300, -2.92600, approximate: true),
  'Hay Al Matar': StopLocation(35.15019, -2.91833, approximate: true),
  'Ouled Mimoun': StopLocation(35.17280, -2.93472, approximate: true),
};

/// Ce qu'on envoie à Google Maps pour un arrêt : ses coordonnées si on les
/// connaît, sinon son nom.
String mapsQuery(String stopName) {
  final location = kStopLocations[stopName];
  return location == null
      ? '$stopName, Nador, Maroc'
      : '${location.lat},${location.lng}';
}

/// Lien Google Maps vers un arrêt (ne demande aucune clé API).
Uri mapsStopUri(String stopName) => Uri.https(
  'www.google.com',
  '/maps/search/',
  {'api': '1', 'query': mapsQuery(stopName)},
);

/// Lien Google Maps vers l'itinéraire passant par tous les arrêts.
Uri mapsRouteUri(List<String> stopNames) {
  final waypoints = stopNames.length > 2
      ? stopNames.sublist(1, stopNames.length - 1).map(mapsQuery).join('|')
      : null;
  return Uri.https('www.google.com', '/maps/dir/', {
    'api': '1',
    'origin': mapsQuery(stopNames.first),
    'destination': mapsQuery(stopNames.last),
    'waypoints': ?waypoints,
    'travelmode': 'driving',
  });
}
