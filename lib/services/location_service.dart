import 'package:geolocator/geolocator.dart';

enum LocationStatus {
  idle,
  loading,
  success,
  disabled,
  denied,
  deniedForever,
  error,
}

class LocationException implements Exception {
  final LocationStatus status;
  final String message;

  const LocationException(this.status, this.message);
}

class LocationService {
  Future<Position> getCurrentLocation() async {
    final enabled = await Geolocator.isLocationServiceEnabled();

    if (!enabled) {
      throw const LocationException(
        LocationStatus.disabled,
        'Activa la ubicación del dispositivo.',
      );
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        LocationStatus.deniedForever,
        'Habilita el permiso desde los ajustes.',
      );
    }

    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      throw const LocationException(
        LocationStatus.denied,
        'Permiso de ubicación no disponible.',
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
  }

  double calculateDistance(
    double fromLat,
    double fromLng,
    double toLat,
    double toLng,
  ) {
    return Geolocator.distanceBetween(fromLat, fromLng, toLat, toLng);
  }

  Future<bool> openLocationSettings() {
    return Geolocator.openLocationSettings();
  }

  Future<bool> openAppSettings() {
    return Geolocator.openAppSettings();
  }

  static String formatDistance(double? meters) {
    if (meters == null) {
      return 'Distancia no disponible';
    }

    if (meters < 1000) {
      return '${meters.toStringAsFixed(0)} m';
    }

    return '${(meters / 1000).toStringAsFixed(2)} km';
  }
}
