import 'package:flutter_test/flutter_test.dart';
import 'package:practica_10/models/activity.dart';

void main() {
  group('Activity model tests', () {
    test('should convert Activity to JSON', () {
      final activity = Activity(
        id: '1',
        title: 'Study Flutter',
        description: 'Practice mobile development',
        category: 'School',
        latitude: 19.8301,
        longitude: -90.5349,
        dateTime: DateTime.parse('2026-11-26T10:00:00'),
      );

      final json = activity.toJson();

      expect(json['id'], '1');
      expect(json['title'], 'Study Flutter');
      expect(json['category'], 'School');
      expect(json['latitude'], 19.8301);
    });

    test('should create Activity from JSON', () {
      final json = {
        'id': '2',
        'title': 'Exercise',
        'description': 'Morning workout',
        'category': 'Personal',
        'imagePath': null,
        'latitude': 19.8,
        'longitude': -90.5,
        'dateTime': '2026-11-26T07:00:00',
      };

      final activity = Activity.fromJson(json);

      expect(activity.id, '2');
      expect(activity.title, 'Exercise');
      expect(activity.category, 'Personal');
      expect(activity.latitude, 19.8);
    });
  });
}
