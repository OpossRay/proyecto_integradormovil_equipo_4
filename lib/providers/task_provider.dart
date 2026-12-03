import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../services/task_service.dart';

class TaskProvider extends ChangeNotifier {
  final TaskService _service;

  TaskProvider(this._service) {
    _tasks = _service.fetchAll();
  }

  List<Task> _tasks = [];

  bool _isSaving = false;
  String? _error;

  List<Task> get tasks => List.unmodifiable(_tasks);

  bool get isSaving => _isSaving;
  String? get error => _error;

  int get totalCount => _tasks.length;

  int get pendingCount => _tasks.where((task) => !task.completed).length;

  int get completedCount => _tasks.where((task) => task.completed).length;

  Future<void> _execute(
    Future<void> Function() operation,
  ) async {
    if (_isSaving) return;

    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      await operation();
      _tasks = _service.fetchAll();
    } catch (e) {
      _error = 'No se pudo completar la operación';
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> add(String title) async {
    final value = title.trim();

    if (value.isEmpty) return;

    await _execute(() => _service.create(value));
  }

  Future<void> toggle(String id) async {
    await _execute(() => _service.toggle(id));
  }

  Future<void> remove(String id) async {
    await _execute(() => _service.delete(id));
  }

  Future<void> update(String id, String title) async {
    final value = title.trim();

    if (value.isEmpty) return;

    await _execute(
      () => _service.update(id, value),
    );
  }
}
