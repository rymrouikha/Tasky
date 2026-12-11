/// Cities where Tasky launches, in launch order (specification, section 3.2).
/// Used by the city dropdowns and filters. These are place names, not UI
/// text, so they are not translated.
const List<String> kLaunchCities = ['Alger', 'Béjaïa', 'Oran'];

/// Rough city-centre coordinates, used only to pick the nearest launch city
/// from the device position (T3 "Use my location").
const Map<String, (double, double)> kLaunchCityCoordinates = {
  'Alger': (36.7538, 3.0588),
  'Béjaïa': (36.7509, 5.0567),
  'Oran': (35.6971, -0.6308),
};

/// The launch city closest to a position. A flat approximation is enough at
/// Algeria's latitudes: the cities are hundreds of kilometres apart.
String nearestLaunchCity(double latitude, double longitude) {
  var nearest = kLaunchCities.first;
  var best = double.infinity;
  for (final city in kLaunchCities) {
    final (cityLat, cityLng) = kLaunchCityCoordinates[city]!;
    final dLat = latitude - cityLat;
    final dLng = longitude - cityLng;
    final distance = dLat * dLat + dLng * dLng;
    if (distance < best) {
      best = distance;
      nearest = city;
    }
  }
  return nearest;
}
