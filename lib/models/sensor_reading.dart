class SensorReading {
  final double x;
  final double y;
  final double z;

  const SensorReading({required this.x, required this.y, required this.z});

  Map<String, dynamic> toJson() {
    return {'x': x, 'y': y, 'z': z};
  }

  factory SensorReading.fromJson(Map<String, dynamic> json) {
    return SensorReading(
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      z: (json['z'] as num).toDouble(),
    );
  }
}
