import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/activity.dart';

class ActivityService {
  static const String _storageKey = 'activities';

  // Retrieve all saved activities.
  Future<List<Activity>> getActivities() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_storageKey);

    if (data == null) {
      return [];
    }

    final List<dynamic> decodedData = jsonDecode(data);

    return decodedData
        .map((item) => Activity.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // Save an activity.
  Future<void> saveActivity(Activity activity) async {
    final activities = await getActivities();

    activities.add(activity);

    await _saveAll(activities);
  }

  // Update an existing activity.
  Future<void> updateActivity(Activity updatedActivity) async {
    final activities = await getActivities();

    final index = activities.indexWhere(
      (activity) => activity.id == updatedActivity.id,
    );

    if (index == -1) {
      return;
    }

    activities[index] = updatedActivity;

    await _saveAll(activities);
  }

  // Delete an activity.
  Future<void> deleteActivity(String id) async {
    final activities = await getActivities();

    activities.removeWhere((activity) => activity.id == id);

    await _saveAll(activities);
  }

  // Store the complete activity list as JSON.
  Future<void> _saveAll(List<Activity> activities) async {
    final prefs = await SharedPreferences.getInstance();

    final String encodedData = jsonEncode(
      activities.map((activity) => activity.toJson()).toList(),
    );

    await prefs.setString(_storageKey, encodedData);
  }
}
