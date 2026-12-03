import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';

import '../models/punto_interes.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';
import '../services/map_service.dart';

class LocationProvider extends ChangeNotifier {
  final LocationService _locationService;
  final StorageService _storageService;
  final MapService _mapService;

  final Uuid _uuid = const Uuid();

  LocationProvider(
    this._locationService,
    this._storageService,
    this._mapService,
  ) {
    try {
      _points = _storageService.loadPoints();
    } catch (_) {
      _storageError = 'No se pudieron recuperar los lugares.';
    }
  }

  List<PuntoInteres> _points = [];
  Position? _position;

  LocationStatus _status = LocationStatus.idle;

  String _message = 'Presiona actualizar para obtener tu ubicación.';

  bool _saving = false;
  String? _storageError;

  List<PuntoInteres> get points => List.unmodifiable(_points);

  Position? get position => _position;

  LocationStatus get status => _status;

  String get message => _message;

  bool get loading => _status == LocationStatus.loading;

  bool get saving => _saving;

  String? get storageError => _storageError;

  Future<void> refreshLocation() async {
    if (loading) return;

    _status = LocationStatus.loading;
    _message = 'Obteniendo ubicación...';
    notifyListeners();

    try {
      _position = await _locationService.getCurrentLocation();

      _status = LocationStatus.success;
      _message = 'Ubicación obtenida correctamente.';
    } on LocationException catch (e) {
      _position = null;
      _status = e.status;
      _message = e.message;
    } on TimeoutException {
      _position = null;
      _status = LocationStatus.error;
      _message = 'Tiempo de espera agotado. Intenta nuevamente.';
    } catch (_) {
      _position = null;
      _status = LocationStatus.error;
      _message = 'No se pudo obtener la ubicación.';
    }

    notifyListeners();
  }

  double? distanceTo(PuntoInteres point) {
    final current = _position;

    if (current == null) return null;

    return _locationService.calculateDistance(
      current.latitude,
      current.longitude,
      point.latitud,
      point.longitud,
    );
  }

  Future<bool> _persist(List<PuntoInteres> updated) async {
    if (_saving) return false;

    _saving = true;
    _storageError = null;
    notifyListeners();

    try {
      await _storageService.savePoints(updated);

      _points = updated;

      return true;
    } catch (_) {
      _storageError = 'No se pudieron guardar los cambios.';

      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<bool> addPoint(String name, double latitude, double longitude) async {
    final title = name.trim();

    if (title.isEmpty ||
        !PuntoInteres.coordenadasValidas(latitude, longitude)) {
      return false;
    }

    final point = PuntoInteres(
      id: _uuid.v4(),
      nombre: title,
      latitud: latitude,
      longitud: longitude,
    );

    return _persist([..._points, point]);
  }

  Future<bool> updatePoint(
    String id,
    String name,
    double latitude,
    double longitude,
  ) async {
    final title = name.trim();

    if (title.isEmpty ||
        !PuntoInteres.coordenadasValidas(latitude, longitude)) {
      return false;
    }

    if (!_points.any((point) => point.id == id)) {
      return false;
    }

    final updated = _points.map((point) {
      if (point.id == id) {
        return point.copyWith(
          nombre: title,
          latitud: latitude,
          longitud: longitude,
        );
      }

      return point;
    }).toList();

    return _persist(updated);
  }

  Future<bool> removePoint(String id) async {
    final updated = _points.where((point) => point.id != id).toList();

    return _persist(updated);
  }

  Future<bool> openMap(double latitude, double longitude) async {
    try {
      return await _mapService.openMap(latitude, longitude);
    } catch (_) {
      return false;
    }
  }

  Future<bool> openSettings() async {
    try {
      if (_status == LocationStatus.disabled) {
        return await _locationService.openLocationSettings();
      }

      return await _locationService.openAppSettings();
    } catch (_) {
      return false;
    }
  }
}
