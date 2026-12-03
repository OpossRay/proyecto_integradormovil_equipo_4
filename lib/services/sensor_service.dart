import 'package:sensors_plus/sensors_plus.dart';

import '../models/sensor_reading.dart';

class SensorService {
  Stream<SensorReading> accelerometerStream() {
    return accelerometerEventStream(
      samplingPeriod: const Duration(milliseconds: 200),
    ).map((event) => SensorReading(x: event.x, y: event.y, z: event.z));
  }

  Stream<SensorReading> gyroscopeStream() {
    return gyroscopeEventStream(
      samplingPeriod: const Duration(milliseconds: 200),
    ).map((event) => SensorReading(x: event.x, y: event.y, z: event.z));
  }
}
