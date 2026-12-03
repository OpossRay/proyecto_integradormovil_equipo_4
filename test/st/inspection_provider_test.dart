import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_9/models/inspection.dart';
import 'package:flutter_application_9/models/sensor_reading.dart';
import 'package:flutter_application_9/providers/inspection_provider.dart';
import 'package:flutter_application_9/services/camera_service.dart';
import 'package:flutter_application_9/services/sensor_service.dart';
import 'package:flutter_application_9/services/storage_service.dart';

class FakeCameraService extends CameraService {
  bool cancelled = false;
  bool denied = false;

  @override
  Future<XFile?> takePhoto() async {
    if (denied) {
      throw PlatformException(code: 'camera_access_denied');
    }

    if (cancelled) return null;

    return XFile('test_photo.jpg');
  }

  @override
  Future<XFile?> selectImage() async {
    return XFile('gallery_photo.jpg');
  }
}

class FakeSensorService extends SensorService {
  @override
  Stream<SensorReading> accelerometerStream() {
    return Stream.value(const SensorReading(x: 1, y: 2, z: 9.8));
  }

  @override
  Stream<SensorReading> gyroscopeStream() {
    return Stream.value(const SensorReading(x: 0.1, y: 0.2, z: 0.3));
  }
}

class FakeStorageService extends StorageService {
  FakeStorageService(super.preferences);

  @override
  Future<String> savePhoto(String originalPath, String id) async {
    return '$id.jpg';
  }

  @override
  Future<void> deletePhoto(String path) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late FakeCameraService camera;
  late InspectionProvider provider;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    preferences = await SharedPreferences.getInstance();

    camera = FakeCameraService();

    provider = InspectionProvider(
      camera,
      FakeSensorService(),
      FakeStorageService(preferences),
    );
  });

  tearDown(() {
    provider.dispose();
  });

  test('Convierte una lectura de sensor a JSON', () {
    const reading = SensorReading(x: 1, y: 2, z: 3);

    final recovered = SensorReading.fromJson(reading.toJson());

    expect(recovered.x, 1);
    expect(recovered.y, 2);
    expect(recovered.z, 3);
  });

  test('Registra las lecturas de ambos sensores', () async {
    provider.startSensors();

    await Future<void>.delayed(Duration.zero);

    expect(provider.accelerometer?.z, 9.8);
    expect(provider.gyroscope?.x, 0.1);
  });

  test('Registra una evidencia con fotografia', () async {
    provider.startSensors();

    await Future<void>.delayed(Duration.zero);

    final result = await provider.createInspection(
      title: 'Inspeccion de prueba',
      description: 'Observaciones',
      fromCamera: true,
    );

    expect(result, true);
    expect(provider.inspections.length, 1);

    final inspection = provider.inspections.first;

    expect(inspection.title, 'Inspeccion de prueba');

    expect(inspection.accelerometer?.z, 9.8);

    expect(inspection.gyroscope?.x, 0.1);
  });

  test('Maneja la cancelacion de la camara', () async {
    camera.cancelled = true;

    final result = await provider.createInspection(
      title: 'Prueba cancelada',
      description: '',
      fromCamera: true,
    );

    expect(result, false);
    expect(provider.inspections.isEmpty, true);
    expect(provider.busy, false);
  });

  test('Maneja permisos denegados', () async {
    camera.denied = true;

    final result = await provider.createInspection(
      title: 'Prueba de permisos',
      description: '',
      fromCamera: true,
    );

    expect(result, false);
    expect(provider.inspections.isEmpty, true);
    expect(provider.busy, false);

    expect(provider.message, contains('permisos'));
  });

  test('Recupera evidencias guardadas', () async {
    await provider.createInspection(
      title: 'Evidencia persistente',
      description: '',
      fromCamera: true,
    );

    await preferences.reload();

    final recovered = InspectionProvider(
      camera,
      FakeSensorService(),
      FakeStorageService(preferences),
    );

    expect(recovered.inspections.length, 1);

    expect(recovered.inspections.first.title, 'Evidencia persistente');

    recovered.dispose();
  });

  test('Elimina una evidencia', () async {
    await provider.createInspection(
      title: 'Evidencia temporal',
      description: '',
      fromCamera: true,
    );

    final id = provider.inspections.first.id;

    final result = await provider.deleteInspection(id);

    expect(result, true);
    expect(provider.inspections.isEmpty, true);
  });

  test('Reconstruye una evidencia desde JSON', () {
    final inspection = Inspection(
      id: 'test-id',
      title: 'Prueba',
      description: '',
      imagePath: 'photo.jpg',
      createdAt: DateTime(2026, 12, 3),
      accelerometer: null,
      gyroscope: null,
      source: 'Camara',
    );

    final recovered = Inspection.fromJson(inspection.toJson());

    expect(recovered.id, 'test-id');
    expect(recovered.title, 'Prueba');
    expect(recovered.imagePath, 'photo.jpg');
    expect(recovered.accelerometer, isNull);
  });
}
