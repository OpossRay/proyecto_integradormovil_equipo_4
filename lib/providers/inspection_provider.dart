import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../models/inspection.dart';
import '../models/sensor_reading.dart';
import '../services/camera_service.dart';
import '../services/sensor_service.dart';
import '../services/storage_service.dart';

class InspectionProvider extends ChangeNotifier {
  final CameraService _cameraService;
  final SensorService _sensorService;
  final StorageService _storageService;

  final Uuid _uuid = const Uuid();

  InspectionProvider(
    this._cameraService,
    this._sensorService,
    this._storageService,
  ) {
    try {
      _inspections = _storageService.loadInspections();
    } catch (_) {
      _message = 'No se pudieron recuperar las evidencias.';
    }
  }

  List<Inspection> _inspections = [];

  SensorReading? _accelerometer;
  SensorReading? _gyroscope;

  StreamSubscription<SensorReading>? _accelerometerSubscription;

  StreamSubscription<SensorReading>? _gyroscopeSubscription;

  bool _busy = false;
  bool _disposed = false;
  String? _message;

  List<Inspection> get inspections => List.unmodifiable(_inspections);

  SensorReading? get accelerometer => _accelerometer;

  SensorReading? get gyroscope => _gyroscope;

  bool get busy => _busy;

  String? get message => _message;

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  void startSensors() {
    _accelerometerSubscription ??= _sensorService.accelerometerStream().listen(
      (reading) {
        _accelerometer = reading;
        _notify();
      },
      onError: (Object error) {
        _accelerometer = null;
        _notify();
      },
    );

    _gyroscopeSubscription ??= _sensorService.gyroscopeStream().listen(
      (reading) {
        _gyroscope = reading;
        _notify();
      },
      onError: (Object error) {
        debugPrint('ERROR GIROSCOPIO: $error');

        _gyroscope = null;
        _notify();
      },
    );
  }

  Future<void> stopSensors() async {
    final accelerometerSub = _accelerometerSubscription;

    final gyroscopeSub = _gyroscopeSubscription;

    _accelerometerSubscription = null;
    _gyroscopeSubscription = null;

    await accelerometerSub?.cancel();
    await gyroscopeSub?.cancel();

    _accelerometer = null;
    _gyroscope = null;

    _notify();
  }

  Future<bool> createInspection({
    required String title,
    required String description,
    required bool fromCamera,
  }) async {
    if (_busy || title.trim().isEmpty) {
      return false;
    }

    _busy = true;
    _message = null;
    _notify();

    try {
      final image = fromCamera
          ? await _cameraService.takePhoto()
          : await _cameraService.selectImage();

      if (image == null) {
        _message = 'Captura cancelada.';
        return false;
      }

      final registeredAt = DateTime.now();

      final accelerometerReading = _accelerometer;
      final gyroscopeReading = _gyroscope;

      await _register(
        title: title.trim(),
        description: description.trim(),
        originalPath: image.path,
        source: fromCamera ? 'Cámara' : 'Galería',
        createdAt: registeredAt,
        acceleration: accelerometerReading,
        rotation: gyroscopeReading,
      );

      _message = 'Evidencia guardada.';
      return true;
    } on PlatformException catch (error) {
      _message =
          'No se pudo acceder a la cámara o '
          'galería. Revisa los permisos '
          '(${error.code}).';

      return false;
    } catch (_) {
      _message = 'No se pudo registrar la evidencia.';

      return false;
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<void> _register({
    required String title,
    required String description,
    required String originalPath,
    required String source,
    required DateTime createdAt,
    required SensorReading? acceleration,
    required SensorReading? rotation,
  }) async {
    final id = _uuid.v4();

    final savedPath = await _storageService.savePhoto(originalPath, id);

    final inspection = Inspection(
      id: id,
      title: title,
      description: description,
      imagePath: savedPath,
      createdAt: createdAt,
      accelerometer: acceleration,
      gyroscope: rotation,
      source: source,
    );

    final updated = [inspection, ..._inspections];

    try {
      await _storageService.saveInspections(updated);

      _inspections = updated;
    } catch (_) {
      try {
        await _storageService.deletePhoto(savedPath);
      } catch (_) {}

      rethrow;
    }
  }

  Future<void> recoverLostPhoto() async {
    if (_busy) return;

    _busy = true;
    _notify();

    try {
      final image = await _cameraService.recoverLostImage();

      if (image == null) return;

      await _register(
        title: 'Evidencia recuperada',
        description:
            'Imagen recuperada después de '
            'una interrupción de Android.',
        originalPath: image.path,
        source: 'Recuperación',
        createdAt: DateTime.now(),
        acceleration: null,
        rotation: null,
      );

      _message = 'Fotografía recuperada.';
    } catch (_) {
      _message = 'No se pudo recuperar la fotografía.';
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<bool> deleteInspection(String id) async {
    if (_busy) return false;

    final index = _inspections.indexWhere((item) => item.id == id);

    if (index == -1) return false;

    _busy = true;
    _notify();

    try {
      final removed = _inspections[index];

      final updated = _inspections.where((item) => item.id != id).toList();

      await _storageService.saveInspections(updated);

      _inspections = updated;

      try {
        await _storageService.deletePhoto(removed.imagePath);
      } catch (_) {}

      _message = 'Evidencia eliminada.';

      return true;
    } catch (_) {
      _message = 'No se pudo eliminar la evidencia.';

      return false;
    } finally {
      _busy = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;

    _accelerometerSubscription?.cancel();
    _gyroscopeSubscription?.cancel();

    super.dispose();
  }
}
