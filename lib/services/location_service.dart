import 'package:geolocator/geolocator.dart';

/// Resultado possível da detecção de localização do aparelho.
enum LocationOutcome {
  ok,
  serviceDisabled,
  denied,
  deniedForever,
  unavailable,
}

/// Encapsula a posição bruta ou o motivo da falha.
class LocationResult {
  const LocationResult.ok(this.position) : outcome = LocationOutcome.ok;
  const LocationResult.failure(this.outcome) : position = null;

  final LocationOutcome outcome;
  final Position? position;
}

/// Detecção aproximada da posição (precisão de rede/Wi-Fi basta:
/// o app só precisa da cidade mais próxima entre as cobertas).
class LocationService {
  const LocationService();

  Future<LocationResult> detect() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult.failure(LocationOutcome.serviceDisabled);
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        return const LocationResult.failure(LocationOutcome.denied);
      }
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.unableToDetermine) {
        return const LocationResult.failure(LocationOutcome.deniedForever);
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      ).timeout(const Duration(seconds: 12));
      return LocationResult.ok(position);
    } catch (_) {
      return const LocationResult.failure(LocationOutcome.unavailable);
    }
  }
}
