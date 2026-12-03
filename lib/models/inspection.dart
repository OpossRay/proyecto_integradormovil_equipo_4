import 'sensor_reading.dart';

class Inspection {
  final String id;
  final String title;
  final String description;
  final String imagePath;
  final DateTime createdAt;
  final SensorReading? accelerometer;
  final SensorReading? gyroscope;
  final String source;

  const Inspection({
    required this.id,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.createdAt,
    required this.accelerometer,
    required this.gyroscope,
    required this.source,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imagePath': imagePath,
      'createdAt': createdAt.toIso8601String(),
      'accelerometer': accelerometer?.toJson(),
      'gyroscope': gyroscope?.toJson(),
      'source': source,
    };
  }

  factory Inspection.fromJson(Map<String, dynamic> json) {
    return Inspection(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      imagePath: json['imagePath'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      accelerometer: json['accelerometer'] == null
          ? null
          : SensorReading.fromJson(
              Map<String, dynamic>.from(json['accelerometer'] as Map),
            ),
      gyroscope: json['gyroscope'] == null
          ? null
          : SensorReading.fromJson(
              Map<String, dynamic>.from(json['gyroscope'] as Map),
            ),
      source: json['source'] as String,
    );
  }
}
