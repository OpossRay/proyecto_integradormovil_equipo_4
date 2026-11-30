class Activity {
  final String id;
  final String title;
  final String description;
  final String category;
  final String? imagePath;
  final double? latitude;
  final double? longitude;
  final DateTime dateTime;

  Activity({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    this.imagePath,
    this.latitude,
    this.longitude,
    required this.dateTime,
  });

  // Convert an Activity object into a JSON-compatible Map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'imagePath': imagePath,
      'latitude': latitude,
      'longitude': longitude,
      'dateTime': dateTime.toIso8601String(),
    };
  }

  // Create an Activity object from a Map.
  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      imagePath: json['imagePath'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      dateTime: DateTime.parse(json['dateTime'] as String),
    );
  }
}
