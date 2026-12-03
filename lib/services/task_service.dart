import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/task.dart';

class TaskService {
  static const String _storageKey = 'planifica_tasks';

  final SharedPreferences _preferences;
  final Uuid _uuid = const Uuid();

  TaskService(this._preferences);

  List<Task> fetchAll() {
    final storedData = _preferences.getString(_storageKey);

    if (storedData == null || storedData.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(storedData) as List<dynamic>;

    return decoded.map((item) {
      return Task.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();
  }

  Future<void> _saveAll(List<Task> tasks) async {
    final encoded = jsonEncode(
      tasks.map((task) => task.toJson()).toList(),
    );

    final saved = await _preferences.setString(
      _storageKey,
      encoded,
    );

    if (!saved) {
      throw StateError('No se pudieron guardar las tareas');
    }
  }

  Future<void> create(String title) async {
    final tasks = fetchAll();

    final task = Task(
      id: _uuid.v4(),
      title: title,
      createdAt: DateTime.now(),
    );

    tasks.insert(0, task);

    await _saveAll(tasks);
  }

  Future<void> toggle(String id) async {
    final tasks = fetchAll();

    final index = tasks.indexWhere(
      (task) => task.id == id,
    );

    if (index == -1) return;

    tasks[index] = tasks[index].copyWith(
      completed: !tasks[index].completed,
    );

    await _saveAll(tasks);
  }

  Future<void> delete(String id) async {
    final tasks = fetchAll();

    tasks.removeWhere((task) => task.id == id);

    await _saveAll(tasks);
  }

  Future<void> update(String id, String title) async {
    final tasks = fetchAll();

    final index = tasks.indexWhere(
      (task) => task.id == id,
    );

    if (index == -1) return;

    tasks[index] = tasks[index].copyWith(
      title: title,
    );

    await _saveAll(tasks);
  }
}
