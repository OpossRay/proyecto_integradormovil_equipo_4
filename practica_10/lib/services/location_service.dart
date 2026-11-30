import 'package:geolocator/geolocator.dart';

class LocationService {
  // Get the current device location.
  Future<Position> getCurrentLocation() async {
    // Check whether location services are enabled.
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception('Activa la ubicación del dispositivo.');
    }

    // Check location permission.
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        throw Exception('No se concedió el permiso de ubicación.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('El permiso está bloqueado. Actívalo desde los ajustes.');
    }

    // Get the current position.
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }
}
