import 'dart:math' as math;

import '../data/cities.dart';

/// Distância em km entre dois pontos (fórmula de haversine).
double haversineKm(double lat1, double lng1, double lat2, double lng2) {
  const earthRadiusKm = 6371.0088;
  final dLat = (lat2 - lat1) * math.pi / 180;
  final dLng = (lng2 - lng1) * math.pi / 180;
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(lat1 * math.pi / 180) *
          math.cos(lat2 * math.pi / 180) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return earthRadiusKm * c;
}

/// Cidade coberta mais próxima de um ponto geográfico.
class NearestCity {
  const NearestCity(this.city, this.distanceKm);

  final City city;
  final double distanceKm;
}

NearestCity nearestCityOf(double latitude, double longitude) {
  City? best;
  double? bestKm;
  for (final city in allCities) {
    final d = haversineKm(latitude, longitude, city.latitude, city.longitude);
    if (bestKm == null || d < bestKm) {
      bestKm = d;
      best = city;
    }
  }
  return NearestCity(best!, bestKm!);
}

/// Mescla [id] na lista de cidades detectadas: mais recente primeiro,
/// sem duplicatas, no máximo [max] entradas.
List<String> mergeDetected(List<String> current, String id, {int max = 6}) {
  final next = [id, ...current.where((e) => e != id)];
  if (next.length > max) {
    return next.sublist(0, max);
  }
  return next;
}
