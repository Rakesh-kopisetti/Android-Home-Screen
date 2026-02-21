import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_model.dart';
import '../services/widget_update_service.dart';

class TaskProvider extends ChangeNotifier {
  static const String _tasksKey = 'saved_tasks';
  
  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _error;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  List<Task> get pendingTasks => _tasks.where((t) => !t.completed).toList();
  List<Task> get completedTasks => _tasks.where((t) => t.completed).toList();
  int get pendingTaskCount => pendingTasks.length;
  int get completedTaskCount => completedTasks.length;
  int get totalTaskCount => _tasks.length;

  Future<void> loadTasks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTasks = prefs.getString(_tasksKey);
      
      if (savedTasks != null && savedTasks.isNotEmpty) {
        final List<dynamic> taskList = json.decode(savedTasks);
        _tasks = taskList.map((t) => Task.fromJson(t)).toList();
      } else {
        await _loadFromAssets();
      }
      
      _sortTasks();
    } catch (e) {
      print('Error loading tasks: $e');
      _error = 'Failed to load tasks';
      await _loadFromAssets();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadFromAssets() async {
    try {
      final taskJsonString = await rootBundle.loadString('assets/tasks.json');
      final taskData = json.decode(taskJsonString) as Map<String, dynamic>;
      final taskList = taskData['tasks'] as List<dynamic>;
      _tasks = taskList.map((t) => Task.fromJson(t as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Error loading from assets: $e');
      _tasks = [];
    }
  }

  Future<void> _saveTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = json.encode(_tasks.map((t) => t.toJson()).toList());
      await prefs.setString(_tasksKey, tasksJson);
      
      final service = WidgetUpdateService();
      await service.updateTaskWidget();
    } catch (e) {
      print('Error saving tasks: $e');
    }
  }

  void _sortTasks() {
    _tasks.sort((a, b) {
      if (a.completed != b.completed) {
        return a.completed ? 1 : -1;
      }
      final priorityOrder = {TaskPriority.high: 0, TaskPriority.medium: 1, TaskPriority.low: 2};
      final priorityCompare = priorityOrder[a.priority]!.compareTo(priorityOrder[b.priority]!);
      if (priorityCompare != 0) return priorityCompare;
      return b.createdAt.compareTo(a.createdAt);
    });
  }

  Future<void> addTask(Task task) async {
    _tasks.insert(0, task);
    _sortTasks();
    notifyListeners();
    await _saveTasks();
  }

  Future<void> updateTask(Task updatedTask) async {
    final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
    if (index >= 0) {
      _tasks[index] = updatedTask;
      _sortTasks();
      notifyListeners();
      await _saveTasks();
    }
  }

  Future<void> deleteTask(String taskId) async {
    _tasks.removeWhere((t) => t.id == taskId);
    notifyListeners();
    await _saveTasks();
  }

  Future<void> toggleTaskCompletion(String taskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index >= 0) {
      final task = _tasks[index];
      _tasks[index] = task.copyWith(completed: !task.completed);
      _sortTasks();
      notifyListeners();
      await _saveTasks();
    }
  }

  Future<void> clearCompletedTasks() async {
    _tasks.removeWhere((t) => t.completed);
    notifyListeners();
    await _saveTasks();
  }

  Future<void> refreshTasks() async {
    await loadTasks();
  }

  String generateTaskId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}
