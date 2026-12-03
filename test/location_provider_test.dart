import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_8/providers/location_provider.dart';
import 'package:flutter_application_8/services/location_service.dart';
import 'package:flutter_application_8/services/storage_service.dart';
import 'package:flutter_application_8/services/map_service.dart';

class FakeLocationService extends LocationService {
  @override
  Future<Position> getCurrentLocation() async {
    return Position(
      latitude: 20,
      longitude: -90,
      timestamp: DateTime.now(),
      accuracy: 5,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }
}

class DisabledLocationService extends LocationService {
  @override
  Future<Position> getCurrentLocation() async {
    throw const LocationException(LocationStatus.disabled, 'GPS desactivado');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late LocationProvider provider;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    preferences = await SharedPreferences.getInstance();

    provider = LocationProvider(
      FakeLocationService(),
      StorageService(preferences),
      MapService(),
    );
  });

  tearDown(() {
    provider.dispose();
  });

  test('Registra tres puntos de interes', () async {
    await provider.addPoint('Universidad', 20, -90);

    await provider.addPoint('Biblioteca', 20.01, -90.01);

    await provider.addPoint('Parque', 20.02, -90.02);

    expect(provider.points.length, 3);
  });

  test('Rechaza coordenadas invalidas', () async {
    final result = await provider.addPoint('Lugar incorrecto', 100, -90);

    expect(result, false);
    expect(provider.points.isEmpty, true);
  });

  test('Edita un punto guardado', () async {
    await provider.addPoint('Nombre anterior', 20, -90);

    final id = provider.points.first.id;

    await provider.updatePoint(id, 'Nombre actualizado', 21, -91);

    expect(provider.points.first.nombre, 'Nombre actualizado');

    expect(provider.points.first.latitud, 21);
  });

  test('Elimina un punto guardado', () async {
    await provider.addPoint('Lugar temporal', 20, -90);

    await provider.removePoint(provider.points.first.id);

    expect(provider.points.isEmpty, true);
  });

  test('Recupera los puntos almacenados', () async {
    await provider.addPoint('Lugar persistente', 20, -90);

    await preferences.reload();

    final recoveredProvider = LocationProvider(
      FakeLocationService(),
      StorageService(preferences),
      MapService(),
    );

    expect(recoveredProvider.points.length, 1);

    expect(recoveredProvider.points.first.nombre, 'Lugar persistente');

    recoveredProvider.dispose();
  });

  test('Obtiene posicion y precision simuladas', () async {
    await provider.refreshLocation();

    expect(provider.status, LocationStatus.success);

    expect(provider.position?.latitude, 20);
    expect(provider.position?.accuracy, 5);
  });

  test('Calcula distancia entre coordenadas', () async {
    await provider.refreshLocation();

    await provider.addPoint('Punto cercano', 20.01, -90);

    final distance = provider.distanceTo(provider.points.first);

    expect(distance, closeTo(1112, 20));
  });

  test('Maneja el GPS desactivado', () async {
    final disabledProvider = LocationProvider(
      DisabledLocationService(),
      StorageService(preferences),
      MapService(),
    );

    await disabledProvider.refreshLocation();

    expect(disabledProvider.status, LocationStatus.disabled);

    expect(disabledProvider.position, isNull);
    expect(disabledProvider.loading, false);

    disabledProvider.dispose();
  });
}
